package erp.com.web;

import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import jakarta.annotation.Resource;
import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpServletRequest;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import lombok.extern.slf4j.Slf4j;

/**
 * 권한등록 : 권한(com_auth) · 권한별 메뉴(com_auth_menu) 조회/저장 (공통 서비스 사용, 프로그램별 Service/Mapper 없음)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.03    Built1      최초 생성
 * 2026.12.04    Built1      엑셀다운로드(selectExcelList.do : 권한목록 · 메뉴목록 전체), 엑셀업로드(uploadAuth.do : 권한명 기준 덮어쓰기) 추가
 * 2026.12.04    Built1      엑셀 시트 읽기(readExcelSheet.do) 추가 : XENI 가 두 번째 시트를 첫 시트 줄 수만큼만 읽어서, 메뉴목록 시트는 서버에서 POI 로 직접 읽음
 * 2026.12.04    Built1      readExcelSheet.do 시트 여러 개 (쉼표 구분 → outSheet1, outSheet2 …, outSheetInfo), 엑셀업로드 빠진 칸은 기존 값 유지
 * 2026.12.07    Built1      메뉴 목록 : 이 권한에 가져온 메뉴만 (NEW_YN = Y : 신규 메뉴 가져오기), 사용 N 도 삭제하지 않고 N 으로 저장
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM11020M")
public class COM11020MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM11020M";

    // 행 상태 (공통 저장 행 상태 키 · 값)
    private static final String ROW_TYPE_KEY = "DataSetRowType";
    private static final int    ROW_INSERT   = DataSet.ROW_TYPE_INSERTED;

    // 엑셀 시트 읽기 최대 줄 수 (제목 포함)
    private static final int    EXCEL_MAX_ROWS = 20000;

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 권한 목록 조회
     * @param inSearch 조회조건 (AUTH_TXT, USE_YN)
     * @return outSelectAuthList
     */
    @RequestMapping(value = "selectAuthList.do")
    public NexacroResult selectAuthList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectAuthList");

        return result;
    }

    /**
     * 메뉴 목록 조회 (선택한 권한에 가져온 메뉴 + 상위 폴더, 사용 · 버튼 지정)
     * @param inSearch 조회조건 (AUTH_ID, NEW_YN : Y 면 아직 가져오지 않은 신규 메뉴도 기본값으로 함께)
     * @return outSelectAuthMenuList
     */
    @RequestMapping(value = "selectAuthMenuList.do")
    public NexacroResult selectAuthMenuList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectAuthMenuList");

        return result;
    }

    /**
     * 권한 · 메뉴 저장 (한 트랜잭션)
     * - 권한   : insert/update/deleteAuth (삭제 시 권한별 메뉴도 함께 삭제)
     * - 메뉴   : updateAuthMenu (MERGE : 있으면 수정, 없으면 등록, 사용 N 은 버튼 모두 N 으로 저장)
     * @param inAuth     권한 목록 (변경 행)
     * @param inAuthMenu 메뉴 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveAuth.do")
    public NexacroResult saveAuth(@ParamDataSet(name = "inAuth", required = false) List<Map<String, Object>> inAuth,
                                  @ParamDataSet(name = "inAuthMenu", required = false) List<Map<String, Object>> inAuthMenu) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Integer> saveMap = commonService.saveAll(PROGRAM_ID, "Auth", inAuth, "AuthMenu", inAuthMenu);

        int saveCount = 0;
        for (Integer nCnt : saveMap.values()) {
            saveCount += (nCnt == null ? 0 : nCnt);
        }

        log.debug("## [ COM11020M.saveAuth ] saveCount : {}", saveMap);

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 엑셀다운로드 : 조회조건에 맞는 권한 전체 + 권한별 전체 화면 메뉴
     * @param inSearch 조회조건 (AUTH_TXT, USE_YN)
     * @return outSelectAuthExcelList (권한목록 시트), outSelectAuthMenuExcelList (메뉴목록 시트)
     */
    @RequestMapping(value = "selectExcelList.do")
    public NexacroResult selectExcelList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectAuthExcelList", "selectAuthMenuExcelList");

        return result;
    }

    /**
     * 엑셀업로드 : 권한목록 · 메뉴목록 시트를 한 트랜잭션으로 저장
     * - 권한 : 권한명으로 찾아 있으면 수정(약칭 · 사용여부 · 비고), 없으면 등록 (insertUploadAuth MERGE), 엑셀에 없는 칸은 기존 값 유지
     * - 메뉴 : 권한명 + 프로그램ID 로 찾아 사용 Y → 등록 · 수정, 사용 N → 사용 N 으로 수정 (mergeUploadAuthMenu, 메뉴등록에서 쓰지 않는 버튼은 N)
     * - 확인 : 권한명 · 약칭 필수 (JM-ERR-10060), 권한명 중복 (JM-ALT-10250), 없는 권한명 (JM-ALT-10230), 없는 프로그램ID (JM-ALT-10240)
     * @param inAuth     권한목록 (AUTH_NAME, AUTH_NAME_S, USER_YN, REMARK)
     * @param inAuthMenu 메뉴목록 (AUTH_NAME, PROGRAM_ID, USE_YN, BTN_*)
     * @return saveCount
     */
    @RequestMapping(value = "uploadAuth.do")
    public NexacroResult uploadAuth(@ParamDataSet(name = "inAuth", required = false) List<Map<String, Object>> inAuth,
                                    @ParamDataSet(name = "inAuthMenu", required = false) List<Map<String, Object>> inAuthMenu) throws Exception {

        NexacroResult result = new NexacroResult();

        List<Map<String, Object>> authRows = new ArrayList<>();
        List<Map<String, Object>> menuRows = new ArrayList<>();

        // 1. 권한목록 : 필수 · 중복 확인
        Set<String> authNameSet = new LinkedHashSet<>();

        if (inAuth != null) {
            for (Map<String, Object> row : inAuth) {
                String sName  = toStr(row.get("AUTH_NAME"));
                String sShort = toStr(row.get("AUTH_NAME_S"));
                if (sName.isEmpty() && sShort.isEmpty()) continue;

                if (sName.isEmpty() || sShort.isEmpty()) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
                }
                if (!authNameSet.add(sName)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10250", sName));   // 엑셀에 같은 권한명이 두 번 이상 있습니다. ({1})
                }

                Map<String, Object> map = new HashMap<>();
                map.put("AUTH_NAME"  , sName);
                map.put("AUTH_NAME_S", sShort);
                // 빈 값(엑셀에 칸 없음) = 기존 값 유지 (새 권한은 Y)
                String sUse = toStr(row.get("USER_YN")).toUpperCase();
                map.put("USER_YN"    , sUse.isEmpty() ? null : ("N".equals(sUse) ? "N" : "Y"));
                map.put("REMARK"     , row.get("REMARK"));
                map.put("REMARK_KEEP", "Y".equals(toStr(row.get("REMARK_KEEP"))) ? "Y" : "N");   // 비고 칸 없음 : 기존 비고 유지
                map.put(ROW_TYPE_KEY , ROW_INSERT);   // insertUploadAuth (MERGE)
                authRows.add(map);
            }
        }

        // 2. 메뉴목록 : 권한명 (엑셀 권한목록 또는 DB) · 프로그램ID 확인
        if (inAuthMenu != null && !inAuthMenu.isEmpty()) {

            List<?> dbAuthList = commonService.selectList(PROGRAM_ID + ".selectAuthNameList", new HashMap<String, Object>());
            List<?> pgmList    = commonService.selectList(PROGRAM_ID + ".selectMenuProgramList", new HashMap<String, Object>());

            Set<String> knownAuth = new LinkedHashSet<>(authNameSet);
            if (dbAuthList != null) for (Object o : dbAuthList) knownAuth.add(String.valueOf(o));

            Set<String> knownPgm = new LinkedHashSet<>();
            if (pgmList != null) for (Object o : pgmList) knownPgm.add(String.valueOf(o).toUpperCase());

            for (Map<String, Object> row : inAuthMenu) {
                String sName = toStr(row.get("AUTH_NAME"));
                String sPgm  = toStr(row.get("PROGRAM_ID")).toUpperCase();
                if (sName.isEmpty() || sPgm.isEmpty()) continue;

                if (!knownAuth.contains(sName)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10230", sName));   // 권한목록에 없는 권한명입니다. ({1})
                }
                if (!knownPgm.contains(sPgm)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10240", sPgm));   // 메뉴에 등록되지 않은 프로그램ID입니다. ({1})
                }

                Map<String, Object> map = new HashMap<>(row);
                map.put("AUTH_NAME" , sName);
                map.put("PROGRAM_ID", sPgm);
                map.put(ROW_TYPE_KEY, ROW_INSERT);   // insertUploadAuthMenu (MERGE)
                menuRows.add(map);
            }
        }

        // 3. 저장 (한 트랜잭션) : 권한 먼저 → 메뉴 (새 권한의 권한ID 를 권한명으로 찾음)
        Map<String, Integer> saveMap = commonService.saveAll(PROGRAM_ID, "UploadAuth", authRows, "UploadAuthMenu", menuRows);

        int saveCount = 0;
        for (Integer nCnt : saveMap.values()) {
            saveCount += (nCnt == null ? 0 : nCnt);
        }

        log.debug("## [ COM11020M.uploadAuth ] saveCount : {}", saveMap);

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 엑셀 시트 읽기 : XENI 가 서버에 올린 엑셀 파일(import-path)에서 시트를 이름으로 읽음 (서버 POI)
     * - XENI(getsheetdata)는 두 번째 이후 시트를 첫 시트 줄 수만큼만 읽어서 (2026-12-04 확인) 시트는 모두 이 메소드로 읽음
     * - 시트는 순서가 아니라 이름으로 찾음 (SHEET_NAME : 쉼표 구분, 예 권한목록,메뉴목록)
     * - 결과 형식은 XENI 와 같음 : 컬럼 Column0, Column1 ... / 1행(제목) 포함, 셀 값은 엑셀에 보이는 글자
     * - 파일은 import-path 안의 xlsx 만 허용 (경로 벗어남 · 없는 파일 : JM-ALT-10260)
     * @param inFile FILE_URL (XENI onsuccess e.url), SHEET_NAME
     * @return outSheet1, outSheet2 … (SHEET_NAME 순서, 시트가 없으면 0건), outSheetInfo (SHEET_NAME, EXIST_YN, ROW_CNT)
     */
    @RequestMapping(value = "readExcelSheet.do")
    public NexacroResult readExcelSheet(@ParamDataSet(name = "inFile") Map<String, Object> inFile, HttpServletRequest request) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUrl   = toStr(inFile == null ? null : inFile.get("FILE_URL"));
        String sNames = toStr(inFile == null ? null : inFile.get("SHEET_NAME"));

        File objFile = findImportFile(request.getServletContext(), sUrl);
        if (objFile == null) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10260", sUrl));   // 엑셀 파일을 찾을 수 없습니다. ({1})
        }

        List<Map<String, Object>> infoRows = new ArrayList<>();

        try (InputStream in = new FileInputStream(objFile); XSSFWorkbook wb = new XSSFWorkbook(in)) {

            String[] arrName = sNames.split(",");

            for (int i = 0; i < arrName.length; i++) {
                String sSheet = arrName[i].trim();
                Sheet  sheet  = sSheet.isEmpty() ? null : wb.getSheet(sSheet);

                List<Map<String, Object>> rows = readSheet(sheet);
                result.addDataSet("outSheet" + (i + 1), rows);

                Map<String, Object> info = new LinkedHashMap<>();
                info.put("SHEET_NAME", sSheet);
                info.put("EXIST_YN"  , sheet == null ? "N" : "Y");
                info.put("ROW_CNT"   , rows.size());
                infoRows.add(info);

                log.debug("## [ COM11020M.readExcelSheet ] {} / {} : {}줄", objFile.getName(), sSheet, rows.size());
            }
        }

        result.addDataSet("outSheetInfo", infoRows);

        return result;
    }

    /** 시트 → 행 목록 (Column0 …, 1행 제목 포함, 셀은 보이는 글자), 시트가 없으면 빈 목록 */
    private List<Map<String, Object>> readSheet(Sheet sheet) {

        List<Map<String, Object>> rows = new ArrayList<>();
        if (sheet == null) return rows;

        DataFormatter fmt = new DataFormatter();

        // 가장 긴 줄의 칸 수
        int nLastRow = Math.min(sheet.getLastRowNum(), EXCEL_MAX_ROWS - 1);
        int nColCnt  = 0;
        for (int r = 0; r <= nLastRow; r++) {
            Row row = sheet.getRow(r);
            if (row != null && row.getLastCellNum() > nColCnt) nColCnt = row.getLastCellNum();
        }

        for (int r = 0; r <= nLastRow; r++) {
            Row row = sheet.getRow(r);
            Map<String, Object> map = new LinkedHashMap<>();
            for (int c = 0; c < nColCnt; c++) {
                Cell cell = (row == null) ? null : row.getCell(c);
                String sVal = (cell == null) ? "" : fmt.formatCellValue(cell).trim();
                map.put("Column" + c, sVal.isEmpty() ? null : sVal);
            }
            rows.add(map);
        }
        return rows;
    }

    /** XENI 업로드 파일 찾기 : import-path (웹 루트 기준, 없으면 WEB-INF 기준) 안의 xlsx 만, 없으면 null */
    private File findImportFile(ServletContext ctx, String sUrl) throws Exception {

        if (sUrl == null || sUrl.isEmpty()) return null;

        String sPath = sUrl.contains("%") ? URLDecoder.decode(sUrl, StandardCharsets.UTF_8) : sUrl;
        sPath = sPath.replace('\\', '/').replaceAll("^/+", "");
        if (!sPath.toLowerCase().endsWith(".xlsx")) return null;

        String sImport = ctx.getInitParameter("import-path");
        if (sImport == null || sImport.trim().isEmpty()) sImport = "import/";
        sImport = sImport.trim().replaceAll("^/+", "");

        for (String sBase : new String[] { "/" + sImport, "/WEB-INF/" + sImport }) {
            String sReal = ctx.getRealPath(sBase);
            if (sReal == null) continue;

            File objBase = new File(sReal).getCanonicalFile();
            File objFile = new File(objBase, sPath).getCanonicalFile();

            // import 폴더 밖으로 벗어나는 경로 차단 (../ 등)
            if (!objFile.getPath().startsWith(objBase.getPath() + File.separator)) continue;
            if (objFile.isFile()) return objFile;
        }
        return null;
    }

    private String toStr(Object obj) {
        return obj == null ? "" : String.valueOf(obj).trim();
    }
}
