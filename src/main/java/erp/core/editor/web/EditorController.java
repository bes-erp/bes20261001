package erp.core.editor.web;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.nio.file.Files;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;

import jakarta.annotation.Resource;
import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MultipartHttpServletRequest;

import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import erp.core.util.UploadFileStore;
import lombok.extern.slf4j.Slf4j;

/**
 * 편집기(webapp/editor/besEditor.html) 이미지 올리기 · 보기
 * <pre>
 * - uploadImage.do : 붙여넣기 · 끌어다 놓기 · [이미지] 버튼으로 넣은 이미지 1개 저장 → JSON { result, url, message }
 *                    로그인 필요, 형식(png · jpg · jpeg · gif · webp · bmp) · 실제 파일 내용(앞부분 서명) · 크기 확인
 *                    저장 : 프로파일 EDITOR_IMAGE_PATH (없으면 WEB-INF/import/editor) / yyyyMM / 임의값.확장자
 *                    크기 : 프로파일 EDITOR_IMAGE_MAX_MB (1 ~ 20, 없으면 10)
 * - image.do       : 이미지 보기 (로그인 필요, 주소 형식이 맞지 않거나 저장 폴더 밖이면 404)
 * - 이미지 주소는 편집기 위치(webapp/editor) 기준 "../core/editor/image.do?f=..." 로 내용에 저장
 *   (HtmlSanitizer 는 이 주소의 이미지만 남김)
 * - 넥사크로 Dataset 이 아닌 일반 요청 (편집기 fetch · img 태그) → 응답을 직접 씀
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.09  Built1    최초 생성 (화면수정요청 COM13010M · 공지사항 SYS14010M · SYS14010P)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "core/editor")
public class EditorController {

    // SQL 네임스페이스 (프로파일 값 조회)
    private static final String SQL_NS = "Editor";

    public  static final String PROFILE_IMAGE_PATH   = "EDITOR_IMAGE_PATH";
    public  static final String PROFILE_IMAGE_MAX_MB = "EDITOR_IMAGE_MAX_MB";
    public  static final String DEFAULT_IMAGE_PATH   = "WEB-INF/import/editor";   // 웹 루트 기준 (브라우저로 직접 열 수 없는 WEB-INF 아래)
    private static final int    DEFAULT_MAX_MB       = 10;
    private static final int    LIMIT_MAX_MB         = 20;     // web.xml multipart max-file-size

    private static final List<String> IMAGE_EXT = List.of("png", "jpg", "jpeg", "gif", "webp", "bmp");
    private static final Pattern      FILE_KEY  = Pattern.compile("^\\d{6}/[0-9a-f]{32}\\.(png|jpg|jpeg|gif|webp|bmp)$");
    private static final String       IMAGE_URL = "../core/editor/image.do?f=";

    @Resource(name = "commonService")
    private CommonService commonService;

    @Autowired
    private ServletContext servletContext;

    /**
     * 이미지 올리기 (편집기 fetch, 파일 1개 : 이름 file)
     * @param request multipart 요청
     * @param response JSON { "result" : "OK" · "ERR", "url" : 이미지 주소, "message" : 오류 }
     */
    @RequestMapping(value = "uploadImage.do")
    public void uploadImage(MultipartHttpServletRequest request, HttpServletResponse response) throws Exception {

        try {
            // 1. 로그인 확인
            String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();

            MultipartFile f = request.getFile("file");
            if (f == null || f.isEmpty()) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10470", ""));   // 이미지 파일만 올릴 수 있습니다. ({1})
            }

            // 2. 형식 · 크기 · 내용 확인
            String sName = UploadFileStore.cleanFileName(f.getOriginalFilename());
            String sExt  = UploadFileStore.extension(sName);
            if ("jpeg".equals(sExt)) sExt = "jpg";

            String sType = f.getContentType() == null ? "" : f.getContentType().toLowerCase(Locale.ROOT);
            if (!IMAGE_EXT.contains(sExt) || !sType.startsWith("image/")) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10470", sName));   // 이미지 파일만 올릴 수 있습니다. ({1})
            }

            int nMaxMb = maxMb();
            if (f.getSize() > nMaxMb * 1024L * 1024L) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10480", nMaxMb));   // 이미지 크기가 {1}MB를 넘습니다.
            }

            byte[] head = new byte[16];
            int    nRead;
            try (InputStream in = f.getInputStream()) {
                nRead = in.readNBytes(head, 0, head.length);
            }
            String sReal = imageType(head, nRead);
            if (sReal == null) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10470", sName));   // 이미지 파일만 올릴 수 있습니다. ({1})
            }

            // 3. 저장 : 폴더 / yyyyMM / 임의값.실제형식
            File   objBase = UploadFileStore.baseDir(profile(PROFILE_IMAGE_PATH), DEFAULT_IMAGE_PATH, servletContext);
            String sKey    = UploadFileStore.newRelativePath() + "." + sReal;
            File   objFile = UploadFileStore.resolve(objBase, sKey);

            if (objFile == null || (!objFile.getParentFile().isDirectory() && !objFile.getParentFile().mkdirs())) {
                throw new IllegalStateException(MessageFinder.getMessage("JM-ERR-10180", sKey));   // 첨부파일 저장 폴더를 사용할 수 없습니다. ({1})
            }
            f.transferTo(objFile);

            log.debug("## [ core/editor.uploadImage ] {} ({} byte, {}) 사용자 : {}", sKey, f.getSize(), sName, sUserId);

            writeJson(response, "OK", IMAGE_URL + sKey, "");

        } catch (Exception e) {
            log.warn("## [ core/editor.uploadImage ] {}", e.getMessage());
            writeJson(response, "ERR", "", e.getMessage() == null ? e.getClass().getSimpleName() : e.getMessage());
        }
    }

    /**
     * 이미지 보기 (img 태그 · 새 창)
     * @param request  f : yyyyMM/임의값.확장자
     * @param response 이미지 (없으면 404)
     */
    @RequestMapping(value = "image.do")
    public void image(HttpServletRequest request, HttpServletResponse response) throws Exception {

        SessionUserInfo.getLoginUserRequired();

        String sKey = request.getParameter("f");
        File   objFile = null;

        if (sKey != null && FILE_KEY.matcher(sKey).matches()) {
            File objBase = UploadFileStore.baseDir(profile(PROFILE_IMAGE_PATH), DEFAULT_IMAGE_PATH, servletContext);
            objFile = UploadFileStore.resolve(objBase, sKey);
        }

        if (objFile == null || !objFile.isFile()) {
            log.warn("## [ core/editor.image ] 이미지 없음 : {}", sKey);
            response.setStatus(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String sExt = UploadFileStore.extension(objFile.getName());
        response.setContentType("jpg".equals(sExt) ? "image/jpeg" : "image/" + sExt);
        response.setContentLengthLong(objFile.length());
        response.setHeader("Cache-Control", "private, max-age=86400");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("Content-Security-Policy", "default-src 'none'; img-src 'self'; style-src 'unsafe-inline'");

        try (InputStream in = Files.newInputStream(objFile.toPath()); OutputStream out = response.getOutputStream()) {
            in.transferTo(out);
            out.flush();
        }
    }

    // 파일 앞부분 서명으로 실제 이미지 형식 (아니면 null)
    private String imageType(byte[] b, int n) {
        if (n >= 8 && (b[0] & 0xFF) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G') return "png";
        if (n >= 3 && (b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF) return "jpg";
        if (n >= 6 && b[0] == 'G' && b[1] == 'I' && b[2] == 'F' && b[3] == '8') return "gif";
        if (n >= 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F' && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P') return "webp";
        if (n >= 2 && b[0] == 'B' && b[1] == 'M') return "bmp";
        return null;
    }

    // 최대 크기(MB) : 프로파일 EDITOR_IMAGE_MAX_MB (1 ~ 20, 그 외 · 미등록 10)
    private int maxMb() {
        try {
            int n = Integer.parseInt(String.valueOf(profile(PROFILE_IMAGE_MAX_MB)).trim());
            return (n >= 1 && n <= LIMIT_MAX_MB) ? n : DEFAULT_MAX_MB;
        } catch (NumberFormatException e) {
            return DEFAULT_MAX_MB;
        }
    }

    private String profile(String sProfileCd) {
        Map<String, Object> param = Collections.singletonMap("PROFILE_CD", sProfileCd);
        return commonService.selectOne(SQL_NS + ".selectProfileValue", param);
    }

    // JSON 응답 (편집기 fetch)
    private void writeJson(HttpServletResponse response, String sResult, String sUrl, String sMessage) throws IOException {
        if (response.isCommitted()) return;
        response.reset();
        response.setStatus(HttpServletResponse.SC_OK);
        response.setContentType("application/json; charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.getWriter().write("{\"result\":\"" + json(sResult) + "\",\"url\":\"" + json(sUrl) + "\",\"message\":\"" + json(sMessage) + "\"}");
    }

    private String json(String s) {
        if (s == null) return "";
        StringBuilder sb = new StringBuilder(s.length() + 8);
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"':  sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n");  break;
                case '\r': sb.append("\\r");  break;
                case '\t': sb.append("\\t");  break;
                case '<':  sb.append("\\u003c"); break;
                default:
                    if (c < 0x20) sb.append(String.format("\\u%04x", (int) c));
                    else sb.append(c);
            }
        }
        return sb.toString();
    }
}
