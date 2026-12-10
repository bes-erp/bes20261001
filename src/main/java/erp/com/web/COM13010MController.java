package erp.com.web;

import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.ArrayList;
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
import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MultipartHttpServletRequest;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.noti.NotiService;
import erp.core.service.CommonService;
import erp.core.util.HtmlSanitizer;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import erp.core.util.UploadFileStore;
import lombok.extern.slf4j.Slf4j;

/**
 * 화면수정요청 : 요청(bcom.com_request, 요청유형 SCR 화면수정) 조회 · 저장 · 처리
 * <pre>
 * - 조회 · 저장 : 공통 서비스 (패턴 A : saveAll · saveList, 프로그램별 Service · Mapper 없음)
 * - 요청자 : 누구나 요청 등록 (희망완료일 필수), 본인 요청은 접수(1) 상태일 때만 수정 · 삭제
 * - 개발자 : 프로파일 REQ_DEV_USER_LIST (쉼표 구분, * 전체) + 관리자
 *            접수 요청 [담당하기] → 처리중(2) · 담당자 = 본인 · 완료예정일 (기본 희망완료일)
 *            담당 중인 요청 : 완료예정일 · 처리내용 저장, [완료] (3), [담당취소] (접수로 되돌림)
 * - 관리자 : 프로파일 REQ_ADMIN_USER_LIST → 모든 요청 수정 · 삭제, [반려] (4, 사유 필수), [다시 열기] (완료 · 반려 · 확인완료 → 처리중 · 접수)
 *            [담당자 변경] (접수 · 처리중 → 접수, 지정 담당자 = 고른 개발자) : 출장 · 병가 등으로 그 요청만 다른 개발자에게
 *            지정 담당자가 [담당하기] 를 눌러야 처리중 (지정된 접수 요청은 지정 담당자 · 관리자만 담당하기)
 * - 요청자 : 완료(3) 된 본인 요청 [확인 완료] → 확인완료(5), [재요청] (확인의견에 사유 필수) → 처리중(2) 같은 담당자
 * - 상태 · 담당자 · 담당일시 · 완료일시는 processRequest.do (처리 버튼) 로만 변경, 저장(saveRequest.do)으로는 바뀌지 않음
 * - 처리는 DB 상태 조건으로 update (동시에 다른 사람이 처리한 경우 0건 → JM-ALT-10400)
 * - 신규 요청 ID 는 outSaveRequest (CLIENT_KEY → REQ_ID) 로 돌려줌 → 화면이 저장한 요청을 다시 선택
 * - 요청내용 : 편집기 HTML (글 + 이미지), 저장 전 HtmlSanitizer 로 허용 태그만 남김
 * - 첨부파일 (bcom.com_request_file, 공지사항 첨부와 같은 방식)
 *   추가 · 삭제 : 요청 항목을 고칠 수 있는 사람 (관리자 · 접수 상태인 본인 요청), 아니면 JM-ALT-10380
 *   저장 : saveRequest.do 로 요청 · 첨부 삭제 행 → 화면이 saveRequestFile.do 로 추가 파일을 한 개씩 올림
 *   내려받기 : checkRequestFile.do (서버 파일 확인) → downloadRequestFile.do (1개 원래 파일 · 여러 개 zip), 로그인 사용자 누구나
 *   서버 폴더 : 프로파일 REQ_FILE_PATH (없으면 WEB-INF/import/com), 크기 REQ_FILE_MAX_MB, 형식 REQ_FILE_EXT
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * 2026.12.08  Built1    처리 흐름 변경 : 개발자 담당하기 · 완료 · 담당취소, 관리자 반려 · 다시 열기 (processRequest.do),
 *                       희망완료일(요청자) · 완료예정일(담당자) · 담당일시 추가
 * 2026.12.09  Built1    첨부파일 (selectRequestFileList · saveRequestFile · checkRequestFile · downloadRequestFile),
 *                       요청내용 편집기 HTML 정리 (HtmlSanitizer)
 * 2026.12.10  Built1    알림 (NotiService → 상단 종 · 새 알림 팝업) : 새 요청 → 담당자, 담당 · 완료 · 반려 → 요청자, 다시 열기 → 담당자
 * 2026.12.10  Built1    담당자 변경은 접수 + 지정 담당자 (지정 담당자가 [담당하기] 눌러야 처리중), 지정된 요청 담당하기는 지정 담당자 · 관리자만
 * 2026.12.10  Built1    관리자 담당자 변경 (ASSIGN), 요청자 확인 완료 (CONFIRM → 확인완료 5) · 재요청 (RETRY → 처리중), 확인의견 (confirm_content)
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
    private static final String STATUS_CONFIRM   = "5";   // 확인완료 (요청자가 완료 결과 확인)

    // 처리 구분 (화면 버튼)
    private static final String ACT_TAKE     = "TAKE";       // 담당하기
    private static final String ACT_CANCEL   = "CANCEL";     // 담당취소
    private static final String ACT_COMPLETE = "COMPLETE";   // 완료
    private static final String ACT_REJECT   = "REJECT";     // 반려 (관리자)
    private static final String ACT_REOPEN   = "REOPEN";     // 다시 열기 (관리자)
    private static final String ACT_ASSIGN   = "ASSIGN";     // 담당자 변경 (관리자)
    private static final String ACT_CONFIRM  = "CONFIRM";    // 확인 완료 (요청자)
    private static final String ACT_RETRY    = "RETRY";      // 재요청 (요청자)

    // 행 상태 키 (공통 서비스와 같음)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    // 첨부파일 프로파일 (저장 폴더 · 최대 크기 · 확장자) 와 기본값 (공지사항 SYS14010MController 와 같은 기준)
    public  static final String PROFILE_FILE_PATH   = "REQ_FILE_PATH";
    public  static final String PROFILE_FILE_MAX_MB = "REQ_FILE_MAX_MB";
    public  static final String PROFILE_FILE_EXT    = "REQ_FILE_EXT";
    public  static final String DEFAULT_FILE_PATH   = "WEB-INF/import/com";   // 웹 루트 기준, 업무 약어 폴더
    private static final int    DEFAULT_MAX_MB      = 10;
    private static final int    LIMIT_MAX_MB        = 20;     // web.xml multipart max-file-size · nginx client_max_body_size
    private static final String DEFAULT_FILE_EXT    = "pdf,hwp,hwpx,doc,docx,xls,xlsx,ppt,pptx,txt,csv,zip,jpg,jpeg,png,gif";

    // 요청자가 바꾸는 항목 · 담당자가 바꾸는 항목 (권한이 없으면 DB 값으로 되돌림)
    private static final String[] REQ_COLS  = { "PROGRAM_ID", "REQ_TITLE", "REQ_CONTENT", "PRIORITY_CD", "DUE_DATE", "REMARK" };
    private static final String[] PROC_COLS = { "PLAN_DATE", "PROCESS_CONTENT" };

    @Resource(name = "commonService")
    private CommonService commonService;

    // 알림 (상단 종 아이콘 · 새 알림 팝업) : 새 요청 → 담당자, 담당 · 완료 · 반려 → 요청자, 다시 열기 → 담당자
    @Resource(name = "notiService")
    private NotiService notiService;

    // 첨부파일 저장 폴더 상대 경로 기준 (웹 루트)
    @Autowired
    private ServletContext servletContext;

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
     * - 둘 다 권한이 없으면 JM-ALT-10380, 한쪽만 있으면 다른 쪽은 DB 값 그대로
     * - 삭제 : 관리자 또는 접수 상태인 본인 요청
     * </pre>
     * @param inRequest 요청 목록 (변경 행, 신규 행은 CLIENT_KEY 포함)
     * @return outSaveRequest (CLIENT_KEY, REQ_ID : 신규 요청), saveCount
     */
    @RequestMapping(value = "saveRequest.do")
    public NexacroResult saveRequest(@ParamDataSet(name = "inRequest", required = false) List<Map<String, Object>> inRequest
                                   , @ParamDataSet(name = "inFile",    required = false) List<Map<String, Object>> inFile) throws Exception {

        NexacroResult result = new NexacroResult();

        String  sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        boolean bAdmin  = isAdmin(sUserId);

        List<Map<String, Object>> rows = inRequest == null ? Collections.emptyList() : inRequest;

        // 1. 행별 권한 · 값 정리 (DB 값 기준)
        for (Map<String, Object> row : rows) {
            int nType = rowType(row);

            if (nType == DataSet.ROW_TYPE_INSERTED) {
                row.put("REQ_CONTENT", HtmlSanitizer.clean(str0(row.get("REQ_CONTENT"))));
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
                if (!bReq) throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10380", str(db.get("REQ_TITLE"))));   // 수정할 수 없는 요청입니다. ({1}) ...
                continue;
            }

            if (!bReq && !bProc) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10380", str(db.get("REQ_TITLE"))));   // 수정할 수 없는 요청입니다. ({1}) ...
            }

            // 권한 없는 항목은 DB 값 그대로 (요청내용은 편집기 HTML 정리)
            if (bReq) {
                row.put("REQ_CONTENT", HtmlSanitizer.clean(str0(row.get("REQ_CONTENT"))));
                checkRequired(row);
            }
            else      for (String c : REQ_COLS)  row.put(c, db.get(c));
            if (!bProc) for (String c : PROC_COLS) row.put(c, db.get(c));
        }

        // 2. 첨부 삭제 행 : 요청 항목을 고칠 수 있는 요청만, 저장 후 지울 서버 파일 (DB 경로 기준, 화면 값은 쓰지 않음)
        List<Map<String, Object>> fileDeletes = new ArrayList<>();
        List<String>              delPaths    = new ArrayList<>();
        Map<String, Boolean>      editMap     = new HashMap<>();

        if (inFile != null) {
            for (Map<String, Object> f : inFile) {
                if (rowType(f) != DataSet.ROW_TYPE_DELETED || f.get("FILE_SEQ") == null) continue;

                String sReqId = str(f.get("REQ_ID"));
                Boolean bOk = editMap.get(sReqId);
                if (bOk == null) {
                    Map<String, Object> db = selectRequest(f.get("REQ_ID"));
                    bOk = canEditRequest(db, sUserId, bAdmin);
                    if (!bOk) throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10380", str(db.get("REQ_TITLE"))));   // 수정할 수 없는 요청입니다. ({1}) ...
                    editMap.put(sReqId, bOk);
                }

                String sPath = commonService.selectOne(PROGRAM_ID + ".selectRequestFilePath", f);
                if (sPath != null) delPaths.add(sPath);
                fileDeletes.add(f);
            }
        }
        for (Map<String, Object> row : rows) {
            if (rowType(row) != DataSet.ROW_TYPE_DELETED) continue;
            for (Map<String, Object> f : commonService.selectList(PROGRAM_ID + ".selectRequestFilePathList", row)) {
                if (f.get("SAVE_FILE_PATH") != null) delPaths.add(String.valueOf(f.get("SAVE_FILE_PATH")));
            }
        }

        // 3. 저장 : 첨부 삭제 → 요청 (한 트랜잭션, 신규 REQ_ID 는 insertRequest selectKey 로 행에 채워짐, 요청 삭제 시 첨부 행은 외래키로 삭제)
        Map<String, Integer> countMap = commonService.saveAll(PROGRAM_ID, "RequestFile", fileDeletes, "Request", rows);

        int saveCount = 0;
        for (Integer n : countMap.values()) saveCount += n == null ? 0 : n;

        // 4. 신규 요청 ID 돌려주기 (화면 CLIENT_KEY 기준)
        List<Map<String, Object>> saved = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            if (rowType(row) != DataSet.ROW_TYPE_INSERTED) continue;
            Map<String, Object> m = new HashMap<>();
            m.put("CLIENT_KEY", row.get("CLIENT_KEY"));
            m.put("REQ_ID",     row.get("REQ_ID"));
            saved.add(m);
        }
        result.addDataSet("outSaveRequest", saved);

        // 4-1. 새 요청 알림 → 담당자 (업무담당자등록, 알림 실패는 저장에 영향 없음)
        for (Map<String, Object> m : saved) {
            notiService.notifyRequest(NotiService.EV_NEW, m.get("REQ_ID"), sUserId);
        }

        // 5. 지운 첨부의 서버 파일 삭제 (저장이 끝난 뒤, 실패해도 저장 결과는 유지)
        if (!delPaths.isEmpty()) {
            File objBase = UploadFileStore.baseDir(profile(PROFILE_FILE_PATH), DEFAULT_FILE_PATH, servletContext);
            for (String sPath : delPaths) {
                if (!UploadFileStore.deleteQuietly(UploadFileStore.resolve(objBase, sPath))) {
                    log.warn("## [ COM13010M.saveRequest ] 첨부파일 삭제 실패 (없거나 사용 중) : {}", sPath);
                }
            }
        }

        log.debug("## [ COM13010M.saveRequest ] saveCount : {}, 관리자 : {}, 첨부 삭제 : {}", saveCount, bAdmin, delPaths.size());

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 요청 처리 (화면 처리 버튼)
     * <pre>
     * - TAKE     담당하기 : 개발자(REQ_DEV_USER_LIST) · 관리자, 접수(1) → 처리중(2), 담당자 = 본인, 담당일시, 완료예정일 (없으면 희망완료일)
     *                         담당자가 지정된 접수 요청(담당자 변경)은 지정 담당자 · 관리자만
     * - CANCEL   담당취소 : 본인 담당 · 관리자, 처리중(2) → 접수(1), 담당자 · 담당일시 · 완료예정일 비움
     * - COMPLETE 완료     : 본인 담당 · 관리자, 처리중(2) → 완료(3), 완료일시, 처리내용
     * - REJECT   반려     : 관리자, 접수 · 처리중 → 반려(4), 완료일시, 처리내용(사유) 필수 (JM-ALT-10370), 담당자 없으면 본인
     * - REOPEN   다시 열기 : 관리자, 완료 · 반려 · 확인완료 → 담당자 있으면 처리중 · 없으면 접수, 완료일시 비움
     * - ASSIGN   담당자 변경 : 관리자, 접수 · 처리중 → 접수, 지정 담당자 = HANDLER_USER_ID (개발자 · 관리자만, JM-ALT-10500), 담당일시 비움
     *                         → 지정 담당자가 [담당하기] 를 눌러야 처리중
     *                         같은 담당자면 JM-ALT-10550, 새 담당자 · 바뀌기 전 담당자에게 알림
     * - CONFIRM  확인 완료 : 요청자 본인 · 관리자, 완료 → 확인완료(5), 확인의견(CONFIRM_CONTENT, 선택) · 확인일시
     * - RETRY    재요청    : 요청자 본인 · 관리자, 완료 → 처리중 (같은 담당자), 확인의견에 사유 필수 (JM-ALT-10560), 완료일시 비움
     * - 권한 · 상태가 맞지 않거나 그 사이 다른 사람이 처리한 경우 JM-ALT-10400
     * </pre>
     * @param inProcess REQ_ID, ACTION, PLAN_DATE (yyyyMMdd), PROCESS_CONTENT, HANDLER_USER_ID (ASSIGN), CONFIRM_CONTENT (CONFIRM · RETRY)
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
        boolean bOwner  = str(db.get("REQ_USER_ID")).equalsIgnoreCase(sUserId);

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
                bOk = bDev && STATUS_RECEIPT.equals(sStatus) && (isEmpty(sHandler) || bMine || bAdmin);   // 지정 담당자가 있으면 그 사람 · 관리자만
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
                bOk = bAdmin && (STATUS_COMPLETE.equals(sStatus) || STATUS_REJECT.equals(sStatus) || STATUS_CONFIRM.equals(sStatus));
                row.put("TO_STATUS",       isEmpty(sHandler) ? STATUS_RECEIPT : STATUS_PROGRESS);
                break;
            case ACT_ASSIGN: {
                String sNew = str(in.get("HANDLER_USER_ID")).toUpperCase();
                bOk = bAdmin && (STATUS_RECEIPT.equals(sStatus) || STATUS_PROGRESS.equals(sStatus)) && !sNew.isEmpty();
                if (bOk && sNew.equalsIgnoreCase(sHandler)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10550", sNew));   // {1} 님은 이미 이 요청의 담당자입니다.
                }
                if (bOk && !isAdmin(sNew) && !isProfileUser(PROFILE_DEV, sNew, commonService)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10500", sNew));   // 담당자는 개발자(프로파일 REQ_DEV_USER_LIST)만 지정할 수 있습니다. ({1})
                }
                row.put("TO_STATUS",       STATUS_RECEIPT);   // 지정 담당자가 [담당하기] 눌러야 처리중
                row.put("HANDLER_USER_ID", sNew);
                row.put("TAKE_YN",         "N");               // 접수로 바뀌면 담당일시 비움
                break;
            }
            case ACT_CONFIRM:
                bOk = (bOwner || bAdmin) && STATUS_COMPLETE.equals(sStatus);
                row.put("TO_STATUS",       STATUS_CONFIRM);
                row.put("CONFIRM_YN",      "Y");
                row.put("CONFIRM_CONTENT", in.get("CONFIRM_CONTENT"));
                break;
            case ACT_RETRY:
                bOk = (bOwner || bAdmin) && STATUS_COMPLETE.equals(sStatus);
                if (bOk && isEmpty(in.get("CONFIRM_CONTENT"))) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10560"));   // 재요청 사유를 입력해 주세요.
                }
                row.put("TO_STATUS",       STATUS_PROGRESS);
                row.put("CONFIRM_YN",      "Y");
                row.put("CONFIRM_CONTENT", in.get("CONFIRM_CONTENT"));
                break;
            default:
                bOk = false;
        }

        // 2. 상태 조건 update (0건 : 그 사이 상태가 바뀜)
        int nCnt = bOk ? commonService.saveList(PROGRAM_ID, "Process", Collections.singletonList(row)) : 0;
        if (nCnt < 1) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10400", str(db.get("REQ_TITLE"))));   // 처리할 수 없는 요청입니다. ({1}) 다시 조회해 주세요.
        }

        log.debug("## [ COM13010M.processRequest ] {} : {} → {} ({})", sAction, sStatus, row.get("TO_STATUS"), db.get("REQ_ID"));

        // 알림 : 담당 · 완료 · 반려 → 요청자, 다시 열기 · 확인 완료 · 재요청 → 담당자, 담당자 변경 → 새 · 바뀌기 전 담당자 (담당취소는 알림 없음)
        switch (sAction) {
            case ACT_TAKE:     notiService.notifyRequest(NotiService.EV_TAKE,     db.get("REQ_ID"), sUserId); break;
            case ACT_COMPLETE: notiService.notifyRequest(NotiService.EV_COMPLETE, db.get("REQ_ID"), sUserId); break;
            case ACT_REJECT:   notiService.notifyRequest(NotiService.EV_REJECT,   db.get("REQ_ID"), sUserId); break;
            case ACT_REOPEN:   notiService.notifyRequest(NotiService.EV_REOPEN,   db.get("REQ_ID"), sUserId); break;
            case ACT_CONFIRM:  notiService.notifyRequest(NotiService.EV_CONFIRM,  db.get("REQ_ID"), sUserId); break;
            case ACT_RETRY:    notiService.notifyRequest(NotiService.EV_RETRY,    db.get("REQ_ID"), sUserId); break;
            case ACT_ASSIGN:
                notiService.notifyRequest(NotiService.EV_ASSIGN, db.get("REQ_ID"), sUserId);
                if (!isEmpty(sHandler)) notiService.notifyRequest(NotiService.EV_UNASSIGN, db.get("REQ_ID"), sUserId, sHandler);
                break;
            default:           break;
        }

        commonService.addSaveCount(result, nCnt);

        return result;
    }

    /**
     * 요청 첨부파일 목록
     * @param inSearch REQ_ID
     * @return outSelectRequestFileList
     */
    @RequestMapping(value = "selectRequestFileList.do")
    public NexacroResult selectRequestFileList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch == null ? new HashMap<>() : inSearch, "selectRequestFileList");

        return result;
    }

    /**
     * 요청 첨부파일 올리기 (넥사크로 FileUpTransfer, 요청 저장 후 한 개씩)
     * <pre>
     * - 요청 항목을 고칠 수 있는 사람만 (관리자 · 접수 상태인 본인 요청), 아니면 JM-ALT-10380
     * - 확장자 · 크기 확인 (JM-ALT-10310 · 10300), 서버 폴더 / yyyyMM / 임의값 으로 저장, DB 오류 시 저장한 파일 삭제
     * </pre>
     * @param request multipart (REQ_ID, 파일)
     * @return outSaveRequestFile (FILE_SEQ, FILE_NM, FILE_SIZE)
     */
    @RequestMapping(value = "saveRequestFile.do")
    public NexacroResult saveRequestFile(MultipartHttpServletRequest request) throws Exception {

        NexacroResult result = new NexacroResult();

        // 1. 로그인 · 요청 · 권한 확인
        String  sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Long    nReqId  = toLong(request.getParameter("REQ_ID"));

        Map<String, Object> db = selectRequest(nReqId);
        if (!canEditRequest(db, sUserId, isAdmin(sUserId))) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10380", str(db.get("REQ_TITLE"))));   // 수정할 수 없는 요청입니다. ({1}) ...
        }

        // 2. 파일 확인 : 확장자 · 크기 (모든 파일 확인 후 저장)
        int         nMaxMb = maxMb();
        Set<String> setExt = UploadFileStore.extensionSet(profile(PROFILE_FILE_EXT), DEFAULT_FILE_EXT);

        List<MultipartFile> files = new ArrayList<>();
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
                files.add(f);
            }
        }

        // 3. 서버 폴더에 저장 → DB 등록 (DB 오류 시 이번에 저장한 파일 삭제)
        File objBase = UploadFileStore.baseDir(profile(PROFILE_FILE_PATH), DEFAULT_FILE_PATH, servletContext);

        List<File>                savedFiles = new ArrayList<>();
        List<Map<String, Object>> rows       = new ArrayList<>();
        try {
            for (MultipartFile f : files) {
                String sRel    = UploadFileStore.newRelativePath();
                File   objFile = UploadFileStore.resolve(objBase, sRel);
                if (objFile == null || (!objFile.getParentFile().isDirectory() && !objFile.getParentFile().mkdirs())) {
                    throw new IllegalStateException(MessageFinder.getMessage("JM-ERR-10180", sRel));   // 첨부파일 저장 폴더를 사용할 수 없습니다. ({1})
                }

                f.transferTo(objFile);
                savedFiles.add(objFile);

                Map<String, Object> row = new HashMap<>();
                row.put(ROW_TYPE_KEY,     DataSet.ROW_TYPE_INSERTED);
                row.put("REQ_ID",         nReqId);
                row.put("FILE_NM",        UploadFileStore.cleanFileName(f.getOriginalFilename()));
                row.put("SAVE_FILE_PATH", sRel);
                row.put("FILE_SIZE",      f.getSize());
                rows.add(row);
            }

            commonService.addSaveCount(result, commonService.saveList(PROGRAM_ID, "RequestFile", rows));

        } catch (Exception e) {
            for (File objFile : savedFiles) UploadFileStore.deleteQuietly(objFile);
            throw e;
        }

        // 4. 결과 : 등록한 파일 (FILE_SEQ 는 insertRequestFile selectKey)
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            Map<String, Object> m = new HashMap<>();
            m.put("FILE_SEQ",  row.get("FILE_SEQ"));
            m.put("FILE_NM",   row.get("FILE_NM"));
            m.put("FILE_SIZE", row.get("FILE_SIZE"));
            out.add(m);
        }
        result.addDataSet("outSaveRequestFile", out);

        log.debug("## [ COM13010M.saveRequestFile ] REQ_ID : {}, 파일 : {}건, 사용자 : {}", nReqId, rows.size(), sUserId);

        return result;
    }

    /**
     * 내려받기 전 서버 파일 확인 (DB 는 공용 · 파일은 PC 마다 다른 로컬 개발 환경 안내)
     * @param inSearch REQ_ID, FILE_SEQ (쉼표 구분)
     * @return outMissingFileList (FILE_SEQ, FILE_NM) : 서버에 없는 파일
     */
    @RequestMapping(value = "checkRequestFile.do")
    public NexacroResult checkRequestFile(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        SessionUserInfo.getLoginUserRequired();

        Map<String, Object> param  = inSearch == null ? new HashMap<>() : inSearch;
        Long                nReqId = toLong(str(param.get("REQ_ID")));
        File                objBase = UploadFileStore.baseDir(profile(PROFILE_FILE_PATH), DEFAULT_FILE_PATH, servletContext);

        List<Map<String, Object>> missing = new ArrayList<>();
        for (Long nSeq : toLongList(str(param.get("FILE_SEQ")))) {
            Map<String, Object> row     = selectRequestFile(nReqId, nSeq);
            File                objFile = row == null ? null : UploadFileStore.resolve(objBase, String.valueOf(row.get("SAVE_FILE_PATH")));

            if (objFile == null || !objFile.isFile()) {
                Map<String, Object> m = new HashMap<>();
                m.put("FILE_SEQ", nSeq);
                m.put("FILE_NM",  row == null ? String.valueOf(nSeq) : String.valueOf(row.get("FILE_NM")));
                missing.add(m);
                log.warn("## [ COM13010M.checkRequestFile ] 서버 파일 없음 : {}-{} ({})", nReqId, nSeq, row == null ? "DB 행 없음" : row.get("SAVE_FILE_PATH"));
            }
        }

        NexacroResult result = new NexacroResult();
        result.addDataSet("outMissingFileList", missing);
        return result;
    }

    /**
     * 첨부 내려받기 (넥사크로 FileDownTransfer) : 1개 원래 파일, 여러 개 zip (요청제목_첨부.zip)
     * @param request  REQ_ID, FILE_SEQ (쉼표 구분)
     * @param response 파일 (없으면 404 text/plain)
     */
    @RequestMapping(value = "downloadRequestFile.do")
    public void downloadRequestFile(HttpServletRequest request, HttpServletResponse response) throws Exception {
        try {
            writeRequestFile(request, response);
        } catch (IllegalArgumentException e) {
            log.warn("## [ COM13010M.downloadRequestFile ] {}", e.getMessage());
            if (!response.isCommitted()) {
                response.reset();
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.setContentType("text/plain; charset=UTF-8");
                response.getWriter().write(e.getMessage() == null ? "" : e.getMessage());
            }
        }
    }

    // 내려받기 본 처리
    private void writeRequestFile(HttpServletRequest request, HttpServletResponse response) throws Exception {

        SessionUserInfo.getLoginUserRequired();

        Long       nReqId  = toLong(request.getParameter("REQ_ID"));
        List<Long> seqList = toLongList(request.getParameter("FILE_SEQ"));

        if (nReqId == null || seqList.isEmpty()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", nReqId + "-" + request.getParameter("FILE_SEQ")));   // 첨부파일을 찾을 수 없습니다. ({1})
        }

        File objBase = UploadFileStore.baseDir(profile(PROFILE_FILE_PATH), DEFAULT_FILE_PATH, servletContext);

        List<String> nameList = new ArrayList<>();
        List<File>   fileList = new ArrayList<>();
        for (Long nSeq : seqList) {
            Map<String, Object> row = selectRequestFile(nReqId, nSeq);
            if (row == null) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", nReqId + "-" + nSeq));   // 첨부파일을 찾을 수 없습니다. ({1})
            }

            String sName   = String.valueOf(row.get("FILE_NM"));
            File   objFile = UploadFileStore.resolve(objBase, String.valueOf(row.get("SAVE_FILE_PATH")));
            if (objFile == null || !objFile.isFile()) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", sName));   // 첨부파일을 찾을 수 없습니다. ({1})
            }
            nameList.add(sName);
            fileList.add(objFile);
        }

        // 1개 : 원래 파일
        if (fileList.size() == 1) {
            writeHeader(response, nameList.get(0), "application/octet-stream");
            response.setContentLengthLong(fileList.get(0).length());
            try (InputStream in = Files.newInputStream(fileList.get(0).toPath()); OutputStream out = response.getOutputStream()) {
                in.transferTo(out);
                out.flush();
            }
            return;
        }

        // 여러 개 : zip 1개 (항목 이름 UTF-8, 같은 이름은 뒤에 (2) · (3))
        Map<String, Object> db = selectRequest(nReqId);
        String sZip = safeFileName(str(db.get("REQ_TITLE"))) + "_첨부.zip";

        writeHeader(response, sZip, "application/zip");

        Set<String> used = new HashSet<>();
        try (ZipOutputStream zip = new ZipOutputStream(response.getOutputStream(), StandardCharsets.UTF_8)) {
            for (int i = 0; i < fileList.size(); i++) {
                zip.putNextEntry(new ZipEntry(uniqueName(nameList.get(i), used)));
                Files.copy(fileList.get(i).toPath(), zip);
                zip.closeEntry();
            }
            zip.finish();
        }
    }

    // 첨부 1건 (REQ_ID · FILE_SEQ)
    private Map<String, Object> selectRequestFile(Long nReqId, Long nSeq) {
        if (nReqId == null || nSeq == null) return null;
        Map<String, Object> key = new HashMap<>();
        key.put("REQ_ID",   nReqId);
        key.put("FILE_SEQ", nSeq);
        return commonService.selectOne(PROGRAM_ID + ".selectRequestFile", key);
    }

    // 첨부파일 최대 크기(MB) : 프로파일 REQ_FILE_MAX_MB (1 ~ 20, 그 외 · 미등록 10)
    private int maxMb() {
        try {
            int n = Integer.parseInt(String.valueOf(profile(PROFILE_FILE_MAX_MB)).trim());
            return (n >= 1 && n <= LIMIT_MAX_MB) ? n : DEFAULT_MAX_MB;
        } catch (NumberFormatException e) {
            return DEFAULT_MAX_MB;
        }
    }

    // 프로파일 값 (없으면 null)
    private String profile(String sProfileCd) {
        return commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", sProfileCd));
    }

    // 내려받기 응답 머리글 : 파일명 UTF-8 (공백 %20), 캐시 안 함
    private void writeHeader(HttpServletResponse response, String sName, String sContentType) {
        String sEnc = URLEncoder.encode(sName, StandardCharsets.UTF_8).replace("+", "%20");
        response.setContentType(sContentType);
        response.setHeader("Content-Disposition", "attachment; filename=\"" + sEnc + "\"; filename*=UTF-8''" + sEnc);
        response.setHeader("Cache-Control", "no-store");
    }

    // 파일 이름에 쓸 수 없는 문자 → _ (윈도우 기준), 너무 길면 자름
    private String safeFileName(String s) {
        String sName = s == null ? "" : s.replaceAll("[\\\\/:*?\"<>|\\r\\n\\t]", "_").trim();
        if (sName.isEmpty()) sName = "화면수정요청";
        return sName.length() > 80 ? sName.substring(0, 80) : sName;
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

    // 쉼표 구분 숫자 목록 (잘못된 값 · 중복 제외, 순서 유지)
    private List<Long> toLongList(String s) {
        Set<Long> set = new LinkedHashSet<>();
        if (s != null) {
            for (String sPart : s.split(",")) {
                Long n = toLong(sPart);
                if (n != null) set.add(n);
            }
        }
        return new ArrayList<>(set);
    }

    private Long toLong(String s) {
        try {
            return (s == null || s.trim().isEmpty()) ? null : Long.valueOf(s.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    // null 이면 null, 아니면 문자열 (요청내용 정리용)
    private String str0(Object o) {
        return o == null ? null : String.valueOf(o);
    }

    // 요청 1건 (DB 값), 없으면 JM-ALT-10390
    private Map<String, Object> selectRequest(Object reqId) {
        Map<String, Object> db = isEmpty(reqId) ? null : commonService.selectOne(PROGRAM_ID + ".selectRequest", Collections.singletonMap("REQ_ID", reqId));
        if (db == null) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10390"));   // 요청을 찾을 수 없습니다. 다시 조회해 주세요.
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
