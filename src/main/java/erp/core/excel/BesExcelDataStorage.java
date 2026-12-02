package erp.core.excel;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletResponse;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.java.xapi.data.VariableList;
import com.nexacro.java.xeni.extend.XeniExcelDataStorageBase;
import com.nexacro.java.xeni.extend.XeniExcelDataStorageDef;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
* =====================================================================================
* @packageName    		: erp.core.excel
* @fileName       		: BesExcelDataStorage.java
* @author         		: Built1
* @date           		: 2026.12.02
* @description    		: 엑셀 다운로드(xlsx) 후처리 후 저장 · 응답은 XENI 기본 처리(XeniExcelDataStorageDef)에 맡김
*                         1) 머리글(1행) 틀 고정
*                         2) 컬럼 너비 : 머리글 · 데이터 중 가장 긴 글자에 맞춤 (한글 2칸 · 영문/숫자 1칸 기준 + 여백 2)
*                            최소 MIN_WIDTH, 최대 MAX_WIDTH (글자 수 기준)
*                         3) 최대 너비를 넘는 컬럼 : 자동 줄바꿈 + 행 높이를 줄 수에 맞춤 (글자 잘림 방지)
*                         - xlsx 가 아니거나(CSV 등) 후처리 중 오류가 나면 원래 파일 그대로 저장
*                         - 주의 : XeniExcelDataStorageDef 를 상속하면 XENI 가 확장을 쓰지 않고 기본 저장을 하므로 인터페이스를 직접 구현하고 위임
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.12.02        	Built1             최초 생성
*/
public class BesExcelDataStorage implements XeniExcelDataStorageBase {

    private static final Logger log = LoggerFactory.getLogger(BesExcelDataStorage.class);

    /** 컬럼 최대 너비 (글자 수, 한글은 2칸) : 넘으면 줄바꿈 */
    private static final int MAX_WIDTH = 60;

    /** 컬럼 최소 너비 (글자 수) */
    private static final int MIN_WIDTH = 6;

    /** 컬럼 좌우 여백 (글자 수) */
    private static final int PADDING = 2;

    /** 엑셀 컬럼 너비 최대값 (POI 제한 255 글자) */
    private static final int EXCEL_MAX_CHARS = 255;

    /** XENI 기본 저장 (파일 저장 · 다운로드 주소 응답) */
    private final XeniExcelDataStorageDef storage = new XeniExcelDataStorageDef();

    @Override
    public InputStream loadTargetStream(String path) throws Exception {
        return storage.loadTargetStream(path);
    }

    @Override
    public String saveImportStream(VariableList variables, InputStream in, String path) throws Exception {
        return storage.saveImportStream(variables, in, path);
    }

    @Override
    public int saveExportStream(VariableList variables, DataSet dataSet, ByteArrayOutputStream out,
                                String path, String url, HttpServletResponse response) throws Exception {
        return storage.saveExportStream(variables, dataSet, arrange(out), path, url, response);
    }

    @Override
    public DataSet saveExportStream(VariableList variables, DataSet dataSet, ByteArrayOutputStream out,
                                    String path, String url) throws Exception {
        return storage.saveExportStream(variables, dataSet, arrange(out), path, url);
    }

    /**
     * 엑셀(xlsx) 후처리 : 머리글 틀 고정 · 컬럼 너비 자동 · 긴 글자 줄바꿈
     * @param out XENI 가 만든 엑셀 파일
     * @return 후처리한 엑셀 파일 (xlsx 가 아니거나 오류 시 원래 파일)
     */
    private ByteArrayOutputStream arrange(ByteArrayOutputStream out) {

        byte[] bytes = out.toByteArray();

        // xlsx (zip : PK) 만 처리
        if (bytes.length < 4 || bytes[0] != 'P' || bytes[1] != 'K') return out;

        try (XSSFWorkbook workbook = new XSSFWorkbook(new ByteArrayInputStream(bytes))) {

            DataFormatter formatter = new DataFormatter();
            Map<Short, CellStyle> wrapStyles = new HashMap<>();

            for (int s = 0; s < workbook.getNumberOfSheets(); s++) {
                Sheet sheet = workbook.getSheetAt(s);
                if (sheet.getPhysicalNumberOfRows() == 0) continue;

                // 1. 머리글(1행) 틀 고정
                sheet.createFreezePane(0, 1, 0, 1);

                // 2. 컬럼별 가장 긴 글자 너비
                int colCount = 0;
                for (Row row : sheet) colCount = Math.max(colCount, row.getLastCellNum());

                double[] widths = new double[Math.max(colCount, 0)];

                for (Row row : sheet) {
                    for (Cell cell : row) {
                        int c = cell.getColumnIndex();
                        if (c >= widths.length) continue;
                        for (String line : formatter.formatCellValue(cell).split("\r?\n")) {
                            widths[c] = Math.max(widths[c], textWidth(line));
                        }
                    }
                }

                // 3. 너비 지정 (최소 ~ 최대), 최대를 넘는 컬럼은 줄바꿈 대상
                boolean[] wrapCols = new boolean[widths.length];

                for (int c = 0; c < widths.length; c++) {
                    double chars = widths[c] + PADDING;
                    if (chars > MAX_WIDTH) wrapCols[c] = true;
                    chars = Math.min(Math.max(chars, MIN_WIDTH), Math.min(MAX_WIDTH, EXCEL_MAX_CHARS));
                    sheet.setColumnWidth(c, (int) Math.round(chars * 256));
                }

                // 4. 최대 너비를 넘는 글자 : 줄바꿈 + 행 높이
                float lineHeight = sheet.getDefaultRowHeightInPoints();

                for (Row row : sheet) {
                    int lines = 1;
                    for (Cell cell : row) {
                        int c = cell.getColumnIndex();
                        if (c >= wrapCols.length || !wrapCols[c]) continue;

                        String text = formatter.formatCellValue(cell);
                        if (text.isEmpty()) continue;

                        int cellLines = 0;
                        for (String line : text.split("\r?\n")) {
                            cellLines += Math.max(1, (int) Math.ceil(textWidth(line) / (MAX_WIDTH - PADDING)));
                        }
                        lines = Math.max(lines, cellLines);

                        CellStyle org = cell.getCellStyle();
                        CellStyle wrap = wrapStyles.get(org.getIndex());
                        if (wrap == null) {
                            wrap = workbook.createCellStyle();
                            wrap.cloneStyleFrom(org);
                            wrap.setWrapText(true);
                            wrapStyles.put(org.getIndex(), wrap);
                        }
                        cell.setCellStyle(wrap);
                    }
                    if (lines > 1) row.setHeightInPoints(Math.max(row.getHeightInPoints(), lines * lineHeight + 2));
                }
            }

            ByteArrayOutputStream result = new ByteArrayOutputStream(bytes.length);
            workbook.write(result);
            return result;

        } catch (Exception e) {
            log.warn("## [ EXCEL ] 다운로드 후처리 실패 (원래 파일로 저장) : {}", e.getMessage());
            return out;
        }
    }

    /**
     * 글자 너비 (엑셀 너비 단위 : 숫자 0 한 글자 = 1) : 한글 · 한자 · 전각 1.8, 영문 대문자 1.2, 그 외 1
     */
    private static double textWidth(String text) {
        double width = 0;
        for (int i = 0; i < text.length(); i++) {
            char ch = text.charAt(i);
            if (ch >= 0x1100)               width += 1.8;
            else if (ch >= 'A' && ch <= 'Z') width += 1.2;
            else                             width += 1.0;
        }
        return width;
    }
}
