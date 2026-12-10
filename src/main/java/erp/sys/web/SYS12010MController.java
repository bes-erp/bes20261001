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
 * 로그정보조회 : 화면 · 배치 처리 로그(sys_log) 및 백업 로그(sys_log_bak) 조회 (공통 서비스 패턴 A, Service / Mapper 없음)
 * <pre>
 * - 조회조건 : 조회기간(필수, 최대 MAX_SEARCH_DAYS 일), 로그구분, 작업구분, 결과, 사용자ID, 프로그램, 백업 포함 여부
 * - 조회기간은 화면에서 검증하고, 서버에서도 한 번 더 검증 (기간 없이 전체 로그를 읽지 않도록)
 * - 이 화면의 조회(selectLogList)도 SysLogAspect 기준으로 기록됨 (프로파일 SYS_LOG_SELECT_YN = Y 일 때)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.11.30  Built1    최초 생성
 * 2026.12.09  Built1    실행 로그(로그 상세) 조회 selectLogDetailList
 * </pre>
 */
@Controller
@RequestMapping(value = "sys/SYS12010M")
public class SYS12010MController {

    // SQL 네임스페이스 = 프로그램ID (SYS12010MMapperSQL.xml)
    private static final String PROGRAM_ID = "SYS12010M";

    // 최대 조회 기간 (일) : 화면 fv_maxDays 와 같은 값
    private static final int MAX_SEARCH_DAYS = 31;

    private static final DateTimeFormatter YYYYMMDD = DateTimeFormatter.ofPattern("yyyyMMdd");

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 로그 목록 조회
     * @param inSearch 조회조건 (FROM_DATE, TO_DATE : yyyyMMdd, LOG_TYPE_CD, ACTION_CD, RESULT_CD, USER_TXT, PROGRAM_TXT, BACKUP_YN)
     * @return outSelectLogList
     */
    @RequestMapping(value = "selectLogList.do")
    public NexacroResult selectLogList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        checkPeriod(inSearch);

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectLogList");

        return result;
    }

    /**
     * 실행 로그 (선택한 로그의 상세 : sys_log_detail + sys_log_detail_bak)
     * @param inSearch 조회조건 (LOG_ID)
     * @return outSelectLogDetailList
     */
    @RequestMapping(value = "selectLogDetailList.do")
    public NexacroResult selectLogDetailList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        Object oLogId = inSearch == null ? null : inSearch.get("LOG_ID");
        if (oLogId == null || String.valueOf(oLogId).trim().isEmpty()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10540"));   // 로그를 선택한 뒤 조회해 주세요.
        }

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectLogDetailList");

        return result;
    }

    /**
     * 조회기간 검증 : 시작 · 종료일자 필수, 시작 &lt;= 종료, 최대 MAX_SEARCH_DAYS 일
     */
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
