package erp.core.web;

import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.web.servlet.HandlerInterceptor;

import com.nexacro.java.xapi.data.PlatformData;
import com.nexacro.java.xapi.data.VariableList;
import com.nexacro.java.xapi.tx.HttpPlatformResponse;
import com.nexacro.java.xapi.tx.PlatformType;

import erp.core.util.ClientIp;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
* =====================================================================================
* @packageName    		: erp.core.web
* @fileName       		: LoginCheckInterceptor.java
* @author         		: Built1
* @date           		: 2026.11.29
* @description    		: 로그인 확인 인터셉터 (보안 점검 S2)
*                         - 모든 .do 요청에서 로그인 세션 확인, 세션이 없으면 Controller 를 실행하지 않음
*                         - 응답 : 넥사크로 오류(ErrorCode -900, ErrorMsg JM-ERR-10000)
*                                  → 화면 공통 콜백(libDataSet._gfn_tranCallback)에서 안내 메시지 후 로그인 화면으로 이동
*                         - 로그인 전에 호출하는 주소는 EXCLUDE_PATHS 에 등록
*                         - 등록 : dispatcher-servlet.xml (RequestMappingHandlerMapping interceptors)
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.11.29        	Built1             최초 생성
* 2026.12.02        	Built1             세션 없음 오류코드 -1 → -900 (화면에서 세션 없음만 구분하여 로그인 화면으로 이동)
*/
@Slf4j
public class LoginCheckInterceptor implements HandlerInterceptor {

    /** 세션 없음 오류코드 (화면 libDataSet.js _gfv_SESSION_ERR_CD 와 같은 값) */
    public static final int SESSION_ERR_CD = -900;

    // 로그인 전에 호출하는 주소 (서블릿 경로 기준)
    private static final Set<String> EXCLUDE_PATHS = new HashSet<>(Arrays.asList(
          "/sys/SYS10000M/login.do"                // 로그인
        , "/sys/SYS10000M/logout.do"               // 로그아웃 (세션 만료 후에도 호출 가능)
        , "/sys/SYS10000M/checkTokenUser.do"       // 로그인 유지 허용 사용자 확인 (로그인 화면)
        , "/msg/MSG10000M/selectMessageList.do"    // 공통 메시지 조회 (로그인 화면)
    ));

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {

        String sPath = request.getServletPath();

        // 1. 로그인 전 허용 주소
        if (EXCLUDE_PATHS.contains(sPath)) {
            return true;
        }

        // 2. 로그인 세션 확인
        if (SessionUserInfo.isLogin()) {
            return true;
        }

        // 3. 세션 없음 : 넥사크로 오류 응답 후 중단 (Controller 미실행)
        log.warn("## [ LOGIN CHECK ] 세션 없음 : {} ({})", sPath, ClientIp.get(request));

        PlatformData platformData = new PlatformData();
        VariableList variableList = platformData.getVariableList();
        variableList.add("ErrorCode", SESSION_ERR_CD);
        variableList.add("ErrorMsg", MessageFinder.getMessage("JM-ERR-10000"));   // 로그인 세션이 존재하지 않습니다.

        HttpPlatformResponse platformResponse = new HttpPlatformResponse(response, PlatformType.CONTENT_TYPE_XML, "UTF-8");
        platformResponse.setData(platformData);
        platformResponse.sendData();

        return false;
    }
}
