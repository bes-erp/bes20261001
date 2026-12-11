package erp.core.batch;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLTimeoutException;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Set;
import java.util.Map;
import java.util.concurrent.CancellationException;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import java.util.regex.Pattern;

import javax.sql.DataSource;

import jakarta.annotation.PreDestroy;
import jakarta.annotation.Resource;

import org.springframework.beans.BeansException;
import org.springframework.context.ApplicationContext;
import org.springframework.context.ApplicationContextAware;
import org.springframework.stereotype.Service;

import erp.core.dao.CommonDao;
import erp.core.log.LogDetail;
import erp.core.log.service.LOG10000MService;
import erp.core.util.MessageFinder;
import lombok.extern.slf4j.Slf4j;

/**
 * 배치 실행 : 배치 1건 실행 + 실행 이력(sys_batch_run) · 로그(sys_log, 로그구분 BATCH) 기록
 * <pre>
 * 실행 순서
 *   1) 스케줄 실행은 실행 권한 확보 : sys_batch.last_run_date 를 이번 실행 시각으로 바꾼 서버만 실행 (같은 DB 를 쓰는 서버가 여러 대여도 1번만)
 *   2) 같은 배치가 실행 중(R)이면 건너뜀(K) 기록
 *   3) 실행 이력 R(실행중) 등록 → 실행 → S(성공) · F(실패) 로 변경, sys_log 1건 기록 (로그정보조회 SYS12010M)
 * 실행 유형
 *   PROC : 스키마.패키지.프로시저 형식만 허용 (임의 PL/SQL 실행 금지)
 *          표준 형식 (p_param in varchar2, o_cnt out number, o_msg out varchar2) → 없으면 파라미터 없는 프로시저로 호출
 *   JAVA : BatchJob 을 구현한 스프링 빈 이름만 허용
 * 제한 시간 : PROC 는 문장 제한 시간(setQueryTimeout), JAVA 는 지정 시간 후 중단 요청 → 실패 처리
 * 실행 중지 : 화면 [실행 중지] → sys_batch_run.stop_req_yn = Y → 실행 중인 톰캣의 BatchScheduler 가 확인 후 stopLocal
 *             PROC 는 문장 취소(cancel), JAVA 는 중단 요청(interrupt) → 정지(X) 기록
 * 기간 정지 : 정지 기간(pause_start_date ~ pause_end_date) 안의 스케줄 · 놓친 실행은 하지 않음 (수동 실행은 가능)
 * 이력 · 로그는 문장마다 바로 반영 (배치 작업의 commit · rollback 과 무관)
 * 실행 로그 (로그 상세 sys_log_detail, 로그정보조회 [실행 로그] 탭)
 *   - 로그ID 를 먼저 받아 실행 로그를 묶고, 끝나면 그 ID 로 로그(sys_log) 저장
 *   - 엔진 : 호출 대상 · 매개변수, 결과(건수 · 메시지) 또는 오류를 자동 기록
 *   - PROC : 실행 전 bsys.sys_log_pkg.set_log_p(로그ID) → 프로시저 안 info_p · debug_p ... 가 이 로그에 저장, 끝나면 clear_log_p
 *   - JAVA : Job 스레드에서 LogDetail.begin → Job 안 LogDetail.info · debug ... 를 모아 저장
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * 2026.12.09  Built1    실행 중지 (정지 X), 기간 정지 · 재기동 이력 (recordEvent), 놓친 실행 여러 회 차례로 (catchUp)
 * 2026.12.09  Built1    실행 로그 (호출 · 매개변수 · 결과 자동, PL/SQL sys_log_pkg · 자바 LogDetail 연결)
 * 2026.12.09  Built1    엔진 실행 로그 시각을 DB 시각으로 (톰캣 · DB 시계 차이로 실행 완료가 프로시저 로그보다 위에 보임)
 * 2026.12.11  Built1    실행 로그 문구 "프로시저 호출" → "PL/SQL 호출"
 * </pre>
 */
@Slf4j
@Service("batchRunner")
public class BatchRunner implements ApplicationContextAware {

    // SQL 네임스페이스 (core/batch/BAT10000MMapperSQL.xml)
    private static final String NS = "BAT10000M.";

    // 실행 구분 · 상태
    public static final String RUN_SCHEDULE = "SCHEDULE";
    public static final String RUN_MANUAL   = "MANUAL";
    public static final String RUN_MISFIRE  = "MISFIRE";
    public static final String RUN_PAUSE    = "PAUSE";
    public static final String RUN_RESUME   = "RESUME";

    public static final String ST_RUN  = "R";
    public static final String ST_OK   = "S";
    public static final String ST_FAIL = "F";
    public static final String ST_SKIP = "K";
    public static final String ST_STOP = "X";      // 정지 (실행 중지 · 기간 정지)
    public static final String ST_RESUME = "Z";    // 재기동

    // 자동 실행 사용자ID
    public static final String BATCH_USER = "BATCH";

    // PL/SQL 실행 대상 : 스키마.패키지.프로시저 또는 패키지.프로시저 (영문 · 숫자 · _ $ #)
    private static final Pattern PROC_PATTERN = Pattern.compile("^[A-Za-z][A-Za-z0-9_$#]{0,29}(\\.[A-Za-z][A-Za-z0-9_$#]{0,29}){1,2}$");

    // 자바 Job 이름 (스프링 빈 이름)
    private static final Pattern JAVA_PATTERN = Pattern.compile("^[A-Za-z][A-Za-z0-9_]{0,99}$");

    // 실행 로그 호출 위치 (엔진이 남기는 줄)
    private static final String ENGINE = "BatchRunner";

    // PL/SQL 실행 로그 연결 · 해제 (같은 연결(세션)에서 프로시저 실행 전 · 후)
    private static final String SQL_SET_LOG   = "{call bsys.sys_log_pkg.set_log_p(?)}";
    private static final String SQL_CLEAR_LOG = "{call bsys.sys_log_pkg.clear_log_p}";

    // 오라클 : 프로시저 인자 수 · 형식이 맞지 않음 (PLS-00306 은 ORA-06550 으로 전달)
    private static final int ORA_WRONG_CALL = 6550;

    @Resource(name = "commonDao")
    private CommonDao commonDao;

    @Resource(name = "dataSource")
    private DataSource dataSource;

    @Resource(name = "LOG10000MService")
    private LOG10000MService logService;

    private ApplicationContext applicationContext;

    // 자바 Job 실행 (제한 시간 확인용)
    private final ExecutorService javaPool = Executors.newCachedThreadPool(r -> {
        Thread t = new Thread(r, "bes-batch-java");
        t.setDaemon(true);
        return t;
    });

    // 이 톰캣에서 실행 중인 실행ID → 중지 방법 (PROC : 문장 취소, JAVA : 중단 요청)
    private final Map<Long, Runnable> runningMap = new ConcurrentHashMap<>();

    // 중지 요청을 받은 실행ID → 중지한 사용자
    private final Map<Long, String> stopMap = new ConcurrentHashMap<>();

    @Override
    public void setApplicationContext(ApplicationContext ctx) throws BeansException {
        this.applicationContext = ctx;
    }

    @PreDestroy
    public void destroy() {
        javaPool.shutdownNow();
    }

    /**
     * 배치 1건 실행 (스케줄 · 수동 · 놓친 실행 공용)
     * @param sBatchId 배치ID
     * @param sRunType SCHEDULE · MANUAL · MISFIRE
     * @param sUserId  실행 사용자 (자동 : BATCH)
     * @param dFire    예정 실행 시각 (스케줄 · 놓친 실행 : 실행 권한 확보 기준, 수동 : 지금)
     */
    public void run(String sBatchId, String sRunType, String sUserId, LocalDateTime dFire) {

        try {
            Map<String, Object> def = commonDao.selectOne(NS + "selectBatch", Collections.singletonMap("BATCH_ID", sBatchId));
            if (def == null) {
                log.warn("## [ BATCH ] 배치 없음 (삭제됨) : {}", sBatchId);
                return;
            }

            boolean bManual = RUN_MANUAL.equals(sRunType);
            if (!bManual && !"Y".equals(def.get("USE_YN"))) return;

            // 기간 정지 : 정지 기간 안의 스케줄 · 놓친 실행은 하지 않음 (재기동할 때 놓친 실행 설정대로 처리)
            if (!bManual && isPaused(def, dFire)) {
                log.info("## [ BATCH ] 정지 기간이라 실행 안 함 : {} ({})", sBatchId, dFire);
                return;
            }

            // 1. 실행 권한 확보 (스케줄 · 놓친 실행 : 같은 실행 시각을 다른 서버가 먼저 가져가면 실행하지 않음)
            Map<String, Object> claim = new HashMap<>();
            claim.put("BATCH_ID",  sBatchId);
            claim.put("FIRE_DATE", Timestamp.valueOf(dFire.withNano(0)));
            claim.put("MANUAL_YN", bManual ? "Y" : "N");
            if (commonDao.update(NS + "updateClaim", claim) == 0) {
                log.info("## [ BATCH ] 다른 서버가 실행 : {} ({})", sBatchId, dFire);
                return;
            }

            // 2. 실행 중이면 건너뜀
            Integer nRunning = commonDao.selectOne(NS + "selectRunningCnt", Collections.singletonMap("BATCH_ID", sBatchId));
            if (nRunning != null && nRunning > 0) {
                Map<String, Object> skip = newRun(def, sRunType, sUserId, ST_SKIP);
                skip.put("RESULT_MSG", "이전 실행이 끝나지 않아 건너뜀");
                commonDao.insert(NS + "insertRun", skip);
                commonDao.update(NS + "updateRunEnd", skip);
                log.info("## [ BATCH ] 실행 중이라 건너뜀 : {}", sBatchId);
                return;
            }

            execute(def, sRunType, sUserId);

        } catch (Exception e) {
            // 이력 기록 자체가 실패한 경우 (DB 연결 등) : 서버 로그만
            log.error("## [ BATCH ] 실행 처리 오류 : {}", sBatchId, e);
        }
    }

    /** 실행 이력 R 등록 → 실행 → 결과 기록 */
    private void execute(Map<String, Object> def, String sRunType, String sUserId) {

        String sBatchId = str(def.get("BATCH_ID"));
        Map<String, Object> run = newRun(def, sRunType, sUserId, ST_RUN);

        commonDao.insert(NS + "insertRun", run);   // RUN_ID : selectKey
        commonDao.update(NS + "updateBatchStatus", status(sBatchId, ST_RUN));

        long nStart = System.currentTimeMillis();
        int  nTimeout = toInt(def.get("TIMEOUT_MIN"));
        Long nRunId   = toLong(run.get("RUN_ID"));
        Long nLogId   = newLogId();
        boolean bJava = "JAVA".equals(def.get("BATCH_TYPE_CD"));
        String sTarget = str(def.get("EXEC_TARGET"));
        String sParam  = str(def.get("EXEC_PARAM"));

        // 실행 로그 : 호출 대상 · 매개변수
        List<Map<String, Object>> lines = new ArrayList<>();
        lines.add(engineLine(LogDetail.INFO, ENGINE, (bJava ? "자바 Job 호출 : " : "PL/SQL 호출 : ") + sTarget,
                  LogDetail.kv("배치", sBatchId, "실행구분", runTypeName(sRunType), "실행자", run.get("RUN_USER"), "실행ID", nRunId,
                               "제한 시간(분)", nTimeout, bJava ? "params" : "p_param", sParam.isEmpty() ? "(없음)" : sParam)));
        saveLines(nLogId, lines);

        String sStatus;
        try {
            BatchResult r = bJava
                          ? runJava(nRunId, nLogId, sTarget, parseParam(sParam), nTimeout)
                          : runProc(nRunId, nLogId, sTarget, sParam, nTimeout);

            sStatus = ST_OK;
            run.put("PROCESS_CNT", r == null ? null : r.getProcessCnt());
            run.put("RESULT_MSG",  r == null ? null : cut(r.getMessage(), 4000));

        } catch (Throwable e) {
            sStatus = null;
            if (nRunId != null && stopMap.containsKey(nRunId)) {
                // 실행 중지 요청으로 멈춤
                sStatus = ST_STOP;
                run.put("RESULT_MSG", "실행 중지 (" + stopMap.get(nRunId) + ")");
            } else if (e instanceof TimeoutException || e instanceof SQLTimeoutException) {
                sStatus = ST_FAIL;
                run.put("ERROR_MSG", "제한 시간(" + nTimeout + "분) 초과로 중단");
            } else {
                sStatus = ST_FAIL;
                Throwable c = (e instanceof java.util.concurrent.ExecutionException && e.getCause() != null) ? e.getCause() : e;
                boolean bTimeout = (c instanceof SQLException) && ((SQLException) c).getErrorCode() == 1013;   // ORA-01013 : 제한 시간으로 취소
                run.put("ERROR_MSG", bTimeout ? "제한 시간(" + nTimeout + "분) 초과로 중단"
                                              : cut(c.getMessage() == null ? c.getClass().getName() : c.getMessage(), 4000));
                log.warn("## [ BATCH ] 실패 : {} - {}", sBatchId, run.get("ERROR_MSG"));
            }
        } finally {
            if (nRunId != null) runningMap.remove(nRunId);
        }
        if (nRunId != null) stopMap.remove(nRunId);

        long nElapsed = System.currentTimeMillis() - nStart;

        // 실행 로그 : 결과
        lines = new ArrayList<>();
        if (ST_OK.equals(sStatus)) {
            lines.add(engineLine(LogDetail.INFO, ENGINE, "실행 완료 (" + nElapsed + "ms)",
                      LogDetail.kv("처리 건수", run.get("PROCESS_CNT"), "결과 메시지", run.get("RESULT_MSG"))));
        } else if (ST_STOP.equals(sStatus)) {
            lines.add(engineLine(LogDetail.WARN, ENGINE, "실행 중지 (" + nElapsed + "ms)", run.get("RESULT_MSG")));
        } else {
            lines.add(engineLine(LogDetail.ERROR, ENGINE, "실행 실패 (" + nElapsed + "ms)", run.get("ERROR_MSG")));
        }
        saveLines(nLogId, lines);

        run.put("STATUS_CD",  sStatus);
        run.put("ELAPSED_MS", nElapsed);
        commonDao.update(NS + "updateRunEnd", run);
        commonDao.update(NS + "updateBatchStatus", status(sBatchId, sStatus));

        // 로그정보조회(SYS12010M) : 로그구분 BATCH
        Map<String, Object> lg = new HashMap<>();
        lg.put("LOG_ID",      nLogId);   // 실행 로그와 같은 로그ID (null 이면 새로 받음)
        lg.put("USER_ID",     run.get("RUN_USER"));
        lg.put("PROGRAM_ID",  sBatchId);
        lg.put("METHOD_NM",   cut(str(def.get("EXEC_TARGET")), 200));
        lg.put("RUN_ID",      run.get("RUN_ID"));
        lg.put("ELAPSED_MS",  nElapsed);
        lg.put("RESULT_CD",   ST_STOP.equals(sStatus) ? ST_FAIL : sStatus);   // 로그정보조회는 성공 · 실패만 (정지는 실패 + 메시지)
        lg.put("ERROR_MSG",   ST_STOP.equals(sStatus) ? run.get("RESULT_MSG") : run.get("ERROR_MSG"));
        lg.put("PROCESS_CNT", run.get("PROCESS_CNT"));
        lg.put("REMARK",      cut("[" + runTypeName(sRunType) + "] " + str(run.get("RESULT_MSG")), 4000));
        try {
            commonDao.insert(NS + "insertBatchLog", lg);
        } catch (Exception e) {
            log.warn("## [ BATCH ] 로그 기록 실패 : {}", sBatchId, e);
        }

        log.info("## [ BATCH ] {} {} : {} ({}ms, {}건)", sBatchId, runTypeName(sRunType), sStatus, nElapsed, run.get("PROCESS_CNT"));
    }

    /**
     * PL/SQL 프로시저 실행 : 표준 형식 (p_param, o_cnt, o_msg) → 인자가 맞지 않으면 파라미터 없이 호출
     */
    private BatchResult runProc(Long nRunId, Long nLogId, String sTarget, String sParam, int nTimeoutMin) throws SQLException {

        checkTarget("PROC", sTarget);

        try (Connection con = dataSource.getConnection()) {
            con.setAutoCommit(true);
            setProcLog(con, nLogId);   // 프로시저 안 sys_log_pkg.info_p ... → 이 실행 로그
            try {
                return callProc(con, nRunId, sTarget, sParam, nTimeoutMin);
            } finally {
                setProcLog(con, null);   // 연결은 다른 곳에서 다시 쓰므로 반드시 해제
            }
        }
    }

    /** 프로시저 호출 (같은 연결) */
    private BatchResult callProc(Connection con, Long nRunId, String sTarget, String sParam, int nTimeoutMin) throws SQLException {
        try (CallableStatement cs = con.prepareCall("{call " + sTarget + "(?, ?, ?)}")) {
            watch(nRunId, cs);
            cs.setString(1, sParam.isEmpty() ? null : sParam);
            cs.registerOutParameter(2, Types.NUMERIC);
            cs.registerOutParameter(3, Types.VARCHAR);
            if (nTimeoutMin > 0) cs.setQueryTimeout(nTimeoutMin * 60);
            cs.execute();

            long nCnt = cs.getBigDecimal(2) == null ? 0 : cs.getBigDecimal(2).longValue();
            return BatchResult.of(nCnt, cs.getString(3));

        } catch (SQLException e) {
            if (e.getErrorCode() != ORA_WRONG_CALL || stopMap.containsKey(nRunId)) throw e;
        }

        // 파라미터 없는 프로시저
        try (CallableStatement cs = con.prepareCall("{call " + sTarget + "}")) {
            watch(nRunId, cs);
            if (nTimeoutMin > 0) cs.setQueryTimeout(nTimeoutMin * 60);
            cs.execute();
            return BatchResult.of(0, null);
        }
    }

    /**
     * 자바 Job 실행 (BatchJob 빈), 제한 시간이 있으면 지난 뒤 중단 요청
     */
    private BatchResult runJava(Long nRunId, Long nLogId, String sTarget, Map<String, String> params, int nTimeoutMin) throws Exception {

        BatchJob job = findJob(sTarget);

        // 실행 중지 · 제한 시간 : 별도 스레드에서 실행하고 중단 요청(interrupt) 가능하게
        // 실행 로그 : Job 스레드에서 LogDetail 로 남긴 줄을 모아 이 실행 로그에 저장
        Future<BatchResult> f = javaPool.submit(() -> {
            LogDetail.end();   // 스레드 재사용 : 이전 내용 비움
            LogDetail.begin();
            try {
                return job.execute(params);
            } finally {
                saveLines(nLogId, LogDetail.end());
            }
        });
        if (nRunId != null) runningMap.put(nRunId, () -> f.cancel(true));
        try {
            return nTimeoutMin > 0 ? f.get(nTimeoutMin, TimeUnit.MINUTES) : f.get();
        } catch (TimeoutException e) {
            f.cancel(true);
            throw e;
        } catch (CancellationException e) {
            throw new IllegalStateException("실행 중지");
        }
    }

    /** 새 로그ID (실패하면 null → 실행 로그 없이 로그만 저장) */
    private Long newLogId() {
        try {
            return logService.nextLogId();
        } catch (Exception e) {
            log.warn("## [ BATCH ] 로그ID 받기 실패 : {}", e.getMessage());
            return null;
        }
    }

    /**
     * 엔진이 남기는 실행 로그 1줄 : 바로 저장하므로 기록 시각은 DB 시각 (LOG_DATE 비움 → systimestamp)
     * (톰캣 PC 와 DB 서버 시계가 달라 PL/SQL 줄과 시각 · 순서가 어긋나지 않게)
     */
    private static Map<String, Object> engineLine(String sLevel, String sCaller, String sMsg, Object oParam) {
        Map<String, Object> m = LogDetail.line(sLevel, sCaller, sMsg, oParam);
        m.remove("LOG_DATE");
        return m;
    }

    /** 실행 로그 저장 (오류는 무시) */
    private void saveLines(Long nLogId, List<Map<String, Object>> lines) {
        if (nLogId == null || lines == null || lines.isEmpty()) return;
        try {
            logService.insertDetails(nLogId, lines);
        } catch (Exception e) {
            log.warn("## [ BATCH ] 실행 로그 저장 실패 : {}", e.getMessage());
        }
    }

    /** PL/SQL 실행 로그 연결 · 해제 (sys_log_pkg 가 없거나 오류여도 배치는 계속) */
    private void setProcLog(Connection con, Long nLogId) {
        try (CallableStatement cs = con.prepareCall(nLogId == null ? SQL_CLEAR_LOG : SQL_SET_LOG)) {
            if (nLogId != null) cs.setLong(1, nLogId);
            cs.execute();
        } catch (SQLException e) {
            log.warn("## [ BATCH ] 실행 로그 {} 실패 (sys_log_pkg 컴파일 확인) : {}", nLogId == null ? "해제" : "연결", e.getMessage());
        }
    }

    /** PL/SQL 문장 취소 등록 (실행 중지) */
    private void watch(Long nRunId, CallableStatement cs) {
        if (nRunId == null) return;
        runningMap.put(nRunId, () -> {
            try {
                cs.cancel();
            } catch (SQLException e) {
                log.warn("## [ BATCH ] 문장 취소 실패 : {}", nRunId, e);
            }
        });
    }

    // ------------------------------------------------------------------ 실행 중지 · 기간 정지 · 재기동

    /** 이 톰캣에서 실행 중인 실행ID */
    public Set<Long> runningIds() {
        return runningMap.keySet();
    }

    /**
     * 실행 중지 : 이 톰캣에서 실행 중이면 취소 요청 → 정지(X) 기록 (실행 스레드에서)
     * @return true : 이 톰캣에서 실행 중이라 중지 요청함
     */
    public boolean stopLocal(Long nRunId, String sStopBy) {
        Runnable r = runningMap.get(nRunId);
        if (r == null) return false;
        stopMap.put(nRunId, (sStopBy == null || sStopBy.isEmpty()) ? BATCH_USER : sStopBy);
        r.run();
        log.info("## [ BATCH ] 실행 중지 요청 : 실행ID {} ({})", nRunId, sStopBy);
        return true;
    }

    /** 기간 정지 중인지 (dAt 이 정지 시작 ~ 종료 안, 종료 없으면 재기동할 때까지) */
    public static boolean isPaused(Map<String, Object> def, LocalDateTime dAt) {
        LocalDateTime dFrom = BatchSchedule.toDateTime(def.get("PAUSE_START_DATE"));
        if (dFrom == null || dAt == null || dAt.isBefore(dFrom)) return false;
        LocalDateTime dTo = BatchSchedule.toDateTime(def.get("PAUSE_END_DATE"));
        return dTo == null || dAt.isBefore(dTo);
    }

    /**
     * 이력 1건 바로 기록 (기간 정지 · 재기동 · 놓친 실행 한도 초과 등 : 실행 없이 시작 = 종료)
     * @param sStatus X 정지 · Z 재기동 · K 건너뜀
     */
    public void recordEvent(Map<String, Object> def, String sRunType, String sStatus, String sUserId, String sMsg) {

        Map<String, Object> run = newRun(def, sRunType, sUserId, sStatus);
        run.put("RESULT_MSG", cut(sMsg, 4000));
        run.put("ELAPSED_MS", 0);
        commonDao.insert(NS + "insertRun", run);
        commonDao.update(NS + "updateRunEnd", run);

        Map<String, Object> lg = new HashMap<>();
        lg.put("USER_ID",    run.get("RUN_USER"));
        lg.put("PROGRAM_ID", def.get("BATCH_ID"));
        lg.put("METHOD_NM",  cut(str(def.get("EXEC_TARGET")), 200));
        lg.put("RUN_ID",     run.get("RUN_ID"));
        lg.put("ELAPSED_MS", 0);
        lg.put("RESULT_CD",  ST_OK);
        lg.put("REMARK",     cut("[" + runTypeName(sRunType) + "] " + str(sMsg), 4000));
        try {
            commonDao.insert(NS + "insertBatchLog", lg);
        } catch (Exception e) {
            log.warn("## [ BATCH ] 로그 기록 실패 : {}", def.get("BATCH_ID"), e);
        }
        log.info("## [ BATCH ] {} {} : {}", def.get("BATCH_ID"), runTypeName(sRunType), sMsg);
    }

    /** 놓친 실행 여러 회 : 오래된 순서대로 하나씩 (앞 실행이 끝난 뒤 다음) */
    public void catchUp(String sBatchId, List<LocalDateTime> times, String sUserId) {
        for (LocalDateTime t : times) {
            run(sBatchId, RUN_MISFIRE, sUserId, t);
        }
    }

    /** 실행 대상 형식 확인 (저장 · 실행 공용) */
    public void checkTarget(String sType, String sTarget) {

        String s = sTarget == null ? "" : sTarget.trim();
        boolean bOk = "JAVA".equals(sType) ? JAVA_PATTERN.matcher(s).matches() : PROC_PATTERN.matcher(s).matches();

        if (!bOk) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10290", s));   // 실행 대상 형식이 올바르지 않습니다. ({1})
        }
        if ("JAVA".equals(sType)) findJob(s);
    }

    /** 자바 Job 빈 (BatchJob 구현 빈만) */
    private BatchJob findJob(String sName) {

        if (applicationContext != null && applicationContext.containsBean(sName)) {
            Object o = applicationContext.getBean(sName);
            if (o instanceof BatchJob) return (BatchJob) o;
        }
        throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10340", sName));   // 등록되지 않은 자바 배치 Job 입니다. ({1})
    }

    // ------------------------------------------------------------------ 내부

    private Map<String, Object> newRun(Map<String, Object> def, String sRunType, String sUserId, String sStatus) {
        Map<String, Object> run = new HashMap<>();
        run.put("BATCH_ID",    def.get("BATCH_ID"));
        run.put("BATCH_NAME",  def.get("BATCH_NAME"));
        run.put("RUN_TYPE_CD", sRunType);
        run.put("STATUS_CD",   sStatus);
        run.put("EXEC_PARAM",  def.get("EXEC_PARAM"));
        run.put("RUN_USER",    (sUserId == null || sUserId.isEmpty()) ? BATCH_USER : sUserId);
        return run;
    }

    private Map<String, Object> status(String sBatchId, String sStatus) {
        Map<String, Object> m = new HashMap<>();
        m.put("BATCH_ID",       sBatchId);
        m.put("LAST_STATUS_CD", sStatus);
        return m;
    }

    /** 파라미터 KEY=VALUE;KEY=VALUE → Map (순서 유지) */
    public static Map<String, String> parseParam(String s) {
        Map<String, String> m = new LinkedHashMap<>();
        if (s == null) return m;
        for (String item : s.split(";")) {
            int n = item.indexOf('=');
            if (n > 0) m.put(item.substring(0, n).trim(), item.substring(n + 1).trim());
            else if (!item.trim().isEmpty()) m.put(item.trim(), "");
        }
        return m;
    }

    private static String runTypeName(String s) {
        if (RUN_MANUAL.equals(s))  return "수동";
        if (RUN_MISFIRE.equals(s)) return "놓친 실행";
        if (RUN_PAUSE.equals(s))   return "기간 정지";
        if (RUN_RESUME.equals(s))  return "재기동";
        return "스케줄";
    }

    private static Long toLong(Object o) {
        if (o instanceof Number) return ((Number) o).longValue();
        try {
            return o == null ? null : Long.valueOf(String.valueOf(o).trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private static String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }

    private static int toInt(Object o) {
        return BatchSchedule.toInt(o);
    }

    /** varchar2(n byte) 컬럼 : UTF-8 바이트 기준으로 자름 */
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
