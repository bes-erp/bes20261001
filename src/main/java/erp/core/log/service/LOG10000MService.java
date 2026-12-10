package erp.core.log.service;

import java.util.List;
import java.util.Map;

/**
 * 로그 서비스 : sys_log 기록 (화면 처리 · 화면 열기)
 * <pre>
 * 2026.11.29  Built1  최초 생성
 * 2026.12.09  Built1  실행 로그(로그 상세 sys_log_detail) : nextLogId, filterDetails, insertDetails
 * </pre>
 */
public interface LOG10000MService {

    /** 로그 1건 저장 (별도 트랜잭션 : 업무 롤백과 무관하게 기록), LOG_ID 가 없으면 새로 받아 logMap 에 넣음 */
    void insertLog(Map<String, Object> logMap);

    /** 조회 작업 기록 여부 (프로파일 SYS_LOG_SELECT_YN, 1분 캐시) */
    boolean isSelectLog();

    /** 새 로그ID (sys_log_s) : 실행 로그를 로그보다 먼저 묶어야 할 때 (배치 엔진) */
    Long nextLogId();

    /** 실행 로그 중 저장할 레벨만 (프로파일 SYS_LOG_DETAIL_LEVEL, 1분 캐시) */
    List<Map<String, Object>> filterDetails(List<Map<String, Object>> lines);

    /** 실행 로그 저장 (별도 트랜잭션, 레벨 거른 뒤 저장, 오류는 무시) */
    void insertDetails(Long nLogId, List<Map<String, Object>> lines);
}
