package erp.sys.web;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.log.SysLogAspect;
import erp.core.util.ClientIp;
import erp.core.util.ServerEnv;
import erp.core.util.SessionConst;
import erp.core.util.SessionUserInfo;
import erp.sys.service.SYS10000MService;
import erp.sys.service.impl.SYS10000MServiceimpl;
import erp.sys.vo.SYS10000MVO;
import lombok.extern.slf4j.Slf4j;
import static erp.core.util.MessageFinder.*;

/**
 * =====================================================================================
 * @packageName     : erp.sys.web
 * @fileName        : SYS10000MController.java
 * @author          : Built1
 * @date            : 2026.11.03
 * @description     : 사용자 로그인 요청 및 세션정보를 처리하는 클래스
 * =====================================================================================
 * 수정일자          수정자             수정내용
 * -------------------------------------------------------------------------------------
 * 2026.11.03        Built1             최초 생성
 * 2026.11.11        Built1             로그인 사용자정보를 세션정보로 전환
 * 2026.11.12        Built1             로그인시간 세션정보 추가, 사용자정보 팝업 연동
 * 2026.11.16        Built1             비밀번호 검증 WAS 이관, 입력값 검증 추가,
 *                                      조회 파라미터에서 비밀번호 제외, 로그인 결과 처리 통합
 * 2026.11.28        Built1             로그인 유지 토큰(sys_token) 적용 : 비밀번호 저장 대체, 입력 Dataset dsLogin → inLogin
 * 2026.11.28        Built1             아이디 : 영문 대문자 + 숫자만 허용 (특수문자 제거, 대문자 변환)
 * 2026.11.29        Built1             한글 메시지 → 메시지번호(JM) 적용, 로그인 유지 허용 사용자 확인(checkTokenUser.do) 추가
 * 2026.11.29        Built1             로그인 로그 : 사용자ID · 실패 결과를 요청 속성으로 전달 (SysLogAspect → sys_log)
 * 2026.11.29        Built1             로그인 결과(outLogin)에 실행 환경(SERVER_ENV) 추가
 * 2026.12.01        Built1             마이페이지 : 비밀번호 변경(changePassword.do, 변경 후 세션 종료),
 *                                      사용자정보 조회 · 수정(selectMyInfo.do · updateMyInfo.do) 추가
 * 2026.12.02        Built1             로그인 세션 유지시간 : 고정값(30분) → 프로파일 SESSION_TIMEOUT_MIN(분) (다음 로그인부터 적용)
 */
@Slf4j
@Controller
@RequestMapping(value = "sys/SYS10000M")
public class SYS10000MController {

    /** 로그인 결과코드 : 성공 */
    private static final String RESULT_SUCCESS = "S";

    /** 로그인 결과코드 : 실패 */
    private static final String RESULT_FAIL    = "F";

    /** 로그인 실패 기본 메시지 (ID 존재 여부를 노출하지 않도록 공통 문구 사용) */
    private static final String MSG_LOGIN_FAIL = "JM-ALT-10050";   // 사용자ID 또는 비밀번호가 올바르지 않습니다.

    /** 로그인시간 표시 형식 */
    private static final DateTimeFormatter LOGIN_TIME_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    @Resource
    private SYS10000MService service;

    /**
     * @methodName          : login
     * @author              : Built1
     * @date                : 2026.11.03
     * @description         : 사용자 로그인 인증 후 세션정보 등록 및 사용자정보·프로파일·메뉴 반환
     * @param paramMap      : 로그인 요청정보 (inLogin : USER_ID, PASSWORD, LANG_CD, LOGIN_TOKEN, SAVE_TOKEN_YN)
     *                        PASSWORD 가 비어 있고 LOGIN_TOKEN 이 있으면 토큰으로 인증
     * @param request       : HTTP 요청정보
     * @return              : outLogin(RESULT_CD, RESULT_DESCR, LOGIN_TOKEN), outSelectUserInfo, outSelectProfileList, outSelectMenuList
     * @throws Exception
     */
    @RequestMapping(value = "login.do")
    public NexacroResult login(@ParamDataSet(name = "inLogin") Map<String, Object> paramMap
                              ,HttpServletRequest request) throws Exception {

        NexacroResult result = new NexacroResult();

        // 요청 Dataset이 비어 있는 경우 대비
        Map<String, Object> reqMap = (paramMap == null) ? Collections.emptyMap() : paramMap;

        String sUserId   = String.valueOf(reqMap.get("USER_ID") == null ? "" : reqMap.get("USER_ID")).replaceAll("[^A-Za-z0-9]", "").toUpperCase();   // 영문 대문자 + 숫자만
        String sPassword = toStr(reqMap.get("PASSWORD"));
        String sLangCd   = toStr(reqMap.get("LANG_CD"));
        String sToken    = toStr(reqMap.get("LOGIN_TOKEN"));
        String sSaveYn   = toStr(reqMap.get("SAVE_TOKEN_YN"));

        // 비밀번호 대신 저장된 토큰으로 로그인하는 경우
        boolean bTokenLogin = isBlank(sPassword) && !isBlank(sToken);

        log.debug("## [ LOGIN ] sUserId : {}", sUserId);
        log.debug("## [ LOGIN ] sLangCd : {}", sLangCd);

        // 로그인 로그 : 세션 생성 전이므로 입력 아이디로 기록 (비밀번호 · 토큰은 기록하지 않음)
        request.setAttribute(SysLogAspect.ATTR_USER_ID, sUserId);

        // ----------------------------------------------------------------------------
        // 1. 입력값 검증 (화면 검증과 별개로 서버에서도 확인)
        // ----------------------------------------------------------------------------
        if (isBlank(sUserId) || (isBlank(sPassword) && !bTokenLogin)) {
            return loginFail(result, request, toMessage(MSG_LOGIN_FAIL, sLangCd));
        }

        // ----------------------------------------------------------------------------
        // 2. 비밀번호 또는 토큰 검증 및 결과 기록 (실패 횟수, 계정 잠금)
        //    만료된 토큰 자동 삭제 (프로파일 LOGIN_TOKEN_AUTO_DEL_YN = Y)
        // ----------------------------------------------------------------------------
        service.deleteExpiredToken();

        Map<String, Object> loginResultMap = bTokenLogin
                ? service.checkToken(sUserId, sToken)
                : service.checkLogin(sUserId, sPassword);

        String sResultCd    = toStr(loginResultMap.get("RESULT_CD"));
        String sResultDescr = toStr(loginResultMap.get("RESULT_DESCR"));

        if (!RESULT_SUCCESS.equals(sResultCd)) {
            return loginFail(result, request, toMessage(isBlank(sResultDescr) ? MSG_LOGIN_FAIL : sResultDescr, sLangCd));
        }

        // ----------------------------------------------------------------------------
        // 3. 로그인 후 데이터 일괄 조회 : 사용자정보, 시스템 프로파일, 메뉴정보
        //    조회 파라미터에는 비밀번호를 넣지 않음
        // ----------------------------------------------------------------------------
        Map<String, Object> queryMap = new HashMap<>();
        queryMap.put("USER_ID", sUserId);
        queryMap.put("LANG_CD", sLangCd);

        log.debug("## [ LOGIN ] queryMap : {}", queryMap);

        Map<String, Object> allDataMap = service.selectAllData(queryMap);

        @SuppressWarnings("unchecked")
        Map<String, Object> comUserInfoMap = (Map<String, Object>) allDataMap.get("comUserInfo");

        // 인증은 성공했으나 사용자정보(사원 매핑 등)가 없는 경우 (로그인 전이라 요청 언어코드로 조회)
        if (comUserInfoMap == null) {
            log.warn("## [ LOGIN ] 사용자정보 없음 : {}", sUserId);
            return loginFail(result, request, getMessageWithoutSession("JM-ALT-10041", sLangCd));  // 사용자정보가 등록되지 않았습니다. 관리자에게 문의해 주세요.
        }

        // ----------------------------------------------------------------------------
        // 4. 세션 등록
        //    기존 세션 무효화 후 신규 세션 생성 (세션 고정 공격 방지)
        // ----------------------------------------------------------------------------
        SYS10000MVO loginUserVO = toSYS10000MVO(comUserInfoMap);
        loginUserVO.setLoginTime(LocalDateTime.now().format(LOGIN_TIME_FORMAT));

        HttpSession oldSession = request.getSession(false);

        if (oldSession != null) {
            oldSession.invalidate();
        }

        HttpSession session = request.getSession(true);
        session.setAttribute(SessionConst.LOGIN_USER, loginUserVO);
        session.setMaxInactiveInterval(service.getSessionTimeout());   // 프로파일 SESSION_TIMEOUT_MIN(분) × 60, 미등록 시 30분

        // ----------------------------------------------------------------------------
        // 5. 로그인 유지 토큰 : 저장 선택 + 허용 사용자(LOGIN_TOKEN_USER_LIST)면 새 토큰 발급 (매 로그인마다 교체), 그 외 삭제
        // ----------------------------------------------------------------------------
        String sNewToken = null;

        if ("Y".equals(sSaveYn) && service.isTokenUser(sUserId)) {
            sNewToken = service.issueToken(sUserId, ClientIp.get(request), request.getHeader("User-Agent"));
        } else {
            service.deleteToken(sUserId);
        }

        // ----------------------------------------------------------------------------
        // 6. 응답 Dataset 구성
        // ----------------------------------------------------------------------------
        result.addDataSet("outSelectUserInfo"   , Collections.singletonList(toUserInfoMap(loginUserVO)));  // gds_user_info
        result.addDataSet("outSelectProfileList", toList(allDataMap.get("sysProfileList")));               // gds_profile
        result.addDataSet("outSelectMenuList"   , toList(allDataMap.get("comUserMenuList")));              // gds_menu

        log.debug("## [ LOGIN ] 성공-sUserId : {}", sUserId);

        return addLoginResult(result, RESULT_SUCCESS, sResultDescr, sNewToken);
    }

    /**
     * @methodName          : getSessionUser
     * @author              : Built1
     * @date                : 2026.11.12
     * @description         : 세션에 등록된 사용자정보 조회 (새로고침 시 gds_user_info 복원용)
     * @param session       : HTTP 세션
     * @return              : outSelectUserInfo
     * @throws Exception
     */
    @RequestMapping(value = "getSessionUser.do")
    public NexacroResult getSessionUser(HttpSession session) throws Exception {

        NexacroResult result = new NexacroResult();

        SYS10000MVO sessionUserVO = (SYS10000MVO) session.getAttribute(SessionConst.LOGIN_USER);

        if (sessionUserVO == null) {
            result.setErrorCode(-1);
            result.setErrorMsg(getMessage("JM-ALT-10090"));   // 세션이 만료되었습니다. 다시 로그인해 주세요.
            return result;
        }

        // 세션 사용자ID/언어로 최신 사용자정보 재조회
        Map<String, Object> queryMap = new HashMap<>();
        queryMap.put("USER_ID", sessionUserVO.getUserId());
        queryMap.put("LANG_CD", sessionUserVO.getLangCd());

        Map<String, Object> comUserInfoMap = service.selectLoginUserInfo(queryMap);

        if (comUserInfoMap != null) {
            SYS10000MVO refreshUserVO = toSYS10000MVO(comUserInfoMap);
            refreshUserVO.setLoginTime(sessionUserVO.getLoginTime());     // 로그인시간 유지

            session.setAttribute(SessionConst.LOGIN_USER, refreshUserVO);
            sessionUserVO = refreshUserVO;
        }

        result.addDataSet("outSelectUserInfo", Collections.singletonList(toUserInfoMap(sessionUserVO)));   // gds_user_info

        return result;
    }

    /**
     * 로그인 유지(토큰 저장) 허용 사용자 확인 : 로그인 화면에서 저장 체크박스 표시 여부 판단 (로그인 전 호출)
     * @param paramMap      : inLogin (USER_ID)
     * @return              : outCheckTokenUser (TOKEN_USER_YN : Y/N)
     */
    @RequestMapping(value = "checkTokenUser.do")
    public NexacroResult checkTokenUser(@ParamDataSet(name = "inLogin") Map<String, Object> paramMap) throws Exception {

        NexacroResult result = new NexacroResult();

        // 1. 아이디 정리 (영문 대문자 + 숫자만)
        Object oUserId = (paramMap == null) ? null : paramMap.get("USER_ID");
        String sUserId = String.valueOf(oUserId == null ? "" : oUserId).replaceAll("[^A-Za-z0-9]", "").toUpperCase();

        // 2. 프로파일 LOGIN_TOKEN_USER_LIST 기준 허용 여부
        Map<String, Object> outMap = new HashMap<>();
        outMap.put("TOKEN_USER_YN", !isBlank(sUserId) && service.isTokenUser(sUserId) ? "Y" : "N");

        result.addDataSet("outCheckTokenUser", Collections.singletonList(outMap));

        return result;
    }

    /**
     * @methodName          : logout
     * @author              : Built1
     * @date                : 2026.11.12
     * @description         : 사용자 로그아웃 및 세션 무효화
     * @param request       : HTTP 요청정보
     * @return              : 처리 결과
     * @throws Exception
     */
    @RequestMapping(value = "logout.do")
    public NexacroResult logout(HttpServletRequest request) throws Exception {

        HttpSession session = request.getSession(false);

        if (session != null) {
            session.invalidate();
        }

        return new NexacroResult();
    }

    /**
     * @methodName          : changePassword
     * @author              : Built1
     * @date                : 2026.12.01
     * @description         : 비밀번호 변경 (마이페이지 → SYS90020P)
     *                        - 대상 사용자는 항상 세션 사용자 (화면에서 사용자ID 를 받지 않음)
     *                        - 현재 비밀번호 확인 → 새 비밀번호 저장 → 로그인 유지 토큰 삭제 → 세션 종료 (화면은 로그인으로 전환)
     *                        - 실패 시 ErrorCode -1 · ErrorMsg (언어별 메시지)
     * @param paramMap      : inPassword (CURRENT_PASSWORD, NEW_PASSWORD)
     * @param request       : HTTP 요청정보
     * @return              : 처리 결과
     * @throws Exception
     */
    @RequestMapping(value = "changePassword.do")
    public NexacroResult changePassword(@ParamDataSet(name = "inPassword") Map<String, Object> paramMap
                                       ,HttpServletRequest request) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> reqMap = (paramMap == null) ? Collections.emptyMap() : paramMap;

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();

        // 비밀번호는 로그에 기록하지 않음
        String sMsgNum = service.changePassword(sUserId
                                               ,toStr(reqMap.get("CURRENT_PASSWORD"))
                                               ,toStr(reqMap.get("NEW_PASSWORD")));

        if (sMsgNum != null) {
            result.setErrorCode(-1);
            result.setErrorMsg(getMessage(sMsgNum, SYS10000MServiceimpl.PASSWORD_MIN_LENGTH));
            return result;
        }

        // 변경 완료 : 세션 종료 (새 비밀번호로 다시 로그인)
        HttpSession session = request.getSession(false);

        if (session != null) {
            session.invalidate();
        }

        return result;
    }

    /**
     * @methodName          : selectMyInfo
     * @author              : Built1
     * @date                : 2026.12.01
     * @description         : 본인 사용자정보 조회 (마이페이지 → SYS90030P)
     * @return              : outSelectMyInfo (USER_ID, USER_NAME, EMAIL_ADDRESS, MOBILE_NUMBER)
     * @throws Exception
     */
    @RequestMapping(value = "selectMyInfo.do")
    public NexacroResult selectMyInfo() throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();

        Map<String, Object> myInfoMap = service.selectMyInfo(sUserId);

        result.addDataSet("outSelectMyInfo", myInfoMap == null ? Collections.emptyList() : Collections.singletonList(myInfoMap));

        return result;
    }

    /**
     * @methodName          : updateMyInfo
     * @author              : Built1
     * @date                : 2026.12.01
     * @description         : 본인 사용자정보 수정 (마이페이지 → SYS90030P)
     *                        - 수정 항목 : 사용자명, 이메일, 전화번호 (대상은 항상 세션 사용자)
     *                        - 수정 후 세션 사용자명 갱신, 화면 gds_user_info 갱신용 outSelectUserInfo 반환
     * @param paramMap      : inMyInfo (USER_NAME, EMAIL_ADDRESS, MOBILE_NUMBER)
     * @param session       : HTTP 세션
     * @return              : outSelectUserInfo
     * @throws Exception
     */
    @RequestMapping(value = "updateMyInfo.do")
    public NexacroResult updateMyInfo(@ParamDataSet(name = "inMyInfo") Map<String, Object> paramMap
                                     ,HttpSession session) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> reqMap = (paramMap == null) ? Collections.emptyMap() : paramMap;

        SYS10000MVO sessionUserVO = SessionUserInfo.getLoginUserRequired();

        // 사용자명 필수 (화면 검증과 별개로 서버에서도 확인)
        String sUserName = reqMap.get("USER_NAME") == null ? "" : String.valueOf(reqMap.get("USER_NAME")).trim();

        if (isBlank(sUserName)) {
            result.setErrorCode(-1);
            result.setErrorMsg(getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
            return result;
        }

        service.updateMyInfo(sessionUserVO.getUserId(), reqMap);

        // 세션 사용자명 갱신 (사용자정보 뷰 : USER_NM · EMP_NM = com_user.user_name)
        sessionUserVO.setUserNm(sUserName);
        sessionUserVO.setEmpNm(sUserName);
        session.setAttribute(SessionConst.LOGIN_USER, sessionUserVO);

        result.addDataSet("outSelectUserInfo", Collections.singletonList(toUserInfoMap(sessionUserVO)));   // gds_user_info

        return result;
    }

    /**
     * @methodName          : addLoginResult
     * @description         : 로그인 결과 Dataset(outLogin) 추가 (결과코드/메시지만 전송)
     * @param result        : 응답 객체
     * @param resultCd      : 결과코드 (S:성공, F:실패)
     * @param resultDescr   : 결과메시지
     * @return              : 응답 객체
     */
    private NexacroResult addLoginResult(NexacroResult result, String resultCd, String resultDescr) {
        return addLoginResult(result, resultCd, resultDescr, null);
    }

    // 로그인 실패 응답 + 로그 결과(F) · 사유 기록
    private NexacroResult loginFail(NexacroResult result, HttpServletRequest request, String sMessage) {
        request.setAttribute(SysLogAspect.ATTR_RESULT_CD, RESULT_FAIL);
        request.setAttribute(SysLogAspect.ATTR_ERROR_MSG, sMessage);
        return addLoginResult(result, RESULT_FAIL, sMessage);
    }

    // 메시지번호(JM-ALT-10050 등)면 요청 언어코드로 변환, 그 외(DB 프로시저 메시지 등)는 그대로
    private String toMessage(String text, String langCd) {
        return (text != null && text.matches("^[NJ]M-[A-Z]{3}-\\d{5}$")) ? getMessageWithoutSession(text, langCd) : text;
    }

    // 로그인 결과 Dataset(outLogin) 추가 + 로그인 유지 토큰 (저장 선택 시)
    private NexacroResult addLoginResult(NexacroResult result, String resultCd, String resultDescr, String loginToken) {

        Map<String, Object> outLoginMap = new HashMap<>();
        outLoginMap.put("RESULT_CD",    resultCd);
        outLoginMap.put("RESULT_DESCR", resultDescr);
        outLoginMap.put("LOGIN_TOKEN",  loginToken);
        outLoginMap.put("SERVER_ENV",   ServerEnv.get());   // 실행 환경 (local · dev · prod) : 화면 상단 환경 표시

        result.addDataSet("outLogin", Collections.singletonList(outLoginMap));

        return result;
    }

    /**
     * @methodName          : toSYS10000MVO
     * @description         : 조회된 사용자정보 Map을 세션 VO로 변환
     * @param userInfoMap   : 사용자정보
     * @return              : 세션 VO
     */
    private SYS10000MVO toSYS10000MVO(Map<String, Object> userInfoMap) {

        SYS10000MVO vo = new SYS10000MVO();

        vo.setLangCd(toStr(userInfoMap.get("LANG_CD")));
        vo.setUserId(toStr(userInfoMap.get("USER_ID")));
        vo.setUserNm(toStr(userInfoMap.get("USER_NM")));
        vo.setEmpId(toLong(userInfoMap.get("EMP_ID")));
        vo.setEmpNum(toStr(userInfoMap.get("EMP_NUM")));
        vo.setEmpNm(toStr(userInfoMap.get("EMP_NM")));
        vo.setCompanyCd(toStr(userInfoMap.get("COMPANY_CD")));
        vo.setCompanyNm(toStr(userInfoMap.get("COMPANY_NM")));
        vo.setDeptCd(toStr(userInfoMap.get("DEPT_CD")));
        vo.setDeptNm(toStr(userInfoMap.get("DEPT_NM")));
        vo.setGradeCd(toStr(userInfoMap.get("GRADE_CD")));
        vo.setGradeNm(toStr(userInfoMap.get("GRADE_NM")));
        vo.setJobCd(toStr(userInfoMap.get("JOB_CD")));
        vo.setJobNm(toStr(userInfoMap.get("JOB_NM")));
        vo.setPositionCd(toStr(userInfoMap.get("POSITION_CD")));
        vo.setPositionNm(toStr(userInfoMap.get("POSITION_NM")));
        vo.setHireDate(toStr(userInfoMap.get("HIRE_DATE")));
        vo.setRetireDate(toStr(userInfoMap.get("RETIRE_DATE")));
        vo.setSupervisorEmpId(toLong(userInfoMap.get("SUPERVISOR_EMP_ID")));
        vo.setSupervisorEmpNum(toStr(userInfoMap.get("SUPERVISOR_EMP_NUM")));
        vo.setSupervisorEmpNm(toStr(userInfoMap.get("SUPERVISOR_EMP_NM")));

        return vo;
    }

    /**
     * @methodName          : toUserInfoMap
     * @description         : 세션 VO를 넥사크로 Dataset용 Map으로 변환 (gds_user_info 컬럼 구조)
     * @param vo            : 세션 VO
     * @return              : 사용자정보 Map
     */
    private Map<String, Object> toUserInfoMap(SYS10000MVO vo) {

        Map<String, Object> userInfoMap = new LinkedHashMap<>();

        userInfoMap.put("LANG_CD",            vo.getLangCd());
        userInfoMap.put("USER_ID",            vo.getUserId());
        userInfoMap.put("USER_NM",            vo.getUserNm());
        userInfoMap.put("EMP_ID",             vo.getEmpId());
        userInfoMap.put("EMP_NUM",            vo.getEmpNum());
        userInfoMap.put("EMP_NM",             vo.getEmpNm());
        userInfoMap.put("COMPANY_CD",         vo.getCompanyCd());
        userInfoMap.put("COMPANY_NM",         vo.getCompanyNm());
        userInfoMap.put("DEPT_CD",            vo.getDeptCd());
        userInfoMap.put("DEPT_NM",            vo.getDeptNm());
        userInfoMap.put("GRADE_CD",           vo.getGradeCd());
        userInfoMap.put("GRADE_NM",           vo.getGradeNm());
        userInfoMap.put("JOB_CD",             vo.getJobCd());
        userInfoMap.put("JOB_NM",             vo.getJobNm());
        userInfoMap.put("POSITION_CD",        vo.getPositionCd());
        userInfoMap.put("POSITION_NM",        vo.getPositionNm());
        userInfoMap.put("HIRE_DATE",          vo.getHireDate());
        userInfoMap.put("RETIRE_DATE",        vo.getRetireDate());
        userInfoMap.put("SUPERVISOR_EMP_ID",  vo.getSupervisorEmpId());
        userInfoMap.put("SUPERVISOR_EMP_NUM", vo.getSupervisorEmpNum());
        userInfoMap.put("SUPERVISOR_EMP_NM",  vo.getSupervisorEmpNm());
        userInfoMap.put("LOGIN_TIME",         vo.getLoginTime());

        return userInfoMap;
    }

    // 조회 결과 List 변환 (null이면 빈 목록 : 빈 Dataset으로 응답)
    private List<?> toList(Object obj) {
        return (obj instanceof List) ? (List<?>) obj : Collections.emptyList();
    }

    // 문자열 공백 여부
    private boolean isBlank(String str) {
        return str == null || str.trim().isEmpty();
    }

    // Object → String 변환 (null 안전)
    private String toStr(Object obj) {
        return obj == null ? null : String.valueOf(obj);
    }

    // Object → Long 변환 (BigDecimal, Integer 등 숫자형 및 숫자 문자열 대응)
    private Long toLong(Object obj) {
        if (obj == null) {
            return null;
        }
        if (obj instanceof Number) {
            return ((Number) obj).longValue();
        }
        String str = String.valueOf(obj).trim();
        return str.isEmpty() ? null : Long.valueOf(str);
    }
}