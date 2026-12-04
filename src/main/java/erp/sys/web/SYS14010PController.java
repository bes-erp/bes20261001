package erp.sys.web;

import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

import jakarta.annotation.Resource;
import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import erp.core.util.UploadFileStore;
import lombok.extern.slf4j.Slf4j;

/**
 * 공지사항 팝업 : 게시 중 공지 · 첨부파일 조회, 첨부파일 내려받기 (공통 서비스 사용)
 * <pre>
 * - 호출 : 홈 공지사항 카드(제목 클릭 · 더보기), 로그인 팝업 공지, 공지사항등록(SYS14010M) 미리보기 · 내려받기
 * - 게시 중 : 사용(use_yn Y) 이고 오늘이 게시시작일 ~ 게시종료일(없으면 계속) 안
 * - 미리보기(PREVIEW_ID) : 게시 기간 · 사용여부와 관계없이 해당 공지 1건
 * - 내려받기 : 로그인 사용자 (POST 값 NOTICE_ID, FILE_SEQ), 파일 이름은 올린 이름 그대로
 *              응답에 직접 씀 (NexacroFileView 는 파일명 공백을 + 로 바꾸므로 사용하지 않음, filename* UTF-8 인코딩)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.04  Built1    최초 생성
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "sys/SYS14010P")
public class SYS14010PController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "SYS14010P";

    @Resource(name = "commonService")
    private CommonService commonService;

    // 첨부파일 저장 폴더 상대 경로 기준 (웹 루트)
    @Autowired
    private ServletContext servletContext;

    /**
     * 게시 중 공지 · 첨부파일 조회
     * @param inSearch 조회조건 (POPUP_YN : Y 로그인 팝업 공지만, PREVIEW_ID : 미리보기 공지ID)
     * @return outSelectPostList, outSelectPostFileList
     */
    @RequestMapping(value = "selectPostList.do")
    public NexacroResult selectPostList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> param = inSearch == null ? new HashMap<>() : inSearch;

        commonService.select(result, PROGRAM_ID, param, "selectPostList", "selectPostFileList");

        return result;
    }

    /**
     * 첨부파일 내려받기 (넥사크로 FileDownTransfer)
     * @param request POST 값 NOTICE_ID, FILE_SEQ
     * @param response 파일 (Content-Disposition attachment, 올린 파일 이름)
     */
    @RequestMapping(value = "downloadNoticeFile.do")
    public void downloadNoticeFile(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // 1. 로그인 확인 (없으면 JM-ERR-10000)
        SessionUserInfo.getLoginUserRequired();

        Map<String, Object> param = new HashMap<>();
        param.put("NOTICE_ID", toLong(request.getParameter("NOTICE_ID")));
        param.put("FILE_SEQ",  toLong(request.getParameter("FILE_SEQ")));

        String sKey = param.get("NOTICE_ID") + "-" + param.get("FILE_SEQ");

        // 2. 첨부 행 확인
        Map<String, Object> row = (param.get("NOTICE_ID") == null || param.get("FILE_SEQ") == null)
                                ? null : commonService.selectOne(PROGRAM_ID + ".selectNoticeFile", param);
        if (row == null) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", sKey));   // 첨부파일을 찾을 수 없습니다. ({1})
        }

        String sName = String.valueOf(row.get("FILE_NM"));

        // 3. 서버 파일 (저장 폴더 밖 경로 · 없는 파일은 거부)
        String sBasePath = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", SYS14010MController.PROFILE_FILE_PATH));
        File   objBase   = UploadFileStore.baseDir(sBasePath, SYS14010MController.DEFAULT_FILE_PATH, servletContext);
        File   objFile   = UploadFileStore.resolve(objBase, String.valueOf(row.get("SAVE_FILE_PATH")));

        if (objFile == null || !objFile.isFile()) {
            log.warn("## [ SYS14010P.downloadNoticeFile ] 서버 파일 없음 : {} ({})", sKey, row.get("SAVE_FILE_PATH"));
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", sName));   // 첨부파일을 찾을 수 없습니다. ({1})
        }

        // 4. 내려받기 : 파일명 UTF-8 (공백 %20), 캐시 안 함
        String sEnc = URLEncoder.encode(sName, StandardCharsets.UTF_8).replace("+", "%20");

        response.setContentType("application/octet-stream");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + sEnc + "\"; filename*=UTF-8''" + sEnc);
        response.setHeader("Cache-Control", "no-store");
        response.setContentLengthLong(objFile.length());

        try (InputStream in = Files.newInputStream(objFile.toPath()); OutputStream out = response.getOutputStream()) {
            in.transferTo(out);
            out.flush();
        }
    }

    // 숫자 변환 (잘못된 값 null)
    private Long toLong(String s) {
        try {
            return (s == null || s.trim().isEmpty()) ? null : Long.valueOf(s.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
