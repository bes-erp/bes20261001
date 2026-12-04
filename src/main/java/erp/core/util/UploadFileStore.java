package erp.core.util;

import java.io.File;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashSet;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

import jakarta.servlet.ServletContext;

/**
 * 업로드 파일 저장 위치 · 이름 공통 처리 (공지사항 첨부파일 등)
 * <pre>
 * - 저장 폴더 : 프로파일 값 (절대 경로 또는 웹 루트 기준 상대 경로 예. WEB-INF/import/sys), 없으면 자동 생성
 *               웹 루트를 알 수 없으면(압축 WAR 실행 등) Tomcat 폴더(catalina.base) 기준
 * - 저장 파일 : 저장 폴더 / yyyyMM / 임의값(UUID, 확장자 없음) → 올린 파일 이름 · 확장자로 실행 · 덮어쓰기 불가
 * - DB 에는 저장 폴더 기준 상대 경로(yyyyMM/UUID)만 저장, 읽을 때 저장 폴더 밖 경로는 거부
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.04  Built1    최초 생성 (공지사항 첨부파일 SYS14010M · SYS14010P)
 * 2026.12.04  Built1    상대 경로 기준을 Tomcat 폴더 → 웹 루트로 변경 (업무 약어 폴더 예. WEB-INF/import/sys)
 * 2026.12.04  Built1    웹 루트를 WEB-INF/web.xml 위치로 찾음 (이클립스 m2e-wtp 에서 getRealPath("/") 가 target 폴더를 가리킴)
 * </pre>
 */
public final class UploadFileStore {

    private UploadFileStore() {
    }

    /**
     * 저장 폴더 (없으면 생성)
     * @param sPath    프로파일 값 (절대 경로 또는 상대 경로)
     * @param sDefault 프로파일 값이 비어 있을 때 사용할 상대 경로 (예. WEB-INF/import/sys)
     * @param ctx      서블릿 컨텍스트 (상대 경로 기준 웹 루트, null 이면 Tomcat 폴더 기준)
     * @return 저장 폴더 (정규 경로)
     * @throws IllegalStateException 폴더를 만들 수 없거나 쓸 수 없음 (JM-ERR-10180)
     */
    public static File baseDir(String sPath, String sDefault, ServletContext ctx) {

        String sDir = (sPath == null || sPath.trim().isEmpty()) ? sDefault : sPath.trim();

        File objDir = new File(sDir);
        if (!objDir.isAbsolute()) {
            File objRoot = webRoot(ctx);
            objDir = objRoot != null ? new File(objRoot, sDir)
                                     : new File(System.getProperty("catalina.base", System.getProperty("user.dir", ".")), sDir);
        }

        try {
            objDir = objDir.getCanonicalFile();
        } catch (IOException e) {
            throw new IllegalStateException(MessageFinder.getMessage("JM-ERR-10180", sDir), e);   // 첨부파일 저장 폴더를 사용할 수 없습니다. ({1})
        }

        if (!objDir.isDirectory() && !objDir.mkdirs()) {
            throw new IllegalStateException(MessageFinder.getMessage("JM-ERR-10180", objDir.getPath()));   // 첨부파일 저장 폴더를 사용할 수 없습니다. ({1})
        }
        if (!objDir.canWrite()) {
            throw new IllegalStateException(MessageFinder.getMessage("JM-ERR-10180", objDir.getPath()));   // 첨부파일 저장 폴더를 사용할 수 없습니다. ({1})
        }
        return objDir;
    }

    /**
     * 웹 루트 폴더 : WEB-INF/web.xml 이 있는 폴더 기준 (모르면 null)
     * <pre>
     * - getRealPath("/") 를 쓰지 않는 이유 : 이클립스(m2e-wtp)는 웹 루트가 target\m2e-wtp\web-resources 와 src\main\webapp 두 곳이라
     *   getRealPath("/") 가 target\m2e-wtp\web-resources 를 돌려줌 → 소스 webapp 의 WEB-INF\import 가 아닌 곳을 보게 됨
     * - web.xml 은 실제 웹 루트(이클립스 : src\main\webapp, 운영 : 압축 푼 WAR 폴더)에만 있음
     * </pre>
     */
    private static File webRoot(ServletContext ctx) {

        if (ctx == null) return null;

        String sWebXml = ctx.getRealPath("/WEB-INF/web.xml");
        if (sWebXml != null) {
            File objWebXml = new File(sWebXml);
            if (objWebXml.isFile()) return objWebXml.getParentFile().getParentFile();
        }

        String sRoot = ctx.getRealPath("/");
        return sRoot == null ? null : new File(sRoot);
    }

    /**
     * 새 파일 상대 경로 : yyyyMM/UUID (월 폴더는 저장 시 생성)
     */
    public static String newRelativePath() {
        return LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM")) + "/" + UUID.randomUUID().toString().replace("-", "");
    }

    /**
     * 상대 경로 → 실제 파일 (저장 폴더 밖이면 null : ../ 등 경로 조작 방지)
     */
    public static File resolve(File objBase, String sRelative) {

        if (objBase == null || sRelative == null || sRelative.trim().isEmpty()) return null;

        try {
            File objFile = new File(objBase, sRelative.replace('\\', '/')).getCanonicalFile();
            String sBase = objBase.getCanonicalPath() + File.separator;

            return objFile.getPath().startsWith(sBase) ? objFile : null;
        } catch (IOException e) {
            return null;
        }
    }

    /**
     * 올린 파일 이름 정리 : 경로 제거 (일부 브라우저는 전체 경로 전송), 제어 문자 제거, 300자
     */
    public static String cleanFileName(String sName) {

        String s = sName == null ? "" : sName;
        s = s.substring(Math.max(s.lastIndexOf('/'), s.lastIndexOf('\\')) + 1);
        s = s.replaceAll("[\\p{Cntrl}]", "").trim();

        if (s.length() > 300) s = s.substring(s.length() - 300);
        return s;
    }

    /**
     * 확장자 (소문자, 점 제외, 없으면 "")
     */
    public static String extension(String sName) {

        String s = sName == null ? "" : sName;
        int nDot = s.lastIndexOf('.');

        return (nDot < 0 || nDot == s.length() - 1) ? "" : s.substring(nDot + 1).toLowerCase(Locale.ROOT);
    }

    /**
     * 확장자 목록 (쉼표 구분 문자열 → 소문자 Set, 점 · 공백 제거), 비어 있으면 기본 목록
     */
    public static Set<String> extensionSet(String sList, String sDefault) {

        String s = (sList == null || sList.trim().isEmpty()) ? sDefault : sList;
        Set<String> set = new LinkedHashSet<>();

        for (String sItem : s.split(",")) {
            String sExt = sItem.trim().replaceFirst("^\\*?\\.", "").toLowerCase(Locale.ROOT);
            if (!sExt.isEmpty()) set.add(sExt);
        }
        return set;
    }

    /**
     * 파일 삭제 (없거나 실패해도 오류 없음) : 삭제 여부 반환
     */
    public static boolean deleteQuietly(File objFile) {
        try {
            return objFile != null && objFile.isFile() && objFile.delete();
        } catch (SecurityException e) {
            return false;
        }
    }
}
