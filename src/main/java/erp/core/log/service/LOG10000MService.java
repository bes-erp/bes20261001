package erp.core.log.service;

import java.util.Map;

/**
 * 로그 서비스 : sys_log 기록 (화면 처리 · 화면 열기)
 * <pre>
 * 2026.11.29  Built1  최초 생성
 * </pre>
 */
public interface LOG10000MService {

    /** 로그 1건 저장 (별도 트랜잭션 : 업무 롤백과 무관하게 기록) */
    void insertLog(Map<String, Object> logMap);

    /** 조회 작업 기록 여부 (프로파일 SYS_LOG_SELECT_YN, 1분 캐시) */
    boolean isSelectLog();
}
