package erp.com.web;

import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.json.simple.JSONObject;
import org.json.simple.JSONValue;
import org.json.simple.parser.JSONParser;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MultipartHttpServletRequest;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.excel.ApprFormExcel;
import erp.core.noti.NotiService;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import erp.core.util.UploadFileStore;
import lombok.extern.slf4j.Slf4j;

/**
 * 결재상신 : 내 결재 문서 작성 · 임시저장 · 상신 · 회수 · 삭제, 첨부(DB blob)
 * <pre>
 * - 문서 bcom.com_appr_doc, 결재선 com_appr_line, 첨부 com_appr_file (파일 내용 blob : 다른 PC 서버로 접속해도 내려받기 가능)
 * - 결재선 : 1번 = 작성자 본인, 2번부터 양식에 정한 결재선 직급 (결재양식 COM14010M : appr_pos_list, 공통코드 APPR_LINE_POS 정렬순서대로)
 *   [2026.12.14] 양식 관리자(프로파일 APPR_FORM_ADMIN_USER_LIST)만 상신할 때 직급을 바꿀 수 있음, 그 외는 양식 그대로 (서버에서 다시 만듦)
 *   전결 : 양식의 전결 직급(final_pos_cd)이 최종 승인, 그 뒤 직급은 결과 SKIP (결재자 없음 · 차례 없음, 결재칸 "전결")
 *   [2026.12.14 오후] 결재자 = 조직도 (selectOrgLine) : 작성자 부서부터 위로 올라가며 직책(duty_cd)이 결재선 직급(pos_cd)과 같은 재직 사원
 *     본인 · 조직도에 없는 직급은 결재선에서 뺌 (전결 직급이 빠지면 그 다음 결재할 직급이 전결), 양식 관리자만 결재자를 직접 바꿀 수 있음
 * - 상태 (APPR_STATUS_CD) : TMP 임시저장 → (상신) ING 진행중 → DONE 완료 / REJ 반려, (회수) RET
 *   고치기 · 첨부 · 삭제 · 상신 : 작성자 본인, TMP · REJ · RET 상태만
 *   회수 : 작성자 본인, ING 이고 아직 아무도 승인하지 않았을 때
 * - 결재선 결과 (APPR_RESULT_CD) : 1번 SUBMIT 상신, 차례 WAIT → APPR 승인 · REJ 반려 (결재함 COM14030M)
 * - 상세 · 첨부 내려받기는 결재함(COM14030M)에서도 사용 : 작성자 또는 (상신한 문서의) 결재자만
 * - [2026.12.11] 화면 양식 : 양식을 고르면 엑셀 양식이 화면에 그려지고(webapp/appr/besApprForm.html) 칸에 바로 입력
 *   · 입력칸 = 엑셀의 빈 칸 모두, 결재칸 = 체크한 결재선으로 양식 오른쪽 위에 그림
 *   · 입력값 form_value (JSON : v 항목별 값, cells 엑셀 주소별 값), 저장할 때 양식 레이아웃을 문서에 같이 저장 (form_snapshot)
 *     → 나중에 양식을 바꿔도 이미 쓴 문서는 쓸 때 모양 그대로
 *   · downloadExcel.do : 입력값을 양식 파일에 넣고 오른쪽 위에 결재칸을 붙여 엑셀로 내려받기 (작성자 · 결재자)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.10  Built1    최초 생성
 * 2026.12.11  Built1    화면 양식 (엑셀 양식에 바로 입력 · form_value · form_snapshot), 엑셀 내려받기
 * 2026.12.11  Built1    결재선 = 체크한 결재선 직급 (공통코드 APPR_LINE_POS), 양식별 결재선 칸 · 필수 입력칸 없앰
 * 2026.12.14  Built1    결재선 = 양식의 결재선 직급 · 전결 (양식 관리자만 바꿈), pos_cd 저장, 양식 선택 팝업 (selectFormPop.do)
 * 2026.12.14  Built1    결재자 = 조직도 자동 (selectOrgLine, 본인 · 없는 직급 생략, 전결 이동)
 * 2026.12.14  Built1    엑셀 결재칸 날짜 년/월/일 (2026/12/14)
 * 2026.12.14  Built1    엑셀 결재칸 상신 · 승인 = 도장 그림 (ApprFormExcel signs[2])
 * 2026.12.14  Built1    양식 관리자 : 모든 사람의 상신한 문서 목록 · 보기 · 첨부 · 엑셀 받기 (고치기는 작성자만)
 * 2026.12.15  Built1    selectDocList : 내 사원 정보(outSelectMyInfo : 소속 · 직위 미리 채움) · 회사 휴무일(outSelectHolidayList : 날짜 칸 휴무일 막기)
 * 2026.12.15  Built1    엑셀 받기 : 상신한 문서는 양식 (인) 자리에 작성자 도장 그림
 * 2026.12.14  Built1    상신하면 첫 결재자에게 알림 [결재 요청] (NotiService.notifyAppr)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM14020M")
public class COM14020MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM14020M";

    // 행 상태 키 (공통 서비스와 같음)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    // 문서 상태 · 결재 결과 (공통코드 APPR_STATUS_CD · APPR_RESULT_CD)
    public static final String ST_TMP  = "TMP";
    public static final String ST_ING  = "ING";
    public static final String ST_DONE = "DONE";
    public static final String ST_REJ  = "REJ";
    public static final String ST_RET  = "RET";

    // 저장 동작 : 임시저장 · 상신
    private static final String ACT_SAVE   = "SAVE";
    private static final String ACT_SUBMIT = "SUBMIT";

    // 첨부 크기 · 형식 (화면수정요청 첨부와 같은 프로파일)
    private static final int    DEFAULT_MAX_MB   = 10;
    private static final int    LIMIT_MAX_MB     = 20;
    private static final int    MAX_DOWN_CNT     = 50;
    private static final String DEFAULT_FILE_EXT = "pdf,hwp,hwpx,doc,docx,xls,xlsx,ppt,pptx,txt,csv,zip,jpg,jpeg,png,gif";

    // 입력값 JSON 최대 크기 (글자 수)
    private static final int MAX_VALUE_JSON = 1_000_000;

    @Resource(name = "commonService")
    private CommonService commonService;

    @Resource(name = "notiService")
    private NotiService notiService;

    /**
     * 내 결재 문서 목록 (양식 관리자는 모든 사람의 상신한 문서도) · 양식 목록 · 결재선 직급 목록 · 조직도 결재자 (직급마다, outSelectOrgLine)
     * @param inSearch STATUS_CD (빈 값 전체), SEARCH_TXT (제목 · 양식명)
     * @return outSelectDocList, outSelectFormList, outSelectLinePosList (CODE, CODE_NM, DEF_YN 처음부터 체크)
     */
    @RequestMapping(value = "selectDocList.do")
    public NexacroResult selectDocList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        param.put("USER_ID", sUserId);
        // 양식 관리자 : 모든 사람의 상신한 문서도 (다른 사람 임시저장은 빼고), 서버에서 정함
        param.put("ADMIN_YN", COM14010MController.isFormAdmin(sUserId, commonService) ? "Y" : "N");

        // 내 사원 정보 (양식 소속 · 직위 미리 채움)
        commonService.select(result, PROGRAM_ID, param, "selectDocList", "selectFormList", "selectLinePosList", "selectOrgLine", "selectMyInfo");

        // 회사 휴무일 (양식 날짜 칸 : 토 · 일 · 휴무일은 고를 수 없음)
        //   휴무달력 테이블이 아직 없는 DB 여도 화면은 열리게 : 실패하면 빈 목록 (토 · 일만 막음) + 로그
        try {
            commonService.select(result, PROGRAM_ID, param, "selectHolidayList");
        } catch (Exception e) {
            log.warn("## [ COM14020M.selectHolidayList ] 회사 휴무일 조회 실패 → 토 · 일만 막음 : {}", e.getMessage());
        }

        return result;
    }

    /**
     * 양식 선택 팝업 (COM90030P) : 사용 중 양식 · 결재선 직급
     * @param inSearch FORM_BIZ_CD (빈 값 전체), FORM_SEARCH_TXT (양식명 · 설명)
     * @return outSelectFormList (CODE, CODE_NM, BIZ_CD, BIZ_NM, FORM_DESC, APPR_LINE_DESC, APPR_POS_LIST, FINAL_POS_CD, FILE_NM, SCREEN_YN), outSelectLinePosList
     */
    @RequestMapping(value = "selectFormPop.do")
    public NexacroResult selectFormPop(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        SessionUserInfo.getLoginUserRequired();   // 로그인 확인

        Map<String, Object> param = new HashMap<>();
        param.put("FORM_BIZ_CD",     inSearch == null ? "" : str(inSearch.get("FORM_BIZ_CD")));
        param.put("FORM_SEARCH_TXT", inSearch == null ? "" : str(inSearch.get("FORM_SEARCH_TXT")));
        commonService.select(result, PROGRAM_ID, param, "selectFormList", "selectLinePosList");

        return result;
    }

    /**
     * 문서 상세 : 결재선 · 첨부 목록 (작성자 또는 상신한 문서의 결재자, 결재함 COM14030M 에서도 사용)
     * @param inSearch DOC_ID
     * @return outSelectLineList, outSelectFileList, outDocForm (FORM_VALUE, LAYOUT_JSON, LAYOUT_ERR)
     */
    @RequestMapping(value = "selectDocDetail.do")
    public NexacroResult selectDocDetail(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(inSearch == null ? null : inSearch.get("DOC_ID"));
        checkView(db, sUserId, COM14010MController.isFormAdmin(sUserId, commonService));

        commonService.select(result, PROGRAM_ID, Collections.singletonMap("DOC_ID", db.get("DOC_ID")), "selectLineList", "selectFileList");
        result.addDataSet("outDocForm", Collections.singletonList(docForm(db)));

        return result;
    }

    /**
     * 새 문서 · 양식을 바꿀 때 : 작성자 칸 + 양식 레이아웃
     * @param inSearch FORM_CD
     * @return outSelectFormLine (1행 : LINE_SEQ 1, LINE_NM 작성, 작성자 본인), outFormLayout (LAYOUT_JSON, LAYOUT_ERR)
     */
    @RequestMapping(value = "selectFormLine.do")
    public NexacroResult selectFormLine(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> param = new HashMap<>();
        param.put("FORM_CD", inSearch == null ? null : str(inSearch.get("FORM_CD")));
        param.put("USER_ID", SessionUserInfo.getLoginUserRequired().getUserId());

        commonService.select(result, PROGRAM_ID, param, "selectFormLine");

        // 화면 양식 (레이아웃)
        Map<String, Object> form = new HashMap<>();
        try {
            form = COM14010MController.loadForm(str(param.get("FORM_CD")).toUpperCase(), false, commonService);
        } catch (IllegalArgumentException e) {
            form.put("LAYOUT_ERR", e.getMessage());
        }
        result.addDataSet("outFormLayout", Collections.singletonList(form));

        return result;
    }

    /**
     * 저장 : 임시저장(SAVE) · 상신(SUBMIT)
     * <pre>
     * - inDoc  : 문서 1행 (DOC_ID 없으면 신규, FORM_CD · DOC_TITLE · DOC_CONTENT · FORM_VALUE 화면 양식 입력값 JSON)
     * - inLine : 결재선 (CHK, POS_CD, LINE_NM, APPROVER_USER_ID) → 1번 작성자 + 양식의 결재선 직급 (공통코드 APPR_LINE_POS 정렬순서대로 2번부터)
     *            양식 관리자만 체크(CHK 1 · Y)한 직급으로 바꿀 수 있음, 결재자는 직급(POS_CD, 없으면 칸 이름)으로 찾음
     *            전결 직급 뒤 칸은 SKIP (결재자 없음)
     * - inFile : 첨부 삭제 행 (신규 첨부는 저장 후 saveFile.do 로 올림)
     * - 상신 : 결재할 칸 1개 이상, 결재자 모두 지정 · 사용 중인 사용자 · 본인 아님 · 중복 아님 (JM-ALT-10730), 1번 SUBMIT · 2번 WAIT
     * - 고칠 수 있는 문서 : 작성자 본인, TMP · REJ · RET (JM-ALT-10720), 양식은 처음 저장 후 바꿀 수 없음
     * </pre>
     * @return outSaveDoc (DOC_ID)
     */
    @RequestMapping(value = "saveDoc.do")
    @SuppressWarnings("unchecked")
    public NexacroResult saveDoc(@ParamDataSet(name = "inDoc",  required = false) List<Map<String, Object>> inDoc
                               , @ParamDataSet(name = "inLine", required = false) List<Map<String, Object>> inLine
                               , @ParamDataSet(name = "inFile", required = false) List<Map<String, Object>> inFile
                               , @ParamDataSet(name = "inArg",  required = false) Map<String, Object> inArg) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        String sAction = inArg == null ? ACT_SAVE : str(inArg.get("ACTION")).toUpperCase();
        if (!ACT_SUBMIT.equals(sAction)) sAction = ACT_SAVE;

        // 1. 문서 행 (화면 행 상태와 관계없이 DOC_ID 로 신규 · 수정 판단)
        Map<String, Object> in = null;
        for (Map<String, Object> row : nvl(inDoc)) {
            if (rowType(row) != DataSet.ROW_TYPE_DELETED) { in = row; break; }
        }
        if (in == null || isEmpty(in.get("FORM_CD")) || isEmpty(in.get("DOC_TITLE"))) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
        }

        boolean bNew  = isEmpty(in.get("DOC_ID"));
        String  sForm = str(in.get("FORM_CD")).toUpperCase();
        Map<String, Object> db = null;
        if (!bNew) {
            db = selectDoc(in.get("DOC_ID"));
            checkEdit(db, sUserId);
            sForm = str(db.get("FORM_CD"));   // 양식은 처음 저장 후 바꾸지 않음
        }

        // 2. 결재선 : 1번 작성자 + 결재선 직급 (공통코드 정렬순서 = 결재 순서, 화면 순서 · 번호는 쓰지 않음)
        //    - 직급 : 양식에 정한 직급 (결재양식 appr_pos_list), 양식 관리자만 화면에서 체크한 직급으로 바꿀 수 있음
        //    - 전결 : 양식의 전결 직급이 결재선에 있으면 그 직급이 최종 승인, 뒤 직급은 SKIP (결재자 없음)
        //    - 결재자 : 조직도 (selectOrgLine), 양식 관리자는 화면에서 고른 결재자 (없으면 조직도)
        List<Map<String, Object>> pos = commonService.selectList(PROGRAM_ID + ".selectLinePosList", Collections.emptyMap());
        Map<String, String> posName  = new HashMap<>();   // 직급 코드 → 이름
        Map<String, String> nameToCd = new HashMap<>();   // 이름 → 직급 코드 (예전 문서 : 코드 없이 이름만)
        for (Map<String, Object> p : pos) {
            String sCd = str(p.get("CODE")).toUpperCase();
            posName.put(sCd, str(p.get("CODE_NM")));
            nameToCd.putIfAbsent(str(p.get("CODE_NM")), sCd);
        }

        Map<String, Object> formPos = COM14010MController.selectFormPos(sForm, commonService);
        String  sFormPos = formPos == null ? "" : str(formPos.get("APPR_POS_LIST")).toUpperCase();
        String  sFinal   = formPos == null ? "" : str(formPos.get("FINAL_POS_CD")).toUpperCase();
        boolean bAdmin   = COM14010MController.isFormAdmin(sUserId, commonService);

        Map<String, String> approvers = new HashMap<>();   // 직급 코드 → 결재자
        List<String> checked = new ArrayList<>();
        for (Map<String, Object> row : nvl(inLine)) {
            if (rowType(row) == DataSet.ROW_TYPE_DELETED || "Y".equals(str(row.get("FIX_YN")))) continue;
            String sCd = str(row.get("POS_CD")).toUpperCase();
            if (sCd.isEmpty()) sCd = nameToCd.getOrDefault(str(row.get("LINE_NM")), "");
            if (sCd.isEmpty() || !posName.containsKey(sCd)) continue;
            approvers.put(sCd, str(row.get("APPROVER_USER_ID")).toUpperCase());
            String sChk = str(row.get("CHK")).toUpperCase();
            if ("1".equals(sChk) || "Y".equals(sChk) || "TRUE".equals(sChk)) checked.add(sCd);
        }
        List<String> codes = COM14010MController.sortPos(bAdmin ? checked : Arrays.asList(sFormPos.split(",")), pos);
        boolean bSubmit = ACT_SUBMIT.equals(sAction);

        // 2-1. 조직도 결재자 : 본인 · 조직도에 없는 직급은 결재선에서 뺌 (양식 관리자가 결재자를 고른 직급은 넣음)
        //      전결 직급이 빠지면 그 다음 결재할 직급이 전결
        Map<String, Map<String, Object>> org = new HashMap<>();
        List<Map<String, Object>> orgList = commonService.selectList(PROGRAM_ID + ".selectOrgLine", Collections.singletonMap("USER_ID", sUserId));
        for (Map<String, Object> o : orgList) {
            org.put(str(o.get("POS_CD")).toUpperCase(), o);
        }
        List<String> live = new ArrayList<>();
        int     nFinal     = -1;
        boolean bWantFinal = false;
        for (String sCd : codes) {
            String  sSt   = org.get(sCd) == null ? "NONE" : str(org.get(sCd).get("ORG_ST"));
            String  sPick = bAdmin ? approvers.getOrDefault(sCd, "") : "";
            if (("SELF".equals(sSt) || "NONE".equals(sSt)) && sPick.isEmpty()) {
                if (sCd.equals(sFinal)) bWantFinal = true;
                continue;
            }
            if (bSubmit && !bAdmin && "NOEMP".equals(sSt)) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10730", MessageFinder.getMessage("NM-ALT-11060")));   // 결재선이 올바르지 않습니다. (조직도에 내 사원 정보가 없어 …)
            }
            live.add(sCd);
            if (nFinal < 0 && (sCd.equals(sFinal) || bWantFinal)) nFinal = live.size() - 1;

            // 결재자 : 양식 관리자가 고른 사람 → 조직도
            Map<String, Object> o = org.get(sCd);
            String sOrg = o != null && "OK".equals(str(o.get("ORG_ST"))) ? str(o.get("APPROVER_USER_ID")).toUpperCase() : "";
            approvers.put(sCd, sPick.isEmpty() ? sOrg : sPick);
        }
        codes = live;
        int nAppr = nFinal >= 0 ? nFinal + 1 : codes.size();   // 결재하는 직급 수 (나머지는 전결로 생략)

        if (bSubmit && nAppr == 0) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10730", MessageFinder.getMessage(bAdmin ? "NM-ALT-11020" : "NM-ALT-11040")));   // 결재선이 올바르지 않습니다. (결재선을 1개 이상 체크해 주세요. / 이 양식은 결재선이 정해져 있지 않습니다 …)
        }

        // 신규 문서ID (시퀀스, 결재선 · 첨부와 같은 트랜잭션으로 저장하려고 먼저 받음)
        Object oDocId = bNew ? commonService.selectOne(PROGRAM_ID + ".selectNewDocId", Collections.emptyMap()) : db.get("DOC_ID");

        Set<String> used = new HashSet<>();
        List<Map<String, Object>> lineRows = new ArrayList<>();
        for (int i = -1; i < codes.size(); i++) {
            int     nSeq  = i + 2;
            boolean bSkip = i >= nAppr;
            String  sCd   = i < 0 ? null : codes.get(i);
            String  sNm   = i < 0 ? MessageFinder.getMessage("NM-ALT-11030") : posName.get(sCd);   // 작성
            String  sAppr = i < 0 ? sUserId : (bSkip ? "" : approvers.getOrDefault(sCd, ""));

            if (bSubmit && i >= 0 && !bSkip) {
                if (sAppr.isEmpty() && !bAdmin) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10730", MessageFinder.getMessage("NM-ALT-11050", sNm)));   // 결재선이 올바르지 않습니다. (조직도에서 결재자를 찾을 수 없습니다 …)
                }
                checkApprover(sAppr, sNm, sUserId, used);
            }

            Map<String, Object> r = new HashMap<>();
            r.put(ROW_TYPE_KEY,       DataSet.ROW_TYPE_UPDATED);   // merge (updateLine)
            r.put("DOC_ID",           oDocId);
            r.put("LINE_SEQ",         nSeq);
            r.put("LINE_NM",          sNm);
            r.put("POS_CD",           sCd);
            r.put("APPROVER_USER_ID", sAppr.isEmpty() ? null : sAppr);
            r.put("SUBMIT_YN",        bSubmit ? "Y" : "N");
            r.put("SKIP_YN",          bSkip ? "Y" : "N");
            lineRows.add(r);
        }
        int nMaxSeq = lineRows.size();

        // 체크를 뺀 결재선 지우기 (결재선이 줄었을 때)
        Map<String, Object> trim = new HashMap<>();
        trim.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_UPDATED);
        trim.put("DOC_ID",     oDocId);
        trim.put("MAX_SEQ",    nMaxSeq);

        // 3. 문서 행
        Map<String, Object> doc = new HashMap<>();
        doc.put(ROW_TYPE_KEY,     bNew ? DataSet.ROW_TYPE_INSERTED : DataSet.ROW_TYPE_UPDATED);
        doc.put("DOC_ID",         oDocId);
        doc.put("FORM_CD",        sForm);
        doc.put("DOC_TITLE",      str(in.get("DOC_TITLE")));
        doc.put("DOC_CONTENT",    in.get("DOC_CONTENT") == null ? null : String.valueOf(in.get("DOC_CONTENT")));
        doc.put("SUBMIT_YN",      bSubmit ? "Y" : "N");

        // 화면 양식 : 입력값 + 지금 양식 레이아웃
        String sValue = in.get("FORM_VALUE") == null ? "" : String.valueOf(in.get("FORM_VALUE")).trim();
        String sSnap  = null;
        if (!sValue.isEmpty()) {
            parseJson(sValue);   // 형식 확인
            Map<String, Object> form = COM14010MController.loadForm(sForm, true, commonService);
            if (!isEmpty(form.get("LAYOUT_JSON"))) {
                JSONObject snap = new JSONObject();
                snap.put("layout", new JSONParser().parse(String.valueOf(form.get("LAYOUT_JSON"))));
                sSnap = snap.toJSONString();
            }
        }
        doc.put("FORM_VALUE",    sValue.isEmpty() ? null : sValue);
        doc.put("FORM_SNAPSHOT", sSnap);

        // 4. 첨부 삭제 행
        List<Map<String, Object>> fileRows = new ArrayList<>();
        for (Map<String, Object> row : nvl(inFile)) {
            if (rowType(row) != DataSet.ROW_TYPE_DELETED || isEmpty(row.get("FILE_SEQ"))) continue;
            Map<String, Object> r = new HashMap<>();
            r.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_DELETED);
            r.put("DOC_ID",     oDocId);
            r.put("FILE_SEQ",   row.get("FILE_SEQ"));
            fileRows.add(r);
        }

        // 5. 저장 (한 트랜잭션, SQL 마다 "본인 · 고칠 수 있는 상태" 조건)
        //    결재선 · 첨부 → 문서 상태 (문서 상태가 바뀌기 전에 결재선 조건 확인 → 상태가 맞지 않으면 모두 0건)
        //    신규 문서는 먼저 임시저장(TMP)으로 넣고 같은 순서로 처리 → 마지막 DocState 에서 상태(임시저장 · 진행중) 정함
        Map<String, Object> state = new HashMap<>(doc);
        state.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_UPDATED);

        Map<String, Integer> counts = commonService.saveAll(PROGRAM_ID,
                "Doc",      bNew ? Collections.singletonList(doc) : Collections.emptyList(),
                "Line",     lineRows,
                "LineTrim", Collections.singletonList(trim),
                "File",     fileRows,
                "DocState", Collections.singletonList(state));

        if (nz(counts.get("DocState")) < 1) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10720", bNew ? str(in.get("DOC_TITLE")) : str(db.get("DOC_TITLE"))));   // 고칠 수 없는 문서입니다. ({1}) ...
        }

        Map<String, Object> out = new HashMap<>();
        out.put("DOC_ID", oDocId);
        result.addDataSet("outSaveDoc", Collections.singletonList(out));
        commonService.addSaveCount(result, 1);

        log.debug("## [ COM14020M.saveDoc ] {} : DOC_ID {}, 결재선 {}칸, 첨부 삭제 {}건, 사용자 : {}", sAction, oDocId, lineRows.size(), fileRows.size(), sUserId);

        // 상신 : 첫 결재자에게 [결재 요청] 알림 (실패해도 상신은 그대로)
        if (bSubmit) notiService.notifyAppr(oDocId, sUserId);

        return result;
    }

    /**
     * 삭제 : 작성자 본인, TMP · REJ · RET (결재선 · 첨부도 함께 삭제)
     * @param inArg DOC_ID
     */
    @RequestMapping(value = "deleteDoc.do")
    public NexacroResult deleteDoc(@ParamDataSet(name = "inArg", required = false) Map<String, Object> inArg) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(inArg == null ? null : inArg.get("DOC_ID"));
        checkEdit(db, sUserId);

        Map<String, Object> row = new HashMap<>();
        row.put(ROW_TYPE_KEY,     DataSet.ROW_TYPE_DELETED);
        row.put("DOC_ID",         db.get("DOC_ID"));
        row.put("WRITER_USER_ID", sUserId);

        int nCnt = nz(commonService.saveAll(PROGRAM_ID, "Doc", Collections.singletonList(row)).get("Doc"));
        if (nCnt < 1) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10720", str(db.get("DOC_TITLE"))));   // 고칠 수 없는 문서입니다. ({1}) ...
        }
        commonService.addSaveCount(result, nCnt);

        return result;
    }

    /**
     * 회수 : 작성자 본인, 진행중(ING)이고 아직 아무도 승인하지 않았을 때 → RET (고쳐서 다시 상신)
     * @param inArg DOC_ID
     */
    @RequestMapping(value = "retrieveDoc.do")
    public NexacroResult retrieveDoc(@ParamDataSet(name = "inArg", required = false) Map<String, Object> inArg) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(inArg == null ? null : inArg.get("DOC_ID"));

        Map<String, Object> row = new HashMap<>();
        row.put(ROW_TYPE_KEY,     DataSet.ROW_TYPE_UPDATED);
        row.put("DOC_ID",         db.get("DOC_ID"));
        row.put("WRITER_USER_ID", sUserId);

        // 문서 → 회수 (조건 : 본인 · 진행중 · 승인한 사람 없음), 결재선 결과 지우기 (회수된 문서만)
        Map<String, Integer> counts = commonService.saveAll(PROGRAM_ID, "Retrieve", Collections.singletonList(row), "RetrieveLine", Collections.singletonList(new HashMap<>(row)));
        if (nz(counts.get("Retrieve")) < 1) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10740", str(db.get("DOC_TITLE"))));   // 처리할 수 없는 문서입니다. ({1}) 다시 조회해 주세요.
        }
        commonService.addSaveCount(result, 1);

        log.debug("## [ COM14020M.retrieveDoc ] DOC_ID {}, 사용자 : {}", db.get("DOC_ID"), sUserId);

        return result;
    }

    /**
     * 첨부 올리기 (FileUpTransfer, 파일 1개씩) : 작성자 본인 · 고칠 수 있는 문서, 파일 내용은 DB blob
     * @param request multipart (DOC_ID, 파일)
     * @return outSaveFile (FILE_SEQ, FILE_NM, FILE_SIZE)
     */
    @RequestMapping(value = "saveFile.do")
    public NexacroResult saveFile(MultipartHttpServletRequest request) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(request.getParameter("DOC_ID"));
        checkEdit(db, sUserId);

        int         nMaxMb = maxMb();
        Set<String> setExt = UploadFileStore.extensionSet(profile("REQ_FILE_EXT"), DEFAULT_FILE_EXT);

        List<Map<String, Object>> rows = new ArrayList<>();
        for (List<MultipartFile> list : request.getMultiFileMap().values()) {
            for (MultipartFile f : list) {
                if (f == null || f.isEmpty()) continue;

                String sName = UploadFileStore.cleanFileName(f.getOriginalFilename());
                if (sName.isEmpty() || !setExt.contains(UploadFileStore.extension(sName))) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10310", sName));   // 허용되지 않은 첨부파일 형식입니다. ({1})
                }
                if (f.getSize() > nMaxMb * 1024L * 1024L) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10300", nMaxMb, sName));   // 첨부파일 크기가 {1}MB를 넘습니다. ({2})
                }

                Map<String, Object> row = new HashMap<>();
                row.put(ROW_TYPE_KEY,     DataSet.ROW_TYPE_INSERTED);
                row.put("DOC_ID",         db.get("DOC_ID"));
                row.put("WRITER_USER_ID", sUserId);
                row.put("FILE_NM",        sName);
                row.put("FILE_SIZE",      f.getSize());
                row.put("FILE_DATA",      f.getBytes());
                rows.add(row);
            }
        }

        int nCnt = rows.isEmpty() ? 0 : nz(commonService.saveAll(PROGRAM_ID, "File", rows).get("File"));
        if (nCnt < rows.size()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10720", str(db.get("DOC_TITLE"))));   // 고칠 수 없는 문서입니다. ({1}) ...
        }

        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            Map<String, Object> m = new HashMap<>();
            m.put("FILE_SEQ",  row.get("FILE_SEQ"));
            m.put("FILE_NM",   row.get("FILE_NM"));
            m.put("FILE_SIZE", row.get("FILE_SIZE"));
            out.add(m);
        }
        result.addDataSet("outSaveFile", out);

        log.debug("## [ COM14020M.saveFile ] DOC_ID {}, 파일 {}건, 사용자 : {}", db.get("DOC_ID"), rows.size(), sUserId);

        return result;
    }

    /**
     * 첨부 내려받기 (FileDownTransfer) : 작성자 또는 상신한 문서의 결재자, 1개 원래 파일 · 여러 개 zip
     * @param request DOC_ID, FILE_SEQ (쉼표 구분)
     */
    @RequestMapping(value = "downloadFile.do")
    public void downloadFile(HttpServletRequest request, HttpServletResponse response) throws Exception {
        try {
            writeFile(request, response);
        } catch (IllegalArgumentException e) {
            log.warn("## [ COM14020M.downloadFile ] {}", e.getMessage());
            if (!response.isCommitted()) {
                response.reset();
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.setContentType("text/plain; charset=UTF-8");
                response.getWriter().write(e.getMessage() == null ? "" : e.getMessage());
            }
        }
    }

    // 내려받기 본 처리
    private void writeFile(HttpServletRequest request, HttpServletResponse response) throws Exception {

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(request.getParameter("DOC_ID"));
        checkView(db, sUserId, COM14010MController.isFormAdmin(sUserId, commonService));

        Set<Long> seqs = new LinkedHashSet<>();
        for (String s : String.valueOf(request.getParameter("FILE_SEQ")).split(",")) {
            try { seqs.add(Long.valueOf(s.trim())); } catch (NumberFormatException e) { /* 무시 */ }
        }
        if (seqs.isEmpty() || seqs.size() > MAX_DOWN_CNT) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", String.valueOf(request.getParameter("FILE_SEQ"))));   // 첨부파일을 찾을 수 없습니다. ({1})
        }

        List<String> names = new ArrayList<>();
        List<byte[]> datas = new ArrayList<>();
        for (Long nSeq : seqs) {
            Map<String, Object> p = new HashMap<>();
            p.put("DOC_ID",   db.get("DOC_ID"));
            p.put("FILE_SEQ", nSeq);
            Map<String, Object> row = commonService.selectOne(PROGRAM_ID + ".selectFileData", p);
            Object oData = row == null ? null : row.get("FILE_DATA");
            if (!(oData instanceof byte[])) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", String.valueOf(nSeq)));   // 첨부파일을 찾을 수 없습니다. ({1})
            }
            names.add(String.valueOf(row.get("FILE_NM")));
            datas.add((byte[]) oData);
        }

        if (datas.size() == 1) {
            writeHeader(response, names.get(0), "application/octet-stream");
            response.setContentLengthLong(datas.get(0).length);
            try (OutputStream out = response.getOutputStream()) {
                out.write(datas.get(0));
                out.flush();
            }
            return;
        }

        writeHeader(response, safeName(str(db.get("DOC_TITLE"))) + "_첨부.zip", "application/zip");
        Set<String> used = new HashSet<>();
        try (ZipOutputStream zip = new ZipOutputStream(response.getOutputStream(), StandardCharsets.UTF_8)) {
            for (int i = 0; i < datas.size(); i++) {
                zip.putNextEntry(new ZipEntry(uniqueName(names.get(i), used)));
                zip.write(datas.get(i));
                zip.closeEntry();
            }
            zip.finish();
        }
    }

    /**
     * 문서 엑셀 내려받기 (FileDownTransfer) : 작성자 또는 상신한 문서의 결재자
     * <pre>
     * - 양식 파일에 입력값(form_value.cells)을 넣고, 오른쪽 위에 결재칸 (결재선 이름, 결재자 이름 · 날짜 · 반려)
     * - 파일 형식은 양식 파일과 같음 (xls · xlsx), 이름 : 제목.확장자
     * </pre>
     * @param request DOC_ID
     */
    @RequestMapping(value = "downloadExcel.do")
    public void downloadExcel(HttpServletRequest request, HttpServletResponse response) throws Exception {
        try {
            writeExcel(request, response);
        } catch (IllegalArgumentException e) {
            log.warn("## [ COM14020M.downloadExcel ] {}", e.getMessage());
            if (!response.isCommitted()) {
                response.reset();
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.setContentType("text/plain; charset=UTF-8");
                response.getWriter().write(e.getMessage() == null ? "" : e.getMessage());
            }
        }
    }

    @SuppressWarnings("unchecked")
    private void writeExcel(HttpServletRequest request, HttpServletResponse response) throws Exception {

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(request.getParameter("DOC_ID"));
        checkView(db, sUserId, COM14010MController.isFormAdmin(sUserId, commonService));

        Map<String, Object> form = docForm(db);
        Map<String, Object> file = COM14010MController.selectFormFileAll(str(db.get("FORM_CD")), commonService);
        Object oData = file == null ? null : file.get("FILE_DATA");
        if (!(oData instanceof byte[]) || isEmpty(form.get("FORM_VALUE"))) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10860", str(db.get("DOC_TITLE"))));   // 엑셀로 내려받을 수 있는 문서가 아닙니다. ({1}) 화면 양식으로 작성한 문서만 내려받을 수 있습니다.
        }

        // 1. 입력값
        Map<String, Map<String, Object>> cells = new HashMap<>();
        Object oCells = parseJson(String.valueOf(form.get("FORM_VALUE"))).get("cells");
        if (oCells instanceof JSONObject) {
            for (Object k : ((JSONObject) oCells).keySet()) {
                Object v = ((JSONObject) oCells).get(k);
                if (v instanceof JSONObject) cells.put(String.valueOf(k), (Map<String, Object>) v);
            }
        }

        // 2. 결재칸 : 결재선 순서대로 [이름, 칸 글자, 도장] (상신 · 승인 = 도장 그림 + 날짜, 반려 = 결재자 + 반려, 아직 = 결재자)
        List<String[]> signs = new ArrayList<>();
        List<Map<String, Object>> lines = commonService.selectList(PROGRAM_ID + ".selectLineList", Collections.singletonMap("DOC_ID", db.get("DOC_ID")));
        for (int k = 0; k < lines.size(); k++) {
            Map<String, Object> ln = lines.get(k);
            String sRes = str(ln.get("RESULT_CD"));
            // 전결 직급 : 바로 뒤 칸이 전결(SKIP)이면 이 칸에도 "전결"
            boolean bFinal = !"SKIP".equals(sRes) && k + 1 < lines.size() && "SKIP".equals(str(lines.get(k + 1).get("RESULT_CD")));
            String sTxt   = str(ln.get("APPROVER_USER_NM"));
            String sStamp = null;
            if ("SUBMIT".equals(sRes) || "APPR".equals(sRes)) {
                // 상신 · 승인 : 도장 그림 (이름) + 아래 날짜 년/월/일 (그림을 못 넣으면 이름 글자)
                sStamp = sTxt;
                sTxt   = str(ln.get("RESULT_DATE")).replaceAll(" .*$", "").replace('-', '/');
            } else if ("REJ".equals(sRes)) {
                sTxt += "\n반려";
            } else if ("SKIP".equals(sRes)) {
                sTxt = "전결";   // 전결 직급보다 위 칸
            }
            if (bFinal) sTxt += "\n전결";
            signs.add(new String[] { str(ln.get("LINE_NM")), sTxt, sStamp });
        }

        // 3. 작성자 도장 : 상신한 문서는 양식의 "(인)" 자리에 작성자 도장 그림
        String sWriterStamp = null;
        if (!lines.isEmpty()) {
            String sRes0 = str(lines.get(0).get("RESULT_CD"));
            if ("SUBMIT".equals(sRes0) || "APPR".equals(sRes0)) sWriterStamp = str(lines.get(0).get("APPROVER_USER_NM"));
        }

        byte[] out = ApprFormExcel.fill((byte[]) oData, cells, signs, sWriterStamp);

        String sExt = UploadFileStore.extension(str(file.get("FILE_NM")));
        writeHeader(response, safeName(str(db.get("DOC_TITLE"))) + "." + (sExt.isEmpty() ? "xlsx" : sExt), "application/octet-stream");
        response.setContentLengthLong(out.length);
        try (OutputStream os = response.getOutputStream()) {
            os.write(out);
            os.flush();
        }

        log.debug("## [ COM14020M.downloadExcel ] DOC_ID {}, 칸 {}개, 사용자 : {}", db.get("DOC_ID"), cells.size(), sUserId);
    }

    /* =====================================================================
     * 결재함(COM14030M) 등에서 같이 쓰는 함수
     * ===================================================================== */

    /**
     * 문서 1건 (DB 값), 없으면 JM-ALT-10710
     * @param oDocId  문서ID
     * @param service 공통 서비스
     * @return DOC_ID, FORM_CD, DOC_TITLE, STATUS_CD, WRITER_USER_ID, CUR_SEQ, LINE_CNT, APPROVER_LIST(쉼표), APPR_CNT(승인 수)
     */
    public static Map<String, Object> selectDoc(Object oDocId, CommonService service) {
        Map<String, Object> db = null;
        if (oDocId != null && !String.valueOf(oDocId).trim().isEmpty()) {
            try {
                db = service.selectOne(PROGRAM_ID + ".selectDoc", Collections.singletonMap("DOC_ID", Long.valueOf(String.valueOf(oDocId).trim())));
            } catch (NumberFormatException e) {
                db = null;
            }
        }
        if (db == null) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10710"));   // 문서를 찾을 수 없습니다. 다시 조회해 주세요.
        }
        return db;
    }

    /**
     * 볼 수 있는 사람인지 : 작성자, 또는 임시저장이 아닌 문서의 결재자 (아니면 JM-ALT-10750)
     * @param db      selectDoc 결과
     * @param sUserId 로그인 사용자
     */
    public static void checkView(Map<String, Object> db, String sUserId) {
        checkView(db, sUserId, false);
    }

    /**
     * 볼 수 있는 사람인지 : 작성자, 임시저장이 아닌 문서의 결재자 · 양식 관리자 (아니면 JM-ALT-10750)
     * @param db      selectDoc 결과
     * @param sUserId 로그인 사용자
     * @param bAdmin  양식 관리자 (보기만, 고치기 · 상신 · 삭제는 작성자만)
     */
    public static void checkView(Map<String, Object> db, String sUserId, boolean bAdmin) {
        if (bAdmin && !ST_TMP.equals(String.valueOf(db.get("STATUS_CD")))) return;
        String sUser = sUserId == null ? "" : sUserId.trim().toUpperCase();
        boolean bWriter = sUser.equalsIgnoreCase(String.valueOf(db.get("WRITER_USER_ID")));
        boolean bAppr   = !ST_TMP.equals(String.valueOf(db.get("STATUS_CD")))
                          && ("," + String.valueOf(db.get("APPROVER_LIST")).toUpperCase() + ",").contains("," + sUser + ",");
        if (!bWriter && !bAppr) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10750"));   // 볼 수 없는 문서입니다.
        }
    }

    /* =====================================================================
     * 내부 함수
     * ===================================================================== */

    private Map<String, Object> selectDoc(Object oDocId) {
        return selectDoc(oDocId, commonService);
    }

    // 고칠 수 있는 문서 : 작성자 본인, 임시저장 · 반려 · 회수 (아니면 JM-ALT-10720)
    private void checkEdit(Map<String, Object> db, String sUserId) {
        String sSt = str(db.get("STATUS_CD"));
        if (!str(db.get("WRITER_USER_ID")).equalsIgnoreCase(sUserId) || !(ST_TMP.equals(sSt) || ST_REJ.equals(sSt) || ST_RET.equals(sSt))) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10720", str(db.get("DOC_TITLE"))));   // 고칠 수 없는 문서입니다. ({1}) ...
        }
    }

    // 상신 결재자 : 지정 · 본인 아님 · 중복 아님 · 사용 중인 사용자 (아니면 JM-ALT-10730 + 칸 이름)
    private void checkApprover(String sAppr, String sLineNm, String sUserId, Set<String> used) {
        boolean bOk = !sAppr.isEmpty() && !sAppr.equalsIgnoreCase(sUserId) && used.add(sAppr)
                      && toInt(commonService.selectOne(PROGRAM_ID + ".selectUserCnt", Collections.singletonMap("APPROVER_USER_ID", sAppr))) > 0;
        if (!bOk) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10730", sLineNm + (sAppr.isEmpty() ? "" : " " + sAppr)));   // 결재선이 올바르지 않습니다. ({1})
        }
    }

    // 문서 화면 양식 : 입력값 + (저장한 양식 → 없으면 지금 양식) 레이아웃
    private Map<String, Object> docForm(Map<String, Object> db) throws Exception {
        Map<String, Object> row = commonService.selectOne(PROGRAM_ID + ".selectDocForm", Collections.singletonMap("DOC_ID", db.get("DOC_ID")));
        Map<String, Object> out = new HashMap<>();
        out.put("FORM_VALUE", row == null ? null : row.get("FORM_VALUE"));

        String sSnap = row == null ? null : (String) row.get("FORM_SNAPSHOT");
        if (!isEmpty(sSnap)) {
            JSONObject snap = parseJson(sSnap);
            out.put("LAYOUT_JSON", JSONValue.toJSONString(snap.get("layout")));
            return out;
        }
        try {
            Map<String, Object> form = COM14010MController.loadForm(str(db.get("FORM_CD")), true, commonService);
            out.put("LAYOUT_JSON", form.get("LAYOUT_JSON"));
            out.put("LAYOUT_ERR",  form.get("LAYOUT_ERR"));
        } catch (IllegalArgumentException e) {
            out.put("LAYOUT_ERR", e.getMessage());
        }
        return out;
    }

    // JSON 객체 (아니면 JM-ALT-10820)
    private static JSONObject parseJson(String s) {
        if (s == null || s.length() > MAX_VALUE_JSON) throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10820", "size"));   // 입력칸 정보가 올바르지 않습니다. ({1})
        try {
            Object o = new JSONParser().parse(s);
            if (o instanceof JSONObject) return (JSONObject) o;
        } catch (Exception e) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10820", e.getMessage()));
        }
        throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10820", "object"));
    }

    // 첨부 최대 크기(MB) : 프로파일 REQ_FILE_MAX_MB (1 ~ 20, 그 외 10)
    private int maxMb() {
        try {
            int n = Integer.parseInt(str(profile("REQ_FILE_MAX_MB")));
            return (n >= 1 && n <= LIMIT_MAX_MB) ? n : DEFAULT_MAX_MB;
        } catch (NumberFormatException e) {
            return DEFAULT_MAX_MB;
        }
    }

    private String profile(String sProfileCd) {
        return commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", sProfileCd));
    }

    private void writeHeader(HttpServletResponse response, String sName, String sContentType) {
        String sEnc = URLEncoder.encode(sName, StandardCharsets.UTF_8).replace("+", "%20");
        response.setContentType(sContentType);
        response.setHeader("Content-Disposition", "attachment; filename=\"" + sEnc + "\"; filename*=UTF-8''" + sEnc);
        response.setHeader("Cache-Control", "no-store");
    }

    // zip 이름용 : 파일명에 쓸 수 없는 글자 빼기, 길면 자름
    private String safeName(String s) {
        String r = s.replaceAll("[\\\\/:*?\"<>|\\r\\n\\t]", " ").trim();
        if (r.isEmpty()) r = "결재문서";
        return r.length() > 60 ? r.substring(0, 60) : r;
    }

    private String uniqueName(String sName, Set<String> used) {
        String sResult = sName;
        int    nDot    = sName.lastIndexOf('.');
        String sBase   = nDot > 0 ? sName.substring(0, nDot) : sName;
        String sExt    = nDot > 0 ? sName.substring(nDot) : "";
        for (int n = 2; used.contains(sResult.toLowerCase()); n++) sResult = sBase + "(" + n + ")" + sExt;
        used.add(sResult.toLowerCase());
        return sResult;
    }

    private static List<Map<String, Object>> nvl(List<Map<String, Object>> list) {
        return list == null ? Collections.emptyList() : list;
    }

    private static int rowType(Map<String, Object> row) {
        Object obj = row.get(ROW_TYPE_KEY);
        if (obj instanceof Number) return ((Number) obj).intValue();
        try {
            return obj == null ? -1 : Integer.parseInt(String.valueOf(obj));
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private static int toInt(Object o) {
        if (o instanceof Number) return ((Number) o).intValue();
        try {
            return o == null ? 0 : Integer.parseInt(String.valueOf(o).trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static int nz(Integer n) {
        return n == null ? 0 : n;
    }

    private static boolean isEmpty(Object o) {
        return o == null || String.valueOf(o).trim().isEmpty();
    }

    private static String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }
}
