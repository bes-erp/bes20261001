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
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MultipartHttpServletRequest;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import erp.core.util.UploadFileStore;
import lombok.extern.slf4j.Slf4j;

/**
 * 결재상신 : 내 결재 문서 작성 · 임시저장 · 상신 · 회수 · 삭제, 첨부(DB blob)
 * <pre>
 * - 문서 bcom.com_appr_doc, 결재선 com_appr_line, 첨부 com_appr_file (파일 내용 blob : 다른 PC 서버로 접속해도 내려받기 가능)
 * - 결재선 칸 : 양식별 com_appr_form_line (1번 = 작성자 본인, 2번부터 결재자), 서버가 양식 칸으로 만들고 화면에서는 결재자만 받음
 *   결재자는 지금은 사용자 선택 팝업으로 고름 (조직도 개발 후 칸 이름으로 자동 지정 예정)
 * - 상태 (APPR_STATUS_CD) : TMP 임시저장 → (상신) ING 진행중 → DONE 완료 / REJ 반려, (회수) RET
 *   고치기 · 첨부 · 삭제 · 상신 : 작성자 본인, TMP · REJ · RET 상태만
 *   회수 : 작성자 본인, ING 이고 아직 아무도 승인하지 않았을 때
 * - 결재선 결과 (APPR_RESULT_CD) : 1번 SUBMIT 상신, 차례 WAIT → APPR 승인 · REJ 반려 (결재함 COM14030M)
 * - 상세 · 첨부 내려받기는 결재함(COM14030M)에서도 사용 : 작성자 또는 (상신한 문서의) 결재자만
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.10  Built1    최초 생성
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM14020M")
public class COM14020MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM14020M";

    // 행 상태 키 (공통 서비스와 같음)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    // 문서 상태 · 결재 결과 (공통코드 APPR_STATUS_CD · APPR_RESULT_CD)
    public static final String ST_TMP  = "TMP";
    public static final String ST_ING  = "ING";
    public static final String ST_DONE = "DONE";
    public static final String ST_REJ  = "REJ";
    public static final String ST_RET  = "RET";

    // 저장 동작 : 임시저장 · 상신
    private static final String ACT_SAVE   = "SAVE";
    private static final String ACT_SUBMIT = "SUBMIT";

    // 첨부 크기 · 형식 (화면수정요청 첨부와 같은 프로파일)
    private static final int    DEFAULT_MAX_MB   = 10;
    private static final int    LIMIT_MAX_MB     = 20;
    private static final int    MAX_DOWN_CNT     = 50;
    private static final String DEFAULT_FILE_EXT = "pdf,hwp,hwpx,doc,docx,xls,xlsx,ppt,pptx,txt,csv,zip,jpg,jpeg,png,gif";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 내 결재 문서 목록 · 양식 목록(콤보)
     * @param inSearch STATUS_CD (빈 값 전체), SEARCH_TXT (제목 · 양식명)
     * @return outSelectDocList, outSelectFormList
     */
    @RequestMapping(value = "selectDocList.do")
    public NexacroResult selectDocList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        param.put("USER_ID", SessionUserInfo.getLoginUserRequired().getUserId());

        commonService.select(result, PROGRAM_ID, param, "selectDocList", "selectFormList");

        return result;
    }

    /**
     * 문서 상세 : 결재선 · 첨부 목록 (작성자 또는 상신한 문서의 결재자, 결재함 COM14030M 에서도 사용)
     * @param inSearch DOC_ID
     * @return outSelectLineList, outSelectFileList
     */
    @RequestMapping(value = "selectDocDetail.do")
    public NexacroResult selectDocDetail(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(inSearch == null ? null : inSearch.get("DOC_ID"));
        checkView(db, sUserId);

        commonService.select(result, PROGRAM_ID, Collections.singletonMap("DOC_ID", db.get("DOC_ID")), "selectLineList", "selectFileList");

        return result;
    }

    /**
     * 양식 결재선 칸 (새 문서 · 양식을 바꿀 때)
     * @param inSearch FORM_CD
     * @return outSelectFormLine (LINE_SEQ, LINE_NM, 1번은 작성자 본인)
     */
    @RequestMapping(value = "selectFormLine.do")
    public NexacroResult selectFormLine(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> param = new HashMap<>();
        param.put("FORM_CD", inSearch == null ? null : str(inSearch.get("FORM_CD")));
        param.put("USER_ID", SessionUserInfo.getLoginUserRequired().getUserId());

        commonService.select(result, PROGRAM_ID, param, "selectFormLine");

        return result;
    }

    /**
     * 저장 : 임시저장(SAVE) · 상신(SUBMIT)
     * <pre>
     * - inDoc  : 문서 1행 (DOC_ID 없으면 신규, FORM_CD · DOC_TITLE · DOC_CONTENT)
     * - inLine : 결재선 (LINE_SEQ, APPROVER_USER_ID) → 칸 이름 · 개수는 서버가 양식 결재선으로 정함
     * - inFile : 첨부 삭제 행 (신규 첨부는 저장 후 saveFile.do 로 올림)
     * - 상신 : 결재자 모두 지정 · 사용 중인 사용자 · 본인 아님 · 중복 아님 (JM-ALT-10730), 1번 SUBMIT · 2번 WAIT
     * - 고칠 수 있는 문서 : 작성자 본인, TMP · REJ · RET (JM-ALT-10720), 양식은 처음 저장 후 바꿀 수 없음
     * </pre>
     * @return outSaveDoc (DOC_ID)
     */
    @RequestMapping(value = "saveDoc.do")
    public NexacroResult saveDoc(@ParamDataSet(name = "inDoc",  required = false) List<Map<String, Object>> inDoc
                               , @ParamDataSet(name = "inLine", required = false) List<Map<String, Object>> inLine
                               , @ParamDataSet(name = "inFile", required = false) List<Map<String, Object>> inFile
                               , @ParamDataSet(name = "inArg",  required = false) Map<String, Object> inArg) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        String sAction = inArg == null ? ACT_SAVE : str(inArg.get("ACTION")).toUpperCase();
        if (!ACT_SUBMIT.equals(sAction)) sAction = ACT_SAVE;

        // 1. 문서 행 (화면 행 상태와 관계없이 DOC_ID 로 신규 · 수정 판단)
        Map<String, Object> in = null;
        for (Map<String, Object> row : nvl(inDoc)) {
            if (rowType(row) != DataSet.ROW_TYPE_DELETED) { in = row; break; }
        }
        if (in == null || isEmpty(in.get("FORM_CD")) || isEmpty(in.get("DOC_TITLE"))) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
        }

        boolean bNew  = isEmpty(in.get("DOC_ID"));
        String  sForm = str(in.get("FORM_CD")).toUpperCase();
        Map<String, Object> db = null;
        if (!bNew) {
            db = selectDoc(in.get("DOC_ID"));
            checkEdit(db, sUserId);
            sForm = str(db.get("FORM_CD"));   // 양식은 처음 저장 후 바꾸지 않음
        }

        // 2. 결재선 : 양식 칸 + 화면 결재자 (LINE_SEQ 기준)
        List<Map<String, Object>> tpl = commonService.selectList(PROGRAM_ID + ".selectFormLine", formParam(sForm, sUserId));
        if (tpl == null || tpl.size() < 2) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10730", sForm));   // 결재선이 올바르지 않습니다. ({1})
        }
        Map<String, String> approvers = new HashMap<>();
        for (Map<String, Object> row : nvl(inLine)) {
            if (rowType(row) == DataSet.ROW_TYPE_DELETED) continue;
            approvers.put(String.valueOf(toInt(row.get("LINE_SEQ"))), str(row.get("APPROVER_USER_ID")).toUpperCase());
        }

        // 신규 문서ID (시퀀스, 결재선 · 첨부와 같은 트랜잭션으로 저장하려고 먼저 받음)
        Object oDocId = bNew ? commonService.selectOne(PROGRAM_ID + ".selectNewDocId", Collections.emptyMap()) : db.get("DOC_ID");

        boolean bSubmit = ACT_SUBMIT.equals(sAction);
        Set<String> used = new HashSet<>();
        int nMaxSeq = 0;
        List<Map<String, Object>> lineRows = new ArrayList<>();
        for (Map<String, Object> t : tpl) {
            int    nSeq  = toInt(t.get("LINE_SEQ"));
            String sAppr = nSeq == 1 ? sUserId : approvers.getOrDefault(String.valueOf(nSeq), "");
            String sNm   = str(t.get("LINE_NM"));
            nMaxSeq = Math.max(nMaxSeq, nSeq);

            if (bSubmit && nSeq > 1) checkApprover(sAppr, sNm, sUserId, used);

            Map<String, Object> r = new HashMap<>();
            r.put(ROW_TYPE_KEY,       DataSet.ROW_TYPE_UPDATED);   // merge (updateLine)
            r.put("DOC_ID",           oDocId);
            r.put("LINE_SEQ",         nSeq);
            r.put("LINE_NM",          sNm);
            r.put("APPROVER_USER_ID", sAppr.isEmpty() ? null : sAppr);
            r.put("SUBMIT_YN",        bSubmit ? "Y" : "N");
            lineRows.add(r);
        }

        // 양식 칸보다 많은 결재선 지우기 (양식 칸이 줄었을 때)
        Map<String, Object> trim = new HashMap<>();
        trim.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_UPDATED);
        trim.put("DOC_ID",     oDocId);
        trim.put("MAX_SEQ",    nMaxSeq);

        // 3. 문서 행
        Map<String, Object> doc = new HashMap<>();
        doc.put(ROW_TYPE_KEY,     bNew ? DataSet.ROW_TYPE_INSERTED : DataSet.ROW_TYPE_UPDATED);
        doc.put("DOC_ID",         oDocId);
        doc.put("FORM_CD",        sForm);
        doc.put("DOC_TITLE",      str(in.get("DOC_TITLE")));
        doc.put("DOC_CONTENT",    in.get("DOC_CONTENT") == null ? null : String.valueOf(in.get("DOC_CONTENT")));
        doc.put("SUBMIT_YN",      bSubmit ? "Y" : "N");

        // 4. 첨부 삭제 행
        List<Map<String, Object>> fileRows = new ArrayList<>();
        for (Map<String, Object> row : nvl(inFile)) {
            if (rowType(row) != DataSet.ROW_TYPE_DELETED || isEmpty(row.get("FILE_SEQ"))) continue;
            Map<String, Object> r = new HashMap<>();
            r.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_DELETED);
            r.put("DOC_ID",     oDocId);
            r.put("FILE_SEQ",   row.get("FILE_SEQ"));
            fileRows.add(r);
        }

        // 5. 저장 (한 트랜잭션, SQL 마다 "본인 · 고칠 수 있는 상태" 조건)
        //    결재선 · 첨부 → 문서 상태 (문서 상태가 바뀌기 전에 결재선 조건 확인 → 상태가 맞지 않으면 모두 0건)
        //    신규 문서는 먼저 임시저장(TMP)으로 넣고 같은 순서로 처리 → 마지막 DocState 에서 상태(임시저장 · 진행중) 정함
        Map<String, Object> state = new HashMap<>(doc);
        state.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_UPDATED);

        Map<String, Integer> counts = commonService.saveAll(PROGRAM_ID,
                "Doc",      bNew ? Collections.singletonList(doc) : Collections.emptyList(),
                "Line",     lineRows,
                "LineTrim", Collections.singletonList(trim),
                "File",     fileRows,
                "DocState", Collections.singletonList(state));

        if (nz(counts.get("DocState")) < 1) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10720", bNew ? str(in.get("DOC_TITLE")) : str(db.get("DOC_TITLE"))));   // 고칠 수 없는 문서입니다. ({1}) ...
        }

        Map<String, Object> out = new HashMap<>();
        out.put("DOC_ID", oDocId);
        result.addDataSet("outSaveDoc", Collections.singletonList(out));
        commonService.addSaveCount(result, 1);

        log.debug("## [ COM14020M.saveDoc ] {} : DOC_ID {}, 결재선 {}칸, 첨부 삭제 {}건, 사용자 : {}", sAction, oDocId, lineRows.size(), fileRows.size(), sUserId);

        return result;
    }

    /**
     * 삭제 : 작성자 본인, TMP · REJ · RET (결재선 · 첨부도 함께 삭제)
     * @param inArg DOC_ID
     */
    @RequestMapping(value = "deleteDoc.do")
    public NexacroResult deleteDoc(@ParamDataSet(name = "inArg", required = false) Map<String, Object> inArg) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(inArg == null ? null : inArg.get("DOC_ID"));
        checkEdit(db, sUserId);

        Map<String, Object> row = new HashMap<>();
        row.put(ROW_TYPE_KEY,     DataSet.ROW_TYPE_DELETED);
        row.put("DOC_ID",         db.get("DOC_ID"));
        row.put("WRITER_USER_ID", sUserId);

        int nCnt = nz(commonService.saveAll(PROGRAM_ID, "Doc", Collections.singletonList(row)).get("Doc"));
        if (nCnt < 1) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10720", str(db.get("DOC_TITLE"))));   // 고칠 수 없는 문서입니다. ({1}) ...
        }
        commonService.addSaveCount(result, nCnt);

        return result;
    }

    /**
     * 회수 : 작성자 본인, 진행중(ING)이고 아직 아무도 승인하지 않았을 때 → RET (고쳐서 다시 상신)
     * @param inArg DOC_ID
     */
    @RequestMapping(value = "retrieveDoc.do")
    public NexacroResult retrieveDoc(@ParamDataSet(name = "inArg", required = false) Map<String, Object> inArg) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(inArg == null ? null : inArg.get("DOC_ID"));

        Map<String, Object> row = new HashMap<>();
        row.put(ROW_TYPE_KEY,     DataSet.ROW_TYPE_UPDATED);
        row.put("DOC_ID",         db.get("DOC_ID"));
        row.put("WRITER_USER_ID", sUserId);

        // 문서 → 회수 (조건 : 본인 · 진행중 · 승인한 사람 없음), 결재선 결과 지우기 (회수된 문서만)
        Map<String, Integer> counts = commonService.saveAll(PROGRAM_ID, "Retrieve", Collections.singletonList(row), "RetrieveLine", Collections.singletonList(new HashMap<>(row)));
        if (nz(counts.get("Retrieve")) < 1) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10740", str(db.get("DOC_TITLE"))));   // 처리할 수 없는 문서입니다. ({1}) 다시 조회해 주세요.
        }
        commonService.addSaveCount(result, 1);

        log.debug("## [ COM14020M.retrieveDoc ] DOC_ID {}, 사용자 : {}", db.get("DOC_ID"), sUserId);

        return result;
    }

    /**
     * 첨부 올리기 (FileUpTransfer, 파일 1개씩) : 작성자 본인 · 고칠 수 있는 문서, 파일 내용은 DB blob
     * @param request multipart (DOC_ID, 파일)
     * @return outSaveFile (FILE_SEQ, FILE_NM, FILE_SIZE)
     */
    @RequestMapping(value = "saveFile.do")
    public NexacroResult saveFile(MultipartHttpServletRequest request) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(request.getParameter("DOC_ID"));
        checkEdit(db, sUserId);

        int         nMaxMb = maxMb();
        Set<String> setExt = UploadFileStore.extensionSet(profile("REQ_FILE_EXT"), DEFAULT_FILE_EXT);

        List<Map<String, Object>> rows = new ArrayList<>();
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

                Map<String, Object> row = new HashMap<>();
                row.put(ROW_TYPE_KEY,     DataSet.ROW_TYPE_INSERTED);
                row.put("DOC_ID",         db.get("DOC_ID"));
                row.put("WRITER_USER_ID", sUserId);
                row.put("FILE_NM",        sName);
                row.put("FILE_SIZE",      f.getSize());
                row.put("FILE_DATA",      f.getBytes());
                rows.add(row);
            }
        }

        int nCnt = rows.isEmpty() ? 0 : nz(commonService.saveAll(PROGRAM_ID, "File", rows).get("File"));
        if (nCnt < rows.size()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10720", str(db.get("DOC_TITLE"))));   // 고칠 수 없는 문서입니다. ({1}) ...
        }

        List<Map<String, Object>> out = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            Map<String, Object> m = new HashMap<>();
            m.put("FILE_SEQ",  row.get("FILE_SEQ"));
            m.put("FILE_NM",   row.get("FILE_NM"));
            m.put("FILE_SIZE", row.get("FILE_SIZE"));
            out.add(m);
        }
        result.addDataSet("outSaveFile", out);

        log.debug("## [ COM14020M.saveFile ] DOC_ID {}, 파일 {}건, 사용자 : {}", db.get("DOC_ID"), rows.size(), sUserId);

        return result;
    }

    /**
     * 첨부 내려받기 (FileDownTransfer) : 작성자 또는 상신한 문서의 결재자, 1개 원래 파일 · 여러 개 zip
     * @param request DOC_ID, FILE_SEQ (쉼표 구분)
     */
    @RequestMapping(value = "downloadFile.do")
    public void downloadFile(HttpServletRequest request, HttpServletResponse response) throws Exception {
        try {
            writeFile(request, response);
        } catch (IllegalArgumentException e) {
            log.warn("## [ COM14020M.downloadFile ] {}", e.getMessage());
            if (!response.isCommitted()) {
                response.reset();
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                response.setContentType("text/plain; charset=UTF-8");
                response.getWriter().write(e.getMessage() == null ? "" : e.getMessage());
            }
        }
    }

    // 내려받기 본 처리
    private void writeFile(HttpServletRequest request, HttpServletResponse response) throws Exception {

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> db = selectDoc(request.getParameter("DOC_ID"));
        checkView(db, sUserId);

        Set<Long> seqs = new LinkedHashSet<>();
        for (String s : String.valueOf(request.getParameter("FILE_SEQ")).split(",")) {
            try { seqs.add(Long.valueOf(s.trim())); } catch (NumberFormatException e) { /* 무시 */ }
        }
        if (seqs.isEmpty() || seqs.size() > MAX_DOWN_CNT) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", String.valueOf(request.getParameter("FILE_SEQ"))));   // 첨부파일을 찾을 수 없습니다. ({1})
        }

        List<String> names = new ArrayList<>();
        List<byte[]> datas = new ArrayList<>();
        for (Long nSeq : seqs) {
            Map<String, Object> p = new HashMap<>();
            p.put("DOC_ID",   db.get("DOC_ID"));
            p.put("FILE_SEQ", nSeq);
            Map<String, Object> row = commonService.selectOne(PROGRAM_ID + ".selectFileData", p);
            Object oData = row == null ? null : row.get("FILE_DATA");
            if (!(oData instanceof byte[])) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10320", String.valueOf(nSeq)));   // 첨부파일을 찾을 수 없습니다. ({1})
            }
            names.add(String.valueOf(row.get("FILE_NM")));
            datas.add((byte[]) oData);
        }

        if (datas.size() == 1) {
            writeHeader(response, names.get(0), "application/octet-stream");
            response.setContentLengthLong(datas.get(0).length);
            try (OutputStream out = response.getOutputStream()) {
                out.write(datas.get(0));
                out.flush();
            }
            return;
        }

        writeHeader(response, safeName(str(db.get("DOC_TITLE"))) + "_첨부.zip", "application/zip");
        Set<String> used = new HashSet<>();
        try (ZipOutputStream zip = new ZipOutputStream(response.getOutputStream(), StandardCharsets.UTF_8)) {
            for (int i = 0; i < datas.size(); i++) {
                zip.putNextEntry(new ZipEntry(uniqueName(names.get(i), used)));
                zip.write(datas.get(i));
                zip.closeEntry();
            }
            zip.finish();
        }
    }

    /* =====================================================================
     * 결재함(COM14030M) 등에서 같이 쓰는 함수
     * ===================================================================== */

    /**
     * 문서 1건 (DB 값), 없으면 JM-ALT-10710
     * @param oDocId  문서ID
     * @param service 공통 서비스
     * @return DOC_ID, FORM_CD, DOC_TITLE, STATUS_CD, WRITER_USER_ID, CUR_SEQ, LINE_CNT, APPROVER_LIST(쉼표), APPR_CNT(승인 수)
     */
    public static Map<String, Object> selectDoc(Object oDocId, CommonService service) {
        Map<String, Object> db = null;
        if (oDocId != null && !String.valueOf(oDocId).trim().isEmpty()) {
            try {
                db = service.selectOne(PROGRAM_ID + ".selectDoc", Collections.singletonMap("DOC_ID", Long.valueOf(String.valueOf(oDocId).trim())));
            } catch (NumberFormatException e) {
                db = null;
            }
        }
        if (db == null) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10710"));   // 문서를 찾을 수 없습니다. 다시 조회해 주세요.
        }
        return db;
    }

    /**
     * 볼 수 있는 사람인지 : 작성자, 또는 임시저장이 아닌 문서의 결재자 (아니면 JM-ALT-10750)
     * @param db      selectDoc 결과
     * @param sUserId 로그인 사용자
     */
    public static void checkView(Map<String, Object> db, String sUserId) {
        String sUser = sUserId == null ? "" : sUserId.trim().toUpperCase();
        boolean bWriter = sUser.equalsIgnoreCase(String.valueOf(db.get("WRITER_USER_ID")));
        boolean bAppr   = !ST_TMP.equals(String.valueOf(db.get("STATUS_CD")))
                          && ("," + String.valueOf(db.get("APPROVER_LIST")).toUpperCase() + ",").contains("," + sUser + ",");
        if (!bWriter && !bAppr) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10750"));   // 볼 수 없는 문서입니다.
        }
    }

    /* =====================================================================
     * 내부 함수
     * ===================================================================== */

    private Map<String, Object> selectDoc(Object oDocId) {
        return selectDoc(oDocId, commonService);
    }

    // 고칠 수 있는 문서 : 작성자 본인, 임시저장 · 반려 · 회수 (아니면 JM-ALT-10720)
    private void checkEdit(Map<String, Object> db, String sUserId) {
        String sSt = str(db.get("STATUS_CD"));
        if (!str(db.get("WRITER_USER_ID")).equalsIgnoreCase(sUserId) || !(ST_TMP.equals(sSt) || ST_REJ.equals(sSt) || ST_RET.equals(sSt))) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10720", str(db.get("DOC_TITLE"))));   // 고칠 수 없는 문서입니다. ({1}) ...
        }
    }

    // 상신 결재자 : 지정 · 본인 아님 · 중복 아님 · 사용 중인 사용자 (아니면 JM-ALT-10730 + 칸 이름)
    private void checkApprover(String sAppr, String sLineNm, String sUserId, Set<String> used) {
        boolean bOk = !sAppr.isEmpty() && !sAppr.equalsIgnoreCase(sUserId) && used.add(sAppr)
                      && toInt(commonService.selectOne(PROGRAM_ID + ".selectUserCnt", Collections.singletonMap("APPROVER_USER_ID", sAppr))) > 0;
        if (!bOk) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10730", sLineNm + (sAppr.isEmpty() ? "" : " " + sAppr)));   // 결재선이 올바르지 않습니다. ({1})
        }
    }

    private Map<String, Object> formParam(String sForm, String sUserId) {
        Map<String, Object> p = new HashMap<>();
        p.put("FORM_CD", sForm);
        p.put("USER_ID", sUserId);
        return p;
    }

    // 첨부 최대 크기(MB) : 프로파일 REQ_FILE_MAX_MB (1 ~ 20, 그 외 10)
    private int maxMb() {
        try {
            int n = Integer.parseInt(str(profile("REQ_FILE_MAX_MB")));
            return (n >= 1 && n <= LIMIT_MAX_MB) ? n : DEFAULT_MAX_MB;
        } catch (NumberFormatException e) {
            return DEFAULT_MAX_MB;
        }
    }

    private String profile(String sProfileCd) {
        return commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", sProfileCd));
    }

    private void writeHeader(HttpServletResponse response, String sName, String sContentType) {
        String sEnc = URLEncoder.encode(sName, StandardCharsets.UTF_8).replace("+", "%20");
        response.setContentType(sContentType);
        response.setHeader("Content-Disposition", "attachment; filename=\"" + sEnc + "\"; filename*=UTF-8''" + sEnc);
        response.setHeader("Cache-Control", "no-store");
    }

    // zip 이름용 : 파일명에 쓸 수 없는 글자 빼기, 길면 자름
    private String safeName(String s) {
        String r = s.replaceAll("[\\\\/:*?\"<>|\\r\\n\\t]", " ").trim();
        if (r.isEmpty()) r = "결재문서";
        return r.length() > 60 ? r.substring(0, 60) : r;
    }

    private String uniqueName(String sName, Set<String> used) {
        String sResult = sName;
        int    nDot    = sName.lastIndexOf('.');
        String sBase   = nDot > 0 ? sName.substring(0, nDot) : sName;
        String sExt    = nDot > 0 ? sName.substring(nDot) : "";
        for (int n = 2; used.contains(sResult.toLowerCase()); n++) sResult = sBase + "(" + n + ")" + sExt;
        used.add(sResult.toLowerCase());
        return sResult;
    }

    private static List<Map<String, Object>> nvl(List<Map<String, Object>> list) {
        return list == null ? Collections.emptyList() : list;
    }

    private static int rowType(Map<String, Object> row) {
        Object obj = row.get(ROW_TYPE_KEY);
        if (obj instanceof Number) return ((Number) obj).intValue();
        try {
            return obj == null ? -1 : Integer.parseInt(String.valueOf(obj));
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private static int toInt(Object o) {
        if (o instanceof Number) return ((Number) o).intValue();
        try {
            return o == null ? 0 : Integer.parseInt(String.valueOf(o).trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static int nz(Integer n) {
        return n == null ? 0 : n;
    }

    private static boolean isEmpty(Object o) {
        return o == null || String.valueOf(o).trim().isEmpty();
    }

    private static String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }
}
