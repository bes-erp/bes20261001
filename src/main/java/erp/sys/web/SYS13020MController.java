package erp.sys.web;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.temporal.ChronoUnit;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.MessageFinder;

/**
 * 배치이력조회 : 배치 실행 이력(sys_batch_run) 조회 (조회 전용, 이력은 배치 엔진이 기록)
 * <pre>
 * - 조회기간 필수 · 최대 31일 (로그정보조회 SYS12010M 과 같은 기준, JM-ALT-10110)
 * - 보관 기간(프로파일 BATCH_RUN_KEEP_DAYS, 기본 90일)이 지난 이력은 로그 백업 배치(SYS_LOG_BACKUP)가 삭제
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * </pre>
 */
@Controller
@RequestMapping(value = "sys/SYS13020M")
public class SYS13020MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "SYS13020M";

    // 최대 조회 기간 (일) : 화면 fv_maxDays 와 같은 값
    private static final int MAX_SEARCH_DAYS = 31;

    private static final DateTimeFormatter YYYYMMDD = DateTimeFormatter.ofPattern("yyyyMMdd");

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 배치 실행 이력 조회
     * @param inSearch 조회조건 (FROM_DATE, TO_DATE : yyyyMMdd, BATCH_TXT, RUN_TYPE_CD, STATUS_CD, RUN_USER)
     * @return outSelectBatchRunList
     */
    @RequestMapping(value = "selectBatchRunList.do")
    public NexacroResult selectBatchRunList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        checkPeriod(inSearch);

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectBatchRunList");

        return result;
    }

    /** 조회기간 검증 : 시작 · 종료일자 필수, 시작 &lt;= 종료, 최대 MAX_SEARCH_DAYS 일 */
    private void checkPeriod(Map<String, Object> inSearch) {

        LocalDate dFrom = toDate(inSearch == null ? null : inSearch.get("FROM_DATE"));
        LocalDate dTo   = toDate(inSearch == null ? null : inSearch.get("TO_DATE"));

        if (dFrom == null || dTo == null || dFrom.isAfter(dTo)
         || ChronoUnit.DAYS.between(dFrom, dTo) + 1 > MAX_SEARCH_DAYS) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10110", MAX_SEARCH_DAYS));   // 조회 기간이 올바르지 않습니다. (최대 {1}일)
        }
    }

    // yyyyMMdd 문자열 → 날짜 (형식 오류 · 빈 값은 null)
    private LocalDate toDate(Object oValue) {
        if (oValue == null) return null;

        String sValue = String.valueOf(oValue).trim();
        if (sValue.length() < 8) return null;

        try {
            return LocalDate.parse(sValue.substring(0, 8), YYYYMMDD);
        } catch (DateTimeParseException e) {
            return null;
        }
    }
}
