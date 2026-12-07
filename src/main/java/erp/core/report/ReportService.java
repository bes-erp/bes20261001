package erp.core.report;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import jakarta.annotation.PostConstruct;
import jakarta.annotation.Resource;
import jakarta.servlet.ServletContext;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Service;

import erp.core.service.CommonService;
import erp.core.util.ServerEnv;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;
import net.sf.jasperreports.engine.DefaultJasperReportsContext;
import net.sf.jasperreports.engine.JRParameter;
import net.sf.jasperreports.engine.JasperCompileManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.engine.JasperReportsContext;
import net.sf.jasperreports.engine.data.JRMapCollectionDataSource;
import net.sf.jasperreports.engine.util.JRLoader;
import net.sf.jasperreports.export.Exporter;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;

/**
* =====================================================================================
* @packageName    		: erp.core.report
* @fileName       		: ReportService.java
* @author         		: Built1
* @date           		: 2026.12.07
* @description    		: 리포트(재스퍼) 공통 처리 : 양식 읽기 · 컴파일 캐시 → MyBatis 조회 → 데이터 채우기 → PDF · XLSX 변환
*                         - 데이터 : 업무 Mapper SQL(commonService.selectList) 결과를 JRMapCollectionDataSource 로 넘김
*                                    (양식 안에 SQL · DB 접속정보를 두지 않음, 컬럼명은 대문자로 맞춤 → 양식 필드명도 대문자)
*                         - 양식   : {template}.jrxml 를 처음 한 번 컴파일해서 메모리에 보관 (local 환경은 매번 다시 읽음 : 양식 수정 바로 확인)
*                                    jrxml 이 없고 {template}.jasper 만 있으면 그대로 사용
*                         - 결과   : 파일로 저장하지 않고 byte[] 로 돌려줌 (ReportController 가 응답에 바로 씀)
*                         - 양식 파라미터 (공통) : P_TITLE 제목, P_PRINT_USER 출력자, P_PRINT_DATE 출력일시 + 조회조건 (이름 그대로)
*                         - 두드림 방식과 다른 점 : javac 외부 실행(JRJavacCompiler2) · DriverManager 직접 연결 · WEB-INF 에 PDF 저장 사용 안 함
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.12.07        	Built1             최초 생성
*/
@Slf4j
@Service("reportService")
public class ReportService {

    public static final String TYPE_PDF  = "PDF";
    public static final String TYPE_XLSX = "XLSX";

    // 버전에 따라 패키지가 달라 이름으로 찾음 (7.x : jasperreports-pdf 모듈, 6.x : 코어)
    private static final String[] PDF_EXPORTERS  = { "net.sf.jasperreports.pdf.JRPdfExporter",
                                                     "net.sf.jasperreports.engine.export.JRPdfExporter" };
    private static final String[] XLSX_EXPORTERS = { "net.sf.jasperreports.engine.export.ooxml.JRXlsxExporter" };

    // 양식 컴파일러 (jasperreports-jdt 가 있으면 JDT, 없으면 JDK 내장 javac 를 같은 프로세스에서 사용)
    private static final String[] JDT_COMPILERS  = { "net.sf.jasperreports.jdt.JRJdtCompiler",
                                                     "net.sf.jasperreports.engine.design.JRJdtCompiler" };
    private static final String   JAVAC_COMPILER = "net.sf.jasperreports.engine.design.JRJavacCompiler";

    private static final DateTimeFormatter PRINT_DATE = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final DateTimeFormatter FILE_DATE  = DateTimeFormatter.ofPattern("yyyyMMdd_HHmmss");

    @Resource(name = "commonService")
    private CommonService commonService;

    @Autowired
    private ServletContext servletContext;

    // 컴파일한 양식 (리포트ID → 양식)
    private final Map<String, JasperReport> reportCache = new ConcurrentHashMap<>();

    /**
     * 재스퍼 설정 (서버 기동 시 1회)
     * - 컴파일 임시 폴더 : Tomcat 임시 폴더 (기본값 user.dir 은 쓰기 권한이 없을 수 있음 : 두드림 "파일 엑세스 거부" 오류)
     * - JDT 가 없을 때 : javac(JDK 내장)에 WEB-INF/classes · lib 를 classpath 로 넘김 (Tomcat 은 java.class.path 에 웹앱 jar 가 없음)
     */
    @PostConstruct
    public void init() {

        DefaultJasperReportsContext ctx = DefaultJasperReportsContext.getInstance();

        File objTemp = (File) servletContext.getAttribute(ServletContext.TEMPDIR);
        String sTemp = (objTemp != null) ? objTemp.getAbsolutePath() : System.getProperty("java.io.tmpdir");
        ctx.setProperty("net.sf.jasperreports.compiler.temp.dir", sTemp);

        if (findClass(JDT_COMPILERS) == null && findClass(new String[] { JAVAC_COMPILER }) != null) {
            ctx.setProperty("net.sf.jasperreports.compiler.java", JAVAC_COMPILER);
            ctx.setProperty("net.sf.jasperreports.compiler.classpath", webappClassPath());
            log.info("## [ REPORT ] 양식 컴파일러 : javac (JDT 없음)");
        }

        log.info("## [ REPORT ] 재스퍼 설정 완료 (임시 폴더 : {})", sTemp);
    }

    /**
     * 리포트 출력
     * @param def     리포트 정의
     * @param param   조회조건 (ReportDef.paramNames 만)
     * @param outType PDF | XLSX
     * @return 출력 결과 (내용 · 파일 이름 · Content-Type)
     */
    public ReportFile export(ReportDef def, Map<String, Object> param, String outType) throws Exception {

        String sType = TYPE_XLSX.equalsIgnoreCase(outType) ? TYPE_XLSX : TYPE_PDF;

        // 1. 양식
        JasperReport report = getReport(def);

        // 2. 데이터 : 업무 SQL 그대로 (컬럼명 대문자)
        List<Map<String, Object>> rows = commonService.selectList(def.sqlId(), param);
        List<Map<String, ?>> data = new ArrayList<>(rows == null ? 0 : rows.size());
        if (rows != null) {
            for (Map<String, Object> row : rows) {
                data.add(upperKeys(row));
            }
        }

        // 3. 양식 파라미터
        Map<String, Object> reportParam = new HashMap<>(param);
        reportParam.put("P_TITLE",      def.title());
        reportParam.put("P_PRINT_USER", SessionUserInfo.getUserNm());
        reportParam.put("P_PRINT_DATE", LocalDateTime.now().format(PRINT_DATE));
        reportParam.put(JRParameter.REPORT_LOCALE, Locale.KOREA);

        // 4. 채우기 → 변환
        JasperPrint print = JasperFillManager.fillReport(report, reportParam, new JRMapCollectionDataSource(data));
        byte[] bytes = exportTo(print, TYPE_XLSX.equals(sType) ? XLSX_EXPORTERS : PDF_EXPORTERS);

        String sFileName = def.title() + "_" + LocalDateTime.now().format(FILE_DATE) + (TYPE_XLSX.equals(sType) ? ".xlsx" : ".pdf");
        String sContent  = TYPE_XLSX.equals(sType) ? "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" : "application/pdf";

        log.debug("## [ REPORT ] {} {} : {}건, {} bytes", def.reportId(), sType, data.size(), bytes.length);

        return new ReportFile(bytes, sFileName, sContent);
    }

    /**
     * 양식 조회 : jrxml 컴파일 (없으면 .jasper), local 이 아니면 캐시
     */
    private JasperReport getReport(ReportDef def) throws Exception {

        boolean bCache = !ServerEnv.isLocal();

        if (bCache) {
            JasperReport cached = reportCache.get(def.reportId());
            if (cached != null) return cached;
        }

        JasperReport report;
        ClassPathResource jrxml  = new ClassPathResource(def.template() + ".jrxml");
        ClassPathResource jasper = new ClassPathResource(def.template() + ".jasper");

        if (jrxml.exists()) {
            try (InputStream in = jrxml.getInputStream()) {
                report = JasperCompileManager.compileReport(in);
            }
        } else if (jasper.exists()) {
            try (InputStream in = jasper.getInputStream()) {
                report = (JasperReport) JRLoader.loadObject(in);
            }
        } else {
            throw new IllegalArgumentException("리포트 양식이 없습니다. (" + def.template() + ".jrxml)");
        }

        if (bCache) reportCache.put(def.reportId(), report);

        return report;
    }

    /**
     * 변환 (PDF · XLSX) : 응답에 쓸 byte[]
     */
    @SuppressWarnings({ "unchecked", "rawtypes" })
    private byte[] exportTo(JasperPrint print, String[] exporterNames) throws Exception {

        Class<?> cls = findClass(exporterNames);
        if (cls == null) {
            throw new IllegalStateException("리포트 변환 모듈이 없습니다. (" + exporterNames[0] + ", pom.xml 확인)");
        }

        Exporter exporter = (Exporter) cls.getConstructor(JasperReportsContext.class).newInstance(DefaultJasperReportsContext.getInstance());

        ByteArrayOutputStream out = new ByteArrayOutputStream();
        exporter.setExporterInput(new SimpleExporterInput(print));
        exporter.setExporterOutput(new SimpleOutputStreamExporterOutput(out));
        exporter.exportReport();

        return out.toByteArray();
    }

    // 컬럼명 대문자 (DB 종류 · 별칭 표기와 관계없이 양식 필드명 대문자로 통일)
    private Map<String, Object> upperKeys(Map<String, Object> row) {
        Map<String, Object> map = new LinkedHashMap<>();
        for (Map.Entry<String, Object> e : row.entrySet()) {
            map.put(e.getKey() == null ? null : e.getKey().toUpperCase(Locale.ROOT), e.getValue());
        }
        return map;
    }

    // 웹앱 classpath : WEB-INF/classes + WEB-INF/lib/*.jar
    private String webappClassPath() {
        List<String> list = new ArrayList<>();

        String sClasses = servletContext.getRealPath("/WEB-INF/classes");
        if (sClasses != null) list.add(sClasses);

        String sLib = servletContext.getRealPath("/WEB-INF/lib");
        File[] jars = (sLib == null) ? null : new File(sLib).listFiles((d, n) -> n.endsWith(".jar"));
        if (jars != null) {
            for (File f : jars) list.add(f.getAbsolutePath());
        }

        return String.join(File.pathSeparator, list);
    }

    // 클래스 찾기 (없으면 null)
    private Class<?> findClass(String[] names) {
        for (String s : names) {
            try {
                return Class.forName(s);
            } catch (ClassNotFoundException | LinkageError e) {
                // 다음 후보
            }
        }
        return null;
    }

    /**
     * 출력 결과
     * @param bytes       내용
     * @param fileName    파일 이름 (제목_yyyyMMdd_HHmmss.pdf)
     * @param contentType Content-Type
     */
    public record ReportFile(byte[] bytes, String fileName, String contentType) {
    }
}
