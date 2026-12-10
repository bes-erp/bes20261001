package erp.core.log;

import java.sql.Timestamp;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;

import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import erp.core.log.service.LOG10000MService;
import erp.core.util.ClientIp;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
 * 화면 처리 로그 : 모든 Controller 호출을 sys_log 에 기록 (컨트롤러 수정 없이 공통 처리)
 * <pre>
 * - 등록 : dispatcher-servlet.xml 에 &lt;aop:aspectj-autoproxy/&gt; + bean(erp.core.log.SysLogAspect)
 * - 프로그램ID · 메소드 : URL [업무]/[프로그램ID]/[메소드].do
 * - 작업구분 : 메소드명 앞부분 (select → SELECT, save · merge · insert · update → SAVE, delete → DELETE ...)
 * - 조회(SELECT)는 프로파일 SYS_LOG_SELECT_YN = Y 일 때만 기록
 * - 컨트롤러 · 공통 서비스가 요청 속성(LOG_*)으로 사용자 · 결과 · 건수를 넘길 수 있음
 * - 로그 저장 오류는 업무 처리에 영향을 주지 않음 (별도 트랜잭션, 오류 무시)
 * - 실행 로그 : 요청 동안 LogDetail.info · debug ... 로 남긴 줄을 이 로그(sys_log_detail)에 묶어 저장
 *              조회 작업이라도 실행 로그가 있으면 기록 (로그정보조회 [실행 로그] 탭)
 *
 * 2026.11.29  Built1  최초 생성
 * 2026.12.09  Built1  실행 로그(LogDetail → sys_log_detail) 모으기 · 저장
 * 2026.12.10  Built1  새 알림 확인(nti/NTI10000M/selectNotiNew.do) 기록 제외 (반복 호출)
 * </pre>
 */
@Slf4j
@Aspect
public class SysLogAspect {

    /** 요청 속성 : 컨트롤러 · 공통 서비스에서 로그 값 지정 */
    public static final String ATTR_USER_ID    = "LOG_USER_ID";      // 사용자ID (로그인 전 요청 등)
    public static final String ATTR_PROGRAM_ID = "LOG_PROGRAM_ID";   // 프로그램ID (화면 열기 등)
    public static final String ATTR_ACTION_CD  = "LOG_ACTION_CD";    // 작업구분
    public static final String ATTR_RESULT_CD  = "LOG_RESULT_CD";    // 결과 (정상 응답이지만 업무 실패 : 로그인 실패 등)
    public static final String ATTR_ERROR_MSG  = "LOG_ERROR_MSG";    // 오류 메시지
    public static final String ATTR_INSERT_CNT = "LOG_INSERT_CNT";   // 신규 건수 (CommonService 저장 시 자동)
    public static final String ATTR_UPDATE_CNT = "LOG_UPDATE_CNT";   // 수정 건수
    public static final String ATTR_DELETE_CNT = "LOG_DELETE_CNT";   // 삭제 건수

    /** 기록하지 않는 URL (공통 조회 · 세션 확인 등 반복 호출) */
    private static final String[] EXCLUDE_URL = {
        "/msg/MSG10000M/", "/cbo/CBO10000M/", "/dtl/DTL10000M/",
        "/sys/SYS10000M/getSessionUser.do", "/sys/SYS10000M/checkTokenUser.do",
        "/nti/NTI10000M/selectNotiNew.do"   // 새 알림 확인 (NOTI_POLL_SEC 마다 반복, 2026.12.10)
    };

    @Resource(name = "LOG10000MService")
    private LOG10000MService logService;

    @Around("@within(org.springframework.stereotype.Controller)")
    public Object around(ProceedingJoinPoint joinPoint) throws Throwable {

        HttpServletRequest request = currentRequest();
        if (request == null || isExcluded(request.getRequestURI())) {
            return joinPoint.proceed();
        }

        // 1. 처리 전 : 시작 시각, 사용자(로그아웃은 처리 후 세션이 없으므로 미리 조회)
        long   lStart    = System.currentTimeMillis();
        String sUserId   = SessionUserInfo.getUserId();
        String sErrorMsg = null;
        boolean bBegin   = LogDetail.begin();   // 실행 로그 모으기 (안쪽 컨트롤러 호출이면 바깥이 저장)

        try {
            return joinPoint.proceed();
        } catch (Throwable e) {
            sErrorMsg = e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage();
            throw e;
        } finally {
            // 2. 처리 후 : 로그 기록 (오류는 무시)
            List<Map<String, Object>> lines = bBegin ? LogDetail.end() : null;
            try {
                if (bBegin) writeLog(request, lStart, sUserId, sErrorMsg, lines);
            } catch (Exception e) {
                log.warn("## [ SYS_LOG ] 로그 저장 실패 : {}", e.getMessage());
            }
        }
    }

    // 로그 값 구성 후 저장
    private void writeLog(HttpServletRequest request, long lStart, String sUserId, String sErrorMsg, List<Map<String, Object>> lines) {

        String sUri      = request.getRequestURI();
        String sPath     = sUri.substring(request.getContextPath().length());
        String[] arrPath = sPath.replaceFirst("^/", "").split("/");

        String sMethod   = arrPath.length > 0 ? arrPath[arrPath.length - 1].replaceFirst("\\.do$", "") : "";
        String sProgram  = arrPath.length > 1 ? arrPath[arrPath.length - 2] : "";
        String sAction   = nvl(attr(request, ATTR_ACTION_CD), actionCd(sMethod));

        // 실행 로그 (저장할 레벨만)
        List<Map<String, Object>> details = logService.filterDetails(lines);

        // 조회는 프로파일 SYS_LOG_SELECT_YN = Y 일 때만 (실행 로그가 있으면 기록)
        if ("SELECT".equals(sAction) && !logService.isSelectLog() && details.isEmpty()) return;

        String sResultCd = nvl(attr(request, ATTR_RESULT_CD), sErrorMsg == null ? "S" : "F");
        long   lEnd      = System.currentTimeMillis();

        Map<String, Object> logMap = new HashMap<>();
        logMap.put("LOG_TYPE_CD", "SCREEN");
        logMap.put("USER_ID",     nvl(attr(request, ATTR_USER_ID), nvl(sUserId, SessionUserInfo.getUserId())));
        logMap.put("PROGRAM_ID",  nvl(attr(request, ATTR_PROGRAM_ID), sProgram));
        logMap.put("METHOD_NM",   sMethod);
        logMap.put("ACTION_CD",   sAction);
        logMap.put("SVC_URL",     cut(sPath, 500));
        logMap.put("START_DATE",  new Timestamp(lStart));
        logMap.put("END_DATE",    new Timestamp(lEnd));
        logMap.put("ELAPSED_MS",  lEnd - lStart);
        logMap.put("RESULT_CD",   sResultCd);
        logMap.put("ERROR_MSG",   cut(nvl(attr(request, ATTR_ERROR_MSG), sErrorMsg), 4000));
        logMap.put("INSERT_CNT",  request.getAttribute(ATTR_INSERT_CNT));
        logMap.put("UPDATE_CNT",  request.getAttribute(ATTR_UPDATE_CNT));
        logMap.put("DELETE_CNT",  request.getAttribute(ATTR_DELETE_CNT));
        logMap.put("CLIENT_IP",   cut(ClientIp.get(request), 50));          // 2026.11.30 : nginx 를 거친 실제 접속 IP
        logMap.put("CLIENT_INFO", cut(request.getHeader("User-Agent"), 500));

        logService.insertLog(logMap);   // LOG_ID 를 받아 logMap 에 넣음

        if (!details.isEmpty()) {
            Object oId = logMap.get("LOG_ID");
            logService.insertDetails(oId == null ? null : Long.valueOf(String.valueOf(oId)), details);
        }
    }

    // 메소드명 → 작업구분
    private String actionCd(String sMethod) {
        String s = sMethod == null ? "" : sMethod.toLowerCase();
        if (s.startsWith("select") || s.startsWith("get"))    return "SELECT";
        if (s.startsWith("delete"))                           return "DELETE";
        if (s.startsWith("save")   || s.startsWith("merge")
         || s.startsWith("insert") || s.startsWith("update")) return "SAVE";
        if (s.startsWith("excel"))                            return "EXCEL";
        if (s.startsWith("print"))                            return "PRINT";
        if (s.startsWith("login"))                            return "LOGIN";
        if (s.startsWith("logout"))                           return "LOGOUT";
        if (s.startsWith("open"))                             return "OPEN";
        if (s.startsWith("execute"))                          return "EXECUTE";
        return "ETC";
    }

    // 현재 요청 (요청이 없는 스레드면 null)
    private HttpServletRequest currentRequest() {
        ServletRequestAttributes attrs = (ServletRequestAttributes) RequestContextHolder.getRequestAttributes();
        return attrs == null ? null : attrs.getRequest();
    }

    // 제외 URL 여부
    private boolean isExcluded(String sUri) {
        for (String sEx : EXCLUDE_URL) {
            if (sUri != null && sUri.contains(sEx)) return true;
        }
        return false;
    }

    // 요청 속성 문자열
    private String attr(HttpServletRequest request, String sKey) {
        Object o = request.getAttribute(sKey);
        return o == null ? null : String.valueOf(o);
    }

    // null 이면 대체값
    private String nvl(String s, String sDefault) {
        return (s == null || s.isEmpty()) ? sDefault : s;
    }

    // 길이 제한
    private String cut(String s, int nMax) {
        return (s == null || s.length() <= nMax) ? s : s.substring(0, nMax);
    }
}
