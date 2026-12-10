package erp.core.log;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * 실행 로그 (로그 상세 sys_log_detail) : 개발자가 화면 서비스 · 자바 배치 Job 안에서 남기는 줄 단위 로그
 * <pre>
 * 사용 (static, 어디서나 한 줄)
 *   LogDetail.info("대상 조회", LogDetail.kv("CORP_CD", sCorpCd, "YM", sYm));   // 매개변수 : CORP_CD=1000, YM=202612
 *   LogDetail.debug("1건 처리", row);                                              // Map · 목록 · 값 그대로 (프로파일 DEBUG 일 때만 저장)
 *   LogDetail.warn("단가 없음 → 0 처리", "ITEM_CD=" + sItemCd);
 *   LogDetail.error("저장 실패", e);                                               // 예외 메시지 · 발생 위치 자동
 *
 * 저장 · 조회
 *   - 화면 : SysLogAspect 가 요청마다 begin → 끝나면 그 요청의 로그(sys_log) 1건에 묶어 저장
 *            (조회 작업은 원래 SYS_LOG_SELECT_YN = Y 일 때만 기록하지만, 실행 로그가 있으면 기록)
 *   - 자바 배치 Job : 배치 엔진(BatchRunner)이 실행 로그(sys_log) 1건에 묶어 저장
 *   - 로그정보조회(SYS12010M) 로그 상세 [실행 로그] 탭에서 확인 (호출 위치 클래스.메소드:줄 자동)
 *   - 레벨 DEBUG &lt; INFO &lt; WARN &lt; ERROR : 프로파일 SYS_LOG_DETAIL_LEVEL (기본 INFO) 미만은 저장 안 함 (서버 콘솔에는 출력)
 *   - 요청 · 배치 밖(스케줄러 스레드 등)에서 부르면 서버 콘솔에만 출력
 *   - 한 요청 · 실행에 최대 MAX_LINES 줄 (넘으면 이후 생략 1줄)
 *   - 비밀번호 · 개인정보 등 민감한 값은 남기지 않음
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.09  Built1    최초 생성
 * </pre>
 */
public final class LogDetail {

    public static final String DEBUG = "DEBUG";
    public static final String INFO  = "INFO";
    public static final String WARN  = "WARN";
    public static final String ERROR = "ERROR";

    /** 한 요청 · 실행에 모을 최대 줄 수 */
    public static final int MAX_LINES = 2000;

    private static final Logger LOG = LoggerFactory.getLogger(LogDetail.class);

    // 지금 스레드에서 모으는 실행 로그 (null : 모으지 않음 → 콘솔만)
    private static final ThreadLocal<List<Map<String, Object>>> LINES = new ThreadLocal<>();

    private LogDetail() {
    }

    // ------------------------------------------------------------------ 모으기 시작 · 끝 (SysLogAspect · BatchRunner)

    /**
     * 실행 로그 모으기 시작
     * @return true : 새로 시작 (이 호출자가 end 해야 함), false : 이미 모으는 중 (바깥 호출자가 end)
     */
    public static boolean begin() {
        if (LINES.get() != null) return false;
        LINES.set(new ArrayList<>());
        return true;
    }

    /** 모은 실행 로그를 꺼내고 끝냄 (없으면 빈 목록) */
    public static List<Map<String, Object>> end() {
        List<Map<String, Object>> list = LINES.get();
        LINES.remove();
        return list == null ? Collections.emptyList() : list;
    }

    // ------------------------------------------------------------------ 기록

    public static void debug(String sMsg)                 { add(DEBUG, sMsg, null, null); }
    public static void debug(String sMsg, Object oParam)  { add(DEBUG, sMsg, oParam, null); }
    public static void info(String sMsg)                  { add(INFO,  sMsg, null, null); }
    public static void info(String sMsg, Object oParam)   { add(INFO,  sMsg, oParam, null); }
    public static void warn(String sMsg)                  { add(WARN,  sMsg, null, null); }
    public static void warn(String sMsg, Object oParam)   { add(WARN,  sMsg, oParam, null); }
    public static void error(String sMsg)                 { add(ERROR, sMsg, null, null); }
    public static void error(String sMsg, Object oParam)  { add(ERROR, sMsg, oParam, null); }

    /** 예외 : 매개변수 자리에 예외 종류 · 메시지 · 발생 위치 */
    public static void error(String sMsg, Throwable e) {
        add(ERROR, sMsg, e == null ? null : errorText(e), null);
    }

    /**
     * 매개변수 문자열 : kv("CORP_CD", "1000", "YM", "202612") → "CORP_CD=1000, YM=202612"
     */
    public static String kv(Object... arr) {
        if (arr == null) return null;
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < arr.length; i += 2) {
            if (sb.length() > 0) sb.append(", ");
            sb.append(arr[i]).append('=').append(i + 1 < arr.length ? text(arr[i + 1]) : "");
        }
        return sb.toString();
    }

    /**
     * 실행 로그 1줄 Map (배치 엔진이 직접 만드는 줄 : 호출 · 결과)
     */
    public static Map<String, Object> line(String sLevel, String sCaller, String sMsg, Object oParam) {
        Map<String, Object> m = new HashMap<>();
        m.put("LOG_DATE",  new Timestamp(System.currentTimeMillis()));
        m.put("LEVEL_CD",  sLevel);
        m.put("SRC_CD",    "JAVA");
        m.put("CALLER_NM", sCaller);
        m.put("MESSAGE",   sMsg);
        m.put("PARAM_TXT", oParam == null ? null : text(oParam));
        return m;
    }

    // ------------------------------------------------------------------ 내부

    private static void add(String sLevel, String sMsg, Object oParam, String sCaller) {

        String sWhere = sCaller != null ? sCaller : caller();
        String sParam = oParam == null ? null : text(oParam);

        // 서버 콘솔 (저장 여부와 관계없이)
        if (ERROR.equals(sLevel))     LOG.error("[{}] {} {}", sWhere, sMsg, sParam == null ? "" : "(" + sParam + ")");
        else if (WARN.equals(sLevel)) LOG.warn("[{}] {} {}", sWhere, sMsg, sParam == null ? "" : "(" + sParam + ")");
        else if (INFO.equals(sLevel)) LOG.info("[{}] {} {}", sWhere, sMsg, sParam == null ? "" : "(" + sParam + ")");
        else                          LOG.debug("[{}] {} {}", sWhere, sMsg, sParam == null ? "" : "(" + sParam + ")");

        List<Map<String, Object>> list = LINES.get();
        if (list == null) return;

        if (list.size() >= MAX_LINES) {
            if (list.size() == MAX_LINES) list.add(line(WARN, sWhere, "실행 로그가 " + MAX_LINES + "줄을 넘어 이후는 저장하지 않음", null));
            return;
        }
        Map<String, Object> m = line(sLevel, sWhere, sMsg, null);
        m.put("PARAM_TXT", sParam);
        list.add(m);
    }

    // 호출 위치 : LogDetail 밖 첫 번째 (클래스.메소드:줄)
    private static String caller() {
        StackTraceElement[] st = new Throwable().getStackTrace();
        for (StackTraceElement e : st) {
            if (!LogDetail.class.getName().equals(e.getClassName())) {
                String sCls = e.getClassName();
                return sCls.substring(sCls.lastIndexOf('.') + 1) + "." + e.getMethodName() + ":" + e.getLineNumber();
            }
        }
        return null;
    }

    // 매개변수 → 문자열 (Map : KEY=VALUE, ..., 배열 : [a, b])
    private static String text(Object o) {
        if (o == null) return "null";
        if (o instanceof Map) {
            StringBuilder sb = new StringBuilder();
            for (Map.Entry<?, ?> en : ((Map<?, ?>) o).entrySet()) {
                if (sb.length() > 0) sb.append(", ");
                sb.append(en.getKey()).append('=').append(en.getValue());
            }
            return sb.toString();
        }
        if (o instanceof Object[]) return Arrays.deepToString((Object[]) o);
        return String.valueOf(o);
    }

    // 예외 → 종류 · 메시지 · 처음 발생한 업무 코드 위치
    private static String errorText(Throwable e) {
        Throwable c = e;
        while (c.getCause() != null && c.getCause() != c) c = c.getCause();
        StringBuilder sb = new StringBuilder(c.getClass().getSimpleName());
        if (c.getMessage() != null) sb.append(" : ").append(c.getMessage());
        for (StackTraceElement s : c.getStackTrace()) {
            if (s.getClassName().startsWith("erp.")) {
                String sCls = s.getClassName();
                sb.append(" @ ").append(sCls.substring(sCls.lastIndexOf('.') + 1)).append('.').append(s.getMethodName()).append(':').append(s.getLineNumber());
                break;
            }
        }
        return sb.toString();
    }
}
