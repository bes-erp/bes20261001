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
 * 직책등록 : 부서(조직) + 직무 = 직책(bhrm.hrm_duty) 조회 · 저장 (공통 서비스 : 패턴 A)
 * <pre>
 * - 조회 : 법인 · 사용여부 → 부서 트리(outSelectDeptTree, 조회만) + 직책(outSelectDutyList, 화면에서 부서별로 걸러 봄) + 직무(outSelectJobList, 콤보)
 * - 저장 (한 트랜잭션) : 직책 신규 · 수정 → 직책 삭제
 *   · 코드 형식 · 법인 안 중복, 직책명 · 직무 · 유효시작일 필수, 종료일은 시작일 이후
 *   · 직무는 직책 부서나 그 상위 부서의 직무만 (JM-ALT-10670)
 * - 법인 : 전체 법인 사용자(프로파일 HRM_ALL_CORP_USER_LIST)가 아니면 로그인 회사 법인만 (JM-ALT-10610)
 *
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.15    Built1      최초 생성
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "hrm/HRM12030M")
public class HRM12030MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "HRM12030M";

    // 행 상태 키 (넥사크로 UI Adapter)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 화면 시작 : 법인 콤보 (유효한 법인, 전체 법인 사용자가 아니면 로그인 회사 법인만)
     * @return outSelectCorpList
     */
    @RequestMapping(value = "selectInit.do")
    public NexacroResult selectInit() throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, putCorpLimit(new HashMap<String, Object>(), myCorpLimit()), "selectCorpList");

        return result;
    }

    /**
     * 직책 조회 : 부서 트리 + 직책 + 직무 (콤보)
     * @param inSearch 조회조건 (CORP_CD 필수, USE_YN)
     * @return outSelectDeptTree, outSelectDutyList, outSelectJobList
     */
    @RequestMapping(value = "selectDuty.do")
    public NexacroResult selectDuty(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        checkCorp(inSearch);
        commonService.select(result, PROGRAM_ID, inSearch, "selectDeptTree", "selectDutyList", "selectJobList");

        return result;
    }

    /**
     * 직책 저장
     * @param inSearch 법인 (CORP_CD)
     * @param inDuty   직책 변경 행
     * @return saveCount
     */
    @RequestMapping(value = "saveDuty.do")
    public NexacroResult saveDuty(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch
                                , @ParamDataSet(name = "inDuty", required = false) List<Map<String, Object>> inDuty) throws Exception {

        NexacroResult result = new NexacroResult();

        String sCorp = checkCorp(inSearch);
        Map<String, Object> pCorp = Collections.singletonMap("CORP_CD", sCorp);

        Map<String, String> upper = new HashMap<>();   // 부서 → 상위부서
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectDeptKeyList", pCorp)) upper.put(str(m.get("DEPT_CD")), str(m.get("UPPER_DEPT_CD")));
        Map<String, String> jobDept = new HashMap<>(); // 직무 → 부서
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectJobKeyList", pCorp)) jobDept.put(str(m.get("JOB_CD")), str(m.get("DEPT_CD")));
        Set<String> duties = new HashSet<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectDutyKeyList", pCorp)) duties.add(str(m.get("DUTY_CD")));

        List<Map<String, Object>> dutySave = new ArrayList<>();
        List<Map<String, Object>> dutyDel  = new ArrayList<>();
        Set<String> newDuty = new HashSet<>();

        for (Map<String, Object> row : inDuty == null ? Collections.<Map<String, Object>>emptyList() : inDuty) {
            int nType = rowType(row);
            row.put("CORP_CD", sCorp);
            String sCd = str(row.get("DUTY_CD"));

            if (nType == DataSet.ROW_TYPE_DELETED) {
                dutyDel.add(row);
                continue;
            }
            if (nType != DataSet.ROW_TYPE_INSERTED && nType != DataSet.ROW_TYPE_UPDATED) continue;

            checkRow(row, "DUTY_CD", "직책코드", "DUTY_NM", "직책명");
            String sDept = str(row.get("DEPT_CD"));
            String sJob  = str(row.get("JOB_CD"));
            if (!upper.containsKey(sDept)) fail("부서", sCd + " " + sDept);
            if (!jobDept.containsKey(sJob)) fail("직무", sCd + " " + sJob);

            // 직무 부서 = 직책 부서 또는 그 상위 부서
            boolean bOk = false;
            Set<String> seen = new HashSet<>();
            for (String sCur = sDept; sCur != null && !sCur.isEmpty() && seen.add(sCur); sCur = upper.get(sCur)) {
                if (sCur.equals(jobDept.get(sJob))) { bOk = true; break; }
            }
            if (!bOk) throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10670", sCd + " " + sJob));   // 직책에는 그 부서나 상위 부서의 직무만 지정할 수 있습니다. ({1})

            if (nType == DataSet.ROW_TYPE_INSERTED && (duties.contains(sCd) || !newDuty.add(sCd))) fail("직책코드", sCd + " 이미 있는 코드");
            dutySave.add(row);
        }

        // 저장 : 신규 · 수정 → 삭제
        commonService.saveAll(PROGRAM_ID, "Duty", dutySave, "Duty", dutyDel);
        int saveCount = dutySave.size() + dutyDel.size();

        log.debug("## [ HRM12030M.saveDuty ] {} : 직책 {} · 삭제 {}", sCorp, dutySave.size(), dutyDel.size());

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 법인 제한 : 전체 법인 사용자(프로파일 HRM_ALL_CORP_USER_LIST, 미등록이면 ADMIN)가 아니면 로그인 회사 법인만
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

    /** 법인 필수 + 다른 법인 조회 · 저장 막기 */
    private String checkCorp(Map<String, Object> inSearch) {
        String sCorp = inSearch == null ? "" : str(inSearch.get("CORP_CD"));
        if (sCorp.isEmpty()) fail("법인", "");
        String sLimit = myCorpLimit();
        if (sLimit != null && !sLimit.equals(sCorp)) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10610", sCorp));   // 다른 법인의 정보는 조회 · 수정할 수 없습니다. ({1})
        }
        return sCorp;
    }

    /** 코드 · 이름 · 유효시작일 · 유효종료일 확인 (신규 · 수정 행) */
    private void checkRow(Map<String, Object> row, String sCdKey, String sCdNm, String sNmKey, String sNmNm) {
        String sCd = str(row.get(sCdKey));
        if (!sCd.matches("^[A-Za-z0-9_\\-]{1,20}$")) fail(sCdNm, sCd);
        if (str(row.get(sNmKey)).isEmpty())          fail(sNmNm, sCd);
        String sStart = str(row.get("START_DATE"));
        String sEnd   = str(row.get("END_DATE"));
        if (!sStart.matches("^\\d{8}$"))                          fail("유효시작일", sCd);
        if (!sEnd.isEmpty() && (!sEnd.matches("^\\d{8}$") || sEnd.compareTo(sStart) < 0)) fail("유효종료일", sCd + " " + sEnd);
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
