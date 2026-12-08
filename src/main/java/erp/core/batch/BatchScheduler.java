package erp.core.batch;

import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Collections;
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
 * - 놓친 실행 : 서버가 꺼져 있던 동안 실행했어야 할 배치는 MISFIRE_CD = RUN 이면 시작 후 1회 실행 (SKIP 이면 건너뜀)
 * - 실행 처리 · 이력 기록은 BatchRunner
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * </pre>
 */
@Slf4j
@Service("batchScheduler")
public class BatchScheduler implements SmartLifecycle {

    private static final String NS = "BAT10000M.";

    private static final int DEFAULT_THREAD = 3;
    private static final int MAX_THREAD     = 10;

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

        // 놓친 실행 : 서버가 꺼져 있던 동안 실행했어야 할 시각이 있으면 1회 실행
        if (bMisfire && "RUN".equals(def.get("MISFIRE_CD"))) {
            LocalDateTime dMissed = s.missed(BatchSchedule.toDateTime(def.get("LAST_RUN_DATE")), LocalDateTime.now());
            if (dMissed != null) {
                log.info("## [ BATCH ] 놓친 실행 1회 : {} (예정 {})", sBatchId, dMissed);
                scheduler.execute(() -> batchRunner.run(sBatchId, BatchRunner.RUN_MISFIRE, BatchRunner.BATCH_USER, dMissed));
            }
        }

        BatchTrigger trigger = new BatchTrigger(s);
        ScheduledFuture<?> f = scheduler.schedule(
                () -> batchRunner.run(sBatchId, BatchRunner.RUN_SCHEDULE, BatchRunner.BATCH_USER, trigger.planned()), trigger);

        if (f != null) futures.put(sBatchId, f);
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
