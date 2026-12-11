package erp.core.excel.web;

import java.io.InputStream;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.DateUtil;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MultipartHttpServletRequest;

import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
 * 엑셀 업로드 읽기 (공통) : 화면 libGrid.js gfn_excelImport → FileUpTransfer → readExcel.do
 * <pre>
 * - 넥사크로 XENI(XExportImportServlet) 대신 서버에서 직접 읽음 (2026.12.11)
 *   · XENI 는 파일명에 ( ) [ ] ; 공백 등이 있으면 거부 (같은 파일을 두 번 받으면 브라우저가 "이름 (1).xlsx" 로 저장)
 *   · XENI 는 지정한 시트(Sheet1)가 없으면 오류 (엑셀다운로드 때 시트명을 바꾼 화면 : 휴무일등록 "휴무일")
 * - 시트 : SHEET 이름이 있으면 그 시트, 없으면 첫 번째 시트
 * - 결과 outExcel : 컬럼 COL0 ~ COLn (모두 문자), 1행 = 제목(머리글), 2행부터 데이터
 *   · 날짜 셀 : yyyyMMdd (시각이 있으면 yyyyMMddHHmmss), 숫자 : 쉼표 없는 숫자 (1000, 12.5), 수식 : 계산된 값
 * - 로그인 사용자만, xlsx · xls, 최대 MAX_MB MB · MAX_ROWS 행 · MAX_COLS 열
 * - 읽지 못하면 JM-ALT-10570 (엑셀 파일을 읽을 수 없습니다 ... ({1}))
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.11  Built1    최초 생성
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "excel")
public class ExcelController {

    private static final int MAX_MB   = 20;
    private static final int MAX_ROWS = 10000;
    private static final int MAX_COLS = 200;

    /**
     * 엑셀 파일 읽기
     * @param request multipart (파일 1개, SHEET : 시트명 - 생략 가능)
     * @return outExcel (COL0 ~ COLn), SHEET_NM (읽은 시트)
     */
    @RequestMapping(value = "readExcel.do")
    public NexacroResult readExcel(MultipartHttpServletRequest request) throws Exception {

        SessionUserInfo.getLoginUserRequired();

        // 1. 파일 (첫 번째)
        MultipartFile file = null;
        for (List<MultipartFile> list : request.getMultiFileMap().values()) {
            for (MultipartFile f : list) {
                if (f != null && !f.isEmpty()) { file = f; break; }
            }
            if (file != null) break;
        }
        if (file == null) fail("파일 없음");

        String sName = file.getOriginalFilename() == null ? "" : file.getOriginalFilename();
        String sLow  = sName.toLowerCase();
        if (!sLow.endsWith(".xlsx") && !sLow.endsWith(".xls")) fail("xlsx · xls 파일만 : " + sName);
        if (file.getSize() > MAX_MB * 1024L * 1024L)              fail(MAX_MB + "MB 초과 : " + sName);

        // 2. 읽기
        String sSheet = request.getParameter("SHEET");
        List<Map<String, Object>> rows = new ArrayList<>();
        String sReadSheet;

        try (InputStream in = file.getInputStream(); Workbook wb = WorkbookFactory.create(in)) {

            Sheet sheet = (sSheet == null || sSheet.trim().isEmpty()) ? null : wb.getSheet(sSheet.trim());
            if (sheet == null) sheet = wb.getSheetAt(0);
            sReadSheet = sheet.getSheetName();

            int nLastRow = Math.min(sheet.getLastRowNum(), MAX_ROWS);
            int nCols    = 0;
            for (int r = 0; r <= nLastRow; r++) {
                Row row = sheet.getRow(r);
                if (row != null) nCols = Math.max(nCols, row.getLastCellNum());
            }
            nCols = Math.min(Math.max(nCols, 0), MAX_COLS);

            for (int r = 0; r <= nLastRow; r++) {
                Row row = sheet.getRow(r);
                Map<String, Object> m = new LinkedHashMap<>();
                for (int c = 0; c < nCols; c++) {
                    Cell cell = (row == null) ? null : row.getCell(c);
                    m.put("COL" + c, cellText(cell));
                }
                rows.add(m);
            }
        } catch (IllegalArgumentException e) {
            throw e;
        } catch (Exception e) {
            log.warn("## [ EXCEL ] 읽기 실패 : {} - {}", sName, e.toString());
            fail(e.getClass().getSimpleName() + (e.getMessage() == null ? "" : " : " + e.getMessage()));
            return null;
        }

        log.debug("## [ EXCEL ] 읽기 : {} / 시트 {} / {}행", sName, sReadSheet, rows.size());

        NexacroResult result = new NexacroResult();
        result.addDataSet("outExcel", rows);
        result.addVariable("SHEET_NM", sReadSheet);
        return result;
    }

    /** 셀 → 문자 (날짜 yyyyMMdd(HHmmss), 숫자 쉼표 없음, 수식은 계산된 값) */
    private static String cellText(Cell cell) {
        if (cell == null) return "";

        CellType type = cell.getCellType();
        if (type == CellType.FORMULA) type = cell.getCachedFormulaResultType();

        switch (type) {
            case NUMERIC:
                if (DateUtil.isCellDateFormatted(cell)) {
                    Date d = cell.getDateCellValue();
                    if (d == null) return "";
                    Calendar cal = Calendar.getInstance();
                    cal.setTime(d);
                    boolean bTime = cal.get(Calendar.HOUR_OF_DAY) != 0 || cal.get(Calendar.MINUTE) != 0 || cal.get(Calendar.SECOND) != 0;
                    return new SimpleDateFormat(bTime ? "yyyyMMddHHmmss" : "yyyyMMdd").format(d);
                }
                return BigDecimal.valueOf(cell.getNumericCellValue()).stripTrailingZeros().toPlainString();
            case STRING:
                return cell.getStringCellValue() == null ? "" : cell.getStringCellValue();
            case BOOLEAN:
                return cell.getBooleanCellValue() ? "TRUE" : "FALSE";
            default:
                return "";
        }
    }

    private static void fail(String sDetail) {
        throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10570", sDetail));   // 엑셀 파일을 읽을 수 없습니다. ... ({1})
    }
}
