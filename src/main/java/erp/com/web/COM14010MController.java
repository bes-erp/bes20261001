package erp.com.web;

import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
 * 결재양식 : 결재 양식 파일(bcom.com_appr_form) 목록 · 내려받기
 * <pre>
 * - 양식 파일은 DB(file_data, blob)에 저장 : 공유 DB 라서 어느 PC 서버로 접속해도 같은 파일을 내려받음
 * - 양식 등록 · 교체는 화면이 아닌 sql (com\100.데이터 등록\결재양식 등록.sql), 이 화면은 조회 · 내려받기만
 * - 조회 : 업무(BIZ_CD), 검색어(양식명 · 설명), 사용(USE_YN Y)만, 목록에는 파일 내용 제외
 * - 내려받기 : downloadForm.do (FORM_CD 쉼표 구분) → 1개 원래 파일, 여러 개 "결재양식.zip", 로그인 사용자 누구나
 * - 결재선(appr_line_desc)은 칸 이름만 표시 (사람 지정 · 상신은 전자결재 · 조직도 개발 후)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.10  Built1    최초 생성 (경조금신청서)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM14010M")
public class COM14010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM14010M";

    // 한 번에 내려받을 수 있는 양식 수 (zip)
    private static final int MAX_DOWN_CNT = 50;

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 양식 목록 조회 (파일 내용 제외)
     * @param inSearch 조회조건 (BIZ_CD, SEARCH_TXT)
     * @return outSelectFormList (FORM_CD, BIZ_CD, BIZ_NM, FORM_NM, FORM_DESC, APPR_LINE_DESC, FILE_NM, FILE_SIZE, UPDATE_DATE)
     */
    @RequestMapping(value = "selectFormList.do")
    public NexacroResult selectFormList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        SessionUserInfo.getLoginUserRequired();   // 로그인 확인

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        commonService.select(result, PROGRAM_ID, param, "selectFormList");

        return result;
    }

    /**
     * 양식 내려받기 (넥사크로 FileDownTransfer) : 1개 원래 파일, 여러 개 zip (결재양식.zip)
     * @param request  FORM_CD (쉼표 구분)
     * @param response 파일 (없으면 404 text/plain)
     */
    @RequestMapping(value = "downloadForm.do")
    public void downloadForm(HttpServletRequest request, HttpServletResponse response) throws Exception {
        try {
            writeForm(request, response);
        } catch (IllegalArgumentException e) {
            log.warn("## [ COM14010M.downloadForm ] {}", e.getMessage());
            if (!response.isCommitted()) {
                response.reset();
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.setContentType("text/plain; charset=UTF-8");
                response.getWriter().write(e.getMessage() == null ? "" : e.getMessage());
            }
        }
    }

    // 내려받기 본 처리
    private void writeForm(HttpServletRequest request, HttpServletResponse response) throws Exception {

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();

        Set<String> codes = new LinkedHashSet<>();
        for (String s : String.valueOf(request.getParameter("FORM_CD")).split(",")) {
            String sCd = s.trim().toUpperCase();
            if (!sCd.isEmpty() && !"NULL".equals(sCd)) codes.add(sCd);
        }
        if (codes.isEmpty() || codes.size() > MAX_DOWN_CNT) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10700", String.valueOf(request.getParameter("FORM_CD"))));   // 양식 파일을 찾을 수 없습니다. ({1})
        }

        List<String> nameList = new ArrayList<>();
        List<byte[]> dataList = new ArrayList<>();
        for (String sCd : codes) {
            Map<String, Object> row = commonService.selectOne(PROGRAM_ID + ".selectFormFile", Collections.singletonMap("FORM_CD", sCd));
            Object oData = row == null ? null : row.get("FILE_DATA");
            if (!(oData instanceof byte[]) || ((byte[]) oData).length == 0) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10700", row == null ? sCd : String.valueOf(row.get("FILE_NM"))));   // 양식 파일을 찾을 수 없습니다. ({1})
            }
            nameList.add(String.valueOf(row.get("FILE_NM")));
            dataList.add((byte[]) oData);
        }

        log.debug("## [ COM14010M.downloadForm ] 양식 : {}, 사용자 : {}", codes, sUserId);

        // 1개 : 원래 파일
        if (dataList.size() == 1) {
            writeHeader(response, nameList.get(0), "application/octet-stream");
            response.setContentLengthLong(dataList.get(0).length);
            try (OutputStream out = response.getOutputStream()) {
                out.write(dataList.get(0));
                out.flush();
            }
            return;
        }

        // 여러 개 : zip 1개 (항목 이름 UTF-8, 같은 이름은 뒤에 (2) · (3))
        writeHeader(response, "결재양식.zip", "application/zip");

        Set<String> used = new HashSet<>();
        try (ZipOutputStream zip = new ZipOutputStream(response.getOutputStream(), StandardCharsets.UTF_8)) {
            for (int i = 0; i < dataList.size(); i++) {
                zip.putNextEntry(new ZipEntry(uniqueName(nameList.get(i), used)));
                zip.write(dataList.get(i));
                zip.closeEntry();
            }
            zip.finish();
        }
    }

    // 내려받기 응답 머리글 : 파일명 UTF-8 (공백 %20), 캐시 안 함
    private void writeHeader(HttpServletResponse response, String sName, String sContentType) {
        String sEnc = URLEncoder.encode(sName, StandardCharsets.UTF_8).replace("+", "%20");
        response.setContentType(sContentType);
        response.setHeader("Content-Disposition", "attachment; filename=\"" + sEnc + "\"; filename*=UTF-8''" + sEnc);
        response.setHeader("Cache-Control", "no-store");
    }

    // zip 안 같은 이름 : 이름(2).확장자
    private String uniqueName(String sName, Set<String> used) {
        String sResult = sName;
        int    nDot    = sName.lastIndexOf('.');
        String sBase   = nDot > 0 ? sName.substring(0, nDot) : sName;
        String sExt    = nDot > 0 ? sName.substring(nDot) : "";
        for (int n = 2; used.contains(sResult.toLowerCase()); n++) sResult = sBase + "(" + n + ")" + sExt;
        used.add(sResult.toLowerCase());
        return sResult;
    }
}
