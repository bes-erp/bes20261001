package erp.sys.service.impl;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.HashMap;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import erp.core.dao.CommonDao;
import erp.core.util.PasswordHasher;
import erp.core.util.SessionConst;
import erp.sys.service.SYS10000MService;
import lombok.extern.slf4j.Slf4j;

/**
 * 사용자 로그인 인증 서비스 구현 (SYS10000M)
 * <pre>
 * 2026.11.02  Built1  최초 생성
 * 2026.11.16  Built1  비밀번호 검증 WAS 이관 (PL/SQL login_password_p 사용 중지), Map 키 대문자 규칙 적용
 * 2026.11.28  Built1  공통 DAO(CommonDao) 적용 (SYS10000MMapper 미사용), 로그인 유지 토큰 추가
 * 2026.11.29  Built1  한글 메시지 → 메시지번호(JM) 반환 (컨트롤러에서 언어별 변환), 로그인 유지 허용 사용자(프로파일) 추가
 * 2026.12.01  Built1  비밀번호 규칙 : 8자 이상 + 특수문자 포함
 * 2026.12.01  Built1  비밀번호 정책 : 영문 · 숫자 포함, 사용자ID 포함 불가, 같은 문자 연속 불가 추가 (JM-ALT-10150 · 10160)
 * 2026.12.01  Built1  마이페이지 : 비밀번호 변경(changePassword), 사용자정보 조회 · 수정(selectMyInfo · updateMyInfo) 추가
 * 2026.12.02  Built1  메시지번호 중복 정리 : 현재 비밀번호 불일치 JM-ALT-10120 → JM-ALT-10170 (코드등록 메시지와 번호 중복)
 * 2026.12.02  Built1  로그인 세션 유지시간 : 프로파일 SESSION_TIMEOUT_MIN(분) 조회 (getSessionTimeout)
 * </pre>
 */
@Slf4j
@Service
public class SYS10000MServiceimpl implements SYS10000MService {

    /** SQL ID 접두어 (SYS10000MMapperSQL.xml namespace) */
    private static final String NS = "SYS10000M.";

    private static final String RESULT_FAIL    = "F";

    /** 메시지번호 (로그인 전이라 언어 변환은 컨트롤러에서 처리) */
    private static final String MSG_LOGIN_FAIL  = "JM-ALT-10050";   // 사용자ID 또는 비밀번호가 올바르지 않습니다.
    private static final String MSG_TOKEN_FAIL  = "JM-ALT-10060";   // 저장된 로그인 정보가 만료되었습니다. 비밀번호를 입력해 주세요.
    private static final String MSG_USER_END    = "JM-ALT-10070";   // 종료된 사용자 계정입니다.
    private static final String MSG_USER_LOCK   = "JM-ALT-10080";   // 사용자 계정이 잠겼습니다. 관리자에게 문의해 주세요.

    /** 마이페이지 비밀번호 변경 메시지번호 */
    private static final String MSG_REQUIRED    = "JM-ERR-10060";   // 필수 항목을 입력하시기 바랍니다.
    private static final String MSG_PW_CURRENT  = "JM-ALT-10170";   // 현재 비밀번호가 올바르지 않습니다.
    private static final String MSG_PW_LENGTH   = "JM-ALT-10130";   // 비밀번호는 {1}자 이상이며 영문 · 숫자 · 특수문자를 각각 1자 이상 포함해야 합니다.
    private static final String MSG_PW_SAME     = "JM-ALT-10140";   // 새 비밀번호는 현재 비밀번호와 다르게 입력해야 합니다.
    private static final String MSG_PW_USER_ID  = "JM-ALT-10150";   // 사용자ID가 포함된 비밀번호는 사용할 수 없습니다.
    private static final String MSG_PW_REPEAT   = "JM-ALT-10160";   // 같은 문자가 연속된 비밀번호는 사용할 수 없습니다.

    /** 비밀번호 최소 길이 (DB bcom.com_user_pkg.change_password_p 와 같은 기준) */
    public static final int PASSWORD_MIN_LENGTH = 8;

    /** 비밀번호 특수문자 (키보드 기호 1개 이상 포함, 화면 SYS90020P.fv_specialChar 와 같은 기준) */
    private static final java.util.regex.Pattern PASSWORD_SPECIAL = java.util.regex.Pattern.compile("[!-/:-@\\[-`{-~]");
    private static final java.util.regex.Pattern PASSWORD_LETTER  = java.util.regex.Pattern.compile("[A-Za-z]");
    private static final java.util.regex.Pattern PASSWORD_DIGIT   = java.util.regex.Pattern.compile("[0-9]");
    private static final java.util.regex.Pattern PASSWORD_REPEAT  = java.util.regex.Pattern.compile("(.)\\1");   // 같은 문자 2번 연속

    /** 로그인 유지 허용 사용자 프로파일 : 쉼표 구분, * 전체, 빈 값 사용 안 함 */
    private static final String PROFILE_TOKEN_USER = "LOGIN_TOKEN_USER_LIST";

    /** 토큰 만료 일수 기본값 (프로파일 LOGIN_TOKEN_DAYS 미등록 시) */
    private static final int TOKEN_DAYS_DEFAULT = 7;

    /** 로그인 세션 유지시간 프로파일 (분 단위) */
    private static final String PROFILE_SESSION_TIMEOUT = "SESSION_TIMEOUT_MIN";

    /** 로그인 세션 유지시간 허용 범위 (분) : 1분 ~ 1440분(24시간) */
    private static final int SESSION_TIMEOUT_MIN_MIN = 1;
    private static final int SESSION_TIMEOUT_MIN_MAX = 1440;

    private static final SecureRandom RANDOM = new SecureRandom();

    @Resource(name = "commonDao")
    private CommonDao commonDao;

    @Override
    @Transactional
    public Map<String, Object> checkLogin(String userId, String password) throws Exception {

        // 1. 저장된 비밀번호 해시와 계정 상태 조회 (PASSWORD, USER_YN, LOCK_YN)
        Map<String, Object> user = commonDao.selectOne(NS + "selectLoginPassword", userId);

        // 2. 미등록 사용자 : 등록 사용자와 응답 시간을 맞추기 위해 더미 검증
        if (user == null) {
            PasswordHasher.dummyVerify(password);
            return result(RESULT_FAIL, MSG_LOGIN_FAIL);
        }

        // 3. 계정 상태 확인 (사용 종료 · 잠김)
        Map<String, Object> stateResult = checkUserState(user);
        if (stateResult != null) return stateResult;

        // 4. 비밀번호 검증 (Java PBKDF2-SHA256) 및 결과 기록
        boolean isMatch = PasswordHasher.verify(password, (String) user.get("PASSWORD"));

        return loginResult(userId, isMatch);
    }

    @Override
    @Transactional
    public Map<String, Object> checkToken(String userId, String token) throws Exception {

        // 1. 로그인 유지 허용 사용자 확인 (프로파일 LOGIN_TOKEN_USER_LIST)
        if (!isTokenUser(userId)) {
            deleteToken(userId);
            return result(RESULT_FAIL, MSG_TOKEN_FAIL);
        }

        // 2. 사용자 계정 상태 확인
        Map<String, Object> user = commonDao.selectOne(NS + "selectLoginPassword", userId);
        if (user == null) return result(RESULT_FAIL, MSG_TOKEN_FAIL);

        Map<String, Object> stateResult = checkUserState(user);
        if (stateResult != null) return stateResult;

        // 3. 저장된 토큰 조회 (TOKEN_HASH, VALID_YN)
        Map<String, Object> saved = commonDao.selectOne(NS + "selectToken", param("USER_ID", userId));
        if (saved == null) return result(RESULT_FAIL, MSG_TOKEN_FAIL);

        // 4. 만료된 토큰 : 삭제 후 비밀번호 입력 요청
        if (!"Y".equals(saved.get("VALID_YN"))) {
            deleteToken(userId);
            return result(RESULT_FAIL, MSG_TOKEN_FAIL);
        }

        // 5. 해시 비교 및 결과 기록 (실패 횟수 · 잠금은 비밀번호와 동일하게 적용)
        boolean isMatch = MessageDigest.isEqual(
                hash(token).getBytes(StandardCharsets.UTF_8),
                String.valueOf(saved.get("TOKEN_HASH")).getBytes(StandardCharsets.UTF_8));

        return loginResult(userId, isMatch);
    }

    @Override
    @Transactional
    public String issueToken(String userId, String clientIp, String clientInfo) throws Exception {

        // 1. 무작위 토큰 생성 (32바이트, URL 안전 Base64)
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);

        // 2. 해시 · 만료 일수 저장 (원본 토큰은 저장하지 않음)
        Map<String, Object> paramMap = param("USER_ID", userId);
        paramMap.put("TOKEN_HASH",  hash(token));
        paramMap.put("TOKEN_DAYS",  tokenDays());
        paramMap.put("CLIENT_IP",   cut(clientIp, 50));
        paramMap.put("CLIENT_INFO", cut(clientInfo, 500));

        commonDao.update(NS + "mergeToken", paramMap);

        return token;
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isTokenUser(String userId) {

        // 1. 허용 사용자 목록 조회 (미등록 · 빈 값 : 사용 안 함)
        String sList = commonDao.selectOne(NS + "selectProfileValue", PROFILE_TOKEN_USER);
        if (userId == null || sList == null || sList.trim().isEmpty()) return false;

        // 2. * : 전체 사용자 허용, 그 외 쉼표 구분 목록에 포함 여부
        String sUserId = userId.trim().toUpperCase();

        for (String sItem : sList.split(",")) {
            String sAllow = sItem.trim().toUpperCase();
            if ("*".equals(sAllow) || sAllow.equals(sUserId)) return true;
        }

        return false;
    }

    @Override
    @Transactional
    public void deleteToken(String userId) {
        commonDao.delete(NS + "deleteToken", param("USER_ID", userId));
    }

    @Override
    @Transactional
    public int deleteExpiredToken() {

        // 프로파일 LOGIN_TOKEN_AUTO_DEL_YN = Y 일 때만 삭제
        String sAutoDelYn = commonDao.selectOne(NS + "selectProfileValue", "LOGIN_TOKEN_AUTO_DEL_YN");
        if (!"Y".equals(sAutoDelYn)) return 0;

        int nCnt = commonDao.delete(NS + "deleteExpiredToken", null);
        log.debug("## [ LOGIN ] 만료 토큰 삭제 : {}건", nCnt);

        return nCnt;
    }

    @Override
    @Transactional(readOnly = true)
    public int getSessionTimeout() {

        // 1. 프로파일 SESSION_TIMEOUT_MIN (분) 조회
        String sMin = null;
        try {
            sMin = commonDao.selectOne(NS + "selectProfileValue", PROFILE_SESSION_TIMEOUT);
        } catch (Exception e) {
            log.warn("## [ LOGIN ] 세션 유지시간 프로파일 조회 오류 : {}", e.getMessage());
        }

        // 2. 숫자가 아니거나 범위(1 ~ 1440분)를 벗어나면 기본값 (30분)
        try {
            int nMin = Integer.parseInt(sMin == null ? "" : sMin.trim());
            if (nMin >= SESSION_TIMEOUT_MIN_MIN && nMin <= SESSION_TIMEOUT_MIN_MAX) {
                log.debug("## [ LOGIN ] 세션 유지시간 : {}분", nMin);
                return nMin * 60;
            }
            log.warn("## [ LOGIN ] 세션 유지시간 범위 오류 ({}분) : 기본값 {}초 적용", nMin, SessionConst.SESSION_TIMEOUT);
        } catch (NumberFormatException e) {
            log.warn("## [ LOGIN ] 세션 유지시간 프로파일 미등록 · 숫자 아님 ({}) : 기본값 {}초 적용", sMin, SessionConst.SESSION_TIMEOUT);
        }

        return SessionConst.SESSION_TIMEOUT;
    }

    @Override
    @Transactional(readOnly = true)
    public Map<String, Object> selectLoginUserInfo(Map<String, Object> paramMap) {
        return commonDao.selectOne(NS + "selectLoginUserInfo", paramMap);
    }

    @Override
    @Transactional(readOnly = true)
    public Map<String, Object> selectAllData(Map<String, Object> paramMap) {

        Map<String, Object> allDataMap = new HashMap<>();

        // 1. 사용자정보 (1건) : 세션 데이터
        allDataMap.put("comUserInfo", commonDao.selectOne(NS + "selectLoginUserInfo", paramMap));

        // 2. 시스템 프로파일 (목록)
        allDataMap.put("sysProfileList", commonDao.selectList(NS + "selectProfileList", null));

        // 3. 메뉴정보 (목록)  TODO 사용자 → 권한 → 권한별 메뉴 조회로 변경 예정
        Map<String, Object> menuParamMap = param("USER_ID", paramMap.get("USER_ID"));
        menuParamMap.put("USER_YN", "Y");

        allDataMap.put("comUserMenuList", commonDao.selectList(NS + "selectMenuList", menuParamMap));

        return allDataMap;
    }

    @Override
    @Transactional
    public String changePassword(String userId, String currentPassword, String newPassword) throws Exception {

        // 1. 입력값 확인 (화면 검증과 별개로 서버에서도 확인)
        if (isEmpty(userId) || isEmpty(currentPassword) || isEmpty(newPassword)) return MSG_REQUIRED;
        if (newPassword.length() < PASSWORD_MIN_LENGTH
         || !PASSWORD_LETTER.matcher(newPassword).find()
         || !PASSWORD_DIGIT.matcher(newPassword).find()
         || !PASSWORD_SPECIAL.matcher(newPassword).find())                        return MSG_PW_LENGTH;    // 8자 이상 + 영문 · 숫자 · 특수문자
        if (newPassword.toUpperCase().contains(userId.toUpperCase()))            return MSG_PW_USER_ID;   // 사용자ID 포함 불가
        if (PASSWORD_REPEAT.matcher(newPassword).find())                          return MSG_PW_REPEAT;    // 같은 문자 연속 불가
        // 대소문자 구분 : 해시 비교(PasswordHasher.verify)가 대소문자를 구분 / 로그인 5회 실패 잠금 : login_result_p

        // 2. 현재 비밀번호 확인
        Map<String, Object> user = commonDao.selectOne(NS + "selectLoginPassword", userId);

        if (user == null || !PasswordHasher.verify(currentPassword, (String) user.get("PASSWORD"))) {
            log.debug("## [ CHANGE PW ] 현재 비밀번호 불일치 : {}", userId);
            return MSG_PW_CURRENT;
        }

        // 3. 새 비밀번호가 현재 비밀번호와 같으면 변경 불가
        if (newPassword.equals(currentPassword)) return MSG_PW_SAME;

        // 4. 새 비밀번호 저장 (PBKDF2-SHA256 해시, 최종비밀번호변경일자 갱신)
        Map<String, Object> paramMap = param("USER_ID", userId);
        paramMap.put("PASSWORD", PasswordHasher.encode(newPassword));

        commonDao.update(NS + "updatePassword", paramMap);

        // 5. 로그인 유지 토큰 삭제 (다른 PC · 브라우저의 자동 로그인도 해제)
        commonDao.delete(NS + "deleteToken", param("USER_ID", userId));

        log.info("## [ CHANGE PW ] 비밀번호 변경 완료 : {}", userId);

        return null;
    }

    @Override
    @Transactional(readOnly = true)
    public Map<String, Object> selectMyInfo(String userId) {
        return commonDao.selectOne(NS + "selectMyInfo", param("USER_ID", userId));
    }

    @Override
    @Transactional
    public int updateMyInfo(String userId, Map<String, Object> paramMap) {

        // 수정 대상은 항상 세션 사용자 (화면에서 받은 USER_ID 는 사용하지 않음)
        Map<String, Object> updateMap = param("USER_ID", userId);
        updateMap.put("USER_NAME",     trim(paramMap.get("USER_NAME")));
        updateMap.put("EMAIL_ADDRESS", trim(paramMap.get("EMAIL_ADDRESS")));
        updateMap.put("MOBILE_NUMBER", trim(paramMap.get("MOBILE_NUMBER")));

        return commonDao.update(NS + "updateMyInfo", updateMap);
    }

    // 계정 상태 확인 (사용 종료 · 잠김), 정상이면 null
    private Map<String, Object> checkUserState(Map<String, Object> user) {
        if (!"Y".equals(user.get("USER_YN"))) return result(RESULT_FAIL, MSG_USER_END);    // 종료된 사용자 계정입니다.
        if ("Y".equals(user.get("LOCK_YN")))  return result(RESULT_FAIL, MSG_USER_LOCK);   // 사용자 계정이 잠겼습니다. 관리자에게 문의해 주세요.
        return null;
    }

    // 로그인 결과 기록 (bcom.com_user_pkg.login_result_p : 실패 횟수, 계정 잠금)
    private Map<String, Object> loginResult(String userId, boolean isMatch) {

        Map<String, Object> paramMap = param("USER_ID", userId);
        paramMap.put("SUCCESS_YN", isMatch ? "Y" : "N");

        commonDao.update(NS + "loginResult", paramMap);    // OUT : RESULT_CD, RESULT_DESCR

        log.debug("## [ LOGIN ] 검증 결과 : {} / {}", userId, paramMap.get("RESULT_CD"));

        return result((String) paramMap.get("RESULT_CD"), (String) paramMap.get("RESULT_DESCR"));
    }

    // 토큰 만료 일수 (프로파일 LOGIN_TOKEN_DAYS, 미등록 · 오류 시 기본값)
    private int tokenDays() {
        try {
            String sDays = commonDao.selectOne(NS + "selectProfileValue", "LOGIN_TOKEN_DAYS");
            int nDays = Integer.parseInt(sDays.trim());
            return nDays > 0 ? nDays : TOKEN_DAYS_DEFAULT;
        } catch (Exception e) {
            return TOKEN_DAYS_DEFAULT;
        }
    }

    // SHA-256 해시 (16진수 64자)
    private String hash(String text) throws Exception {
        byte[] digest = MessageDigest.getInstance("SHA-256").digest(text.getBytes(StandardCharsets.UTF_8));
        StringBuilder sb = new StringBuilder();
        for (byte b : digest) sb.append(String.format("%02x", b));
        return sb.toString();
    }

    // 결과 Map (RESULT_CD, RESULT_DESCR)
    private Map<String, Object> result(String resultCd, String resultDescr) {
        Map<String, Object> resultMap = new HashMap<>();
        resultMap.put("RESULT_CD",    resultCd);
        resultMap.put("RESULT_DESCR", resultDescr);
        return resultMap;
    }

    // 파라미터 Map 생성
    private Map<String, Object> param(String key, Object value) {
        Map<String, Object> map = new HashMap<>();
        map.put(key, value);
        return map;
    }

    // 빈 값 여부
    private boolean isEmpty(String str) {
        return str == null || str.isEmpty();
    }

    // 앞뒤 공백 제거 (null 은 null)
    private String trim(Object obj) {
        return obj == null ? null : String.valueOf(obj).trim();
    }

    // 문자열 길이 제한 (DB 컬럼 크기)
    private String cut(String str, int max) {
        return (str == null || str.length() <= max) ? str : str.substring(0, max);
    }
}
