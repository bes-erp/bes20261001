package erp.com.web;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
 * 화면수정요청 : 요청(bcom.com_request, 요청유형 SCR 화면수정) 조회 · 저장 · 처리
 * <pre>
 * - 조회 · 저장 : 공통 서비스 (패턴 A : saveAll · saveList, 프로그램별 Service · Mapper 없음)
 * - 요청자 : 누구나 요청 등록 (희망완료일 필수), 본인 요청은 접수(1) 상태일 때만 수정 · 삭제
 * - 개발자 : 프로파일 REQ_DEV_USER_LIST (쉼표 구분, * 전체) + 관리자
 *            접수 요청 [담당하기] → 처리중(2) · 담당자 = 본인 · 완료예정일 (기본 희망완료일)
 *            담당 중인 요청 : 완료예정일 · 처리내용 저장, [완료] (3), [담당취소] (접수로 되돌림)
 * - 관리자 : 프로파일 REQ_ADMIN_USER_LIST → 모든 요청 수정 · 삭제, [반려] (4, 사유 필수), [다시 열기] (완료 · 반려 → 처리중 · 접수)
 * - 상태 · 담당자 · 담당일시 · 완료일시는 processRequest.do (처리 버튼) 로만 변경, 저장(saveRequest.do)으로는 바뀌지 않음
 * - 처리는 DB 상태 조건으로 update (동시에 다른 사람이 처리한 경우 0건 → JM-ALT-10360)
 * - 신규 요청 ID 는 outSaveRequest (CLIENT_KEY → REQ_ID) 로 돌려줌 → 화면이 저장한 요청을 다시 선택
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * 2026.12.08  Built1    처리 흐름 변경 : 개발자 담당하기 · 완료 · 담당취소, 관리자 반려 · 다시 열기 (processRequest.do),
 *                       희망완료일(요청자) · 완료예정일(담당자) · 담당일시 추가
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM13010M")
public class COM13010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM13010M";

    // 요청유형 (화면수정)
    public  static final String REQ_TYPE_SCREEN  = "SCR";

    // 관리자 · 개발자 프로파일 (화면 · 홈 카드 공용)
    public  static final String PROFILE_ADMIN    = "REQ_ADMIN_USER_LIST";
    public  static final String PROFILE_DEV      = "REQ_DEV_USER_LIST";

    // 상태 : 1 접수 · 2 처리중 · 3 완료 · 4 반려
    private static final String STATUS_RECEIPT   = "1";
    private static final String STATUS_PROGRESS  = "2";
    private static final String STATUS_COMPLETE  = "3";
    private static final String STATUS_REJECT    = "4";

    // 처리 구분 (화면 버튼)
    private static final String ACT_TAKE     = "TAKE";       // 담당하기
    private static final String ACT_CANCEL   = "CANCEL";     // 담당취소
    private static final String ACT_COMPLETE = "COMPLETE";   // 완료
    private static final String ACT_REJECT   = "REJECT";     // 반려 (관리자)
    private static final String ACT_REOPEN   = "REOPEN";     // 다시 열기 (관리자)

    // 행 상태 키 (공통 서비스와 같음)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    // 요청자가 바꾸는 항목 · 담당자가 바꾸는 항목 (권한이 없으면 DB 값으로 되돌림)
    private static final String[] REQ_COLS  = { "PROGRAM_ID", "REQ_TITLE", "REQ_CONTENT", "PRIORITY_CD", "DUE_DATE", "REMARK" };
    private static final String[] PROC_COLS = { "PLAN_DATE", "PROCESS_CONTENT" };

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 요청 목록 · 화면 목록(콤보) 조회
     * @param inSearch 조회조건 (SEARCH_TXT, STATUS_CD : OPEN 미처리, MY_YN : Y 내 요청 · H 내 담당 · N 전체, FROM_DATE, TO_DATE)
     * @return outSelectRequestList, outSelectProgramList
     */
    @RequestMapping(value = "selectRequestList.do")
    public NexacroResult selectRequestList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        param.put("REQ_TYPE_CD", REQ_TYPE_SCREEN);
        param.put("USER_ID",     SessionUserInfo.getLoginUserRequired().getUserId());

        commonService.select(result, PROGRAM_ID, param, "selectRequestList", "selectProgramList");

        return result;
    }

    /**
     * 요청 저장 (신규 · 수정 · 삭제) : 상태 · 담당자는 바꾸지 않음 (processRequest.do)
     * <pre>
     * - 요청 항목 (화면 · 제목 · 요청내용 · 우선순위 · 희망완료일) : 관리자 또는 접수 상태인 본인 요청
     * - 처리 항목 (완료예정일 · 처리내용)                       : 관리자 또는 처리중인 본인 담당 요청
     * - 둘 다 권한이 없으면 JM-ALT-10340, 한쪽만 있으면 다른 쪽은 DB 값 그대로
     * - 삭제 : 관리자 또는 접수 상태인 본인 요청
     * </pre>
     * @param inRequest 요청 목록 (변경 행, 신규 행은 CLIENT_KEY 포함)
     * @return outSaveRequest (CLIENT_KEY, REQ_ID : 신규 요청), saveCount
     */
    @RequestMapping(value = "saveRequest.do")
    public NexacroResult saveRequest(@ParamDataSet(name = "inRequest", required = false) List<Map<String, Object>> inRequest) throws Exception {

        NexacroResult result = new NexacroResult();

        String  sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        boolean bAdmin  = isAdmin(sUserId);

        List<Map<String, Object>> rows = inRequest == null ? Collections.emptyList() : inRequest;

        // 1. 행별 권한 · 값 정리 (DB 값 기준)
        for (Map<String, Object> row : rows) {
            int nType = rowType(row);

            if (nType == DataSet.ROW_TYPE_INSERTED) {
                checkRequired(row);

                // 요청자 · 접수 상태로 등록 (처리 항목 없음)
                row.put("REQ_TYPE_CD",     REQ_TYPE_SCREEN);
                row.put("REQ_USER_ID",     sUserId);
                row.put("PLAN_DATE",       null);
                row.put("PROCESS_CONTENT", null);
                continue;
            }

            if (nType != DataSet.ROW_TYPE_UPDATED && nType != DataSet.ROW_TYPE_DELETED) continue;

            Map<String, Object> db = selectRequest(row.get("REQ_ID"));

            boolean bReq  = canEditRequest(db, sUserId, bAdmin);
            boolean bProc = canEditProcess(db, sUserId, bAdmin);

            if (nType == DataSet.ROW_TYPE_DELETED) {
                if (!bReq) throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10340", str(db.get("REQ_TITLE"))));   // 수정할 수 없는 요청입니다. ({1}) ...
                continue;
            }

            if (!bReq && !bProc) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10340", str(db.get("REQ_TITLE"))));   // 수정할 수 없는 요청입니다. ({1}) ...
            }

            // 권한 없는 항목은 DB 값 그대로
            if (bReq) checkRequired(row);
            else      for (String c : REQ_COLS)  row.put(c, db.get(c));
            if (!bProc) for (String c : PROC_COLS) row.put(c, db.get(c));
        }

        // 2. 저장 (신규 REQ_ID 는 insertRequest selectKey 로 행에 채워짐)
        Map<String, Integer> countMap = commonService.saveAll(PROGRAM_ID, "Request", rows);

        int saveCount = 0;
        for (Integer n : countMap.values()) saveCount += n == null ? 0 : n;

        // 3. 신규 요청 ID 돌려주기 (화면 CLIENT_KEY 기준)
        List<Map<String, Object>> saved = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            if (rowType(row) != DataSet.ROW_TYPE_INSERTED) continue;
            Map<String, Object> m = new HashMap<>();
            m.put("CLIENT_KEY", row.get("CLIENT_KEY"));
            m.put("REQ_ID",     row.get("REQ_ID"));
            saved.add(m);
        }
        result.addDataSet("outSaveRequest", saved);

        log.debug("## [ COM13010M.saveRequest ] saveCount : {}, 관리자 : {}", saveCount, bAdmin);

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 요청 처리 (화면 처리 버튼)
     * <pre>
     * - TAKE     담당하기 : 개발자(REQ_DEV_USER_LIST) · 관리자, 접수(1) → 처리중(2), 담당자 = 본인, 담당일시, 완료예정일 (없으면 희망완료일)
     * - CANCEL   담당취소 : 본인 담당 · 관리자, 처리중(2) → 접수(1), 담당자 · 담당일시 · 완료예정일 비움
     * - COMPLETE 완료     : 본인 담당 · 관리자, 처리중(2) → 완료(3), 완료일시, 처리내용
     * - REJECT   반려     : 관리자, 접수 · 처리중 → 반려(4), 완료일시, 처리내용(사유) 필수 (JM-ALT-10370), 담당자 없으면 본인
     * - REOPEN   다시 열기 : 관리자, 완료 · 반려 → 담당자 있으면 처리중 · 없으면 접수, 완료일시 비움
     * - 권한 · 상태가 맞지 않거나 그 사이 다른 사람이 처리한 경우 JM-ALT-10360
     * </pre>
     * @param inProcess REQ_ID, ACTION, PLAN_DATE (yyyyMMdd), PROCESS_CONTENT
     * @return saveCount
     */
    @RequestMapping(value = "processRequest.do")
    public NexacroResult processRequest(@ParamDataSet(name = "inProcess", required = false) Map<String, Object> inProcess) throws Exception {

        NexacroResult result = new NexacroResult();

        String  sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        boolean bAdmin  = isAdmin(sUserId);
        boolean bDev    = bAdmin || isProfileUser(PROFILE_DEV, sUserId, commonService);

        Map<String, Object> in = inProcess == null ? new HashMap<>() : inProcess;
        String sAction = str(in.get("ACTION")).toUpperCase();

        Map<String, Object> db = selectRequest(in.get("REQ_ID"));
        String sStatus  = str(db.get("STATUS_CD"));
        String sHandler = str(db.get("HANDLER_USER_ID"));
        boolean bMine   = sHandler.equalsIgnoreCase(sUserId);

        // 처리 후 값 (update 조건 : FROM_STATUS = DB 상태)
        Map<String, Object> row = new HashMap<>();
        row.put(ROW_TYPE_KEY,      DataSet.ROW_TYPE_UPDATED);
        row.put("REQ_ID",          db.get("REQ_ID"));
        row.put("FROM_STATUS",     sStatus);
        row.put("HANDLER_USER_ID", db.get("HANDLER_USER_ID"));
        row.put("TAKE_YN",         "N");
        row.put("PLAN_DATE",       isEmpty(in.get("PLAN_DATE")) ? db.get("PLAN_DATE") : in.get("PLAN_DATE"));
        row.put("PROCESS_CONTENT", in.containsKey("PROCESS_CONTENT") ? in.get("PROCESS_CONTENT") : db.get("PROCESS_CONTENT"));

        boolean bOk = false;
        switch (sAction) {
            case ACT_TAKE:
                bOk = bDev && STATUS_RECEIPT.equals(sStatus);
                row.put("TO_STATUS",       STATUS_PROGRESS);
                row.put("HANDLER_USER_ID", sUserId);
                row.put("TAKE_YN",         "Y");
                if (isEmpty(row.get("PLAN_DATE"))) row.put("PLAN_DATE", db.get("DUE_DATE"));
                break;
            case ACT_CANCEL:
                bOk = (bMine || bAdmin) && STATUS_PROGRESS.equals(sStatus);
                row.put("TO_STATUS",       STATUS_RECEIPT);
                row.put("HANDLER_USER_ID", null);
                row.put("PLAN_DATE",       null);
                break;
            case ACT_COMPLETE:
                bOk = (bMine || bAdmin) && STATUS_PROGRESS.equals(sStatus);
                row.put("TO_STATUS",       STATUS_COMPLETE);
                break;
            case ACT_REJECT:
                bOk = bAdmin && (STATUS_RECEIPT.equals(sStatus) || STATUS_PROGRESS.equals(sStatus));
                row.put("TO_STATUS",       STATUS_REJECT);
                if (isEmpty(sHandler)) row.put("HANDLER_USER_ID", sUserId);
                if (bOk && isEmpty(row.get("PROCESS_CONTENT"))) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10370"));   // 반려 사유를 처리내용에 입력해 주세요.
                }
                break;
            case ACT_REOPEN:
                bOk = bAdmin && (STATUS_COMPLETE.equals(sStatus) || STATUS_REJECT.equals(sStatus));
                row.put("TO_STATUS",       isEmpty(sHandler) ? STATUS_RECEIPT : STATUS_PROGRESS);
                break;
            default:
                bOk = false;
        }

        // 2. 상태 조건 update (0건 : 그 사이 상태가 바뀜)
        int nCnt = bOk ? commonService.saveList(PROGRAM_ID, "Process", Collections.singletonList(row)) : 0;
        if (nCnt < 1) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10360", str(db.get("REQ_TITLE"))));   // 처리할 수 없는 요청입니다. ({1}) 다시 조회해 주세요.
        }

        log.debug("## [ COM13010M.processRequest ] {} : {} → {} ({})", sAction, sStatus, row.get("TO_STATUS"), db.get("REQ_ID"));

        commonService.addSaveCount(result, nCnt);

        return result;
    }

    // 요청 1건 (DB 값), 없으면 JM-ALT-10350
    private Map<String, Object> selectRequest(Object reqId) {
        Map<String, Object> db = isEmpty(reqId) ? null : commonService.selectOne(PROGRAM_ID + ".selectRequest", Collections.singletonMap("REQ_ID", reqId));
        if (db == null) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10350"));   // 요청을 찾을 수 없습니다. 다시 조회해 주세요.
        }
        return db;
    }

    // 요청 항목 수정 · 삭제 : 관리자 또는 접수 상태인 본인 요청
    private boolean canEditRequest(Map<String, Object> db, String sUserId, boolean bAdmin) {
        return bAdmin || (str(db.get("REQ_USER_ID")).equalsIgnoreCase(sUserId) && STATUS_RECEIPT.equals(str(db.get("STATUS_CD"))));
    }

    // 처리 항목 수정 : 관리자 또는 처리중인 본인 담당 요청
    private boolean canEditProcess(Map<String, Object> db, String sUserId, boolean bAdmin) {
        return bAdmin || (str(db.get("HANDLER_USER_ID")).equalsIgnoreCase(sUserId) && STATUS_PROGRESS.equals(str(db.get("STATUS_CD"))));
    }

    // 필수 항목 : 화면 · 제목 · 요청내용 · 희망완료일 (화면에서도 확인, 없으면 JM-ERR-10060)
    private void checkRequired(Map<String, Object> row) {
        if (isEmpty(row.get("PROGRAM_ID")) || isEmpty(row.get("REQ_TITLE")) || isEmpty(row.get("REQ_CONTENT")) || isEmpty(row.get("DUE_DATE"))) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
        }
    }

    /**
     * 요청 관리자 여부 : 프로파일 REQ_ADMIN_USER_LIST (쉼표 구분, * 전체), 홈 카드(HOM10000MController)에서도 사용
     * @param sUserId 사용자ID
     * @param service 공통 서비스
     * @return 관리자 여부
     */
    public static boolean isAdmin(String sUserId, CommonService service) {
        return isProfileUser(PROFILE_ADMIN, sUserId, service);
    }

    /**
     * 프로파일 사용자 목록에 포함 여부 (쉼표 구분, * 전체)
     * @param sProfileCd 프로파일 (REQ_ADMIN_USER_LIST, REQ_DEV_USER_LIST)
     * @param sUserId    사용자ID
     * @param service    공통 서비스
     * @return 포함 여부
     */
    public static boolean isProfileUser(String sProfileCd, String sUserId, CommonService service) {
        String sList = service.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", sProfileCd));
        if (sList == null || sUserId == null) return false;

        String sUser = sUserId.trim().toUpperCase();
        for (String sItem : sList.split(",")) {
            String sAllow = sItem.trim().toUpperCase();
            if ("*".equals(sAllow) || sAllow.equals(sUser)) return true;
        }
        return false;
    }

    private boolean isAdmin(String sUserId) {
        return isAdmin(sUserId, commonService);
    }

    private int rowType(Map<String, Object> row) {
        Object obj = row.get(ROW_TYPE_KEY);
        if (obj instanceof Number) return ((Number) obj).intValue();
        try {
            return obj == null ? -1 : Integer.parseInt(String.valueOf(obj));
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private boolean isEmpty(Object o) {
        return o == null || String.valueOf(o).trim().isEmpty();
    }

    private String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }
}
