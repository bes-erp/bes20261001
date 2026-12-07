package erp.core.report.web;

import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import erp.core.report.ReportDef;
import erp.core.report.ReportRegistry;
import erp.core.report.ReportService;
import erp.core.report.ReportService.ReportFile;
import erp.core.util.ClientIp;
import erp.core.util.ServerEnv;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
* =====================================================================================
* @packageName    		: erp.core.report.web
* @fileName       		: ReportController.java
* @author         		: Built1
* @date           		: 2026.12.07
* @description    		: 리포트(재스퍼) 출력 : 화면 [출력] 버튼 → PDF 미리보기(새 창) · 내려받기
*                         - 호출 : 넥사크로 공통 함수 gfn_report (libUtil.js)
*                                  · 미리보기 : 새 브라우저 창에서 GET (브라우저 PDF 뷰어로 보기 · 인쇄, pdf.js 사용 안 함)
*                                  · 내려받기 : FileDownTransfer POST
*                         - 값 : REPORT_ID (ReportRegistry 등록 ID), OUT_TYPE (PDF 기본 · XLSX), DOWN_YN (Y 내려받기)
*                                + 리포트에 등록한 조회조건 (ReportDef.paramNames)
*                         - 로그인 확인 : LoginCheckInterceptor (모든 .do) + 여기서 한 번 더
*                         - 결과는 서버에 파일로 저장하지 않고 응답에 바로 씀
*                         - 오류 : HTML 안내 문구 (상태 500, 미리보기 창에 표시 · FileDownTransfer onerror)
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.12.07        	Built1             최초 생성
*/
@Slf4j
@Controller
@RequestMapping(value = "core/report")
public class ReportController {

    @Resource(name = "reportService")
    private ReportService reportService;

    /**
     * 리포트 출력
     * @param request  REPORT_ID, OUT_TYPE, DOWN_YN, 조회조건
     * @param response PDF · XLSX (inline 미리보기 / attachment 내려받기)
     */
    @RequestMapping(value = "print.do")
    public void print(HttpServletRequest request, HttpServletResponse response) throws Exception {

        String sReportId = request.getParameter("REPORT_ID");

        try {
            // 1. 로그인 확인
            SessionUserInfo.getLoginUserRequired();

            // 2. 등록된 리포트만
            ReportDef def = ReportRegistry.get(sReportId);
            if (def == null) {
                throw new IllegalArgumentException("등록되지 않은 리포트입니다. (" + sReportId + ")");
            }

            // 3. 조회조건 : 리포트에 등록한 이름만 (빈 값은 null)
            Map<String, Object> param = new HashMap<>();
            for (String sName : def.paramNames()) {
                String sValue = request.getParameter(sName);
                param.put(sName, (sValue == null || sValue.trim().isEmpty()) ? null : sValue.trim());
            }

            // 4. 출력
            ReportFile file = reportService.export(def, param, request.getParameter("OUT_TYPE"));

            boolean bDown = "Y".equalsIgnoreCase(request.getParameter("DOWN_YN"));
            String  sEnc  = URLEncoder.encode(file.fileName(), StandardCharsets.UTF_8).replace("+", "%20");

            response.setContentType(file.contentType());
            response.setHeader("Content-Disposition", (bDown ? "attachment" : "inline") + "; filename=\"" + sEnc + "\"; filename*=UTF-8''" + sEnc);
            response.setHeader("Cache-Control", "no-store");
            response.setContentLength(file.bytes().length);

            try (OutputStream out = response.getOutputStream()) {
                out.write(file.bytes());
                out.flush();
            }

            log.info("## [ REPORT ] {} 출력 : {} ({})", sReportId, SessionUserInfo.getUserId(), ClientIp.get(request));

        } catch (IllegalArgumentException | IllegalStateException e) {
            log.warn("## [ REPORT ] {} 출력 실패 : {}", sReportId, e.getMessage());
            writeError(response, e.getMessage());

        } catch (Exception e) {
            log.error("## [ REPORT ] {} 출력 오류", sReportId, e);
            // 운영 · 개발 서버는 상세 내용을 보여주지 않음
            writeError(response, ServerEnv.isLocal() ? "리포트 출력 중 오류가 발생했습니다. (" + e + ")" : "리포트 출력 중 오류가 발생했습니다.");
        }
    }

    // 오류 안내 (HTML)
    private void writeError(HttpServletResponse response, String sMessage) throws Exception {

        if (response.isCommitted()) return;

        response.reset();
        response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        response.setContentType("text/html; charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");

        String sHtml = "<!DOCTYPE html><html lang=\"ko\"><head><meta charset=\"UTF-8\"><title>출력 오류</title></head>"
                     + "<body style=\"font-family:'Malgun Gothic',sans-serif;font-size:14px;padding:24px;color:#333\">"
                     + "<p>" + escapeHtml(sMessage) + "</p></body></html>";

        response.getWriter().write(sHtml);
    }

    private String escapeHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
}
