package erp.com.web;

import java.io.IOException;
import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collection;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.json.simple.JSONValue;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MultipartHttpServletRequest;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.excel.ApprFormExcel;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import erp.core.util.UploadFileStore;
import lombok.extern.slf4j.Slf4j;

/**
 * 결재양식 : 결재 양식(bcom.com_appr_form) 목록 · 내려받기 · 엑셀 양식 올리기
 * <pre>
 * - 양식 파일은 DB(file_data, blob)에 저장 : 공유 DB 라서 어느 PC 서버로 접속해도 같은 파일을 내려받음
 * - 조회 : 업무(BIZ_CD), 검색어(양식명 · 설명), 사용(USE_YN Y)만 (양식 관리자는 미사용 양식도 : ALL_YN Y)
 * - 내려받기 : downloadForm.do (FORM_CD 쉼표 구분) → 1개 원래 파일, 여러 개 "결재양식.zip", 로그인 사용자 누구나
 * - [2026.12.11] 엑셀 양식 올리기 (양식 관리자 : 프로파일 APPR_FORM_ADMIN_USER_LIST, 없으면 ADMIN)
 *   · parseForm.do  : 양식 화면(webapp/appr/besApprForm.html)이 올린 엑셀 → 레이아웃(JSON) 돌려줌, 파일은 세션에 잠시 보관 (FILE_TOKEN)
 *   · saveForm.do   : 양식 정보 + (새 파일이면 FILE_TOKEN) 저장, 새 양식의 양식코드는 자동 (F0001, F0002 …)
 *   · selectFormDetail.do : 레이아웃 (미리보기, 레이아웃이 없는 예전 양식은 파일로 바로 만들어 보여줌)
 *   · 레이아웃은 결재상신(COM14020M)이 양식을 화면에 그리는 데 사용 (loadForm), 입력칸은 엑셀의 빈 칸 모두 (지정 없음)
 * - [2026.12.14] 결재선 : 양식별로 결재선 직급(공통코드 APPR_LINE_POS) 체크 · 전결 직급 (appr_pos_list · final_pos_cd)
 *   · 목록(selectFormList.do)에 직급 목록(outSelectLinePosList)도 줌 → 화면이 직급마다 체크 칸을 만듦
 *   · 결재상신(COM14020M)은 양식을 고르면 이 직급으로 결재선을 만듦 (selectFormPos · sortPos), 전결 위 직급은 "전결" (결재 안 함)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.10  Built1    최초 생성 (경조금신청서)
 * 2026.12.11  Built1    엑셀 양식 올리기 · 화면 작성 (입력칸 지정), 양식 관리자
 * 2026.12.11  Built1    입력칸 지정 · 결재선 칸 없앰, 양식코드 자동
 * 2026.12.14  Built1    양식별 결재선 직급 · 전결 (목록 체크 칸, saveForm), 결재선 직급 목록
 * 2026.12.14  Built1    양식 받기 글꼴 맑은 고딕 (ApprFormExcel.malgun)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM14010M")
public class COM14010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM14010M";

    // 행 상태 키 (공통 서비스와 같음)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    // 한 번에 내려받을 수 있는 양식 수 (zip)
    private static final int MAX_DOWN_CNT = 50;

    // 양식 관리자 · 양식 파일 크기 (프로파일)
    public  static final String PROFILE_ADMIN  = "APPR_FORM_ADMIN_USER_LIST";
    private static final String PROFILE_MAX_MB = "APPR_FORM_MAX_MB";
    private static final int    DEFAULT_MAX_MB = 5;
    private static final int    LIMIT_MAX_MB   = 20;

    // 올린 양식 파일 세션 보관 (저장 전까지, 최대 5개)
    private static final String SESSION_UPLOAD = "COM14010M_UPLOAD";
    private static final int    MAX_UPLOAD_KEEP = 5;

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 양식 목록 조회 (파일 내용 제외)
     * @param inSearch 조회조건 (BIZ_CD, SEARCH_TXT, ALL_YN : 양식 관리자만 미사용 포함)
     * @return outSelectFormList (FORM_CD, BIZ_CD, BIZ_NM, FORM_NM, FORM_DESC, APPR_LINE_DESC, APPR_POS_LIST, FINAL_POS_CD, FILE_NM, FILE_SIZE, SORT_SEQ, USE_YN, SCREEN_YN, UPDATE_DATE)
     *         outSelectLinePosList (CODE, CODE_NM, DEF_YN : 결재선 직급, 결재 순서)
     */
    @RequestMapping(value = "selectFormList.do")
    public NexacroResult selectFormList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();   // 로그인 확인

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        param.put("ALL_YN", "Y".equals(str(param.get("ALL_YN"))) && isFormAdmin(sUserId, commonService) ? "Y" : "N");
        commonService.select(result, PROGRAM_ID, param, "selectFormList", "selectLinePosList");

        return result;
    }

    /**
     * 양식 상세 : 레이아웃 (미리보기)
     * @param inSearch FORM_CD
     * @return outFormDetail (FORM_CD, LAYOUT_JSON, LAYOUT_ERR)
     */
    @RequestMapping(value = "selectFormDetail.do")
    public NexacroResult selectFormDetail(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        String sForm   = inSearch == null ? "" : str(inSearch.get("FORM_CD")).toUpperCase();

        Map<String, Object> form = loadForm(sForm, isFormAdmin(sUserId, commonService), commonService);
        result.addDataSet("outFormDetail", Collections.singletonList(form));

        return result;
    }

    /**
     * 엑셀 양식 읽기 (양식 화면 besApprForm.html 의 fetch, 파일 1개 : 이름 file) : 양식 관리자만
     * <pre>
     * - xls · xlsx, 크기 프로파일 APPR_FORM_MAX_MB (기본 5MB)
     * - 파일은 세션에 잠시 보관 → [저장] (saveForm.do FILE_TOKEN) 때 DB 에 넣음
     * </pre>
     * @param request  multipart (file)
     * @param response JSON { result : OK · ERR, token, fileNm, fileSize, layout, message }
     */
    @RequestMapping(value = "parseForm.do")
    public void parseForm(MultipartHttpServletRequest request, HttpServletResponse response) throws Exception {

        try {
            String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
            checkAdmin(sUserId);

            MultipartFile f = request.getFile("file");
            String sName = f == null ? "" : UploadFileStore.cleanFileName(f.getOriginalFilename());
            String sExt  = UploadFileStore.extension(sName);
            if (f == null || f.isEmpty() || !("xls".equals(sExt) || "xlsx".equals(sExt))) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10770", sName));   // 엑셀 파일(xls · xlsx)만 올릴 수 있습니다. ({1})
            }
            int nMaxMb = maxMb();
            if (f.getSize() > nMaxMb * 1024L * 1024L) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10300", nMaxMb, sName));   // 첨부파일 크기가 {1}MB를 넘습니다. ({2})
            }

            byte[] data = f.getBytes();
            Map<String, Object> layout;
            try {
                layout = ApprFormExcel.parse(data);
            } catch (IllegalArgumentException e) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10780", e.getMessage()));   // 엑셀 양식을 읽을 수 없습니다. ({1})
            }

            String sToken = keepUpload(request.getSession(), sName, data);

            Map<String, Object> out = new LinkedHashMap<>();
            out.put("result",   "OK");
            out.put("token",    sToken);
            out.put("fileNm",   sName);
            out.put("fileSize", data.length);
            out.put("layout",   layout);
            writeJson(response, out);

            log.debug("## [ COM14010M.parseForm ] {} ({} byte, {}칸) 사용자 : {}", sName, data.length, ((List<?>) layout.get("cells")).size(), sUserId);

        } catch (Exception e) {
            log.warn("## [ COM14010M.parseForm ] {}", e.getMessage());
            Map<String, Object> out = new LinkedHashMap<>();
            out.put("result",  "ERR");
            out.put("message", e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage());
            writeJson(response, out);
        }
    }

    /**
     * 양식 저장 : 양식 관리자만
     * <pre>
     * - inForm 1행 : NEW_YN, FORM_CD (수정일 때), BIZ_CD, FORM_NM, FORM_DESC, SORT_SEQ, USE_YN, FILE_TOKEN (새 파일을 올렸을 때)
     *               APPR_POS_LIST (결재선 직급 코드 쉼표, 1개 이상), FINAL_POS_CD (전결 직급, 체크한 직급 중 하나 · 빈 값 없음)
     * - 새 양식 : 양식코드 자동 (F + 4자리 순번), 파일 필수
     * - 파일을 바꾸면 레이아웃도 새 파일로 (이미 작성한 문서는 작성할 때 모양 그대로 : form_snapshot)
     * </pre>
     * @return outSaveForm (FORM_CD)
     */
    @RequestMapping(value = "saveForm.do")
    public NexacroResult saveForm(@ParamDataSet(name = "inForm", required = false) Map<String, Object> inForm, HttpServletRequest request) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        checkAdmin(sUserId);

        if (inForm == null) throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.

        boolean bNew  = "Y".equals(str(inForm.get("NEW_YN")));
        String  sForm = bNew ? "" : str(inForm.get("FORM_CD")).toUpperCase();
        String  sNm   = str(inForm.get("FORM_NM"));
        String  sBiz  = str(inForm.get("BIZ_CD")).toUpperCase();
        if (sNm.isEmpty() || sBiz.isEmpty() || (!bNew && sForm.isEmpty())) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
        }
        if (!bNew && commonService.selectOne(PROGRAM_ID + ".selectFormOne", Collections.singletonMap("FORM_CD", sForm)) == null) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10700", sForm));   // 양식 파일을 찾을 수 없습니다. ({1})
        }

        // 1. 새 파일 (세션에 보관한 파일)
        Map<String, Object> upload = null;
        String sToken = str(inForm.get("FILE_TOKEN"));
        if (!sToken.isEmpty()) {
            upload = takeUpload(request.getSession(), sToken);
            if (upload == null) throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10810"));   // 올린 엑셀 파일을 찾을 수 없습니다. 파일을 다시 올려 주세요.
        }
        if (bNew && upload == null) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10810"));   // 올린 엑셀 파일을 찾을 수 없습니다. 파일을 다시 올려 주세요.
        }

        // 2. 새 양식코드 (F0001 …)
        if (bNew) sForm = commonService.selectOne(PROGRAM_ID + ".selectNewFormCd", Collections.emptyMap());

        // 3. 결재선 직급 (공통코드 순서로 정리, 1개 이상) · 전결 (체크한 직급 중 하나)
        List<Map<String, Object>> pos = selectLinePos(commonService);
        List<String> posCds = sortPos(Arrays.asList(str(inForm.get("APPR_POS_LIST")).toUpperCase().split(",")), pos);
        if (posCds.isEmpty()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10730", MessageFinder.getMessage("NM-ALT-11020")));   // 결재선이 올바르지 않습니다. (결재선을 1개 이상 체크해 주세요.)
        }
        String sFinal = str(inForm.get("FINAL_POS_CD")).toUpperCase();
        if (!posCds.contains(sFinal)) sFinal = "";

        // 4. 양식 행
        Map<String, Object> row = new HashMap<>();
        row.put(ROW_TYPE_KEY,  bNew ? DataSet.ROW_TYPE_INSERTED : DataSet.ROW_TYPE_UPDATED);
        row.put("FORM_CD",     sForm);
        row.put("BIZ_CD",      sBiz);
        row.put("FORM_NM",     sNm);
        row.put("FORM_DESC",   str(inForm.get("FORM_DESC")));
        row.put("SORT_SEQ",    toInt(inForm.get("SORT_SEQ")));
        row.put("USE_YN",      "N".equals(str(inForm.get("USE_YN"))) ? "N" : "Y");
        row.put("FILE_YN",     upload == null ? "N" : "Y");
        row.put("APPR_POS_LIST",  String.join(",", posCds));
        row.put("FINAL_POS_CD",   sFinal.isEmpty() ? null : sFinal);
        row.put("APPR_LINE_DESC", lineDesc(posCds, sFinal, pos));
        if (upload != null) {
            byte[] data = (byte[]) upload.get("data");
            row.put("FILE_NM",     upload.get("name"));
            row.put("FILE_SIZE",   data.length);
            row.put("FILE_DATA",   data);
            row.put("LAYOUT_JSON", JSONValue.toJSONString(ApprFormExcel.parse(data)));
        }

        commonService.saveAll(PROGRAM_ID, "Form", Collections.singletonList(row));

        Map<String, Object> out = new HashMap<>();
        out.put("FORM_CD", sForm);
        result.addDataSet("outSaveForm", Collections.singletonList(out));
        commonService.addSaveCount(result, 1);

        log.debug("## [ COM14010M.saveForm ] {} {} : 파일 {}, 사용자 : {}", bNew ? "신규" : "수정", sForm, upload == null ? "그대로" : upload.get("name"), sUserId);

        return result;
    }

    /**
     * 양식 내려받기 (넥사크로 FileDownTransfer) : 1개 원래 파일, 여러 개 zip (결재양식.zip)
     * @param request  FORM_CD (쉼표 구분)
     * @param response 파일 (없으면 404 text/plain)
     */
    @RequestMapping(value = "downloadForm.do")
    public void downloadForm(HttpServletRequest request, HttpServletResponse response) throws Exception {
        try {
            writeForm(request, response);
        } catch (IllegalArgumentException e) {
            log.warn("## [ COM14010M.downloadForm ] {}", e.getMessage());
            if (!response.isCommitted()) {
                response.reset();
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.setContentType("text/plain; charset=UTF-8");
                response.getWriter().write(e.getMessage() == null ? "" : e.getMessage());
            }
        }
    }

    /* =====================================================================
     * 결재상신(COM14020M) 등에서 같이 쓰는 함수
     * ===================================================================== */

    /**
     * 양식 화면 정보 : 레이아웃
     * <pre>
     * - 레이아웃이 저장되지 않은 예전 양식(sql 로 등록)은 파일로 바로 만듦 (저장하지 않음)
     * - 파일을 읽을 수 없으면 LAYOUT_ERR 에 이유 (화면은 "양식 받기 → 첨부" 로 안내)
     * </pre>
     * @param sForm   양식코드
     * @param bAll    미사용 양식도 (양식 관리자)
     * @param service 공통 서비스
     * @return FORM_CD, FORM_NM, LAYOUT_JSON, LAYOUT_ERR (양식이 없으면 JM-ALT-10700)
     */
    public static Map<String, Object> loadForm(String sForm, boolean bAll, CommonService service) throws Exception {

        Map<String, Object> p = new HashMap<>();
        p.put("FORM_CD", sForm);
        p.put("ALL_YN",  bAll ? "Y" : "N");
        Map<String, Object> db = service.selectOne(PROGRAM_ID + ".selectFormScreen", p);
        if (db == null) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10700", sForm));   // 양식 파일을 찾을 수 없습니다. ({1})
        }

        Map<String, Object> out = new HashMap<>();
        out.put("FORM_CD",     db.get("FORM_CD"));
        out.put("FORM_NM",     db.get("FORM_NM"));
        out.put("LAYOUT_JSON", db.get("LAYOUT_JSON"));
        out.put("LAYOUT_ERR",  null);

        if (isEmpty(db.get("LAYOUT_JSON"))) {
            Map<String, Object> file = service.selectOne(PROGRAM_ID + ".selectFormFileAll", Collections.singletonMap("FORM_CD", sForm));
            Object oData = file == null ? null : file.get("FILE_DATA");
            try {
                if (!(oData instanceof byte[])) throw new IllegalArgumentException("no file");
                out.put("LAYOUT_JSON", JSONValue.toJSONString(ApprFormExcel.parse((byte[]) oData)));
            } catch (Exception e) {
                out.put("LAYOUT_ERR", e.getMessage());
                log.warn("## [ COM14010M.loadForm ] {} 레이아웃 만들기 실패 : {}", sForm, e.getMessage());
            }
        }
        return out;
    }

    /**
     * 양식 파일 (사용 여부 관계없이 : 이미 작성한 문서의 엑셀 내려받기)
     * @return FILE_NM, FILE_DATA (byte[]) 없으면 null
     */
    public static Map<String, Object> selectFormFileAll(String sForm, CommonService service) {
        return service.selectOne(PROGRAM_ID + ".selectFormFileAll", Collections.singletonMap("FORM_CD", sForm));
    }

    /**
     * 결재선 직급 목록 (공통코드 APPR_LINE_POS, 결재 순서 = 정렬순서)
     * @return CODE, CODE_NM, DEF_YN
     */
    public static List<Map<String, Object>> selectLinePos(CommonService service) {
        return service.selectList(PROGRAM_ID + ".selectLinePosList", Collections.emptyMap());
    }

    /**
     * 양식 결재선 직급 · 전결 (사용 여부 관계없이, 양식이 없으면 null)
     * @return FORM_CD, APPR_POS_LIST (쉼표), FINAL_POS_CD
     */
    public static Map<String, Object> selectFormPos(String sForm, CommonService service) {
        return service.selectOne(PROGRAM_ID + ".selectFormPos", Collections.singletonMap("FORM_CD", sForm));
    }

    /**
     * 결재선 직급 코드를 결재 순서(공통코드 정렬순서)로 정리 : 목록에 없는 코드 · 빈 값 · 중복은 뺌
     * @param codes 직급 코드
     * @param pos   selectLinePos 결과
     * @return 결재 순서대로 코드
     */
    public static List<String> sortPos(Collection<String> codes, List<Map<String, Object>> pos) {
        Set<String> want = new HashSet<>();
        for (String s : codes) if (s != null && !s.trim().isEmpty()) want.add(s.trim().toUpperCase());
        List<String> out = new ArrayList<>();
        for (Map<String, Object> p : pos) {
            String sCd = str(p.get("CODE")).toUpperCase();
            if (want.contains(sCd) && !out.contains(sCd)) out.add(sCd);
        }
        return out;
    }

    // 결재선 안내 글자 (목록 · 내려받기 안내) : 작성 → 팀장 → 관리팀장 (전결, 본부장 생략)
    private static String lineDesc(List<String> posCds, String sFinal, List<Map<String, Object>> pos) {
        Map<String, String> names = new HashMap<>();
        for (Map<String, Object> p : pos) names.put(str(p.get("CODE")).toUpperCase(), str(p.get("CODE_NM")));
        StringBuilder sb = new StringBuilder(MessageFinder.getMessage("NM-ALT-11030"));   // 작성
        List<String> skipped = new ArrayList<>();
        boolean bAfter = false;
        for (String sCd : posCds) {
            String sNm = names.getOrDefault(sCd, sCd);
            if (bAfter) { skipped.add(sNm); continue; }
            sb.append(" → ").append(sNm);
            if (sCd.equals(sFinal)) bAfter = true;
        }
        if (!sFinal.isEmpty()) sb.append(" (전결").append(skipped.isEmpty() ? "" : ", " + String.join(" · ", skipped) + " 생략").append(")");
        return sb.length() > 500 ? sb.substring(0, 500) : sb.toString();
    }

    /**
     * 양식 관리자인지 : 프로파일 APPR_FORM_ADMIN_USER_LIST (쉼표 구분, * 전체, 등록 안 되어 있으면 ADMIN)
     */
    public static boolean isFormAdmin(String sUserId, CommonService service) {
        String sList = service.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", PROFILE_ADMIN));
        if (sList == null) sList = "ADMIN";
        String sUser = sUserId == null ? "" : sUserId.trim().toUpperCase();
        for (String s : sList.toUpperCase().split(",")) {
            String t = s.trim();
            if ("*".equals(t) || (!t.isEmpty() && t.equals(sUser))) return true;
        }
        return false;
    }

    /* =====================================================================
     * 내부 함수
     * ===================================================================== */

    // 내려받기 본 처리
    private void writeForm(HttpServletRequest request, HttpServletResponse response) throws Exception {

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();

        Set<String> codes = new LinkedHashSet<>();
        for (String s : String.valueOf(request.getParameter("FORM_CD")).split(",")) {
            String sCd = s.trim().toUpperCase();
            if (!sCd.isEmpty() && !"NULL".equals(sCd)) codes.add(sCd);
        }
        if (codes.isEmpty() || codes.size() > MAX_DOWN_CNT) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10700", String.valueOf(request.getParameter("FORM_CD"))));   // 양식 파일을 찾을 수 없습니다. ({1})
        }

        // 양식 관리자는 미사용 양식도
        String sSql = isFormAdmin(sUserId, commonService) ? ".selectFormFileAll" : ".selectFormFile";

        List<String> nameList = new ArrayList<>();
        List<byte[]> dataList = new ArrayList<>();
        for (String sCd : codes) {
            Map<String, Object> row = commonService.selectOne(PROGRAM_ID + sSql, Collections.singletonMap("FORM_CD", sCd));
            Object oData = row == null ? null : row.get("FILE_DATA");
            if (!(oData instanceof byte[]) || ((byte[]) oData).length == 0) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10700", row == null ? sCd : String.valueOf(row.get("FILE_NM"))));   // 양식 파일을 찾을 수 없습니다. ({1})
            }
            nameList.add(String.valueOf(row.get("FILE_NM")));
            dataList.add(ApprFormExcel.malgun((byte[]) oData));   // 글꼴 맑은 고딕 (엑셀이 아니면 그대로)
        }

        log.debug("## [ COM14010M.downloadForm ] 양식 : {}, 사용자 : {}", codes, sUserId);

        // 1개 : 원래 파일 (글꼴만 맑은 고딕)
        if (dataList.size() == 1) {
            writeHeader(response, nameList.get(0), "application/octet-stream");
            response.setContentLengthLong(dataList.get(0).length);
            try (OutputStream out = response.getOutputStream()) {
                out.write(dataList.get(0));
                out.flush();
            }
            return;
        }

        // 여러 개 : zip 1개 (항목 이름 UTF-8, 같은 이름은 뒤에 (2) · (3))
        writeHeader(response, "결재양식.zip", "application/zip");

        Set<String> used = new HashSet<>();
        try (ZipOutputStream zip = new ZipOutputStream(response.getOutputStream(), StandardCharsets.UTF_8)) {
            for (int i = 0; i < dataList.size(); i++) {
                zip.putNextEntry(new ZipEntry(uniqueName(nameList.get(i), used)));
                zip.write(dataList.get(i));
                zip.closeEntry();
            }
            zip.finish();
        }
    }

    // 양식 관리자가 아니면 JM-ALT-10840
    private void checkAdmin(String sUserId) {
        if (!isFormAdmin(sUserId, commonService)) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10840"));   // 결재양식을 관리할 권한이 없습니다.
        }
    }

    // 올린 파일 세션 보관 : 토큰 → { name, data } (오래된 것부터 지움)
    @SuppressWarnings("unchecked")
    private String keepUpload(HttpSession session, String sName, byte[] data) {
        synchronized (session) {
            Map<String, Map<String, Object>> map = (Map<String, Map<String, Object>>) session.getAttribute(SESSION_UPLOAD);
            if (map == null) map = new LinkedHashMap<>();
            while (map.size() >= MAX_UPLOAD_KEEP) map.remove(map.keySet().iterator().next());
            String sToken = UUID.randomUUID().toString().replace("-", "");
            Map<String, Object> item = new HashMap<>();
            item.put("name", sName);
            item.put("data", data);
            map.put(sToken, item);
            session.setAttribute(SESSION_UPLOAD, map);
            return sToken;
        }
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> takeUpload(HttpSession session, String sToken) {
        synchronized (session) {
            Map<String, Map<String, Object>> map = (Map<String, Map<String, Object>>) session.getAttribute(SESSION_UPLOAD);
            if (map == null) return null;
            Map<String, Object> item = map.remove(sToken);
            session.setAttribute(SESSION_UPLOAD, map);
            return item;
        }
    }

    // 양식 파일 최대 크기(MB) : 프로파일 APPR_FORM_MAX_MB (1 ~ 20, 그 외 5)
    private int maxMb() {
        try {
            String s = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", PROFILE_MAX_MB));
            int n = Integer.parseInt(str(s));
            return (n >= 1 && n <= LIMIT_MAX_MB) ? n : DEFAULT_MAX_MB;
        } catch (NumberFormatException e) {
            return DEFAULT_MAX_MB;
        }
    }

    // JSON 응답 (양식 화면 fetch)
    private void writeJson(HttpServletResponse response, Map<String, Object> out) throws IOException {
        if (response.isCommitted()) return;
        response.reset();
        response.setStatus(HttpServletResponse.SC_OK);
        response.setContentType("application/json; charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.getWriter().write(JSONValue.toJSONString(out).replace("<", "\\u003c"));
    }

    // 내려받기 응답 머리글 : 파일명 UTF-8 (공백 %20), 캐시 안 함
    private void writeHeader(HttpServletResponse response, String sName, String sContentType) {
        String sEnc = URLEncoder.encode(sName, StandardCharsets.UTF_8).replace("+", "%20");
        response.setContentType(sContentType);
        response.setHeader("Content-Disposition", "attachment; filename=\"" + sEnc + "\"; filename*=UTF-8''" + sEnc);
        response.setHeader("Cache-Control", "no-store");
    }

    // zip 안 같은 이름 : 이름(2).확장자
    private String uniqueName(String sName, Set<String> used) {
        String sResult = sName;
        int    nDot    = sName.lastIndexOf('.');
        String sBase   = nDot > 0 ? sName.substring(0, nDot) : sName;
        String sExt    = nDot > 0 ? sName.substring(nDot) : "";
        for (int n = 2; used.contains(sResult.toLowerCase()); n++) sResult = sBase + "(" + n + ")" + sExt;
        used.add(sResult.toLowerCase());
        return sResult;
    }

    private static int toInt(Object o) {
        if (o instanceof Number) return ((Number) o).intValue();
        try {
            return o == null ? 0 : Integer.parseInt(String.valueOf(o).trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static boolean isEmpty(Object o) {
        return o == null || String.valueOf(o).trim().isEmpty();
    }

    private static String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }
}
