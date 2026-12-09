package erp.sys.web;

import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import jakarta.annotation.Resource;
import jakarta.servlet.ServletContext;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MultipartHttpServletRequest;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.HtmlSanitizer;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import erp.core.util.UploadFileStore;
import lombok.extern.slf4j.Slf4j;

/**
 * 공지사항등록 : 공지사항(bsys.sys_notice) · 첨부파일(bsys.sys_notice_file) 조회 · 저장 · 파일 올리기
 * <pre>
 * - 조회 · 저장 : 공통 서비스 (패턴 A : saveAll, 프로그램별 Service · Mapper 없음)
 * - 저장 : 첨부파일 삭제 행 → 공지 (신규 · 수정 · 삭제) 한 트랜잭션, 공지 삭제 시 첨부 행은 외래키(on delete cascade)로 삭제
 *          저장이 끝난 뒤 지운 첨부의 서버 파일 삭제 (실패해도 저장은 유지, 로그만 남김)
 *          신규 공지 ID 는 outSaveNotice (CLIENT_KEY → NOTICE_ID) 로 돌려줌 → 화면이 이어서 첨부파일을 올림
 * - 파일 올리기(saveNoticeFile.do) : 넥사크로 FileUpTransfer (multipart), 요청 1건 = 파일 1개 이상
 *          확장자 · 크기 확인 (프로파일 NOTICE_FILE_EXT · NOTICE_FILE_MAX_MB), 저장 폴더 NOTICE_FILE_PATH (기본 웹 루트\WEB-INF\import\sys)
 *          dispatcher-servlet.xml multipartResolver · web.xml action 서블릿 multipart-config 필요
 * - 내려받기 · 게시 중 공지 조회는 SYS14010PController (공지사항 팝업 · 홈 공용)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.04  Built1    최초 생성
 * 2026.12.04  Built1    첨부파일 기본 저장 폴더 WEB-INF/import/sys (웹 루트 기준, 업무 약어 → 년월)
 * 2026.12.09  Built1    내용 편집기 HTML 정리 (HtmlSanitizer, 글 + 이미지 붙여넣기)
 * 2026.12.09  Built1    첨부 최대 크기 상한 20 → 50MB (프로파일 NOTICE_FILE_MAX_MB 1 ~ 50, web.xml 50MB)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "sys/SYS14010M")
public class SYS14010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "SYS14010M";

    // 프로파일 (첨부파일 저장 폴더 · 최대 크기 · 확장자) 와 기본값
    public  static final String PROFILE_FILE_PATH   = "NOTICE_FILE_PATH";
    public  static final String PROFILE_FILE_MAX_MB = "NOTICE_FILE_MAX_MB";
    public  static final String PROFILE_FILE_EXT    = "NOTICE_FILE_EXT";
    public  static final String DEFAULT_FILE_PATH   = "WEB-INF/import/sys";   // 웹 루트 기준, 업무 약어(sys · com · hrm) 폴더 (브라우저로 직접 열 수 없는 WEB-INF 아래)
    private static final int    DEFAULT_MAX_MB      = 10;
    private static final int    LIMIT_MAX_MB        = 50;     // web.xml multipart max-file-size (50MB) · nginx client_max_body_size
    private static final String DEFAULT_FILE_EXT    = "pdf,hwp,hwpx,doc,docx,xls,xlsx,ppt,pptx,txt,csv,zip,jpg,jpeg,png,gif";

    // 행 상태 키 · 값 (공통 서비스와 같음)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    @Resource(name = "commonService")
    private CommonService commonService;

    // 첨부파일 저장 폴더 상대 경로 기준 (웹 루트)
    @Autowired
    private ServletContext servletContext;

    /**
     * 공지 목록 조회 (내용 · 첨부 건수 · 게시상태 포함)
     * @param inSearch 조회조건 (SEARCH_TXT, POST_STAT_CD : POST 게시중 · WAIT 게시예정 · END 게시종료, USE_YN)
     * @return outSelectNoticeList
     */
    @RequestMapping(value = "selectNoticeList.do")
    public NexacroResult selectNoticeList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectNoticeList");

        return result;
    }

    /**
     * 선택한 공지의 첨부파일 목록 조회
     * @param inSearch 조회조건 (NOTICE_ID)
     * @return outSelectNoticeFileList
     */
    @RequestMapping(value = "selectNoticeFileList.do")
    public NexacroResult selectNoticeFileList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectNoticeFileList");

        return result;
    }

    /**
     * 공지 · 첨부파일(삭제 행) 저장
     * @param inNotice 공지 목록 (변경 행, 신규 행은 CLIENT_KEY 포함)
     * @param inFile   선택한 공지의 첨부파일 (변경 행 : 삭제 행만 처리, 신규 파일은 saveNoticeFile.do 로 올림)
     * @return outSaveNotice (CLIENT_KEY, NOTICE_ID : 신규 공지), saveCount
     */
    @RequestMapping(value = "saveNotice.do")
    public NexacroResult saveNotice(@ParamDataSet(name = "inNotice", required = false) List<Map<String, Object>> inNotice
                                  , @ParamDataSet(name = "inFile",   required = false) List<Map<String, Object>> inFile) throws Exception {

        NexacroResult result = new NexacroResult();

        List<Map<String, Object>> noticeRows = inNotice == null ? Collections.emptyList() : inNotice;

        // 0. 내용 : 편집기 HTML (글 + 이미지) → 허용한 태그 · 속성만 남김
        for (Map<String, Object> row : noticeRows) {
            if (rowType(row) == DataSet.ROW_TYPE_DELETED || row.get("NOTICE_CONTENT") == null) continue;
            row.put("NOTICE_CONTENT", HtmlSanitizer.clean(String.valueOf(row.get("NOTICE_CONTENT"))));
        }

        // 1. 첨부파일 : 삭제 행만 (화면에서 추가만 하고 아직 올리지 않은 행 등은 제외)
        List<Map<String, Object>> fileDeletes = new ArrayList<>();
        if (inFile != null) {
            for (Map<String, Object> row : inFile) {
                if (rowType(row) == DataSet.ROW_TYPE_DELETED && row.get("FILE_SEQ") != null) fileDeletes.add(row);
            }
        }

        // 2. 저장 후 지울 서버 파일 (저장 전에 DB 에서 경로 확인 : 화면 값은 쓰지 않음)
        List<String> delPaths = new ArrayList<>();
        for (Map<String, Object> row : fileDeletes) {
            String sPath = commonService.selectOne(PROGRAM_ID + ".selectNoticeFilePath", row);
            if (sPath != null) delPaths.add(sPath);
        }
        for (Map<String, Object> row : noticeRows) {
            if (rowType(row) != DataSet.ROW_TYPE_DELETED) continue;
            List<Map<String, Object>> files = commonService.selectList(PROGRAM_ID + ".selectNoticeFilePathList", row);
            for (Map<String, Object> f : files) {
                Object oPath = f.get("SAVE_FILE_PATH");
                if (oPath != null) delPaths.add(String.valueOf(oPath));
            }
        }

        // 3. 저장 : 첨부 삭제 → 공지 (한 트랜잭션, 신규 공지 NOTICE_ID 는 insertNotice selectKey 로 행에 채워짐)
        Map<String, Integer> countMap = commonService.saveAll(PROGRAM_ID, "NoticeFile", fileDeletes, "Notice", noticeRows);

        int saveCount = 0;
        for (Integer n : countMap.values()) saveCount += n == null ? 0 : n;

        // 4. 신규 공지 ID 돌려주기 (화면 CLIENT_KEY 기준)
        List<Map<String, Object>> saved = new ArrayList<>();
        for (Map<String, Object> row : noticeRows) {
            if (rowType(row) != DataSet.ROW_TYPE_INSERTED) continue;
            Map<String, Object> m = new HashMap<>();
            m.put("CLIENT_KEY", row.get("CLIENT_KEY"));
            m.put("NOTICE_ID",  row.get("NOTICE_ID"));
            saved.add(m);
        }
        result.addDataSet("outSaveNotice", saved);

        // 5. 지운 첨부의 서버 파일 삭제 (저장이 끝난 뒤, 실패해도 저장 결과는 유지)
        if (!delPaths.isEmpty()) {
            File objBase = UploadFileStore.baseDir(profile(PROFILE_FILE_PATH), DEFAULT_FILE_PATH, servletContext);
            for (String sPath : delPaths) {
                File objFile = UploadFileStore.resolve(objBase, sPath);
                if (!UploadFileStore.deleteQuietly(objFile)) {
                    log.warn("## [ SYS14010M.saveNotice ] 첨부파일 삭제 실패 (없거나 사용 중) : {}", sPath);
                }
            }
        }

        log.debug("## [ SYS14010M.saveNotice ] saveCount : {}, 첨부 삭제 : {}", saveCount, delPaths.size());

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 첨부파일 올리기 (넥사크로 FileUpTransfer : multipart)
     * @param request multipart 요청 (POST 값 NOTICE_ID, 파일 1개 이상)
     * @return outSaveNoticeFile (FILE_SEQ, FILE_NM, FILE_SIZE), saveCount
     */
    @RequestMapping(value = "saveNoticeFile.do")
    public NexacroResult saveNoticeFile(MultipartHttpServletRequest request) throws Exception {

        NexacroResult result = new NexacroResult();

        // 1. 로그인 확인 (없으면 JM-ERR-10000), 공지 확인
        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();

        Map<String, Object> param = new HashMap<>();
        param.put("NOTICE_ID", toLong(request.getParameter("NOTICE_ID")));

        Integer nCnt = param.get("NOTICE_ID") == null ? null : commonService.selectOne(PROGRAM_ID + ".selectNoticeCnt", param);
        if (nCnt == null || nCnt == 0) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10330"));   // 공지사항을 찾을 수 없습니다. 다시 조회해 주세요.
        }

        // 2. 파일 확인 : 확장자 · 크기 (모든 파일 확인 후 저장)
        int         nMaxMb = maxMb();
        Set<String> setExt = UploadFileStore.extensionSet(profile(PROFILE_FILE_EXT), DEFAULT_FILE_EXT);

        List<MultipartFile> files = new ArrayList<>();
        for (List<MultipartFile> list : request.getMultiFileMap().values()) {
            for (MultipartFile f : list) {
                if (f == null || f.isEmpty()) continue;

                String sName = UploadFileStore.cleanFileName(f.getOriginalFilename());
                if (sName.isEmpty() || !setExt.contains(UploadFileStore.extension(sName))) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10310", sName));   // 허용되지 않은 첨부파일 형식입니다. ({1})
                }
                if (f.getSize() > nMaxMb * 1024L * 1024L) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10300", nMaxMb, sName));   // 첨부파일 크기가 {1}MB를 넘습니다. ({2})
                }
                files.add(f);
            }
        }

        // 3. 서버 폴더에 저장 → DB 등록 (DB 오류 시 이번에 저장한 파일 삭제)
        File objBase = UploadFileStore.baseDir(profile(PROFILE_FILE_PATH), DEFAULT_FILE_PATH, servletContext);

        List<File>                savedFiles = new ArrayList<>();
        List<Map<String, Object>> rows       = new ArrayList<>();
        try {
            for (MultipartFile f : files) {
                String sRel    = UploadFileStore.newRelativePath();
                File   objFile = UploadFileStore.resolve(objBase, sRel);
                if (objFile == null) {
                    throw new IllegalStateException(MessageFinder.getMessage("JM-ERR-10180", sRel));   // 첨부파일 저장 폴더를 사용할 수 없습니다. ({1})
                }
                if (!objFile.getParentFile().isDirectory() && !objFile.getParentFile().mkdirs()) {
                    throw new IllegalStateException(MessageFinder.getMessage("JM-ERR-10180", objFile.getParent()));   // 첨부파일 저장 폴더를 사용할 수 없습니다. ({1})
                }

                f.transferTo(objFile);
                savedFiles.add(objFile);

                Map<String, Object> row = new HashMap<>();
                row.put(ROW_TYPE_KEY,     DataSet.ROW_TYPE_INSERTED);
                row.put("NOTICE_ID",      param.get("NOTICE_ID"));
                row.put("FILE_NM",        UploadFileStore.cleanFileName(f.getOriginalFilename()));
                row.put("SAVE_FILE_PATH", sRel);
                row.put("FILE_SIZE",      f.getSize());
                rows.add(row);
            }

            int saveCount = commonService.saveList(PROGRAM_ID, "NoticeFile", rows);

            commonService.addSaveCount(result, saveCount);

        } catch (Exception e) {
            for (File objFile : savedFiles) UploadFileStore.deleteQuietly(objFile);
            throw e;
        }

        // 4. 결과 : 등록한 파일 (FILE_SEQ 는 insertNoticeFile selectKey)
        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            Map<String, Object> m = new HashMap<>();
            m.put("FILE_SEQ",  row.get("FILE_SEQ"));
            m.put("FILE_NM",   row.get("FILE_NM"));
            m.put("FILE_SIZE", row.get("FILE_SIZE"));
            out.add(m);
        }
        result.addDataSet("outSaveNoticeFile", out);

        log.debug("## [ SYS14010M.saveNoticeFile ] NOTICE_ID : {}, 파일 : {}건, 사용자 : {}", param.get("NOTICE_ID"), rows.size(), sUserId);

        return result;
    }

    // 첨부파일 최대 크기(MB) : 프로파일 NOTICE_FILE_MAX_MB (1 ~ 50, 그 외 · 미등록 10)
    private int maxMb() {
        try {
            int n = Integer.parseInt(String.valueOf(profile(PROFILE_FILE_MAX_MB)).trim());
            return (n >= 1 && n <= LIMIT_MAX_MB) ? n : DEFAULT_MAX_MB;
        } catch (NumberFormatException e) {
            return DEFAULT_MAX_MB;
        }
    }

    // 프로파일 값 (없으면 null)
    private String profile(String sProfileCd) {
        return commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", sProfileCd));
    }

    // 행 상태 (숫자 · 문자 모두 대응, 없으면 -1)
    private int rowType(Map<String, Object> row) {
        Object obj = row.get(ROW_TYPE_KEY);
        if (obj instanceof Number) return ((Number) obj).intValue();
        try {
            return obj == null ? -1 : Integer.parseInt(String.valueOf(obj));
        } catch (NumberFormatException e) {
            return -1;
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
