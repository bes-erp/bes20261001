package erp.sys.web;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.batch.BatchRunner;
import erp.core.batch.BatchSchedule;
import erp.core.batch.BatchScheduler;
import erp.core.dao.CommonDao;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
 * 배치설정 : 배치(sys_batch) 조회 · 저장 · 즉시 실행, 최근 실행 이력(sys_batch_run) 조회
 * <pre>
 * - 조회 · 저장 : 공통 서비스 (패턴 A : saveList)
 * - 저장 후 배치 엔진(BatchScheduler)에 다시 등록 → 바로 새 스케줄로 실행 (톰캣 재시작 불필요)
 * - 즉시 실행 : 엔진이 별도 스레드로 실행하고 바로 돌아감 (결과는 최근 실행 이력)
 * - 다음 실행 미리 보기 : 저장 전 화면 값으로 계산 (BatchSchedule, 엔진과 같은 계산)
 * - 실행 중지 : 실행 중(R) 이력에 중지 요청 표시 → 실행 중인 톰캣이 3초 안에 확인해 중지 → 정지(X)
 * - 기간 정지 : 정지 시작 ~ 종료(비우면 재기동할 때까지) 동안 자동 실행 안 함 → 정지(X) 이력
 *   재기동 : [재기동] 또는 정지 종료일시 지남 → 재기동(Z) 이력 + 놓친 실행 설정대로 처리
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * 2026.12.09  Built1    실행 중지 (stopBatch), 기간 정지 (pauseBatch), 재기동 (resumeBatch), 놓친 실행 ALL(모두 소급) 허용
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "sys/SYS13010M")
public class SYS13010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "SYS13010M";

    // 행 상태 (공통 저장 행 상태 키 · 값)
    private static final String ROW_TYPE_KEY = "DataSetRowType";
    private static final int    ROW_INSERT   = DataSet.ROW_TYPE_INSERTED;
    private static final int    ROW_UPDATE   = DataSet.ROW_TYPE_UPDATED;

    // 배치ID : 영문 대문자로 시작, 영문 대문자 · 숫자 · _ (최대 50)
    private static final Pattern BATCH_ID_PATTERN = Pattern.compile("^[A-Z][A-Z0-9_]{1,49}$");

    // 제한 시간(분) 최대 : 하루
    private static final int MAX_TIMEOUT_MIN = 1440;

    private static final DateTimeFormatter DT_SAVE = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");
    private static final DateTimeFormatter DT_VIEW = DateTimeFormatter.ofPattern("yyyy-MM-dd(E) HH:mm", Locale.KOREAN);
    private static final DateTimeFormatter DT_MIN  = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    @Resource(name = "commonService")
    private CommonService commonService;

    // 실행 중지 요청 · 기간 정지 (한 문장 update, 바로 반영)
    @Resource(name = "commonDao")
    private CommonDao commonDao;

    @Resource(name = "batchScheduler")
    private BatchScheduler batchScheduler;

    @Resource(name = "batchRunner")
    private BatchRunner batchRunner;

    /**
     * 배치 목록 조회 + 엔진 상태 (자동 실행 사용 여부)
     * @param inSearch 조회조건 (BATCH_TXT, BATCH_TYPE_CD, USE_YN)
     * @return outSelectBatchList, outEngine (ENABLED_YN)
     */
    @RequestMapping(value = "selectBatchList.do")
    public NexacroResult selectBatchList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectBatchList");
        result.addDataSet("outEngine", Collections.singletonList(Collections.singletonMap("ENABLED_YN", batchScheduler.isEnabled() ? "Y" : "N")));

        return result;
    }

    /**
     * 선택한 배치의 최근 실행 이력 5건
     * @param inSearch 조회조건 (BATCH_ID)
     * @return outSelectBatchRunList
     */
    @RequestMapping(value = "selectBatchRunList.do")
    public NexacroResult selectBatchRunList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectBatchRunList");

        return result;
    }

    /**
     * 배치 저장 → 엔진 다시 등록
     * @param inBatch 배치 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveBatch.do")
    public NexacroResult saveBatch(@ParamDataSet(name = "inBatch", required = false) List<Map<String, Object>> inBatch) throws Exception {

        NexacroResult result = new NexacroResult();

        List<Map<String, Object>> rows = inBatch == null ? Collections.emptyList() : inBatch;

        // 1. 확인 · 값 정리 (신규 · 수정 행)
        Set<String> batchIds = new LinkedHashSet<>();
        for (Map<String, Object> row : rows) {
            int nType = rowType(row);
            String sId = str(row.get("BATCH_ID")).toUpperCase(Locale.ROOT);
            if (!sId.isEmpty()) batchIds.add(sId);

            if (nType != ROW_INSERT && nType != ROW_UPDATE) continue;

            row.put("BATCH_ID", sId);
            checkRow(row, nType == ROW_INSERT);
        }

        // 2. 저장
        int saveCount = commonService.saveList(PROGRAM_ID, "Batch", rows);

        // 3. 엔진 다시 등록 (삭제 · 사용 해제는 등록 해제)
        for (String sId : batchIds) {
            try {
                batchScheduler.reschedule(sId);
            } catch (Exception e) {
                log.warn("## [ SYS13010M.saveBatch ] 스케줄 등록 실패 : {}", sId, e);
            }
        }

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 즉시 실행 (수동)
     * @param inBatch 실행할 배치 (BATCH_ID)
     */
    @RequestMapping(value = "runBatch.do")
    public NexacroResult runBatch(@ParamDataSet(name = "inBatch") Map<String, Object> inBatch) throws Exception {

        NexacroResult result = new NexacroResult();

        String sId = str(inBatch.get("BATCH_ID")).toUpperCase(Locale.ROOT);
        Integer nCnt = commonService.selectOne(PROGRAM_ID + ".selectBatchCnt", Collections.singletonMap("BATCH_ID", sId));
        if (sId.isEmpty() || nCnt == null || nCnt == 0) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10360", "배치ID", sId));   // {1} 값이 올바르지 않습니다. ({2})
        }

        batchScheduler.runNow(sId, SessionUserInfo.getUserId());

        return result;
    }

    /**
     * 실행 중지 : 실행 중(R) 이력에 중지 요청 (실행 중인 톰캣이 확인 후 중지)
     * @param inBatch BATCH_ID
     * @throws IllegalArgumentException 실행 중이 아님 (JM-ALT-10450)
     */
    @RequestMapping(value = "stopBatch.do")
    public NexacroResult stopBatch(@ParamDataSet(name = "inBatch") Map<String, Object> inBatch) throws Exception {

        NexacroResult result = new NexacroResult();

        String sId = str(inBatch.get("BATCH_ID")).toUpperCase(Locale.ROOT);
        Map<String, Object> p = new HashMap<>();
        p.put("BATCH_ID", sId);
        p.put("USER_ID",  SessionUserInfo.getUserId());

        if (commonDao.update(PROGRAM_ID + ".updateStopReq", p) == 0) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10450", sId));   // {1} 배치는 실행 중이 아닙니다.
        }
        return result;
    }

    /**
     * 기간 정지 : 정지 시작 ~ 종료 (종료 없으면 재기동할 때까지), 정지(X) 이력
     * @param inBatch BATCH_ID, PAUSE_START_DATE, PAUSE_END_DATE (yyyyMMddHHmmss), PAUSE_REMARK
     */
    @RequestMapping(value = "pauseBatch.do")
    public NexacroResult pauseBatch(@ParamDataSet(name = "inBatch") Map<String, Object> inBatch) throws Exception {

        NexacroResult result = new NexacroResult();

        String sId = str(inBatch.get("BATCH_ID")).toUpperCase(Locale.ROOT);
        Map<String, Object> def = commonService.selectOne("BAT10000M.selectBatch", Collections.singletonMap("BATCH_ID", sId));
        if (def == null) fail("배치ID", sId);

        LocalDateTime dStart = BatchSchedule.toDateTime(inBatch.get("PAUSE_START_DATE"));
        LocalDateTime dEnd   = BatchSchedule.toDateTime(inBatch.get("PAUSE_END_DATE"));
        if (dStart == null) fail("정지 시작일시", sId);
        if (dEnd != null && (!dEnd.isAfter(dStart) || !dEnd.isAfter(LocalDateTime.now()))) fail("정지 종료일시", sId);

        Map<String, Object> p = new HashMap<>();
        p.put("BATCH_ID",         sId);
        p.put("PAUSE_START_DATE", dStart.format(DT_SAVE));
        p.put("PAUSE_END_DATE",   dEnd == null ? null : dEnd.format(DT_SAVE));
        p.put("PAUSE_REMARK",     str(inBatch.get("PAUSE_REMARK")));
        p.put("USER_ID",          SessionUserInfo.getUserId());
        commonDao.update(PROGRAM_ID + ".updatePause", p);

        String sRemark = str(inBatch.get("PAUSE_REMARK"));
        batchRunner.recordEvent(def, BatchRunner.RUN_PAUSE, BatchRunner.ST_STOP, SessionUserInfo.getUserId(),
                "기간 정지 " + dStart.format(DT_MIN) + " ~ " + (dEnd == null ? "재기동할 때까지" : dEnd.format(DT_MIN))
                + (sRemark.isEmpty() ? "" : " (" + sRemark + ")"));

        return result;
    }

    /**
     * 재기동 : 기간 정지 해제 → 재기동(Z) 이력 → 정지 동안 놓친 회차를 놓친 실행 설정대로 처리
     * @param inBatch BATCH_ID
     * @throws IllegalArgumentException 정지 상태 아님 (JM-ALT-10460)
     */
    @RequestMapping(value = "resumeBatch.do")
    public NexacroResult resumeBatch(@ParamDataSet(name = "inBatch") Map<String, Object> inBatch) throws Exception {

        NexacroResult result = new NexacroResult();

        String sId = str(inBatch.get("BATCH_ID")).toUpperCase(Locale.ROOT);
        if (!batchScheduler.resume(sId, SessionUserInfo.getUserId())) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10460", sId));   // {1} 배치는 정지 상태가 아닙니다.
        }
        return result;
    }

    /**
     * 다음 실행 미리 보기 (저장 전 화면 값, 3회) : 값이 맞지 않으면 빈 목록 + ERROR_ITEM (항목명)
     * @param inBatch 화면의 현재 배치 1행
     * @return outNextList (NEXT_TXT)
     */
    @RequestMapping(value = "selectNextList.do")
    public NexacroResult selectNextList(@ParamDataSet(name = "inBatch") Map<String, Object> inBatch) throws Exception {

        NexacroResult result = new NexacroResult();

        List<Map<String, Object>> list = new ArrayList<>();
        try {
            BatchSchedule s = BatchSchedule.of(inBatch);
            for (LocalDateTime t : s.nextList(LocalDateTime.now(), 3)) {
                list.add(Collections.singletonMap("NEXT_TXT", t.format(DT_VIEW)));
            }
            if (list.isEmpty()) list.add(Collections.singletonMap("NEXT_TXT", "예정 없음 (종료)"));
        } catch (IllegalArgumentException e) {
            list.add(Collections.singletonMap("NEXT_TXT", e.getMessage() + " 확인 필요"));
        }
        result.addDataSet("outNextList", list);

        return result;
    }

    // ------------------------------------------------------------------ 내부

    /** 저장 행 확인 · 값 정리 (오류는 JM-ALT-10360 : {1} 값이 올바르지 않습니다. ({2})) */
    private void checkRow(Map<String, Object> row, boolean bInsert) {

        String sId = str(row.get("BATCH_ID"));

        if (!BATCH_ID_PATTERN.matcher(sId).matches()) fail("배치ID", sId);
        if (str(row.get("BATCH_NAME")).isEmpty()) fail("배치명", sId);

        String sType = str(row.get("BATCH_TYPE_CD"));
        if (!"PROC".equals(sType) && !"JAVA".equals(sType)) fail("실행유형", sId);

        // 실행 대상 형식 · 자바 Job 등록 여부 (JM-ALT-10290 · 10340)
        batchRunner.checkTarget(sType, str(row.get("EXEC_TARGET")));

        // 주기 · 시각 · 요일 · 일자 · 시작 / 종료일시 (실행 시각은 HH:MI 로 저장)
        String sRun = str(row.get("RUN_TIME")).replace(":", "");
        if (sRun.matches("\\d{4}")) row.put("RUN_TIME", sRun.substring(0, 2) + ":" + sRun.substring(2));
        row.put("WEEK_DAYS",  str(row.get("WEEK_DAYS")).toUpperCase(Locale.ROOT).replace(" ", ""));
        row.put("MONTH_DAYS", str(row.get("MONTH_DAYS")).toUpperCase(Locale.ROOT).replace(" ", ""));
        try {
            BatchSchedule.of(row);
        } catch (IllegalArgumentException e) {
            fail(e.getMessage(), sId);
        }

        LocalDateTime dStart = BatchSchedule.toDateTime(row.get("START_DATE"));
        LocalDateTime dEnd   = BatchSchedule.toDateTime(row.get("END_DATE"));
        row.put("START_DATE", dStart == null ? null : dStart.format(DT_SAVE));
        row.put("END_DATE",   dEnd   == null ? null : dEnd.format(DT_SAVE));

        String sMisfire = str(row.get("MISFIRE_CD"));
        if (!sMisfire.isEmpty() && !"RUN".equals(sMisfire) && !"SKIP".equals(sMisfire) && !"ALL".equals(sMisfire)) fail("놓친 실행", sId);

        String sTimeout = str(row.get("TIMEOUT_MIN"));
        if (!sTimeout.isEmpty()) {
            int n = toInt(sTimeout);
            if (n < 0 || n > MAX_TIMEOUT_MIN) fail("제한 시간", sId);
        }

        // 신규 : 배치ID 중복
        if (bInsert) {
            Integer nCnt = commonService.selectOne(PROGRAM_ID + ".selectBatchCnt", Collections.singletonMap("BATCH_ID", sId));
            if (nCnt != null && nCnt > 0) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10360", "배치ID (중복)", sId));
            }
        }
    }

    private void fail(String sItem, String sId) {
        throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10360", sItem, sId));   // {1} 값이 올바르지 않습니다. ({2})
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

    private static int toInt(String s) {
        try {
            return new java.math.BigDecimal(s).intValue();
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private static String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }
}
