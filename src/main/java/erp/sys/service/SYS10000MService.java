package erp.sys.service;

import java.util.Map;

/**
 * 사용자 로그인 인증 서비스 (SYS10000M)
 * <pre>
 * 2026.11.02  Built1  최초 생성
 * 2026.11.16  Built1  login 삭제 (checkLogin으로 대체)
 * 2026.11.28  Built1  로그인 유지 토큰(sys_token) 발급 · 확인 · 삭제 추가, 공통 DAO 적용
 * 2026.12.01  Built1  마이페이지 : 비밀번호 변경, 사용자정보 조회 · 수정 추가
 * 2026.12.02  Built1  로그인 세션 유지시간(초) 조회 추가 (프로파일 SESSION_TIMEOUT_MIN, 분 단위)
 * </pre>
 */
public interface SYS10000MService {

    /** 비밀번호 검증 및 결과 기록, RESULT_CD(S/F) · RESULT_DESCR 반환 */
    Map<String, Object> checkLogin(String userId, String password) throws Exception;

    /** 로그인 유지 토큰 검증 및 결과 기록, RESULT_CD(S/F) · RESULT_DESCR 반환 */
    Map<String, Object> checkToken(String userId, String token) throws Exception;

    /** 로그인 유지 토큰 발급 (DB 에는 해시만 저장), 원본 토큰 반환 */
    String issueToken(String userId, String clientIp, String clientInfo) throws Exception;

    /** 로그인 유지 허용 사용자 여부 (프로파일 LOGIN_TOKEN_USER_LIST : 쉼표 구분, * 전체) */
    boolean isTokenUser(String userId);

    /** 로그인 유지 토큰 삭제 */
    void deleteToken(String userId);

    /** 만료된 토큰 일괄 삭제 (프로파일 LOGIN_TOKEN_AUTO_DEL_YN = Y 일 때), 삭제 건수 반환 */
    int deleteExpiredToken();

    /** 로그인 세션 유지시간(초) : 프로파일 SESSION_TIMEOUT_MIN(분) × 60, 미등록 · 잘못된 값은 SessionConst.SESSION_TIMEOUT(30분) */
    int getSessionTimeout();

    /** 로그인 사용자정보(세션정보) 조회 */
    Map<String, Object> selectLoginUserInfo(Map<String, Object> paramMap);

    /** 로그인 후 사용자정보 · 프로파일 · 메뉴 일괄 조회 */
    Map<String, Object> selectAllData(Map<String, Object> paramMap);

    /**
     * 비밀번호 변경 (마이페이지) : 현재 비밀번호 확인 → 새 비밀번호 저장 → 로그인 유지 토큰 삭제
     * @return 실패 시 메시지번호(JM-ALT-...), 성공 시 null
     */
    String changePassword(String userId, String currentPassword, String newPassword) throws Exception;

    /** 본인 사용자정보 조회 (마이페이지 : USER_ID, USER_NAME, EMAIL_ADDRESS, MOBILE_NUMBER) */
    Map<String, Object> selectMyInfo(String userId);

    /** 본인 사용자정보 수정 (마이페이지 : USER_NAME, EMAIL_ADDRESS, MOBILE_NUMBER), 수정 건수 반환 */
    int updateMyInfo(String userId, Map<String, Object> paramMap);
}
