package erp.hrm.web;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
 * 조직도등록 : 부서(bhrm.hrm_dept) 트리 · 소속 인원(bhrm.hrm_emp) 조회 · 저장 (공통 서비스 사용 : 패턴 A)
 * <pre>
 * - 조회 : 법인 → 부서 트리(outSelectDeptTree) + 사원(outSelectEmpList, 퇴직 포함)
 * - 저장 : 사원 (삭제 · 수정 · 신규) - 부서는 조회만 (부서 저장은 부서등록 HRM11030M)
 *   · 인원 수정 권한 : 프로파일 ORG_EDIT_USER_LIST 사용자만 (JM-ALT-10600)
 *   · 사원 : 사번 · 성명 필수, 사번 중복 불가 (다른 법인 포함), 부서는 그 법인에 있는 부서
 * - 사원의 로그인 계정 연결 칸은 LINK_USER_ID (USER_ID 는 공통 저장에서 세션 사용자로 쓰임)
 *   · 있는 사용자(com_user)만, 한 계정은 한 사원에만 (다른 법인 사원 포함) → 결재선을 조직도에서 가져올 때 사용
 *   · 저장하면 그 계정의 사용자명을 사원 성명으로 맞춤 (로그인 이름 · 결재칸 · 양식 성명 칸)
 *
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.14    Built1      최초 생성
 * 2026.12.14    Built1      사원 로그인 계정(LINK_USER_ID) 확인 : 없는 사용자 · 다른 사원에 이미 연결된 사용자 저장 불가
 * 2026.12.14    Built1      사원 저장 시 연결된 로그인 계정의 사용자명(com_user.user_name) = 사원 성명 (updateLinkUserNm)
 * 2026.12.14    Built1      부서 저장을 부서등록(HRM11030MController) 으로 옮김 → 사원만 저장
 * 2026.12.14    Built1      인원 수정 권한 : 프로파일 ORG_EDIT_USER_LIST 사용자만 저장 (아니면 JM-ALT-10600)
 * 2026.12.15    Built1      조직도 차수 : 차수 목록 · 차수 조직도 조회, 새 차수(지금 조직 / 과거 차수 불러오기) · 임시저장 · 확정(부서 반영) · 삭제
 *                           (수정은 ORG_EDIT_USER_LIST 사용자, 임시저장 차수만 JM-ALT-10630, 확정 시 부서등록에 없는 부서 JM-ALT-10640)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "hrm/HRM11040M")
public class HRM11040MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "HRM11040M";

    // 행 상태 키 (넥사크로 UI Adapter)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 화면 시작 : 법인 콤보 (유효한 법인)
     * @return outSelectCorpList
     */
    @RequestMapping(value = "selectInit.do")
    public NexacroResult selectInit() throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, new HashMap<String, Object>(), "selectCorpList");

        return result;
    }

    /**
     * 조직도 조회 : 부서 트리 + 사원 (차수를 고르면 그 차수)
     * @param inSearch 조회조건 (CORP_CD, VER_NO : 빈 값이면 지금 조직)
     * @return outSelectDeptTree, outSelectEmpList (지금 조직) / outSelectVerDeptTree, outSelectVerEmpList (차수)
     */
    @RequestMapping(value = "selectOrg.do")
    public NexacroResult selectOrg(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        if (inSearch == null || str(inSearch.get("CORP_CD")).isEmpty()) fail("법인", "");

        // 차수가 없으면 지금 조직, 있으면 그 차수의 조직도 · 소속인원 (2026-12-15)
        String sVer = str(inSearch.get("VER_NO"));
        if (sVer.isEmpty()) {
            commonService.select(result, PROGRAM_ID, inSearch, "selectDeptTree", "selectEmpList");
        } else {
            inSearch.put("VER_NO", toInt(sVer));
            commonService.select(result, PROGRAM_ID, inSearch, "selectVerDeptTree", "selectVerEmpList");
        }

        return result;
    }

    /**
     * 조직도 저장 (사원, 부서는 부서등록에서)
     * @param inSearch 법인 (CORP_CD)
     * @param inEmp    사원 변경 행
     * @return saveCount
     */
    @RequestMapping(value = "saveOrg.do")
    public NexacroResult saveOrg(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch
                               , @ParamDataSet(name = "inEmp",  required = false) List<Map<String, Object>> inEmp) throws Exception {

        NexacroResult result = new NexacroResult();

        checkEditUser();   // 인원 수정 권한

        String sCorp = inSearch == null ? "" : str(inSearch.get("CORP_CD"));
        if (sCorp.isEmpty()) fail("법인", "");

        List<Map<String, Object>> emps  = inEmp  == null ? Collections.emptyList() : inEmp;

        // 1. 법인의 부서 (사원 부서 확인)
        Set<String> tree = new HashSet<>();
        Map<String, Object> pCorp = Collections.singletonMap("CORP_CD", sCorp);
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectDeptKeyList", pCorp)) {
            tree.add(str(m.get("DEPT_CD")));
        }

        // 2. 사원
        Set<String> newEmp = new HashSet<>();

        // 로그인 계정 연결 : 저장 후 사번 → 사용자ID (DB 전체 + 변경)
        Map<String, String> link   = new HashMap<>();
        Map<String, String> linkNm = new HashMap<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectUserLinkList", pCorp)) {
            link.put(str(m.get("EMP_NO")), str(m.get("LINK_USER_ID")));
            linkNm.put(str(m.get("EMP_NO")), str(m.get("EMP_NM")));
        }
        for (Map<String, Object> row : emps) {
            int nType = rowType(row);
            row.put("CORP_CD", sCorp);
            String sNo = str(row.get("EMP_NO")).toUpperCase();

            if (nType == DataSet.ROW_TYPE_DELETED) {
                link.remove(sNo);
                continue;
            }
            if (nType != DataSet.ROW_TYPE_INSERTED && nType != DataSet.ROW_TYPE_UPDATED) continue;

            if (!sNo.matches("^[A-Z0-9_\\-]{1,20}$")) fail("사번", sNo);
            if (str(row.get("EMP_NM")).isEmpty())     fail("성명", sNo);
            String sDept = str(row.get("DEPT_CD"));
            if (!tree.contains(sDept))                fail("부서", sNo + " " + str(row.get("EMP_NM")) + " → " + sDept);
            if (nType == DataSet.ROW_TYPE_INSERTED) {
                if (!newEmp.add(sNo) || toInt(commonService.selectOne(PROGRAM_ID + ".selectEmpNoCnt", row)) > 0) {
                    fail("사번", sNo + " 이미 있는 사번");
                }
            }
            row.put("EMP_NO", sNo);

            // 로그인 계정 : 있는 사용자만
            String sLink = str(row.get("LINK_USER_ID")).toUpperCase();
            if (!sLink.isEmpty() && toInt(commonService.selectOne(PROGRAM_ID + ".selectUserCnt", row)) == 0) {
                fail("사용자ID", sNo + " " + str(row.get("EMP_NM")) + " : 없는 사용자 " + sLink);
            }
            row.put("LINK_USER_ID", sLink.isEmpty() ? null : sLink);
            if (sLink.isEmpty()) link.remove(sNo); else link.put(sNo, sLink);
            linkNm.put(sNo, str(row.get("EMP_NM")));
        }

        // 한 계정은 한 사원에만
        Map<String, String> userEmp = new HashMap<>();
        for (Map.Entry<String, String> e : link.entrySet()) {
            if (e.getValue() == null || e.getValue().isEmpty()) continue;
            String sOther = userEmp.put(e.getValue(), e.getKey());
            if (sOther != null) {
                fail("사용자ID", e.getValue() + " 는 이미 다른 사원에 연결됨 (" + sOther + " " + nvl(linkNm.get(sOther)) + ", " + e.getKey() + " " + nvl(linkNm.get(e.getKey())) + ")");
            }
        }

        // 3. 연결된 로그인 계정의 사용자명 = 사원 성명 (화면 · 결재칸 · 양식 성명에 실제 이름) : 신규 · 수정한 사원만
        List<Map<String, Object>> userNm = new ArrayList<>();
        for (Map<String, Object> row : emps) {
            int nType = rowType(row);
            if (nType != DataSet.ROW_TYPE_INSERTED && nType != DataSet.ROW_TYPE_UPDATED) continue;
            if (row.get("LINK_USER_ID") == null) continue;
            Map<String, Object> m = new HashMap<>();
            m.put("LINK_USER_ID", row.get("LINK_USER_ID"));
            m.put("EMP_NM",       str(row.get("EMP_NM")));
            m.put(ROW_TYPE_KEY,   DataSet.ROW_TYPE_UPDATED);
            userNm.add(m);
        }

        // 4. 저장 : 사원 → 연결 계정 사용자명 (부서는 부서등록에서)
        commonService.saveAll(PROGRAM_ID, "Emp", emps, "LinkUserNm", userNm);
        int saveCount = emps.size();

        log.debug("## [ HRM11040M.saveOrg ] {} : 사원 {}, 계정 이름 {}", sCorp, emps.size(), userNm.size());

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 차수 목록 (2026-12-15)
     * @param inSearch 법인 (CORP_CD)
     * @return outSelectVerList
     */
    @RequestMapping(value = "selectVerList.do")
    public NexacroResult selectVerList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        if (inSearch == null || str(inSearch.get("CORP_CD")).isEmpty()) fail("법인", "");
        commonService.select(result, PROGRAM_ID, inSearch, "selectVerList");

        return result;
    }

    /**
     * 새 차수 (임시저장) : 지금 조직 또는 고른 차수(과거 조직도 불러오기)의 부서 트리 · 소속인원을 복사
     * @param inSearch CORP_CD, SRC_VER_NO (빈 값이면 지금 조직), VER_NM (빈 값이면 "n차 조직도"), APPLY_DATE (빈 값이면 오늘)
     * @return outNewVer (VER_NO)
     */
    @RequestMapping(value = "createVer.do")
    public NexacroResult createVer(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();
        checkEditUser();

        String sCorp = inSearch == null ? "" : str(inSearch.get("CORP_CD"));
        if (sCorp.isEmpty()) fail("법인", "");
        String sSrc = str(inSearch.get("SRC_VER_NO"));

        Map<String, Object> pCorp = new HashMap<>();
        pCorp.put("CORP_CD", sCorp);
        int nVer = toInt(commonService.selectOne(PROGRAM_ID + ".selectNextVerNo", pCorp));

        Map<String, Object> row = new HashMap<>();
        row.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_INSERTED);
        row.put("CORP_CD"   , sCorp);
        row.put("VER_NO"    , nVer);
        row.put("SRC_VER_NO", sSrc.isEmpty() ? null : Integer.valueOf(toInt(sSrc)));
        row.put("VER_NM"    , str(inSearch.get("VER_NM")).isEmpty() ? nVer + "차 조직도" : str(inSearch.get("VER_NM")));
        row.put("APPLY_DATE", str(inSearch.get("APPLY_DATE")));
        row.put("REMARK"    , sSrc.isEmpty() ? "지금 조직에서 만듦" : sSrc + "차에서 불러옴");

        // 한 트랜잭션 : 차수 → 부서 · 소속인원 복사
        commonService.saveAll(PROGRAM_ID, "Ver", Collections.singletonList(row), "VerCopy", Collections.singletonList(new HashMap<>(row)));

        log.debug("## [ HRM11040M.createVer ] {} : {}차 (불러온 차수 {})", sCorp, nVer, sSrc.isEmpty() ? "지금 조직" : sSrc);

        result.addDataSet("outNewVer", Collections.singletonList(Collections.singletonMap("VER_NO", nVer)));
        commonService.addSaveCount(result, 1);

        return result;
    }

    /**
     * 차수 임시저장 : 차수명 · 유효일자 · 비고, 부서 상위부서 · 정렬순서 (임시저장 차수만)
     * @param inSearch CORP_CD, VER_NO
     * @param inVer    차수 정보 (1행)
     * @param inDept   부서 변경 행 (상위부서 · 정렬순서)
     * @return saveCount
     */
    @RequestMapping(value = "saveVer.do")
    public NexacroResult saveVer(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch
                               , @ParamDataSet(name = "inVer",  required = false) List<Map<String, Object>> inVer
                               , @ParamDataSet(name = "inDept", required = false) List<Map<String, Object>> inDept) throws Exception {

        NexacroResult result = new NexacroResult();
        checkEditUser();

        Map<String, Object> pVer = verParam(inSearch);
        checkDraft(pVer);

        // 차수 정보
        List<Map<String, Object>> verSave = new ArrayList<>();
        if (inVer != null) {
            for (Map<String, Object> row : inVer) {
                if (str(row.get("VER_NM")).isEmpty())     fail("차수명", "");
                if (str(row.get("APPLY_DATE")).isEmpty()) fail("유효일자", "");
                row.putAll(pVer);
                row.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_UPDATED);
                verSave.add(row);
            }
        }

        // 부서 : 저장 후 모양 (DB + 변경) → 상위부서는 차수 안에 있어야 하고 순환 불가
        Map<String, String> tree = new HashMap<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectVerDeptKeyList", pVer)) {
            tree.put(str(m.get("DEPT_CD")), str(m.get("UPPER_DEPT_CD")));
        }
        List<Map<String, Object>> deptSave = new ArrayList<>();
        if (inDept != null) {
            for (Map<String, Object> row : inDept) {
                if (rowType(row) != DataSet.ROW_TYPE_UPDATED) continue;   // 차수에서는 이동 · 순서만
                String sCd = str(row.get("DEPT_CD"));
                if (!tree.containsKey(sCd)) fail("부서코드", sCd);
                String sUp = str(row.get("UPPER_DEPT_CD"));
                row.put("UPPER_DEPT_CD", sUp.isEmpty() ? null : sUp);
                row.putAll(pVer);
                tree.put(sCd, sUp);
                deptSave.add(row);
            }
        }
        for (Map.Entry<String, String> e : tree.entrySet()) {
            Set<String> seen = new HashSet<>();
            String sCur = e.getKey();
            while (true) {
                if (!seen.add(sCur)) throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10590", e.getKey()));   // 상위 부서가 올바르지 않습니다. ({1})
                String sUp = tree.get(sCur);
                if (sUp == null || sUp.isEmpty()) break;
                if (!tree.containsKey(sUp)) throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10590", e.getKey() + " → " + sUp));
                sCur = sUp;
            }
        }

        commonService.saveAll(PROGRAM_ID, "Ver", verSave, "VerDept", deptSave);
        int saveCount = verSave.size() + deptSave.size();

        log.debug("## [ HRM11040M.saveVer ] {} {}차 : 차수 {}, 부서 {}", pVer.get("CORP_CD"), pVer.get("VER_NO"), verSave.size(), deptSave.size());

        commonService.addSaveCount(result, saveCount);
        return result;
    }

    /**
     * 차수 확정 : 차수 부서의 상위부서 · 정렬순서를 지금 부서(부서등록)에 반영, 차수는 확정(수정 불가)
     * @param inSearch CORP_CD, VER_NO
     * @return saveCount
     */
    @RequestMapping(value = "confirmVer.do")
    public NexacroResult confirmVer(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();
        checkEditUser();

        Map<String, Object> pVer = verParam(inSearch);
        checkDraft(pVer);

        String sMissing = commonService.selectOne(PROGRAM_ID + ".selectVerMissingDept", pVer);
        if (sMissing != null && !sMissing.trim().isEmpty()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10640", sMissing));   // 부서등록에 없는 부서가 있어 확정할 수 없습니다. ({1})
        }

        Map<String, Object> row = new HashMap<>(pVer);
        row.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_UPDATED);
        commonService.saveAll(PROGRAM_ID, "VerConfirm", Collections.singletonList(row));

        log.info("## [ HRM11040M.confirmVer ] {} {}차 확정", pVer.get("CORP_CD"), pVer.get("VER_NO"));

        commonService.addSaveCount(result, 1);
        return result;
    }

    /**
     * 차수 삭제 (임시저장 차수만)
     * @param inSearch CORP_CD, VER_NO
     * @return saveCount
     */
    @RequestMapping(value = "deleteVer.do")
    public NexacroResult deleteVer(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();
        checkEditUser();

        Map<String, Object> pVer = verParam(inSearch);
        checkDraft(pVer);

        Map<String, Object> row = new HashMap<>(pVer);
        row.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_DELETED);
        commonService.saveAll(PROGRAM_ID, "Ver", Collections.singletonList(row));

        commonService.addSaveCount(result, 1);
        return result;
    }

    /** 차수 조건 (CORP_CD · VER_NO) */
    private Map<String, Object> verParam(Map<String, Object> inSearch) {
        String sCorp = inSearch == null ? "" : str(inSearch.get("CORP_CD"));
        String sVer  = inSearch == null ? "" : str(inSearch.get("VER_NO"));
        if (sCorp.isEmpty()) fail("법인", "");
        if (sVer.isEmpty())  fail("차수", "");
        Map<String, Object> m = new HashMap<>();
        m.put("CORP_CD", sCorp);
        m.put("VER_NO" , toInt(sVer));
        return m;
    }

    /** 임시저장 차수만 수정 · 확정 · 삭제 */
    private void checkDraft(Map<String, Object> pVer) {
        String sStatus = commonService.selectOne(PROGRAM_ID + ".selectVerStatus", pVer);
        if (!"DRAFT".equals(sStatus)) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10630", pVer.get("VER_NO") + "차"));   // 임시저장 상태의 차수만 수정 · 확정 · 삭제할 수 있습니다. ({1})
        }
    }


    /**
     * 인원 수정 권한 확인 : 로그인 사용자가 프로파일 ORG_EDIT_USER_LIST 에 없으면 오류
     * - 프로파일 값 : 사용자ID 쉼표(,) 구분, * : 전체 사용자 (화면 gfn_isProfileUser 와 같은 기준)
     */
    private void checkEditUser() {

        String sUserId = SessionUserInfo.getUserId() == null ? "" : SessionUserInfo.getUserId().trim().toUpperCase();
        String sList   = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", "ORG_EDIT_USER_LIST"));

        if (!sUserId.isEmpty() && sList != null) {
            for (String sAllow : sList.toUpperCase().split(",")) {
                String s = sAllow.trim();
                if ("*".equals(s) || sUserId.equals(s)) return;
            }
        }

        throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10600"));   // 조직도 인원을 수정할 권한이 없습니다.
    }

    private void fail(String sItem, String sValue) {
        throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10360", sItem, sValue));   // {1} 값이 올바르지 않습니다. ({2})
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

    private static int toInt(Object obj) {
        if (obj instanceof Number) return ((Number) obj).intValue();
        try {
            return obj == null ? 0 : Integer.parseInt(String.valueOf(obj).trim());
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static String nvl(String s) {
        return s == null ? "" : s;
    }

    private static String str(Object obj) {
        return obj == null ? "" : String.valueOf(obj).trim();
    }
}
