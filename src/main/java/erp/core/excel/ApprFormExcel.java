package erp.core.excel;

import java.awt.Dimension;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Base64;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

import org.apache.poi.hssf.usermodel.HSSFCellStyle;
import org.apache.poi.hssf.usermodel.HSSFFont;
import org.apache.poi.hssf.usermodel.HSSFPalette;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.hssf.util.HSSFColor;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.ClientAnchor;
import org.apache.poi.ss.usermodel.Color;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.DateUtil;
import org.apache.poi.ss.usermodel.Drawing;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.FormulaEvaluator;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.Picture;
import org.apache.poi.ss.usermodel.PictureData;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.VerticalAlignment;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.apache.poi.ss.util.CellRangeAddress;
import org.apache.poi.ss.util.CellReference;
import org.apache.poi.xssf.model.StylesTable;
import org.apache.poi.xssf.usermodel.XSSFCellStyle;
import org.apache.poi.xssf.usermodel.XSSFColor;
import org.apache.poi.xssf.usermodel.XSSFFont;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.apache.poi.xssf.usermodel.extensions.XSSFCellBorder;
import org.apache.poi.xssf.usermodel.extensions.XSSFCellBorder.BorderSide;
import org.apache.poi.xssf.usermodel.extensions.XSSFCellFill;

/**
 * 전자결재 엑셀 양식 : 엑셀 파일 ↔ 화면 그리기용 레이아웃
 * <pre>
 * - parse : 양식 파일(xls · xlsx)의 첫 번째(활성) 시트를 읽어 화면에 그릴 정보(Map, JSON 으로 저장)를 만듦
 *     열 너비 · 행 높이(px), 셀 병합, 글자 · 숫자 서식 결과, 수식, 글꼴, 정렬, 배경색, 테두리
 *     → webapp/appr/besApprForm.html 이 이 정보로 엑셀과 같은 모양의 표를 그림
 * - fill  : 양식 파일에 입력값을 넣어 엑셀 파일로 다시 만듦 (원래 서식 · 수식 그대로, 수식은 다시 계산)
 *           결재선이 있으면 양식 오른쪽 위에 결재칸 (위에 빈 줄이 3줄보다 적으면 양식을 아래로 내림)
 * - 레이아웃 Map 키 (짧게 : JSON 크기)
 *     v 버전, sheet 시트명, origin [첫 행, 첫 열] (0부터), cols [px], rows [px]
 *     cells [{ r, c, rs, cs, a(주소 A1), t(보이는 글자), n(숫자 값), f(수식, = 없이), nf(표시 형식), dt(날짜 서식 1)
 *              ft { n 글꼴, s 크기 pt, b, i, u, c 색 }, h 가로정렬, va 세로정렬, w 줄바꿈, bg 배경, bd { t, r, b, l } }]
 *     pics [{ x, y, w, h (px, 양식 왼쪽 위 기준), src (data:image/…;base64) }] : 시트에 넣은 그림 (png · jpg · gif · bmp, 없으면 키 없음)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.11  Built1    최초 생성 (결재양식 화면 작성 · 결재문서 엑셀 내려받기)
 * 2026.12.11  Built1    결재칸을 오른쪽 위에 붙임 (fill signs), xlsx 인라인 글자 칸 값 바꾸기
 * 2026.12.14  Built1    그림 (로고 · 도장 등) 도 레이아웃에 넣음 (pics), 결재칸을 넣으려고 양식을 내릴 때 그림도 같이 내림
 * </pre>
 */
public final class ApprFormExcel {

    /** 화면에 그릴 수 있는 최대 크기 (이보다 크면 양식이 아닌 것으로 보고 오류) */
    public static final int MAX_ROWS = 300;
    public static final int MAX_COLS = 60;

    // 그림 : 1개 · 모두 합친 최대 크기 (레이아웃 JSON 에 base64 로 들어감), 최대 개수
    private static final int MAX_PIC_BYTES = 1024 * 1024;
    private static final int MAX_PIC_TOTAL = 3 * 1024 * 1024;
    private static final int MAX_PIC_CNT   = 20;

    private ApprFormExcel() {
    }

    /* =====================================================================
     * 1. 엑셀 → 레이아웃
     * ===================================================================== */

    /**
     * 양식 파일 → 레이아웃 (첫 번째 보이는 시트, 활성 시트가 있으면 활성 시트)
     * @param data 파일 내용 (xls · xlsx)
     * @return 레이아웃 Map (JSON 으로 바꿔 저장)
     * @throws IllegalArgumentException 엑셀이 아니거나 너무 큼 (메시지 : 이유)
     */
    public static Map<String, Object> parse(byte[] data) throws Exception {

        if (data == null || data.length == 0) throw new IllegalArgumentException("빈 파일");

        try (Workbook wb = open(data)) {

            Sheet sheet = formSheet(wb);
            FormulaEvaluator ev  = wb.getCreationHelper().createFormulaEvaluator();
            DataFormatter    fmt = new DataFormatter(Locale.KOREA);

            // 1. 쓰는 범위 (글자 · 테두리 · 배경 · 병합이 있는 칸)
            int r0 = Integer.MAX_VALUE, r1 = -1, c0 = Integer.MAX_VALUE, c1 = -1;
            for (Row row : sheet) {
                for (Cell cell : row) {
                    if (!used(wb, cell)) continue;
                    r0 = Math.min(r0, cell.getRowIndex());    r1 = Math.max(r1, cell.getRowIndex());
                    c0 = Math.min(c0, cell.getColumnIndex()); c1 = Math.max(c1, cell.getColumnIndex());
                }
            }
            for (CellRangeAddress m : sheet.getMergedRegions()) {
                r0 = Math.min(r0, m.getFirstRow());    r1 = Math.max(r1, m.getLastRow());
                c0 = Math.min(c0, m.getFirstColumn()); c1 = Math.max(c1, m.getLastColumn());
            }
            // 그림이 칸 밖(위 · 오른쪽 등)에 있으면 범위를 넓힘
            List<Picture> pics = pictures(sheet);
            for (Picture p : pics) {
                ClientAnchor a = p.getClientAnchor();
                r0 = Math.min(r0, a.getRow1()); r1 = Math.max(r1, a.getRow1());
                c0 = Math.min(c0, a.getCol1()); c1 = Math.max(c1, a.getCol1());
                try {
                    r1 = Math.max(r1, a.getRow2());
                    c1 = Math.max(c1, a.getCol2());
                } catch (RuntimeException e) {
                    // 한 칸 기준 그림 : 끝 칸 없음
                }
            }
            if (r1 < 0) throw new IllegalArgumentException("내용이 없는 시트 (" + sheet.getSheetName() + ")");
            if (r1 - r0 + 1 > MAX_ROWS || c1 - c0 + 1 > MAX_COLS) {
                throw new IllegalArgumentException("양식이 너무 큽니다 (" + (r1 - r0 + 1) + "행 × " + (c1 - c0 + 1) + "열, 최대 " + MAX_ROWS + "행 × " + MAX_COLS + "열)");
            }

            // 2. 열 너비 · 행 높이 (px, 숨김은 0)
            List<Object> cols = new ArrayList<>();
            for (int c = c0; c <= c1; c++) cols.add(sheet.isColumnHidden(c) ? 0 : round1(sheet.getColumnWidthInPixels(c)));
            List<Object> rows = new ArrayList<>();
            for (int r = r0; r <= r1; r++) {
                Row row = sheet.getRow(r);
                float pt = row == null ? sheet.getDefaultRowHeightInPoints() : (row.getZeroHeight() ? 0f : row.getHeightInPoints());
                rows.add(round1(pt * 4f / 3f));
            }

            // 3. 병합
            Map<String, CellRangeAddress> merges = new HashMap<>();
            Set<String> covered = new HashSet<>();
            for (CellRangeAddress m : sheet.getMergedRegions()) {
                merges.put(m.getFirstRow() + "," + m.getFirstColumn(), m);
                for (int r = m.getFirstRow(); r <= m.getLastRow(); r++) {
                    for (int c = m.getFirstColumn(); c <= m.getLastColumn(); c++) {
                        if (r != m.getFirstRow() || c != m.getFirstColumn()) covered.add(r + "," + c);
                    }
                }
            }

            // 4. 칸
            List<Object> cells = new ArrayList<>();
            for (int r = r0; r <= r1; r++) {
                for (int c = c0; c <= c1; c++) {
                    if (covered.contains(r + "," + c)) continue;

                    CellRangeAddress m = merges.get(r + "," + c);
                    int rs = m == null ? 1 : m.getLastRow() - m.getFirstRow() + 1;
                    int cs = m == null ? 1 : m.getLastColumn() - m.getFirstColumn() + 1;

                    Cell cell = cellAt(sheet, r, c);
                    CellStyle st = cell != null ? cell.getCellStyle() : styleAt(sheet, r, c);

                    Map<String, Object> o = new LinkedHashMap<>();
                    o.put("r",  r - r0);
                    o.put("c",  c - c0);
                    o.put("rs", rs);
                    o.put("cs", cs);
                    o.put("a",  new CellReference(r, c).formatAsString(false));

                    // 값 · 수식 · 형식
                    if (cell != null) putValue(o, cell, fmt, ev);

                    if (st != null) {
                        Font ft = wb.getFontAt(st.getFontIndex());
                        Map<String, Object> f = new LinkedHashMap<>();
                        f.put("n", ft.getFontName());
                        f.put("s", ft.getFontHeightInPoints());
                        if (ft.getBold())          f.put("b", 1);
                        if (ft.getItalic())        f.put("i", 1);
                        if (ft.getUnderline() != 0) f.put("u", 1);
                        String sFc = fontColor(wb, ft);
                        if (sFc != null) f.put("c", sFc);
                        o.put("ft", f);

                        o.put("h",  hAlign(st.getAlignment(), cell));
                        o.put("va", vAlign(st.getVerticalAlignment()));
                        if (st.getWrapText()) o.put("w", 1);

                        String sBg = fillColor(wb, st);
                        if (sBg != null) o.put("bg", sBg);
                    }

                    // 테두리 : 병합이면 바깥 칸 기준 (위 · 왼쪽은 첫 칸, 아래는 마지막 행, 오른쪽은 마지막 열)
                    Map<String, Object> bd = new LinkedHashMap<>();
                    putBorder(bd, "t", wb, styleAt(sheet, r, c), Side.TOP);
                    putBorder(bd, "l", wb, styleAt(sheet, r, c), Side.LEFT);
                    putBorder(bd, "b", wb, styleAt(sheet, r + rs - 1, c), Side.BOTTOM);
                    putBorder(bd, "r", wb, styleAt(sheet, r, c + cs - 1), Side.RIGHT);
                    // 이웃 칸이 테두리를 가진 경우 (엑셀은 어느 쪽에 그려도 같은 선)
                    if (!bd.containsKey("t") && r > 0)             putBorder(bd, "t", wb, styleAt(sheet, r - 1, c), Side.BOTTOM);
                    if (!bd.containsKey("l") && c > 0)             putBorder(bd, "l", wb, styleAt(sheet, r, c - 1), Side.RIGHT);
                    if (!bd.containsKey("b"))                      putBorder(bd, "b", wb, styleAt(sheet, r + rs, c), Side.TOP);
                    if (!bd.containsKey("r"))                      putBorder(bd, "r", wb, styleAt(sheet, r, c + cs), Side.LEFT);
                    if (!bd.isEmpty()) o.put("bd", bd);

                    cells.add(o);
                }
            }

            Map<String, Object> out = new LinkedHashMap<>();
            out.put("v",      1);
            out.put("sheet",  sheet.getSheetName());
            out.put("origin", List.of(r0, c0));
            out.put("cols",   cols);
            out.put("rows",   rows);
            out.put("cells",  cells);

            // 5. 그림
            List<Object> picOut = picturesOut(wb, sheet, pics, r0, c0);
            if (!picOut.isEmpty()) out.put("pics", picOut);
            return out;
        }
    }

    /* =====================================================================
     * 2. 입력값 → 엑셀
     * ===================================================================== */

    /**
     * 양식 파일에 입력값을 넣은 엑셀 파일 (원래 형식 xls · xlsx 그대로)
     * @param template 양식 파일 내용
     * @param cells    주소(A1) → { t : n 숫자 · d 날짜(yyyy-MM-dd) · s 글자, v : 값 }
     * @return 새 파일 내용
     */
    public static byte[] fill(byte[] template, Map<String, Map<String, Object>> cells) throws Exception {
        return fill(template, cells, null);
    }

    /**
     * 양식 파일에 입력값 + 오른쪽 위 결재칸을 넣은 엑셀 파일
     * @param template 양식 파일 내용
     * @param cells    주소(A1) → { t, v, txt }
     * @param signs    결재선 순서대로 [칸 이름, 칸 글자 (결재자\n날짜 등)], null · 빈 목록이면 결재칸 없음
     * @return 새 파일 내용
     */
    public static byte[] fill(byte[] template, Map<String, Map<String, Object>> cells, List<String[]> signs) throws Exception {

        try (Workbook wb = open(template); ByteArrayOutputStream out = new ByteArrayOutputStream()) {

            Sheet sheet = formSheet(wb);
            Map<Short, CellStyle> wrapStyles = new HashMap<>();

            for (Map.Entry<String, Map<String, Object>> e : cells.entrySet()) {
                CellReference ref;
                try {
                    ref = new CellReference(e.getKey());
                } catch (Exception ex) {
                    continue;
                }
                if (ref.getRow() < 0 || ref.getCol() < 0 || ref.getRow() > 65535 || ref.getCol() > 255) continue;

                Row  row  = sheet.getRow(ref.getRow());
                if (row == null) row = sheet.createRow(ref.getRow());
                Cell cell = row.getCell(ref.getCol());
                if (cell == null) cell = row.createCell(ref.getCol());

                // 수식 칸은 건드리지 않음 (엑셀이 다시 계산)
                if (cell.getCellType() == CellType.FORMULA) continue;

                Map<String, Object> val = e.getValue();
                String sType = val == null ? "s" : String.valueOf(val.get("t"));
                Object oVal  = val == null ? null : val.get("v");
                String sVal  = oVal == null ? "" : String.valueOf(oVal);

                // 먼저 비움 : xlsx 인라인 글자(inlineStr) 칸은 값만 바꾸면 예전 글자가 그대로 보임
                cell.setBlank();

                if (sVal.isEmpty()) {
                    // 빈 값
                } else if ("n".equals(sType)) {
                    try {
                        cell.setCellValue(Double.parseDouble(sVal.replace(",", "")));
                    } catch (NumberFormatException ex) {
                        cell.setCellValue(sVal);
                    }
                } else if ("d".equals(sType) && DateUtil.isADateFormat(cell.getCellStyle().getDataFormat(), cell.getCellStyle().getDataFormatString())) {
                    try {
                        cell.setCellValue(LocalDate.parse(sVal));
                    } catch (DateTimeParseException ex) {
                        cell.setCellValue(sVal);
                    }
                } else {
                    String sText = val.get("txt") != null ? String.valueOf(val.get("txt")) : sVal;   // 날짜 칸이 날짜 서식이 아니면 화면에 보인 글자 (예 : 2026. 12. 9.)
                    cell.setCellValue(sText);
                    // 여러 줄이면 줄바꿈 서식 (같은 서식 칸끼리 하나만 만듦)
                    if (sText.indexOf('\n') >= 0 && !cell.getCellStyle().getWrapText()) {
                        short nIdx = cell.getCellStyle().getIndex();
                        CellStyle wrap = wrapStyles.get(nIdx);
                        if (wrap == null) {
                            wrap = wb.createCellStyle();
                            wrap.cloneStyleFrom(cell.getCellStyle());
                            wrap.setWrapText(true);
                            wrapStyles.put(nIdx, wrap);
                        }
                        cell.setCellStyle(wrap);
                    }
                }
            }

            // 결재칸 (입력값을 넣은 뒤 : 양식이 아래로 내려가도 수식 · 병합은 같이 내려감)
            if (signs != null && !signs.isEmpty()) signBox(wb, sheet, signs);

            // 수식 다시 계산 (열 때 엑셀도 다시 계산)
            wb.setForceFormulaRecalculation(true);
            try {
                wb.getCreationHelper().createFormulaEvaluator().evaluateAll();
            } catch (Exception ex) {
                // 다른 파일 참조 · 지원하지 않는 함수 : 엑셀이 열 때 계산
            }

            wb.write(out);
            return out.toByteArray();
        }
    }

    /* =====================================================================
     * 내부 함수
     * ===================================================================== */

    private enum Side { TOP, RIGHT, BOTTOM, LEFT }

    // 결재칸 : 위 빈 줄 수 (이름 · 도장 · 띄움), 칸 최소 너비 (1/256 글자)
    private static final int SIGN_ROWS  = 3;
    private static final int SIGN_W     = 2300;
    private static final int SIGN_TTL_W = 700;

    /*
     * 양식 오른쪽 위 결재칸 : [결재] [칸 이름 …] / [결재자 …]
     * - 양식 위에 빈 줄이 3줄보다 적으면 양식을 아래로 내림 (수식 · 병합 같이)
     * - 칸은 양식 오른쪽 열부터 왼쪽으로, 좁은 열은 여러 개를 합침 (모자라면 양식 오른쪽에 새 열)
     */
    private static void signBox(Workbook wb, Sheet sheet, List<String[]> signs) {

        // 1. 쓰는 범위
        int r0 = Integer.MAX_VALUE, c0 = Integer.MAX_VALUE, c1 = -1;
        for (Row row : sheet) {
            for (Cell cell : row) {
                if (!used(wb, cell)) continue;
                r0 = Math.min(r0, cell.getRowIndex());
                c0 = Math.min(c0, cell.getColumnIndex()); c1 = Math.max(c1, cell.getColumnIndex());
            }
        }
        for (CellRangeAddress m : sheet.getMergedRegions()) {
            r0 = Math.min(r0, m.getFirstRow());
            c0 = Math.min(c0, m.getFirstColumn()); c1 = Math.max(c1, m.getLastColumn());
        }
        if (c1 < 0) { r0 = 0; c0 = 0; c1 = 0; }
        // 그림 : xlsx 만 (xls 는 그림 목록을 읽으면 차트 · 복잡한 도형이 깨질 수 있어 예전처럼 둠)
        List<Picture> pics = wb instanceof HSSFWorkbook ? new ArrayList<>() : pictures(sheet);
        for (Picture p : pics) r0 = Math.min(r0, p.getClientAnchor().getRow1());

        // 2. 위에 빈 줄 만들기 (그림은 shiftRows 로 움직이지 않아 따로 내림)
        if (r0 < SIGN_ROWS) {
            int n = SIGN_ROWS - r0;
            if (sheet.getLastRowNum() >= r0) sheet.shiftRows(r0, sheet.getLastRowNum(), n, true, false);
            for (Picture p : pics) {
                try {
                    ClientAnchor a = p.getClientAnchor();
                    int nR2 = a.getRow2();
                    a.setRow1(a.getRow1() + n);
                    if (nR2 >= 0) a.setRow2(nR2 + n);
                } catch (RuntimeException ex) {
                    // 한 칸 기준 그림 등 : 그대로 둠
                }
            }
            r0 += n;
        }
        int top = r0 - SIGN_ROWS;

        // 3. 열 묶음 : 오른쪽부터 [시작, 끝] (마지막이 제목 "결재")
        List<int[]> groups = new ArrayList<>();
        int c = c1;
        for (int k = signs.size(); k >= 0 && c >= 0; k--) {
            int nNeed = k == 0 ? SIGN_TTL_W : SIGN_W, nTo = c, nW = 0;
            while (c >= 0 && nW < nNeed) nW += sheet.isColumnHidden(c) ? 0 : sheet.getColumnWidth(c--);
            if (nW < nNeed) break;
            groups.add(new int[] { c + 1, nTo });
        }
        if (groups.size() < signs.size() + 1) {
            // 양식이 좁음 : 오른쪽에 새 열
            groups.clear();
            for (int k = signs.size(); k >= 0; k--) {
                int nCol = c1 + 1 + k;
                sheet.setColumnWidth(nCol, k == 0 ? SIGN_TTL_W * 2 : SIGN_W);
                groups.add(new int[] { nCol, nCol });
            }
        }

        // 4. 서식 : 가는 선 · 가운데 · 줄바꿈
        Font font = wb.createFont();
        font.setFontName(wb.getFontAt(0).getFontName());
        font.setFontHeightInPoints((short) 10);
        CellStyle box = wb.createCellStyle();
        box.setFont(font);
        box.setAlignment(HorizontalAlignment.CENTER);
        box.setVerticalAlignment(VerticalAlignment.CENTER);
        box.setWrapText(true);
        box.setBorderTop(BorderStyle.THIN);
        box.setBorderBottom(BorderStyle.THIN);
        box.setBorderLeft(BorderStyle.THIN);
        box.setBorderRight(BorderStyle.THIN);

        Row rName = sheet.getRow(top)     != null ? sheet.getRow(top)     : sheet.createRow(top);
        Row rSign = sheet.getRow(top + 1) != null ? sheet.getRow(top + 1) : sheet.createRow(top + 1);
        rName.setHeightInPoints(18f);
        rSign.setHeightInPoints(44f);

        // 5. 칸 (groups 는 오른쪽부터 : 마지막 = 제목)
        int nLast = groups.size() - 1;
        for (int g = 0; g <= nLast; g++) {
            int[] col = groups.get(g);
            boolean bTitle = g == nLast;
            for (int k = col[0]; k <= col[1]; k++) {
                for (Row rw : new Row[] { rName, rSign }) {
                    Cell x = rw.getCell(k) != null ? rw.getCell(k) : rw.createCell(k);
                    x.setBlank();
                    x.setCellStyle(box);
                }
            }
            if (bTitle) {
                rName.getCell(col[0]).setCellValue("결\n재");
                sheet.addMergedRegion(new CellRangeAddress(top, top + 1, col[0], col[1]));
            } else {
                String[] sg = signs.get(signs.size() - 1 - g);
                rName.getCell(col[0]).setCellValue(sg[0] == null ? "" : sg[0]);
                rSign.getCell(col[0]).setCellValue(sg.length > 1 && sg[1] != null ? sg[1] : "");
                if (col[1] > col[0]) {
                    sheet.addMergedRegion(new CellRangeAddress(top, top, col[0], col[1]));
                    sheet.addMergedRegion(new CellRangeAddress(top + 1, top + 1, col[0], col[1]));
                }
            }
        }

        // 6. 인쇄 영역이 있으면 결재칸 · 내려간 양식까지
        int nIdx = wb.getSheetIndex(sheet);
        if (wb.getPrintArea(nIdx) != null) {
            int nC0 = Math.min(c0, groups.get(nLast)[0]);
            int nC1 = Math.max(c1, groups.get(0)[1]);
            wb.removePrintArea(nIdx);
            wb.setPrintArea(nIdx, nC0, nC1, Math.min(top, 0), sheet.getLastRowNum());
        }
    }

    /*
     * 시트의 그림 (위치를 알 수 있는 것만, 도형 묶음 안 그림 · 차트 · 글상자는 빼고)
     */
    private static List<Picture> pictures(Sheet sheet) {
        List<Picture> out = new ArrayList<>();
        try {
            Drawing<?> dr = sheet.getDrawingPatriarch();
            if (dr == null) return out;
            for (Object s : dr) {
                if (s instanceof Picture && ((Picture) s).getClientAnchor() != null) out.add((Picture) s);
            }
        } catch (RuntimeException | LinkageError e) {
            // 그림을 읽지 못해도 양식은 그대로 (그림만 빠짐)
        }
        return out;
    }

    /*
     * 그림 → 레이아웃 pics (양식 왼쪽 위 r0 · c0 기준 px, 화면에서 보일 수 있는 형식만)
     */
    private static List<Object> picturesOut(Workbook wb, Sheet sheet, List<Picture> pics, int r0, int c0) {
        List<Object> out = new ArrayList<>();
        boolean bHssf = wb instanceof HSSFWorkbook;
        long nTotal = 0;
        for (Picture p : pics) {
            if (out.size() >= MAX_PIC_CNT) break;
            try {
                PictureData pd = p.getPictureData();
                byte[] img = pd == null ? null : pd.getData();
                String sMime = pd == null ? "" : String.valueOf(pd.getMimeType()).toLowerCase(Locale.ROOT);
                if (img == null || img.length == 0 || img.length > MAX_PIC_BYTES || nTotal + img.length > MAX_PIC_TOTAL) continue;
                if (!(sMime.equals("image/png") || sMime.equals("image/jpeg") || sMime.equals("image/gif") || sMime.equals("image/bmp"))) continue;   // emf · wmf 는 브라우저가 못 그림

                ClientAnchor a = p.getClientAnchor();
                double x1 = colX(sheet, c0, a.getCol1()) + dxPx(sheet, bHssf, a.getCol1(), a.getDx1());
                double y1 = rowY(sheet, r0, a.getRow1()) + dyPx(sheet, bHssf, a.getRow1(), a.getDy1());
                double x2 = -1, y2 = -1;
                if (a.getCol2() >= a.getCol1() && a.getRow2() >= a.getRow1() && (a.getCol2() > a.getCol1() || a.getDx2() > a.getDx1())) {
                    x2 = colX(sheet, c0, a.getCol2()) + dxPx(sheet, bHssf, a.getCol2(), a.getDx2());
                    y2 = rowY(sheet, r0, a.getRow2()) + dyPx(sheet, bHssf, a.getRow2(), a.getDy2());
                }
                if (x2 <= x1 || y2 <= y1) {
                    Dimension d = p.getImageDimension();   // 한 칸 기준 그림 : 그림 원래 크기
                    x2 = x1 + d.getWidth();
                    y2 = y1 + d.getHeight();
                }

                Map<String, Object> o = new LinkedHashMap<>();
                o.put("x",   round1(x1));
                o.put("y",   round1(y1));
                o.put("w",   round1(x2 - x1));
                o.put("h",   round1(y2 - y1));
                o.put("src", "data:" + sMime + ";base64," + Base64.getEncoder().encodeToString(img));
                out.add(o);
                nTotal += img.length;
            } catch (RuntimeException | LinkageError e) {
                // 이 그림만 빠짐
            }
        }
        return out;
    }

    // 열 c0 왼쪽 끝 → 열 c 왼쪽 끝 (px)
    private static double colX(Sheet sheet, int c0, int c) {
        double x = 0;
        for (int k = c0; k < c; k++) x += colPx(sheet, k);
        return x;
    }

    // 행 r0 위 끝 → 행 r 위 끝 (px)
    private static double rowY(Sheet sheet, int r0, int r) {
        double y = 0;
        for (int k = r0; k < r; k++) y += rowPx(sheet, k);
        return y;
    }

    private static double colPx(Sheet sheet, int c) {
        return sheet.isColumnHidden(c) ? 0 : sheet.getColumnWidthInPixels(c);
    }

    private static double rowPx(Sheet sheet, int r) {
        Row row = sheet.getRow(r);
        float pt = row == null ? sheet.getDefaultRowHeightInPoints() : (row.getZeroHeight() ? 0f : row.getHeightInPoints());
        return pt * 4f / 3f;
    }

    // 칸 안 위치 : xlsx 는 EMU (1px = 9525), xls 는 열 너비의 1/1024 · 행 높이의 1/256
    private static double dxPx(Sheet sheet, boolean bHssf, int c, int dx) {
        return bHssf ? colPx(sheet, c) * Math.min(dx, 1023) / 1024d : dx / 9525d;
    }

    private static double dyPx(Sheet sheet, boolean bHssf, int r, int dy) {
        return bHssf ? rowPx(sheet, r) * Math.min(dy, 255) / 256d : dy / 9525d;
    }

    private static Workbook open(byte[] data) throws Exception {
        try {
            return WorkbookFactory.create(new ByteArrayInputStream(data));
        } catch (Exception e) {
            throw new IllegalArgumentException("엑셀 파일을 읽을 수 없습니다 (" + e.getClass().getSimpleName() + ")");
        }
    }

    // 양식 시트 : 활성 시트 (숨김이면 첫 번째 보이는 시트)
    private static Sheet formSheet(Workbook wb) {
        int n = wb.getActiveSheetIndex();
        if (n >= 0 && n < wb.getNumberOfSheets() && !wb.isSheetHidden(n) && !wb.isSheetVeryHidden(n)) return wb.getSheetAt(n);
        for (int i = 0; i < wb.getNumberOfSheets(); i++) {
            if (!wb.isSheetHidden(i) && !wb.isSheetVeryHidden(i)) return wb.getSheetAt(i);
        }
        return wb.getSheetAt(0);
    }

    private static boolean used(Workbook wb, Cell cell) {
        if (cell.getCellType() != CellType.BLANK && !"".equals(textOf(cell))) return true;
        CellStyle st = cell.getCellStyle();
        if (st == null) return false;
        for (Side side : Side.values()) {
            BorderStyle b = borderOf(wb, st, side);
            if (b != null && b != BorderStyle.NONE) return true;
        }
        return fillColor(wb, st) != null;
    }

    private static String textOf(Cell cell) {
        try {
            return cell.getCellType() == CellType.STRING ? cell.getStringCellValue().trim() : "x";
        } catch (Exception e) {
            return "x";
        }
    }

    private static Cell cellAt(Sheet sheet, int r, int c) {
        Row row = sheet.getRow(r);
        return row == null ? null : row.getCell(c);
    }

    // 칸 서식 (칸이 없으면 행 서식 → 열 서식)
    private static CellStyle styleAt(Sheet sheet, int r, int c) {
        if (r < 0 || c < 0) return null;
        Row row = sheet.getRow(r);
        if (row != null) {
            Cell cell = row.getCell(c);
            if (cell != null) return cell.getCellStyle();
            if (row.isFormatted()) return row.getRowStyle();
        }
        return sheet.getColumnStyle(c);
    }

    private static void putValue(Map<String, Object> o, Cell cell, DataFormatter fmt, FormulaEvaluator ev) {
        CellStyle st = cell.getCellStyle();
        String sNf = st == null ? "General" : st.getDataFormatString();
        if (sNf != null && !"General".equalsIgnoreCase(sNf)) o.put("nf", sNf);

        CellType type = cell.getCellType();
        if (type == CellType.FORMULA) {
            o.put("f", cell.getCellFormula());
            type = cell.getCachedFormulaResultType();
        }

        String sText;
        try {
            sText = fmt.formatCellValue(cell, ev);
        } catch (Exception e) {
            sText = fmt.formatCellValue(cell);   // 계산할 수 없는 수식 : 저장된 값
        }
        if (sText != null && !sText.isEmpty()) o.put("t", sText);

        if (type == CellType.NUMERIC) {
            try {
                o.put("n", cell.getNumericCellValue());
                if (DateUtil.isCellDateFormatted(cell)) o.put("dt", 1);
            } catch (Exception e) {
                // 무시
            }
        }
    }

    private static String hAlign(HorizontalAlignment a, Cell cell) {
        if (a == null) a = HorizontalAlignment.GENERAL;
        switch (a) {
            case CENTER:
            case CENTER_SELECTION: return "center";
            case RIGHT:            return "right";
            case JUSTIFY:
            case DISTRIBUTED:      return "justify";
            case LEFT:
            case FILL:             return "left";
            default:
                // 일반 : 숫자 · 수식 숫자는 오른쪽
                if (cell != null) {
                    CellType t = cell.getCellType() == CellType.FORMULA ? cell.getCachedFormulaResultType() : cell.getCellType();
                    if (t == CellType.NUMERIC) return "right";
                    if (t == CellType.BOOLEAN || t == CellType.ERROR) return "center";
                }
                return "left";
        }
    }

    private static String vAlign(VerticalAlignment a) {
        if (a == VerticalAlignment.TOP)    return "top";
        if (a == VerticalAlignment.CENTER || a == VerticalAlignment.JUSTIFY || a == VerticalAlignment.DISTRIBUTED) return "middle";
        return "bottom";
    }

    private static void putBorder(Map<String, Object> bd, String sKey, Workbook wb, CellStyle st, Side side) {
        if (st == null) return;
        BorderStyle b = borderOf(wb, st, side);
        String sCss = borderCss(b);
        if (sCss == null) return;
        String sColor = borderColor(wb, st, side);
        bd.put(sKey, sCss + " " + (sColor == null ? "#000000" : sColor));
    }

    // 칸 테두리 : xlsx 는 applyBorder 표시가 없어도 테두리 정보로 (엑셀처럼, 다른 프로그램이 만든 파일)
    private static BorderStyle borderOf(Workbook wb, CellStyle st, Side side) {
        if (st instanceof XSSFCellStyle) {
            try {
                XSSFCellBorder b = xssfBorder(wb, (XSSFCellStyle) st);
                if (b != null) return b.getBorderStyle(xssfSide(side));
            } catch (Exception e) {
                // 아래 기본 방법
            }
        }
        switch (side) {
            case TOP:    return st.getBorderTop();
            case RIGHT:  return st.getBorderRight();
            case BOTTOM: return st.getBorderBottom();
            default:     return st.getBorderLeft();
        }
    }

    private static XSSFCellBorder xssfBorder(Workbook wb, XSSFCellStyle xs) {
        StylesTable tbl = wb instanceof XSSFWorkbook ? ((XSSFWorkbook) wb).getStylesSource() : null;
        if (tbl == null || xs.getCoreXf() == null || !xs.getCoreXf().isSetBorderId()) return null;
        return tbl.getBorderAt((int) xs.getCoreXf().getBorderId());
    }

    private static BorderSide xssfSide(Side side) {
        return side == Side.TOP ? BorderSide.TOP : side == Side.RIGHT ? BorderSide.RIGHT : side == Side.BOTTOM ? BorderSide.BOTTOM : BorderSide.LEFT;
    }

    private static String borderCss(BorderStyle b) {
        if (b == null) return null;
        switch (b) {
            case NONE:                return null;
            case THIN:
            case HAIR:                return "1px solid";
            case MEDIUM:              return "2px solid";
            case THICK:               return "3px solid";
            case DOUBLE:              return "3px double";
            case DOTTED:              return "1px dotted";
            case DASHED:
            case DASH_DOT:
            case DASH_DOT_DOT:        return "1px dashed";
            case MEDIUM_DASHED:
            case MEDIUM_DASH_DOT:
            case MEDIUM_DASH_DOT_DOT:
            case SLANTED_DASH_DOT:    return "2px dashed";
            default:                  return "1px solid";
        }
    }

    private static String borderColor(Workbook wb, CellStyle st, Side side) {
        try {
            if (st instanceof XSSFCellStyle) {
                XSSFCellBorder b = xssfBorder(wb, (XSSFCellStyle) st);
                return b == null ? null : hex(b.getBorderColor(xssfSide(side)));
            }
            short n;
            switch (side) {
                case TOP:    n = st.getTopBorderColor();    break;
                case RIGHT:  n = st.getRightBorderColor();  break;
                case BOTTOM: n = st.getBottomBorderColor(); break;
                default:     n = st.getLeftBorderColor();   break;
            }
            return hssfIndex(wb, n);
        } catch (Exception e) {
            return null;
        }
    }

    private static String fillColor(Workbook wb, CellStyle st) {
        try {
            // xlsx : applyFill 표시가 없어도 채우기 정보로
            if (st instanceof XSSFCellStyle) {
                XSSFCellStyle xs = (XSSFCellStyle) st;
                if (!(wb instanceof XSSFWorkbook) || xs.getCoreXf() == null || !xs.getCoreXf().isSetFillId()) return null;
                XSSFCellFill f = ((XSSFWorkbook) wb).getStylesSource().getFillAt((int) xs.getCoreXf().getFillId());
                if (f == null || !"solid".equals(String.valueOf(f.getPatternType()))) return null;
                return hex(f.getFillForegroundColor());
            }
            if (st.getFillPattern() != FillPatternType.SOLID_FOREGROUND) return null;
            if (st instanceof HSSFCellStyle) return hssfIndex(wb, st.getFillForegroundColor());
        } catch (Exception e) {
            // 무시
        }
        return null;
    }

    private static String fontColor(Workbook wb, Font ft) {
        try {
            if (ft instanceof XSSFFont) return hex(((XSSFFont) ft).getXSSFColor());
            if (ft instanceof HSSFFont) return hssfIndex(wb, ft.getColor());
        } catch (Exception e) {
            // 무시
        }
        return null;
    }

    // HSSF 색 번호 → #rrggbb (자동 · 검정 64 / 8 은 기본으로 보고 null)
    private static String hssfIndex(Workbook wb, short n) {
        if (!(wb instanceof HSSFWorkbook) || n == HSSFColor.HSSFColorPredefined.AUTOMATIC.getIndex() || n == 0x7FFF) return null;
        HSSFPalette pal = ((HSSFWorkbook) wb).getCustomPalette();
        HSSFColor c = pal.getColor(n);
        if (c == null) return null;
        short[] t = c.getTriplet();
        return String.format("#%02x%02x%02x", t[0], t[1], t[2]);
    }

    private static String hex(Color color) {
        if (!(color instanceof XSSFColor)) return null;
        XSSFColor x = (XSSFColor) color;
        if (x.isAuto()) return null;
        byte[] rgb = x.getRGBWithTint();
        if (rgb == null) rgb = x.getRGB();
        if (rgb == null || rgb.length < 3) return null;
        int o = rgb.length == 4 ? 1 : 0;
        return String.format("#%02x%02x%02x", rgb[o] & 0xFF, rgb[o + 1] & 0xFF, rgb[o + 2] & 0xFF);
    }

    private static double round1(double d) {
        return Math.round(d * 10) / 10.0;
    }
}
