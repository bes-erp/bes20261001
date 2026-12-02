package erp.core.util;

/**
* =====================================================================================
* @packageName    		: erp.core.util
* @fileName       		: SessionConst.java
* @author         		: Built1
* @date           		: 2026.11.12
* @description    		: 세션과 관련된 정적 변수를 관리하는 클래스
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.11.12        	Built1             최초 생성
* 2026.11.29        	Built1             세션 유지시간 120초(2분) → 1800초(30분) : 주석과 값 불일치 수정 (로그인 확인 인터셉터 적용)
* 2026.12.02        	Built1             세션 유지시간은 프로파일 SESSION_TIMEOUT_MIN(분)으로 관리, SESSION_TIMEOUT 은 프로파일 미등록 · 잘못된 값일 때 기본값
*/
public final class SessionConst {
    private SessionConst() {}

    // 로그인 사용자 세션 키
    public static final String LOGIN_USER = "LOGIN_USER";

    // 세션 유지시간 기본값 : 30분(1800) - 실제 값은 프로파일 SESSION_TIMEOUT_MIN(분) (SYS10000MService.getSessionTimeout)
    public static final int SESSION_TIMEOUT = 1800;   // 초 단위 (HttpSession.setMaxInactiveInterval)
}
