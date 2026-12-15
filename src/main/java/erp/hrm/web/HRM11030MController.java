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
 * 부서등록 : 부서(bhrm.hrm_dept) 목록 조회 · 저장 (공통 서비스 사용 : 패턴 A) - 부서 정보만
 * <pre>
 * - 조회 : 법인 · 부서(코드 · 이름) · 사용여부 → 부서 목록(outSelectDeptList) + 상위부서 콤보(outSelectUpperList, 법인 전체)
 * - 저장 (한 트랜잭션) : 부서 신규 · 수정 → 부서 삭제
 *   · 부서코드 형식 · 법인 안 중복, 부서명 필수, 상위부서는 같은 법인에 있어야 하고 순환 불가 (JM-ALT-10590)
 *   · 부서 삭제 : 하위 부서 · 소속 인원(퇴직 포함)이 있으면 불가 (JM-ALT-10580)
 * - 부서는 이 화면에서만 관리 (조직도등록 HRM11040M 은 부서 조회 · 인원 관리만)
 *   · 소속 인원은 조회하지 않음 (삭제 확인용 인원 수 EMP_ALL_CNT 만)
 *
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.14    Built1      최초 생성
 * 2026.12.15    Built1      로그인 회사 법인만 조회 · 저장 (전체 법인 사용자 제외, 프로파일 HRM_ALL_CORP_USER_LIST, JM-ALT-10610)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "hrm/HRM11030M")
public class HRM11030MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "HRM11030M";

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

        commonService.select(result, PROGRAM_ID, putCorpLimit(new HashMap<String, Object>(), myCorpLimit()), "selectCorpList");

        return result;
    }

    /**
     * 부서 조회 : 부서 목록 + 상위부서 콤보
     * @param inSearch 조회조건 (CORP_CD 필수, DEPT_TXT, USE_YN)
     * @return outSelectDeptList, outSelectUpperList
     */
    @RequestMapping(value = "selectDept.do")
    public NexacroResult selectDept(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        if (inSearch == null || str(inSearch.get("CORP_CD")).isEmpty()) fail("법인", "");
        checkCorp(myCorpLimit(), str(inSearch.get("CORP_CD")));   // 다른 법인 조회 불가
        commonService.select(result, PROGRAM_ID, inSearch, "selectDeptList", "selectUpperList");

        return result;
    }

    /**
     * 부서 저장
     * @param inSearch 법인 (CORP_CD)
     * @param inDept   부서 변경 행
     * @return saveCount
     */
    @RequestMapping(value = "saveDept.do")
    public NexacroResult saveDept(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch
                                , @ParamDataSet(name = "inDept", required = false) List<Map<String, Object>> inDept) throws Exception {

        NexacroResult result = new NexacroResult();

        String sCorp = inSearch == null ? "" : str(inSearch.get("CORP_CD"));
        if (sCorp.isEmpty()) fail("법인", "");
        checkCorp(myCorpLimit(), sCorp);   // 다른 법인 저장 불가

        List<Map<String, Object>> depts = inDept == null ? Collections.emptyList() : inDept;

        // 1. 저장 후 부서 모양 : DB + 변경 (부서코드 → 상위부서코드)
        Map<String, String> tree = new HashMap<>();
        Map<String, Object> pCorp = Collections.singletonMap("CORP_CD", sCorp);
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectDeptKeyList", pCorp)) {
            tree.put(str(m.get("DEPT_CD")), str(m.get("UPPER_DEPT_CD")));
        }

        List<Map<String, Object>> deptSave = new ArrayList<>();   // 신규 · 수정
        List<Map<String, Object>> deptDel  = new ArrayList<>();   // 삭제 (신규 · 수정 뒤)
        Set<String> newDept = new HashSet<>();

        for (Map<String, Object> row : depts) {
            int nType = rowType(row);
            row.put("CORP_CD", sCorp);
            String sCd = str(row.get("DEPT_CD"));

            if (nType == DataSet.ROW_TYPE_DELETED) {
                tree.remove(sCd);
                deptDel.add(row);
                continue;
            }
            if (nType != DataSet.ROW_TYPE_INSERTED && nType != DataSet.ROW_TYPE_UPDATED) continue;

            if (!sCd.matches("^[A-Za-z0-9_\\-]{1,20}$")) fail("부서코드", sCd);
            if (str(row.get("DEPT_NM")).isEmpty())         fail("부서명", sCd);
            if (nType == DataSet.ROW_TYPE_INSERTED) {
                if (tree.containsKey(sCd) || !newDept.add(sCd)) fail("부서코드", sCd + " 이미 있는 부서코드");
            }
            String sUp = str(row.get("UPPER_DEPT_CD"));
            row.put("UPPER_DEPT_CD", sUp.isEmpty() ? null : sUp);
            tree.put(sCd, sUp);
            deptSave.add(row);
        }

        // 상위부서 : 있는 부서 · 순환 없음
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

        // 2. 부서 소속 사원 (퇴직 포함, 부서 삭제 확인)
        Set<String> member = new HashSet<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectEmpKeyList", pCorp)) {
            member.add(str(m.get("DEPT_CD")));
        }

        // 3. 부서 삭제 : 하위 부서(저장 후 기준) · 소속 인원(퇴직 포함) 없음
        for (Map<String, Object> row : deptDel) {
            String sCd = str(row.get("DEPT_CD"));
            boolean bChild = tree.containsValue(sCd);
            boolean bEmp   = member.contains(sCd);
            if (bChild || bEmp) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10580", sCd + " " + str(row.get("DEPT_NM"))));   // 하위 부서나 소속 인원이 있는 부서는 삭제할 수 없습니다. ({1})
            }
        }

        // 4. 저장 : 부서 신규 · 수정 → 부서 삭제
        commonService.saveAll(PROGRAM_ID, "Dept", deptSave, "Dept", deptDel);
        int saveCount = deptSave.size() + deptDel.size();

        log.debug("## [ HRM11030M.saveDept ] {} : 부서 {} · 삭제 {}", sCorp, deptSave.size(), deptDel.size());

        commonService.addSaveCount(result, saveCount);

        return result;
    }
    /**
     * 법인 제한 (2026-12-15) : 전체 법인 사용자(프로파일 HRM_ALL_CORP_USER_LIST, 미등록이면 ADMIN)가 아니면 로그인 회사 법인만
     * @return 제한할 법인코드 (전체 법인 사용자면 null, 회사가 없으면 "")
     */
    private String myCorpLimit() {

        String sUserId = SessionUserInfo.getUserId() == null ? "" : SessionUserInfo.getUserId().trim().toUpperCase();
        String sList   = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", "HRM_ALL_CORP_USER_LIST"));
        if (sList == null || sList.trim().isEmpty()) sList = "ADMIN";

        for (String sAllow : sList.toUpperCase().split(",")) {
            String s = sAllow.trim();
            if ("*".equals(s) || (!sUserId.isEmpty() && sUserId.equals(s))) return null;
        }
        return SessionUserInfo.getCompanyCd() == null ? "" : SessionUserInfo.getCompanyCd().trim();
    }

    /** 조회조건에 법인 제한 넣기 (LIMIT_YN · MY_CORP_CD) */
    private Map<String, Object> putCorpLimit(Map<String, Object> param, String sLimit) {
        Map<String, Object> m = param == null ? new HashMap<>() : param;
        m.put("LIMIT_YN"  , sLimit == null ? "N" : "Y");
        m.put("MY_CORP_CD", sLimit == null ? "" : sLimit);
        return m;
    }

    /** 다른 법인 데이터 저장 막기 */
    private void checkCorp(String sLimit, String sCorp) {
        if (sLimit != null && !sLimit.equals(sCorp == null ? "" : sCorp.trim())) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10610", sCorp));   // 다른 법인의 정보는 조회 · 수정할 수 없습니다. ({1})
        }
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

    private static String str(Object obj) {
        return obj == null ? "" : String.valueOf(obj).trim();
    }
}
