package erp.core.noti;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.Map;
import java.util.Set;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Service;

import erp.com.web.COM13020MController;
import erp.core.dao.CommonDao;
import erp.core.service.CommonService;
import lombok.extern.slf4j.Slf4j;

/**
 * 알림 기록 (bsys.sys_noti) : 상단 종 아이콘 · 새 알림 팝업(SYS90040P)에 보이는 사용자별 알림
 * <pre>
 * 화면수정요청 (COM13010M) 알림
 *   NEW      새 요청   → 담당자 (업무담당자등록 : 화면별 담당자 → 없으면 업무 담당자)
 *   REOPEN   다시 열기 → 지금 담당자 (없으면 위 담당자)
 *   TAKE     담당      → 요청자
 *   COMPLETE 완료      → 요청자
 *   REJECT   반려      → 요청자 · 개발 담당자
 *   ASSIGN   담당자 변경 (관리자) → 새 담당자, UNASSIGN → 바뀌기 전 담당자
 *   CONFIRM  확인 완료 (요청자) → 담당자, RETRY 재요청 (요청자) → 담당자
 *   - 관리자(프로파일 REQ_ADMIN_USER_LIST, 비어 있으면 ADMIN)에게는 모든 알림을 항상 같이 보냄
 *   - 받는 사람이 처리한 본인이면 보내지 않음 (내가 내 요청을 담당 · 완료한 경우 등), 같은 사람에게 두 번 보내지 않음
 *   - 보내는 시점 (2026.12.15) : 담당자 쪽 알림(NEW · REOPEN · ASSIGN · CONFIRM · RETRY)은 업무담당자등록의 그 업무 알림 설정대로
 *       즉시 → 바로, 시간 지정 → 처리 시각(DB) + 지정 시간 뒤, 회사 휴무일 제외 Y 이고 그날이 요청자 회사 휴무일이면 다음 근무일 09:00
 *       (sys_noti.send_date 에 보낼 일시를 넣고, 종 · 새 알림 팝업은 그 시각이 지나야 보임), 같이 받는 관리자도 같은 시각
 *     요청자 쪽 알림(TAKE · COMPLETE · REJECT)과 담당 변경 전 담당자(UNASSIGN)는 바로
 *   - 알림 실패는 업무(저장 · 처리)에 영향 주지 않음 (오류는 서버 로그만)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.10  Built1    최초 생성
 * 2026.12.10  Built1    항상 바로 알림 (알림 시점 · 회사 휴무일 제외는 쓰지 않음, 휴무일 제외는 처리 기간 계산용)
 * 2026.12.10  Built1    관리자(REQ_ADMIN_USER_LIST)에게도 항상 알림
 * 2026.12.10  Built1    반려 알림을 개발 담당자에게도
 * 2026.12.10  Built1    보낼 일시를 DB 시각(sysdate)으로 : 요청한 사람 PC(톰캣) 시계가 DB 보다 빠르면 로그인 중에 안 보이던 문제
 * 2026.12.14  Built1    전자결재 알림 notifyAppr : 상신 · 승인(다음 결재자) → 지금 차례 결재자 [결재 요청], 최종 승인 → 작성자 [결재 완료], 반려 → 작성자 [결재 반려]
 * 2026.12.15  Built1    화면수정요청 담당자 쪽 알림 : 업무담당자등록 알림 시점(즉시 · 시간 지정) · 회사 휴무일 제외대로 보낼 일시 (sendTime)
 *
 * 전자결재 (결재상신 COM14020M · 결재함 COM14030M) 알림
 *   APPR_REQ 결재 요청 → 지금 차례 결재자 (상신 · 앞 결재자 승인 후), 알림을 누르면 결재함
 *   APPR_OK  결재 완료 → 작성자 (마지막 결재자 승인), 알림을 누르면 결재상신
 *   APPR_REJ 결재 반려 → 작성자 (반려 의견 포함), 알림을 누르면 결재상신
 *   - 관리자 알림 · 업무담당자는 쓰지 않음 (결재선에 있는 사람 · 작성자만)
 * </pre>
 */
@Slf4j
@Service("notiService")
public class NotiService {

    // SQL 네임스페이스 (core/noti/NTI10000MMapperSQL.xml)
    private static final String NS = "NTI10000M.";

    // 알림종류 · 알림구분
    public static final String TYPE_REQ       = "REQ";
    public static final String EV_NEW         = "NEW";
    public static final String EV_TAKE        = "TAKE";
    public static final String EV_COMPLETE    = "COMPLETE";
    public static final String EV_REJECT      = "REJECT";
    public static final String EV_REOPEN      = "REOPEN";
    public static final String EV_ASSIGN      = "ASSIGN";     // 담당자 변경 → 새 담당자
    public static final String EV_UNASSIGN    = "UNASSIGN";   // 담당자 변경 → 바뀌기 전 담당자 (관리자에게는 보내지 않음)
    public static final String EV_CONFIRM     = "CONFIRM";    // 요청자 확인 완료 → 담당자
    public static final String EV_RETRY       = "RETRY";      // 요청자 재요청 → 담당자

    // 담당자 쪽 알림 : 업무담당자등록 알림 시점 · 회사 휴무일 제외대로 보냄
    private static final Set<String> HANDLER_EVENTS = new HashSet<>(Arrays.asList(EV_NEW, EV_REOPEN, EV_ASSIGN, EV_CONFIRM, EV_RETRY));

    // DB 시각 형식 (selectDbNow)
    private static final DateTimeFormatter DB_TIME = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    // 화면수정요청 화면 (알림을 누르면 여는 화면)
    private static final String REQ_PROGRAM_ID = "COM13010M";

    // 전자결재 알림
    public static final String TYPE_APPR      = "APPR";
    public static final String EV_APPR_REQ    = "APPR_REQ";   // 결재 요청 → 지금 차례 결재자
    public static final String EV_APPR_OK     = "APPR_OK";    // 결재 완료 → 작성자
    public static final String EV_APPR_REJ    = "APPR_REJ";   // 결재 반려 → 작성자
    private static final String APPR_BOX_PROGRAM_ID    = "COM14030M";   // 결재함
    private static final String APPR_SUBMIT_PROGRAM_ID = "COM14020M";   // 결재상신

    @Resource(name = "commonDao")
    private CommonDao commonDao;

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 화면수정요청 알림 (저장 · 처리 버튼 뒤에 호출, 오류는 무시)
     * @param sEvent   NEW · TAKE · COMPLETE · REJECT · REOPEN
     * @param oReqId   요청ID
     * @param sActorId 처리한 사용자 (세션 사용자)
     */
    public void notifyRequest(String sEvent, Object oReqId, String sActorId) {
        notifyRequest(sEvent, oReqId, sActorId, null);
    }

    /**
     * 화면수정요청 알림 (받는 사람 지정 : UNASSIGN 의 바뀌기 전 담당자)
     * @param sToUser 받는 사람 (null 이면 알림구분 기준)
     */
    public void notifyRequest(String sEvent, Object oReqId, String sActorId, String sToUser) {
        try {
            sendRequest(sEvent, oReqId, sActorId, sToUser);
        } catch (Exception e) {
            log.warn("## [ NOTI ] 화면수정요청 알림 실패 : {} {} - {}", sEvent, oReqId, e.getMessage());
        }
    }

    private void sendRequest(String sEvent, Object oReqId, String sActorId, String sToUser) {

        if (oReqId == null || String.valueOf(oReqId).trim().isEmpty()) return;

        Map<String, Object> req = commonDao.selectOne(NS + "selectReqInfo", Collections.singletonMap("REQ_ID", oReqId));
        if (req == null) return;

        String sReqUser = str(req.get("REQ_USER_ID"));
        String sHandler = str(req.get("HANDLER_USER_ID"));
        String sTitle   = str(req.get("REQ_TITLE"));
        String sPgm     = str(req.get("PROGRAM_NM")).isEmpty() ? str(req.get("PROGRAM_ID"))
                        : str(req.get("PROGRAM_NM")) + "(" + str(req.get("PROGRAM_ID")) + ")";

        String  sTo;
        String  sHead;
        String  sContent;

        switch (sEvent) {
            case EV_NEW:
                sTo        = target(str(req.get("PROGRAM_ID")));
                sHead      = "[새 요청] ";
                sContent   = join(sPgm, label("우선순위 ", req.get("PRIORITY_NM")), label("희망완료일 ", req.get("DUE_DATE")),
                                  label("요청자 ", nvl(str(req.get("REQ_USER_NM")), sReqUser)));
                break;
            case EV_REOPEN:
                sTo        = sHandler.isEmpty() ? target(str(req.get("PROGRAM_ID"))) : sHandler;
                sHead      = "[다시 열림] ";
                sContent   = join(userName(sActorId) + " 님이 요청을 다시 열었습니다.", sPgm, label("희망완료일 ", req.get("DUE_DATE")));
                break;
            case EV_TAKE:
                sTo        = sReqUser;
                sHead      = "[담당] ";
                sContent   = join(nvl(str(req.get("HANDLER_USER_NM")), sHandler) + " 님이 담당했습니다.", label("완료예정일 ", req.get("PLAN_DATE")), sPgm);
                break;
            case EV_COMPLETE:
                sTo        = sReqUser;
                sHead      = "[완료] ";
                sContent   = join(nvl(str(req.get("HANDLER_USER_NM")), sHandler) + " 님이 처리를 완료했습니다.", label("처리내용 : ", req.get("PROCESS_CONTENT")));
                break;
            case EV_REJECT:
                sTo        = sReqUser;
                sHead      = "[반려] ";
                sContent   = join("요청이 반려되었습니다.", label("사유 : ", req.get("PROCESS_CONTENT")));
                break;
            case EV_ASSIGN:
                sTo        = sHandler;
                sHead      = "[담당 지정] ";
                sContent   = join(userName(sActorId) + " 님이 담당자로 지정했습니다. 확인 후 [담당하기] 를 눌러 주세요.", sPgm, label("희망완료일 ", req.get("DUE_DATE")),
                                  label("요청자 ", nvl(str(req.get("REQ_USER_NM")), sReqUser)));
                break;
            case EV_UNASSIGN:
                sTo        = sToUser;
                sHead      = "[담당 변경] ";
                sContent   = join("담당자가 " + nvl(str(req.get("HANDLER_USER_NM")), sHandler) + " 님으로 바뀌었습니다.", sPgm);
                break;
            case EV_CONFIRM:
                sTo        = sHandler;
                sHead      = "[확인 완료] ";
                sContent   = join(nvl(str(req.get("REQ_USER_NM")), sReqUser) + " 님이 처리 결과를 확인했습니다.", label("의견 : ", req.get("CONFIRM_CONTENT")));
                break;
            case EV_RETRY:
                sTo        = sHandler;
                sHead      = "[재요청] ";
                sContent   = join(nvl(str(req.get("REQ_USER_NM")), sReqUser) + " 님이 다시 처리를 요청했습니다.", label("사유 : ", req.get("CONFIRM_CONTENT")));
                break;
            default:
                return;
        }

        // 받는 사람 : 담당자 · 요청자 + 관리자(프로파일 REQ_ADMIN_USER_LIST, 항상), 본인이 한 일 · 중복은 빼고
        // 보낼 일시 : 담당자 쪽 알림은 업무 알림 설정대로 (즉시면 null = DB 시각)
        Timestamp tsSend = HANDLER_EVENTS.contains(sEvent) ? sendTime(str(req.get("PROGRAM_ID")), sReqUser) : null;

        Set<String> toSet = new LinkedHashSet<>();
        if (sTo != null && !sTo.isEmpty()) toSet.add(sTo.toUpperCase());
        if (EV_REJECT.equals(sEvent) && !sHandler.isEmpty()) toSet.add(sHandler.toUpperCase());   // 반려는 개발 담당자에게도
        if (!EV_UNASSIGN.equals(sEvent)) toSet.addAll(adminUsers());   // 담당 변경 알림은 바뀌기 전 담당자만
        toSet.remove(nvl(sActorId, "").toUpperCase());

        if (toSet.isEmpty()) {
            log.debug("## [ NOTI ] 받는 사람 없음 · 본인 처리 : {} {} (받는 사람 {}, 처리 {})", sEvent, oReqId, sTo, sActorId);
            return;
        }

        for (String sUser : toSet) {
            Map<String, Object> m = new HashMap<>();
            m.put("USER_ID",      sUser);
            m.put("NOTI_TYPE_CD", TYPE_REQ);
            m.put("EVENT_CD",     sEvent);
            m.put("REF_ID",       String.valueOf(oReqId));
            m.put("PROGRAM_ID",   REQ_PROGRAM_ID);
            m.put("NOTI_TITLE",   cut(sHead + sTitle, 500));
            m.put("NOTI_CONTENT", cut(sContent, 2000));
            m.put("SEND_DATE",    tsSend);   // null 이면 DB 시각(sysdate) : 톰캣 PC 시계가 DB 보다 빠르면 그만큼 늦게 보이던 문제
            m.put("CREATE_BY",    sActorId);
            commonDao.insert(NS + "insertNoti", m);
        }

        log.info("## [ NOTI ] {} {} → {}{}", sEvent, oReqId, toSet, tsSend == null ? "" : " (보낼 일시 " + tsSend + ")");
    }

    /**
     * 전자결재 알림 (상신 · 승인 · 반려 저장 뒤에 호출, 오류는 무시)
     * - 문서 상태로 알림을 정함 : 진행중(ING) → 지금 차례 결재자 [결재 요청], 완료(DONE) → 작성자 [결재 완료], 반려(REJ) → 작성자 [결재 반려]
     * @param oDocId   문서ID
     * @param sActorId 처리한 사용자 (세션 사용자, 받는 사람에서 뺌)
     */
    public void notifyAppr(Object oDocId, String sActorId) {
        try {
            sendAppr(oDocId, sActorId);
        } catch (Exception e) {
            log.warn("## [ NOTI ] 전자결재 알림 실패 : {} - {}", oDocId, e.getMessage());
        }
    }

    private void sendAppr(Object oDocId, String sActorId) {

        if (oDocId == null || String.valueOf(oDocId).trim().isEmpty()) return;

        Map<String, Object> doc = commonDao.selectOne(NS + "selectApprInfo", Collections.singletonMap("DOC_ID", String.valueOf(oDocId).trim()));
        if (doc == null) return;

        String sStatus = str(doc.get("STATUS_CD"));
        String sWriter = str(doc.get("WRITER_USER_ID"));
        String sForm   = str(doc.get("FORM_NM"));
        String sTitle  = str(doc.get("DOC_TITLE"));

        String sEvent, sTo, sHead, sContent, sPgm;
        switch (sStatus) {
            case "ING":
                sEvent   = EV_APPR_REQ;
                sTo      = str(doc.get("CUR_APPROVER_ID"));
                sHead    = "[결재 요청] ";
                sPgm     = APPR_BOX_PROGRAM_ID;
                sContent = join(nvl(str(doc.get("WRITER_USER_NM")), sWriter) + " 님의 문서를 결재해 주세요.", sForm,
                                label("차례 ", doc.get("CUR_LINE_NM")), label("상신 ", doc.get("SUBMIT_DATE")),
                                toInt(doc.get("APPR_CNT")) > 0 ? label("앞 결재 ", userName(sActorId) + " 승인") : "");
                break;
            case "DONE":
                sEvent   = EV_APPR_OK;
                sTo      = sWriter;
                sHead    = "[결재 완료] ";
                sPgm     = APPR_SUBMIT_PROGRAM_ID;
                sContent = join("모든 결재가 끝났습니다.", sForm, label("마지막 결재 ", userName(sActorId)));
                break;
            case "REJ":
                sEvent   = EV_APPR_REJ;
                sTo      = sWriter;
                sHead    = "[결재 반려] ";
                sPgm     = APPR_SUBMIT_PROGRAM_ID;
                sContent = join(userName(sActorId) + " 님이 반려했습니다.", label("사유 : ", doc.get("REJ_OPINION")), sForm);
                break;
            default:
                return;
        }

        if (sTo.isEmpty() || sTo.equalsIgnoreCase(nvl(sActorId, ""))) {
            log.debug("## [ NOTI ] 전자결재 받는 사람 없음 · 본인 : {} {} (받는 사람 {}, 처리 {})", sEvent, oDocId, sTo, sActorId);
            return;
        }

        Map<String, Object> m = new HashMap<>();
        m.put("USER_ID",      sTo.toUpperCase());
        m.put("NOTI_TYPE_CD", TYPE_APPR);
        m.put("EVENT_CD",     sEvent);
        m.put("REF_ID",       String.valueOf(oDocId).trim());
        m.put("PROGRAM_ID",   sPgm);
        m.put("NOTI_TITLE",   cut(sHead + sTitle, 500));
        m.put("NOTI_CONTENT", cut(sContent, 2000));
        m.put("SEND_DATE",    null);   // DB 시각
        m.put("CREATE_BY",    sActorId);
        commonDao.insert(NS + "insertNoti", m);

        log.info("## [ NOTI ] {} {} → {}", sEvent, oDocId, sTo);
    }

    /**
     * 보낼 일시 : DB 지금 시각 + 업무 알림 시점, 회사 휴무일이면 다음 근무일 09:00 (업무담당자등록 COM13020MController.calcSendTime)
     * @param sProgramId 요청 대상 화면 (업무 = 앞 세 글자)
     * @param sReqUser   요청자 (회사 휴무일 기준)
     * @return 보낼 일시, 즉시 · 계산 실패면 null (DB 시각)
     */
    private Timestamp sendTime(String sProgramId, String sReqUser) {
        try {
            String sNow = commonDao.selectOne(NS + "selectDbNow", Collections.emptyMap());
            if (sNow == null || sNow.isEmpty()) return null;
            LocalDateTime dtNow  = LocalDateTime.parse(sNow, DB_TIME);
            LocalDateTime dtSend = COM13020MController.calcSendTime(sProgramId, sReqUser, dtNow, commonService);
            return dtSend == null || !dtSend.isAfter(dtNow) ? null : Timestamp.valueOf(dtSend);
        } catch (Exception e) {
            log.warn("## [ NOTI ] 보낼 일시 계산 실패 → 바로 보냄 : {} - {}", sProgramId, e.getMessage());
            return null;
        }
    }

    /** 담당자 (업무담당자등록 : 화면별 → 업무별) */
    private String target(String sProgramId) {
        Map<String, Object> t = COM13020MController.findNotiTarget(sProgramId, commonService);
        return t == null ? null : str(t.get("HANDLER_USER_ID"));
    }

    /**
     * 관리자 : 프로파일 REQ_ADMIN_USER_LIST (쉼표 구분), 비어 있거나 * (전체)만 있으면 ADMIN
     * - * 는 건너뜀 (모든 사용자에게 보내지 않음)
     */
    private Set<String> adminUsers() {
        Set<String> set = new LinkedHashSet<>();
        String sList = commonService.selectOne(NS + "selectProfileValue", "REQ_ADMIN_USER_LIST");
        if (sList != null) {
            for (String s : sList.split(",")) {
                String sUser = s.trim().toUpperCase();
                if (!sUser.isEmpty() && !"*".equals(sUser)) set.add(sUser);
            }
        }
        if (set.isEmpty()) set.add("ADMIN");
        return set;
    }

    private String userName(String sUserId) {
        if (sUserId == null || sUserId.isEmpty()) return "";
        String s = commonDao.selectOne(NS + "selectUserName", Collections.singletonMap("USER_ID", sUserId));
        return s == null || s.isEmpty() ? sUserId : s;
    }

    // ------------------------------------------------------------------ 내부

    private static String label(String sLabel, Object oValue) {
        String s = str(oValue);
        return s.isEmpty() ? "" : sLabel + s;
    }

    private static String join(String... arr) {
        StringBuilder sb = new StringBuilder();
        for (String s : arr) {
            if (s == null || s.isEmpty()) continue;
            if (sb.length() > 0) sb.append(" · ");
            sb.append(s);
        }
        return sb.toString();
    }

    private static String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }

    private static int toInt(Object o) {
        try {
            return o == null ? 0 : (int) Double.parseDouble(String.valueOf(o).trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static String nvl(String s, String sDefault) {
        return (s == null || s.isEmpty()) ? sDefault : s;
    }

    /** varchar2(n byte) : UTF-8 바이트 기준으로 자름 */
    private static String cut(String s, int nMaxByte) {
        if (s == null) return null;
        int nByte = 0;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            nByte += (c < 0x80) ? 1 : (c < 0x800 ? 2 : 3);
            if (nByte > nMaxByte) return s.substring(0, i);
        }
        return s;
    }
}
