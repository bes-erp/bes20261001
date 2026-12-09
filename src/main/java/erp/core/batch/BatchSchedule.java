package erp.core.batch;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Date;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * 배치 스케줄 : 배치 정의(sys_batch 1행)로 다음 실행 시각 계산 (배치 엔진 · 배치설정 화면 미리 보기 공용)
 * <pre>
 * 주기(SCHEDULE_CD)별 입력 항목
 *   ONCE    : START_DATE (그 시각에 1회)
 *   MINUTE  : INTERVAL_VAL (N분마다, START_DATE 부터)
 *   HOUR    : INTERVAL_VAL (N시간마다, START_DATE 부터)
 *   DAILY   : RUN_TIME (HH24:MI)
 *   WEEKLY  : RUN_TIME + WEEK_DAYS (MON,TUE,WED,THU,FRI,SAT,SUN)
 *   MONTHLY : RUN_TIME + MONTH_DAYS (1 ~ 31, L : 말일 / 그 달에 없는 날은 건너뜀 예. 31일은 30일까지인 달 제외)
 * 공통 : START_DATE 이전 · END_DATE 이후에는 실행하지 않음 (END_DATE 없으면 계속)
 * cron 식을 쓰지 않고 직접 계산 : 화면 입력값 그대로 저장 · 확인, 사용자는 cron 을 몰라도 됨
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * 2026.12.09  Built1    between 추가 : 기간 안의 실행 시각 목록 (놓친 실행 모두 소급 · 정지 기간)
 * </pre>
 */
public final class BatchSchedule {

    public static final String ONCE    = "ONCE";
    public static final String MINUTE  = "MINUTE";
    public static final String HOUR    = "HOUR";
    public static final String DAILY   = "DAILY";
    public static final String WEEKLY  = "WEEKLY";
    public static final String MONTHLY = "MONTHLY";

    // 간격 범위 : N분 1 ~ 1440 (하루), N시간 1 ~ 168 (일주일)
    public static final int MAX_MINUTE = 1440;
    public static final int MAX_HOUR   = 168;

    private static final String[] WEEK_CODES = {"MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"};

    private final String          scheduleCd;
    private final int             interval;
    private final LocalTime       runTime;
    private final Set<DayOfWeek>  weekDays  = new LinkedHashSet<>();
    private final Set<Integer>    monthDays = new LinkedHashSet<>();
    private final boolean         lastDay;
    private final LocalDateTime   start;
    private final LocalDateTime   end;

    private BatchSchedule(String scheduleCd, int interval, LocalTime runTime, String weekDays, String monthDays,
                          LocalDateTime start, LocalDateTime end) {
        this.scheduleCd = scheduleCd;
        this.interval   = interval;
        this.runTime    = runTime;
        this.start      = start;
        this.end        = end;

        boolean bLast = false;
        if (weekDays != null) {
            for (String s : weekDays.toUpperCase(Locale.ROOT).split(",")) {
                for (int i = 0; i < WEEK_CODES.length; i++) {
                    if (WEEK_CODES[i].equals(s.trim())) this.weekDays.add(DayOfWeek.of(i + 1));
                }
            }
        }
        if (monthDays != null) {
            for (String s : monthDays.toUpperCase(Locale.ROOT).split(",")) {
                String v = s.trim();
                if ("L".equals(v)) {
                    bLast = true;
                } else if (v.matches("\\d{1,2}")) {
                    int n = Integer.parseInt(v);
                    if (n >= 1 && n <= 31) this.monthDays.add(n);
                }
            }
        }
        this.lastDay = bLast;
    }

    /**
     * 배치 정의(sys_batch 1행, 컬럼명 대문자)로 스케줄 생성 + 입력값 확인
     * @throws IllegalArgumentException 입력값 오류 (메시지 = 항목명 : 내용)
     */
    public static BatchSchedule of(Map<String, Object> row) {

        String sCd = str(row.get("SCHEDULE_CD")).toUpperCase(Locale.ROOT);
        LocalDateTime dStart = toDateTime(row.get("START_DATE"));
        LocalDateTime dEnd   = toDateTime(row.get("END_DATE"));

        if (dStart == null) throw new IllegalArgumentException("시작일시");
        if (dEnd != null && !dEnd.isAfter(dStart)) throw new IllegalArgumentException("종료일시");

        int       nInterval = 0;
        LocalTime tRun      = null;

        switch (sCd) {
            case ONCE:
                break;
            case MINUTE:
            case HOUR:
                nInterval = toInt(row.get("INTERVAL_VAL"));
                int nMax = MINUTE.equals(sCd) ? MAX_MINUTE : MAX_HOUR;
                if (nInterval < 1 || nInterval > nMax) throw new IllegalArgumentException("간격");
                break;
            case DAILY:
            case WEEKLY:
            case MONTHLY:
                tRun = toTime(str(row.get("RUN_TIME")));
                if (tRun == null) throw new IllegalArgumentException("실행 시각");
                break;
            default:
                throw new IllegalArgumentException("주기");
        }

        BatchSchedule s = new BatchSchedule(sCd, nInterval, tRun, str(row.get("WEEK_DAYS")), str(row.get("MONTH_DAYS")), dStart, dEnd);

        if (WEEKLY.equals(sCd) && s.weekDays.isEmpty()) throw new IllegalArgumentException("요일");
        if (MONTHLY.equals(sCd) && s.monthDays.isEmpty() && !s.lastDay) throw new IllegalArgumentException("일자");

        return s;
    }

    /**
     * after 보다 뒤의 다음 실행 시각 (없으면 null : 한 번만 실행이 끝났거나 종료일시 지남)
     */
    public LocalDateTime next(LocalDateTime after) {

        LocalDateTime base = after.truncatedTo(ChronoUnit.SECONDS);
        LocalDateTime t;

        switch (scheduleCd) {
            case ONCE:
                t = start.isAfter(base) ? start : null;
                break;

            case MINUTE:
            case HOUR: {
                long nStep = MINUTE.equals(scheduleCd) ? interval * 60L : interval * 3600L;
                if (start.isAfter(base)) {
                    t = start;
                } else {
                    long nPassed = ChronoUnit.SECONDS.between(start, base);
                    t = start.plusSeconds((nPassed / nStep + 1) * nStep);
                }
                break;
            }

            default: {
                // 날짜를 하루씩 넘기며 조건에 맞는 첫 날 (최대 400일 : 매월 31일 등 가장 드문 경우 포함)
                LocalDateTime from = start.isAfter(base) ? start.minusSeconds(1) : base;
                LocalDate     d    = from.toLocalDate();
                t = null;
                for (int i = 0; i <= 400; i++, d = d.plusDays(1)) {
                    if (!matchDay(d)) continue;
                    LocalDateTime c = LocalDateTime.of(d, runTime);
                    if (c.isAfter(from)) {
                        t = c;
                        break;
                    }
                }
            }
        }

        if (t != null && end != null && t.isAfter(end)) return null;
        return t;
    }

    /** 다음 실행 n 회 (미리 보기) */
    public List<LocalDateTime> nextList(LocalDateTime after, int nCount) {

        List<LocalDateTime> list = new ArrayList<>();
        LocalDateTime t = after;
        for (int i = 0; i < nCount; i++) {
            t = next(t);
            if (t == null) break;
            list.add(t);
        }
        return list;
    }

    /**
     * 놓친 실행 : 마지막 실행(없으면 시작 직전) 이후 now 이전에 실행했어야 할 시각이 있으면 그 중 마지막 (없으면 null)
     */
    public LocalDateTime missed(LocalDateTime lastRun, LocalDateTime now) {

        LocalDateTime from = (lastRun == null || lastRun.isBefore(start)) ? start.minusSeconds(1) : lastRun;
        LocalDateTime t    = next(from);
        if (t == null || !t.isBefore(now)) return null;

        // 여러 번 놓쳤으면 마지막 1회만 (N분마다 등 반복 횟수 제한)
        LocalDateTime last = t;
        for (int i = 0; i < 100000; i++) {
            LocalDateTime n = next(last);
            if (n == null || !n.isBefore(now)) break;
            last = n;
        }
        return last;
    }

    /**
     * from 보다 뒤 ~ to 보다 앞의 실행 시각 (오래된 순, 최대 nMax 개)
     * - 놓친 실행 모두 소급 : nMax + 1 개를 달라고 해서 한도를 넘는지 확인
     */
    public List<LocalDateTime> between(LocalDateTime from, LocalDateTime to, int nMax) {

        List<LocalDateTime> list = new ArrayList<>();
        LocalDateTime base = (from == null || from.isBefore(start)) ? start.minusSeconds(1) : from;
        LocalDateTime t    = next(base);

        while (t != null && t.isBefore(to) && list.size() < nMax) {
            list.add(t);
            t = next(t);
        }
        return list;
    }

    private boolean matchDay(LocalDate d) {
        switch (scheduleCd) {
            case WEEKLY:
                return weekDays.contains(d.getDayOfWeek());
            case MONTHLY:
                return monthDays.contains(d.getDayOfMonth()) || (lastDay && d.getDayOfMonth() == d.lengthOfMonth());
            default:
                return true;   // DAILY
        }
    }

    // ------------------------------------------------------------------ 변환

    static String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }

    static int toInt(Object o) {
        if (o instanceof Number) return ((Number) o).intValue();
        try {
            return new BigDecimal(str(o)).intValue();
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    /** HH24:MI (또는 HHMI) → LocalTime, 잘못된 값 null */
    static LocalTime toTime(String s) {
        String v = s.replace(":", "");
        if (!v.matches("\\d{4}")) return null;
        int h = Integer.parseInt(v.substring(0, 2));
        int m = Integer.parseInt(v.substring(2, 4));
        return (h <= 23 && m <= 59) ? LocalTime.of(h, m) : null;
    }

    /** Date · Timestamp · 문자열(yyyyMMddHHmmss, yyyy-MM-dd HH:mm[:ss], yyyyMMdd) → LocalDateTime */
    public static LocalDateTime toDateTime(Object o) {
        if (o == null) return null;
        if (o instanceof Timestamp) return ((Timestamp) o).toLocalDateTime();
        if (o instanceof Date)      return new Timestamp(((Date) o).getTime()).toLocalDateTime();
        if (o instanceof LocalDateTime) return (LocalDateTime) o;

        String v = str(o).replaceAll("[^0-9]", "");
        if (v.isEmpty()) return null;
        if (v.length() == 8)  v += "000000";
        if (v.length() == 12) v += "00";
        if (v.length() > 14)  v = v.substring(0, 14);
        if (v.length() != 14) return null;
        try {
            return LocalDateTime.of(Integer.parseInt(v.substring(0, 4)), Integer.parseInt(v.substring(4, 6)), Integer.parseInt(v.substring(6, 8)),
                                    Integer.parseInt(v.substring(8, 10)), Integer.parseInt(v.substring(10, 12)), Integer.parseInt(v.substring(12, 14)));
        } catch (RuntimeException e) {
            return null;
        }
    }
}
