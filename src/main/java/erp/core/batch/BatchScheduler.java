package erp.core.batch;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ScheduledFuture;

import jakarta.annotation.Resource;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.SmartLifecycle;
import org.springframework.scheduling.Trigger;
import org.springframework.scheduling.TriggerContext;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;
import org.springframework.stereotype.Service;

import erp.core.dao.CommonDao;
import erp.core.util.MessageFinder;
import lombok.extern.slf4j.Slf4j;

/**
 * 배치 엔진 : 톰캣 시작 시 사용 중인 배치(sys_batch, use_yn = Y)를 읽어 스케줄 등록, 배치설정 저장 시 다시 등록
 * <pre>
 * - 실행 스레드 : 프로파일 BATCH_THREAD_CNT (1 ~ 10, 기본 3) → 동시에 실행할 수 있는 배치 수
 * - 자동 실행 사용 : batch.enabled (config/env/app-{환경}.properties 또는 톰캣 실행 옵션 -Dbatch.enabled=true)
 *   false 이면 스케줄 등록 안 함 (수동 [즉시 실행]은 가능) → 개발자 PC 들이 같은 DB 로 동시에 자동 실행하지 않게
 * - 시작 시 정리 : 이전 실행 중(R) 상태로 남은 이력은 실패(F, 서버 중지로 중단) 처리
 * - 놓친 실행 : 서버가 꺼져 있던 동안 · 기간 정지 동안 실행했어야 할 회차
 *     MISFIRE_CD = RUN 1회 실행 (마지막 회차), ALL 모두 소급 실행 (오래된 순, 최대 프로파일 BATCH_CATCHUP_MAX 회, 기본 100), SKIP 건너뜀
 * - 감시 (3초마다, 자동 실행 꺼진 톰캣도) : 실행 중지 요청 확인 (이 톰캣에서 실행 중인 것만)
 *   자동 재기동 (30초마다, 자동 실행 사용 톰캣만) : 정지 종료일시가 지난 배치 → 재기동 이력 + 놓친 실행 처리 (여러 톰캣 중 1곳만)
 * - 실행 처리 · 이력 기록은 BatchRunner
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * 2026.12.09  Built1    실행 중지 감시, 기간 정지 · 재기동 (resume), 놓친 실행 모두 소급 (ALL)
 * </pre>
 */
@Slf4j
@Service("batchScheduler")
public class BatchScheduler implements SmartLifecycle {

    private static final String NS = "BAT10000M.";

    private static final int DEFAULT_THREAD = 3;
    private static final int MAX_THREAD     = 10;

    // 놓친 실행 모두 소급 : 최대 회수 (프로파일 BATCH_CATCHUP_MAX)
    private static final int DEFAULT_CATCHUP = 100;

    // 감시 주기 (실행 중지 3초, 자동 재기동 30초 = 10번에 1번)
    private static final long WATCH_MS    = 3000L;
    private static final int  RESUME_TICK = 10;

    @Resource(name = "commonDao")
    private CommonDao commonDao;

    @Resource(name = "batchRunner")
    private BatchRunner batchRunner;

    // 자동 실행 사용 여부 (없으면 true)
    @Value("${batch.enabled:true}")
    private boolean enabled;

    private ThreadPoolTaskScheduler scheduler;

    // 배치ID → 등록한 스케줄
    private final Map<String, ScheduledFuture<?>> futures = new ConcurrentHashMap<>();

    private volatile boolean running = false;

    // 감시 횟수 (자동 재기동 확인 주기)
    private int watchTick = 0;

    // ------------------------------------------------------------------ 시작 · 중지 (SmartLifecycle)

    @Override
    public void start() {

        scheduler = new ThreadPoolTaskScheduler();
        scheduler.setPoolSize(threadCnt());
        scheduler.setThreadNamePrefix("bes-batch-");
        scheduler.setWaitForTasksToCompleteOnShutdown(false);
        scheduler.setRemoveOnCancelPolicy(true);
        scheduler.initialize();
        running = true;

        try {
            // 이전 실행 중으로 남은 이력 정리 (서버가 실행 중에 꺼진 경우)
            // 2026-12-08 : 제한 시간(+10분)이 지난 것만 정리 → 다른 PC 톰캣에서 지금 실행 중인 배치는 건드리지 않음
            int nCnt = commonDao.update(NS + "updateRunAbort", Collections.emptyMap());
            commonDao.update(NS + "updateBatchAbort", Collections.emptyMap());
            if (nCnt > 0) log.warn("## [ BATCH ] 제한 시간이 지난 실행 중 이력 {}건 실패 처리 (실행하던 서버 중지 등)", nCnt);

            // 감시 : 실행 중지 요청 (모든 톰캣) · 자동 재기동 (자동 실행 사용 톰캣)
            scheduler.scheduleWithFixedDelay(this::watch, Duration.ofMillis(WATCH_MS));

            if (!enabled) {
                log.info("## [ BATCH ] 자동 실행 사용 안 함 (batch.enabled=false) : 수동 실행만 가능");
                return;
            }

            List<Map<String, Object>> list = commonDao.selectList(NS + "selectUseBatchList", Collections.emptyMap());
            for (Map<String, Object> def : list) {
                schedule(def, true);
            }
            log.info("## [ BATCH ] 배치 엔진 시작 : 스케줄 {}건, 스레드 {}개", futures.size(), scheduler.getPoolSize());

        } catch (Exception e) {
            // 배치 테이블이 아직 없거나 DB 오류여도 톰캣 기동은 계속
            log.error("## [ BATCH ] 배치 엔진 시작 오류 (배치 테이블 · DB 확인)", e);
        }
    }

    @Override
    public void stop() {
        running = false;
        futures.values().forEach(f -> f.cancel(false));
        futures.clear();
        if (scheduler != null) scheduler.shutdown();
        log.info("## [ BATCH ] 배치 엔진 중지");
    }

    @Override
    public boolean isRunning() {
        return running;
    }

    /** 다른 빈(DB · 매퍼)이 모두 준비된 뒤 마지막에 시작 */
    @Override
    public int getPhase() {
        return Integer.MAX_VALUE;
    }

    // ------------------------------------------------------------------ 화면에서 사용

    /** 자동 실행 사용 여부 */
    public boolean isEnabled() {
        return enabled;
    }

    /** 배치 저장 후 다시 등록 (삭제 · 사용 해제면 등록 해제) */
    public void reschedule(String sBatchId) {

        cancel(sBatchId);
        if (!enabled || !running) return;

        Map<String, Object> def = commonDao.selectOne(NS + "selectBatch", Collections.singletonMap("BATCH_ID", sBatchId));
        if (def != null) schedule(def, false);
    }

    /** 등록 해제 */
    public void cancel(String sBatchId) {
        ScheduledFuture<?> f = futures.remove(sBatchId);
        if (f != null) f.cancel(false);
    }

    /**
     * 즉시 실행 (수동) : 별도 스레드에서 실행하고 바로 돌아감 (결과는 실행 이력에서 확인)
     * @throws IllegalArgumentException 이미 실행 중 (JM-ALT-10350)
     */
    public void runNow(String sBatchId, String sUserId) {

        Integer nRunning = commonDao.selectOne(NS + "selectRunningCnt", Collections.singletonMap("BATCH_ID", sBatchId));
        if (nRunning != null && nRunning > 0) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10350", sBatchId));   // {1} 배치가 이미 실행 중입니다.
        }
        scheduler.execute(() -> batchRunner.run(sBatchId, BatchRunner.RUN_MANUAL, sUserId, LocalDateTime.now()));
    }

    /**
     * 재기동 : 기간 정지 해제 → 재기동(Z) 이력 → 정지 동안 놓친 회차를 놓친 실행 설정대로 처리
     * - 화면 [재기동] (사용자) · 정지 종료일시 지남 (자동, BATCH)
     * - 여러 톰캣이 같은 배치를 재기동하지 않게 정지 값을 지운 톰캣만 처리
     * @return true : 재기동함
     */
    public boolean resume(String sBatchId, String sUserId) {

        Map<String, Object> def = commonDao.selectOne(NS + "selectBatch", Collections.singletonMap("BATCH_ID", sBatchId));
        if (def == null || def.get("PAUSE_START_DATE") == null) return false;

        LocalDateTime dPause = BatchSchedule.toDateTime(def.get("PAUSE_START_DATE"));
        LocalDateTime dEnd   = BatchSchedule.toDateTime(def.get("PAUSE_END_DATE"));
        LocalDateTime dNow   = LocalDateTime.now();

        Map<String, Object> claim = new HashMap<>();
        claim.put("BATCH_ID",         sBatchId);
        claim.put("PAUSE_START_DATE", def.get("PAUSE_START_DATE"));
        claim.put("USER_ID",          sUserId);
        if (commonDao.update(NS + "updateResume", claim) == 0) return false;   // 다른 톰캣 · 다른 사용자가 먼저 재기동

        // 정지 동안 놓친 회차 : 정지 시작(또는 마지막 실행) 이후 ~ 지금 (정지 종료가 지나 자동 재기동이면 종료일시까지)
        LocalDateTime dTo   = (dEnd != null && dEnd.isBefore(dNow)) ? dEnd : dNow;
        LocalDateTime dLast = BatchSchedule.toDateTime(def.get("LAST_RUN_DATE"));
        LocalDateTime dFrom = (dLast != null && dLast.isAfter(dPause)) ? dLast : dPause.minusSeconds(1);

        String sMsg = "재기동 (정지 " + view(dPause) + " ~ " + view(dNow) + (BatchRunner.BATCH_USER.equals(sUserId) ? ", 정지 종료일시 지남" : "") + ")";
        String sCatch = "";

        def.put("PAUSE_START_DATE", null);
        def.put("PAUSE_END_DATE",   null);
        try {
            BatchSchedule s = BatchSchedule.of(def);
            if ("Y".equals(def.get("USE_YN"))) {
                sCatch = catchUp(def, s, dFrom, dTo, sUserId, "dry");
                if (!sCatch.isEmpty()) sMsg += " · " + sCatch;
            }
            batchRunner.recordEvent(def, BatchRunner.RUN_RESUME, BatchRunner.ST_RESUME, sUserId, sMsg);
            if ("Y".equals(def.get("USE_YN"))) catchUp(def, s, dFrom, dTo, sUserId, null);
        } catch (IllegalArgumentException e) {
            batchRunner.recordEvent(def, BatchRunner.RUN_RESUME, BatchRunner.ST_RESUME, sUserId, sMsg);
        }

        // 이 톰캣의 스케줄 다시 등록 (자동 실행 사용 시)
        reschedule(sBatchId);
        return true;
    }

    /** 스케줄 등록 여부 */
    public boolean isScheduled(String sBatchId) {
        ScheduledFuture<?> f = futures.get(sBatchId);
        return f != null && !f.isDone();
    }

    // ------------------------------------------------------------------ 내부

    /** 배치 1건 스케줄 등록 (bMisfire : 시작 시 놓친 실행 확인) */
    private void schedule(Map<String, Object> def, boolean bMisfire) {

        String sBatchId = BatchSchedule.str(def.get("BATCH_ID"));
        if (!"Y".equals(def.get("USE_YN"))) return;

        BatchSchedule s;
        try {
            s = BatchSchedule.of(def);
        } catch (IllegalArgumentException e) {
            log.warn("## [ BATCH ] 스케줄 값 오류로 등록 안 함 : {} ({})", sBatchId, e.getMessage());
            return;
        }

        // 놓친 실행 : 서버가 꺼져 있던 동안 실행했어야 할 회차 (정지 기간 회차는 재기동할 때 처리)
        if (bMisfire) {
            LocalDateTime dFrom = BatchSchedule.toDateTime(def.get("LAST_RUN_DATE"));
            catchUp(def, s, dFrom, LocalDateTime.now(), BatchRunner.BATCH_USER, null);
        }

        BatchTrigger trigger = new BatchTrigger(s);
        ScheduledFuture<?> f = scheduler.schedule(
                () -> batchRunner.run(sBatchId, BatchRunner.RUN_SCHEDULE, BatchRunner.BATCH_USER, trigger.planned()), trigger);

        if (f != null) futures.put(sBatchId, f);
    }

    /**
     * 놓친 회차 처리 (MISFIRE_CD : RUN 마지막 1회 · ALL 모두 오래된 순 최대 n회 · SKIP 건너뜀)
     * - 정지 기간 안의 회차는 제외 (재기동할 때 처리)
     * @param sMode "dry" : 실행하지 않고 처리 내용 문구만 (재기동 이력 메시지)
     * @return 처리 내용 문구 (놓친 회차 없으면 "")
     */
    private String catchUp(Map<String, Object> def, BatchSchedule s, LocalDateTime dFrom, LocalDateTime dTo, String sUserId, String sMode) {

        String sBatchId = BatchSchedule.str(def.get("BATCH_ID"));
        String sMisfire = BatchSchedule.str(def.get("MISFIRE_CD"));
        int    nMax     = catchUpMax();

        List<LocalDateTime> all = new ArrayList<>();
        for (LocalDateTime t : s.between(dFrom, dTo, 100000)) {
            if (!BatchRunner.isPaused(def, t)) all.add(t);
        }
        if (all.isEmpty()) return "";

        boolean bDry = "dry".equals(sMode);
        List<LocalDateTime> runList = new ArrayList<>();
        String sText;

        if ("SKIP".equals(sMisfire)) {
            sText = "놓친 " + all.size() + "회 건너뜀";
        } else if ("ALL".equals(sMisfire)) {
            runList.addAll(all.subList(0, Math.min(all.size(), nMax)));
            sText = "놓친 " + all.size() + "회 소급 실행" + (all.size() > nMax ? " (최대 " + nMax + "회, " + (all.size() - nMax) + "회 건너뜀)" : "");
        } else {
            runList.add(all.get(all.size() - 1));
            sText = "놓친 " + all.size() + "회 중 마지막 1회 실행";
        }
        if (bDry) return sText;

        log.info("## [ BATCH ] {} : {}", sBatchId, sText);

        // 한도를 넘어 건너뛴 회차 : 이력 1줄
        if ("ALL".equals(sMisfire) && all.size() > nMax) {
            batchRunner.recordEvent(def, BatchRunner.RUN_MISFIRE, BatchRunner.ST_SKIP, sUserId,
                    "놓친 " + all.size() + "회 중 최대 " + nMax + "회만 소급 실행, " + (all.size() - nMax) + "회 건너뜀 (프로파일 BATCH_CATCHUP_MAX)");
        }
        if (!runList.isEmpty()) {
            String sUser = (sUserId == null || sUserId.isEmpty()) ? BatchRunner.BATCH_USER : sUserId;
            scheduler.execute(() -> batchRunner.catchUp(sBatchId, runList, sUser));
        }
        return sText;
    }

    /**
     * 감시 (3초마다) : 실행 중지 요청 확인, 30초마다 자동 재기동
     */
    private void watch() {
        try {
            // 1. 실행 중지 요청 (이 톰캣에서 실행 중인 것만)
            if (!batchRunner.runningIds().isEmpty()) {
                Map<String, Object> p = new HashMap<>();
                p.put("RUN_ID_LIST", new ArrayList<>(batchRunner.runningIds()));
                List<Map<String, Object>> list = commonDao.selectList(NS + "selectStopReqList", p);
                for (Map<String, Object> m : list) {
                    batchRunner.stopLocal(((Number) m.get("RUN_ID")).longValue(), BatchSchedule.str(m.get("STOP_BY")));
                }
            }

            // 2. 자동 재기동 : 정지 종료일시가 지난 배치 (자동 실행 사용 톰캣만)
            if (enabled && ++watchTick >= RESUME_TICK) {
                watchTick = 0;
                List<Map<String, Object>> due = commonDao.selectList(NS + "selectResumeDueList", Collections.emptyMap());
                for (Map<String, Object> m : due) {
                    resume(BatchSchedule.str(m.get("BATCH_ID")), BatchRunner.BATCH_USER);
                }
            }
        } catch (Exception e) {
            log.warn("## [ BATCH ] 감시 오류", e);
        }
    }

    /** 놓친 실행 모두 소급 최대 회수 (프로파일 BATCH_CATCHUP_MAX, 1 ~ 1000, 기본 100) */
    private int catchUpMax() {
        try {
            String v = commonDao.selectOne(NS + "selectProfileValue", Collections.singletonMap("PROFILE_CD", "BATCH_CATCHUP_MAX"));
            int n = Integer.parseInt(String.valueOf(v).trim());
            return (n >= 1 && n <= 1000) ? n : DEFAULT_CATCHUP;
        } catch (Exception e) {
            return DEFAULT_CATCHUP;
        }
    }

    private static String view(LocalDateTime d) {
        return d == null ? "" : d.withNano(0).toString().replace('T', ' ').substring(0, 16);
    }

    /** 실행 스레드 수 (프로파일 BATCH_THREAD_CNT) */
    private int threadCnt() {
        try {
            String v = commonDao.selectOne(NS + "selectProfileValue", Collections.singletonMap("PROFILE_CD", "BATCH_THREAD_CNT"));
            int n = Integer.parseInt(String.valueOf(v).trim());
            return (n >= 1 && n <= MAX_THREAD) ? n : DEFAULT_THREAD;
        } catch (Exception e) {
            return DEFAULT_THREAD;
        }
    }

    /**
     * 스프링 스케줄러 Trigger : 다음 실행 시각 = BatchSchedule.next (실행이 끝난 뒤 다음 시각 계산 → 같은 배치가 겹쳐 실행되지 않음)
     */
    private static final class BatchTrigger implements Trigger {

        private final BatchSchedule schedule;
        private volatile LocalDateTime planned;

        BatchTrigger(BatchSchedule schedule) {
            this.schedule = schedule;
        }

        /** 지금 실행 중인 예정 시각 (실행 권한 확보 기준) */
        LocalDateTime planned() {
            return planned != null ? planned : LocalDateTime.now();
        }

        @Override
        public Instant nextExecution(TriggerContext ctx) {
            Instant last = ctx.lastScheduledExecution();
            LocalDateTime base = (last == null) ? LocalDateTime.now() : LocalDateTime.ofInstant(last, ZoneId.systemDefault());

            // 실행이 늦게 끝나 다음 예정 시각이 이미 지났으면 지금 이후로 (밀린 실행을 연달아 하지 않음)
            LocalDateTime now = LocalDateTime.now();
            if (base.isBefore(now.minusSeconds(1)) && last != null) base = now;

            LocalDateTime n = schedule.next(base);
            planned = n;
            return n == null ? null : n.atZone(ZoneId.systemDefault()).toInstant();
        }
    }
}
