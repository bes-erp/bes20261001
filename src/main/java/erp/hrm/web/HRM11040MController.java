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
import lombok.extern.slf4j.Slf4j;

/**
 * 조직도등록 : 부서(bhrm.hrm_dept) 트리 · 소속 인원(bhrm.hrm_emp) 조회 · 저장 (공통 서비스 사용 : 패턴 A)
 * <pre>
 * - 조회 : 법인 → 부서 트리(outSelectDeptTree) + 사원(outSelectEmpList, 퇴직 포함)
 * - 저장 (한 트랜잭션) : 부서 신규 · 수정 → 사원 (삭제 · 수정 · 신규) → 부서 삭제
 *   · 부서 : 부서코드 형식 · 법인 안 중복, 부서명 필수, 상위부서는 같은 법인에 있어야 하고 순환 불가 (JM-ALT-10590)
 *   · 부서 삭제 : 하위 부서 · 소속 인원(퇴직 포함)이 있으면 불가 (JM-ALT-10580)
 *   · 사원 : 사번 · 성명 필수, 사번 중복 불가 (다른 법인 포함), 부서는 저장 후에도 있는 부서
 * - 사원의 로그인 계정 연결 칸은 LINK_USER_ID (USER_ID 는 공통 저장에서 세션 사용자로 쓰임)
 *   · 있는 사용자(com_user)만, 한 계정은 한 사원에만 (다른 법인 사원 포함) → 결재선을 조직도에서 가져올 때 사용
 *   · 저장하면 그 계정의 사용자명을 사원 성명으로 맞춤 (로그인 이름 · 결재칸 · 양식 성명 칸)
 *
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.14    Built1      최초 생성
 * 2026.12.14    Built1      사원 로그인 계정(LINK_USER_ID) 확인 : 없는 사용자 · 다른 사원에 이미 연결된 사용자 저장 불가
 * 2026.12.14    Built1      사원 저장 시 연결된 로그인 계정의 사용자명(com_user.user_name) = 사원 성명 (updateLinkUserNm)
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
     * 조직도 조회 : 부서 트리 + 사원
     * @param inSearch 조회조건 (CORP_CD)
     * @return outSelectDeptTree, outSelectEmpList
     */
    @RequestMapping(value = "selectOrg.do")
    public NexacroResult selectOrg(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        if (inSearch == null || str(inSearch.get("CORP_CD")).isEmpty()) fail("법인", "");
        commonService.select(result, PROGRAM_ID, inSearch, "selectDeptTree", "selectEmpList");

        return result;
    }

    /**
     * 조직도 저장 (부서 · 사원)
     * @param inSearch 법인 (CORP_CD)
     * @param inDept   부서 변경 행
     * @param inEmp    사원 변경 행
     * @return saveCount
     */
    @RequestMapping(value = "saveOrg.do")
    public NexacroResult saveOrg(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch
                               , @ParamDataSet(name = "inDept", required = false) List<Map<String, Object>> inDept
                               , @ParamDataSet(name = "inEmp",  required = false) List<Map<String, Object>> inEmp) throws Exception {

        NexacroResult result = new NexacroResult();

        String sCorp = inSearch == null ? "" : str(inSearch.get("CORP_CD"));
        if (sCorp.isEmpty()) fail("법인", "");

        List<Map<String, Object>> depts = inDept == null ? Collections.emptyList() : inDept;
        List<Map<String, Object>> emps  = inEmp  == null ? Collections.emptyList() : inEmp;

        // 1. 저장 후 부서 모양 : DB + 변경 (부서코드 → 상위부서코드)
        Map<String, String> tree = new HashMap<>();
        Map<String, Object> pCorp = Collections.singletonMap("CORP_CD", sCorp);
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectDeptKeyList", pCorp)) {
            tree.put(str(m.get("DEPT_CD")), str(m.get("UPPER_DEPT_CD")));
        }

        List<Map<String, Object>> deptSave = new ArrayList<>();   // 신규 · 수정
        List<Map<String, Object>> deptDel  = new ArrayList<>();   // 삭제 (사원 저장 뒤)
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

        // 2. 사원 : 저장 후 소속 (사번 → 부서)
        Map<String, String> member = new HashMap<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectEmpKeyList", pCorp)) {
            member.put(str(m.get("EMP_NO")), str(m.get("DEPT_CD")));
        }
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
                member.remove(sNo);
                link.remove(sNo);
                continue;
            }
            if (nType != DataSet.ROW_TYPE_INSERTED && nType != DataSet.ROW_TYPE_UPDATED) continue;

            if (!sNo.matches("^[A-Z0-9_\\-]{1,20}$")) fail("사번", sNo);
            if (str(row.get("EMP_NM")).isEmpty())     fail("성명", sNo);
            String sDept = str(row.get("DEPT_CD"));
            if (!tree.containsKey(sDept))             fail("부서", sNo + " " + str(row.get("EMP_NM")) + " → " + sDept);
            if (nType == DataSet.ROW_TYPE_INSERTED) {
                if (!newEmp.add(sNo) || toInt(commonService.selectOne(PROGRAM_ID + ".selectEmpNoCnt", row)) > 0) {
                    fail("사번", sNo + " 이미 있는 사번");
                }
            }
            row.put("EMP_NO", sNo);
            member.put(sNo, sDept);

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

        // 3. 부서 삭제 : 하위 부서 · 소속 인원 없음 (저장 후 기준)
        for (Map<String, Object> row : deptDel) {
            String sCd = str(row.get("DEPT_CD"));
            boolean bChild = tree.containsValue(sCd);
            boolean bEmp   = member.containsValue(sCd);
            if (bChild || bEmp) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10580", sCd + " " + str(row.get("DEPT_NM"))));   // 하위 부서나 소속 인원이 있는 부서는 삭제할 수 없습니다. ({1})
            }
        }

        // 연결된 로그인 계정의 사용자명 = 사원 성명 (화면 · 결재칸 · 양식 성명에 실제 이름) : 신규 · 수정한 사원만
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

        // 4. 저장 : 부서 신규 · 수정 → 사원 → 연결 계정 사용자명 → 부서 삭제
        commonService.saveAll(PROGRAM_ID, "Dept", deptSave, "Emp", emps, "LinkUserNm", userNm, "Dept", deptDel);
        int saveCount = deptSave.size() + emps.size() + deptDel.size();

        log.debug("## [ HRM11040M.saveOrg ] {} : 부서 {} · 삭제 {}, 사원 {}", sCorp, deptSave.size(), deptDel.size(), emps.size());

        commonService.addSaveCount(result, saveCount);

        return result;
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
