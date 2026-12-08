package erp.sys.web;

import java.io.File;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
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
 *              FILE_SEQ 를 쉼표로 여러 개 보내면 zip 1개 (공지제목_첨부.zip, 같은 이름은 뒤에 (2) · (3))
 *              응답에 직접 씀 (NexacroFileView 는 파일명 공백을 + 로 바꾸므로 사용하지 않음, filename* UTF-8 인코딩)
 * - 내려받기 전 확인(checkNoticeFile.do) : 서버에 없는 파일 이름을 돌려줌 → 화면에서 NM-ALT-10520 안내
 *              (FileDownTransfer 는 오류 응답을 화면에 알려주지 않아, 파일이 없으면 아무 반응이 없었음)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.04  Built1    최초 생성
 * 2026.12.07  Built1    첨부 여러 개 내려받기 : FILE_SEQ 쉼표 구분 → zip 1개로 묶어서 응답
 * 2026.12.08  Built1    내려받기 전 서버 파일 확인 checkNoticeFile.do 추가 (다른 PC · 서버에서 올린 파일은 DB 에만 있고 파일이 없음),
 *                       내려받기 실패 응답을 상태 404 · 안내 문구로 (넥사크로 오류 XML 대신)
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
     * 내려받기 전 서버 파일 확인 (넥사크로 transaction)
     * - 첨부 행은 DB 에 있어도 파일은 올린 서버의 저장 폴더에만 있음
     *   (로컬 PC 마다 Tomcat 이 따로 있고 DB 는 같이 쓰므로, 다른 사람이 올린 파일은 내 PC 에 없음)
     * @param inSearch NOTICE_ID, FILE_SEQ (쉼표 구분 여러 개)
     * @return outMissingFileList : 서버에 없는 첨부 (FILE_SEQ, FILE_NM), 0건이면 모두 있음
     */
    @RequestMapping(value = "checkNoticeFile.do")
    public NexacroResult checkNoticeFile(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        SessionUserInfo.getLoginUserRequired();

        Map<String, Object> param     = inSearch == null ? new HashMap<>() : inSearch;
        Long                nNoticeId = toLong(param.get("NOTICE_ID") == null ? null : String.valueOf(param.get("NOTICE_ID")));
        List<Long>          seqList   = toLongList(param.get("FILE_SEQ") == null ? null : String.valueOf(param.get("FILE_SEQ")));

        String sBasePath = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", SYS14010MController.PROFILE_FILE_PATH));
        File   objBase   = UploadFileStore.baseDir(sBasePath, SYS14010MController.DEFAULT_FILE_PATH, servletContext);

        List<Map<String, Object>> missing = new ArrayList<>();

        for (Long nSeq : seqList) {
            Map<String, Object> key = new HashMap<>();
            key.put("NOTICE_ID", nNoticeId);
            key.put("FILE_SEQ",  nSeq);

            Map<String, Object> row   = nNoticeId == null ? null : commonService.selectOne(PROGRAM_ID + ".selectNoticeFile", key);
            File                objFile = row == null ? null : UploadFileStore.resolve(objBase, String.valueOf(row.get("SAVE_FILE_PATH")));

            if (objFile == null || !objFile.isFile()) {
                Map<String, Object> m = new HashMap<>();
                m.put("FILE_SEQ", nSeq);
                m.put("FILE_NM",  row == null ? String.valueOf(nSeq) : String.valueOf(row.get("FILE_NM")));
                missing.add(m);

                log.warn("## [ SYS14010P.checkNoticeFile ] 서버 파일 없음 : {}-{} ({})", nNoticeId, nSeq, row == null ? "DB 행 없음" : row.get("SAVE_FILE_PATH"));
            }
        }

        NexacroResult result = new NexacroResult();
        result.addDataSet("outMissingFileList", missing);
        return result;
    }

    /**
     * 첨부파일 내려받기 (넥사크로 FileDownTransfer)
     * - FILE_SEQ 1개 : 원래 파일 그대로
     * - FILE_SEQ 여러 개 (쉼표 구분) : zip 1개 (공지제목_첨부.zip), 하나라도 없으면 전체 거부 (JM-ALT-10320)
     * @param request POST 값 NOTICE_ID, FILE_SEQ (예 : 3 또는 1,3,5)
     * @param response 파일 (Content-Disposition attachment)
     */
    @RequestMapping(value = "downloadNoticeFile.do")
    public void downloadNoticeFile(HttpServletRequest request, HttpServletResponse response) throws Exception {
        try {
            writeNoticeFile(request, response);
        } catch (IllegalArgumentException e) {
            // 파일 없음 : 넥사크로 오류 XML 대신 상태 404 + 안내 문구 (화면은 checkNoticeFile.do 로 먼저 확인)
            log.warn("## [ SYS14010P.downloadNoticeFile ] {}", e.getMessage());
            if (!response.isCommitted()) {
                response.reset();
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.setContentType("text/plain; charset=UTF-8");
                response.getWriter().write(e.getMessage() == null ? "" : e.getMessage());
            }
        }
    }

    // 내려받기 본 처리 (1개 원래 파일 · 여러 개 zip)
    private void writeNoticeFile(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // 1. 로그인 확인 (없으면 JM-ERR-10000)
        SessionUserInfo.getLoginUserRequired();

        Long          nNoticeId = toLong(request.getParameter("NOTICE_ID"));
        List<Long>    seqList   = toLongList(request.getParameter("FILE_SEQ"));

        if (nNoticeId == null || seqList.isEmpty()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", nNoticeId + "-" + request.getParameter("FILE_SEQ")));   // 첨부파일을 찾을 수 없습니다. ({1})
        }

        // 2. 첨부 행 · 서버 파일 확인 (모두 있어야 내려받음)
        String sBasePath = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", SYS14010MController.PROFILE_FILE_PATH));
        File   objBase   = UploadFileStore.baseDir(sBasePath, SYS14010MController.DEFAULT_FILE_PATH, servletContext);

        List<String> nameList = new ArrayList<>();
        List<File>   fileList = new ArrayList<>();

        for (Long nSeq : seqList) {
            Map<String, Object> param = new HashMap<>();
            param.put("NOTICE_ID", nNoticeId);
            param.put("FILE_SEQ",  nSeq);

            String sKey = nNoticeId + "-" + nSeq;

            Map<String, Object> row = commonService.selectOne(PROGRAM_ID + ".selectNoticeFile", param);
            if (row == null) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", sKey));   // 첨부파일을 찾을 수 없습니다. ({1})
            }

            String sName   = String.valueOf(row.get("FILE_NM"));
            File   objFile = UploadFileStore.resolve(objBase, String.valueOf(row.get("SAVE_FILE_PATH")));

            if (objFile == null || !objFile.isFile()) {
                log.warn("## [ SYS14010P.downloadNoticeFile ] 서버 파일 없음 : {} ({})", sKey, row.get("SAVE_FILE_PATH"));
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", sName));   // 첨부파일을 찾을 수 없습니다. ({1})
            }

            nameList.add(sName);
            fileList.add(objFile);
        }

        // 3. 1개 : 원래 파일
        if (fileList.size() == 1) {
            writeHeader(response, nameList.get(0), "application/octet-stream");
            response.setContentLengthLong(fileList.get(0).length());

            try (InputStream in = Files.newInputStream(fileList.get(0).toPath()); OutputStream out = response.getOutputStream()) {
                in.transferTo(out);
                out.flush();
            }
            return;
        }

        // 4. 여러 개 : zip 1개 (항목 이름 UTF-8, 같은 이름은 뒤에 (2) · (3))
        String sTitle = commonService.selectOne(PROGRAM_ID + ".selectNoticeTitle", Collections.singletonMap("NOTICE_ID", nNoticeId));
        String sZip   = safeFileName(sTitle == null ? "공지사항" : sTitle) + "_첨부.zip";

        writeHeader(response, sZip, "application/zip");

        Set<String> used = new HashSet<>();
        try (ZipOutputStream zip = new ZipOutputStream(response.getOutputStream(), StandardCharsets.UTF_8)) {
            for (int i = 0; i < fileList.size(); i++) {
                zip.putNextEntry(new ZipEntry(uniqueName(nameList.get(i), used)));
                Files.copy(fileList.get(i).toPath(), zip);
                zip.closeEntry();
            }
            zip.finish();
        }

        log.debug("## [ SYS14010P.downloadNoticeFile ] zip : {} ({}개)", sZip, fileList.size());
    }

    // 내려받기 응답 머리글 : 파일명 UTF-8 (공백 %20), 캐시 안 함
    private void writeHeader(HttpServletResponse response, String sName, String sContentType) {
        String sEnc = URLEncoder.encode(sName, StandardCharsets.UTF_8).replace("+", "%20");

        response.setContentType(sContentType);
        response.setHeader("Content-Disposition", "attachment; filename=\"" + sEnc + "\"; filename*=UTF-8''" + sEnc);
        response.setHeader("Cache-Control", "no-store");
    }

    // 파일 이름에 쓸 수 없는 문자 → _ (윈도우 기준), 너무 길면 자름
    private String safeFileName(String s) {
        String sName = s.replaceAll("[\\\\/:*?\"<>|\\r\\n\\t]", "_").trim();
        if (sName.isEmpty()) sName = "공지사항";
        return sName.length() > 80 ? sName.substring(0, 80) : sName;
    }

    // zip 안 같은 이름 : 이름(2).확장자
    private String uniqueName(String sName, Set<String> used) {
        String sResult = sName;
        int    nDot    = sName.lastIndexOf('.');
        String sBase   = nDot > 0 ? sName.substring(0, nDot) : sName;
        String sExt    = nDot > 0 ? sName.substring(nDot) : "";

        for (int n = 2; used.contains(sResult.toLowerCase()); n++) {
            sResult = sBase + "(" + n + ")" + sExt;
        }
        used.add(sResult.toLowerCase());
        return sResult;
    }

    // 쉼표 구분 숫자 목록 (잘못된 값 · 중복 제외, 순서 유지)
    private List<Long> toLongList(String s) {
        Set<Long> set = new LinkedHashSet<>();
        if (s != null) {
            for (String sPart : s.split(",")) {
                Long n = toLong(sPart);
                if (n != null) set.add(n);
            }
        }
        return new ArrayList<>(set);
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
