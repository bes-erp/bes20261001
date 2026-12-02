package erp.core.web;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import erp.core.util.ClientIp;
import erp.core.util.SessionConst;
import lombok.extern.slf4j.Slf4j;

/**
* =====================================================================================
* @packageName    		: erp.core.web
* @fileName       		: XeniLoginFilter.java
* @author         		: Built1
* @date           		: 2026.12.02
* @description    		: 엑셀 다운로드 · 업로드(넥사크로 XENI : XExportImportServlet) 로그인 확인 필터
*                         - XENI 서블릿은 Spring(DispatcherServlet) 밖에서 실행되어 LoginCheckInterceptor 가 적용되지 않음
*                         - 로그인 세션(SessionConst.LOGIN_USER)이 없으면 서블릿을 실행하지 않고 401 응답
*                           (화면 : 엑셀 공통함수 onerror → 처리 중 오류 메시지)
*                         - 등록 : web.xml (filter xeniLoginFilter → /XExportImportServlet)
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.12.02        	Built1             최초 생성
*/
@Slf4j
public class XeniLoginFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain) throws IOException, ServletException {

        HttpServletRequest  httpRequest  = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        // 1. 로그인 세션 확인
        HttpSession session = httpRequest.getSession(false);

        if (session != null && session.getAttribute(SessionConst.LOGIN_USER) != null) {
            chain.doFilter(request, response);
            return;
        }

        // 2. 세션 없음 : 엑셀 서블릿 실행 안 함
        log.warn("## [ XENI LOGIN CHECK ] 세션 없음 : {} ({})", httpRequest.getServletPath(), ClientIp.get(httpRequest));
        httpResponse.sendError(HttpServletResponse.SC_UNAUTHORIZED);
    }
}
