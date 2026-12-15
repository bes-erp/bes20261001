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
 * 직무등록 : 부서(조직도)별 직무(bhrm.hrm_job) 조회 · 저장 (공통 서비스 : 패턴 A)
 * <pre>
 * - 조회 : 법인 · 사용여부 → 부서 트리(outSelectDeptTree, 조회만) + 직무(outSelectJobList, 화면에서 부서별로 걸러 봄)
 * - 저장 (한 트랜잭션) : 직무 신규 · 수정 → 직무 삭제
 *   · 코드 형식 · 법인 안 중복, 직무명 · 유효시작일 필수, 종료일은 시작일 이후, 부서는 같은 법인에 있어야 함
 *   · 직책에서 쓰는 직무는 삭제 불가 (JM-ALT-10660)
 * - 법인 : 전체 법인 사용자(프로파일 HRM_ALL_CORP_USER_LIST)가 아니면 로그인 회사 법인만 (JM-ALT-10610)
 *
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.15    Built1      최초 생성
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "hrm/HRM12020M")
public class HRM12020MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "HRM12020M";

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
     * 직무 조회 : 부서 트리 + 직무
     * @param inSearch 조회조건 (CORP_CD 필수, USE_YN)
     * @return outSelectDeptTree, outSelectJobList
     */
    @RequestMapping(value = "selectJob.do")
    public NexacroResult selectJob(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        checkCorp(inSearch);
        commonService.select(result, PROGRAM_ID, inSearch, "selectDeptTree", "selectJobList");

        return result;
    }

    /**
     * 직무 저장
     * @param inSearch 법인 (CORP_CD)
     * @param inJob    직무 변경 행
     * @return saveCount
     */
    @RequestMapping(value = "saveJob.do")
    public NexacroResult saveJob(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch
                               , @ParamDataSet(name = "inJob", required = false) List<Map<String, Object>> inJob) throws Exception {

        NexacroResult result = new NexacroResult();

        String sCorp = checkCorp(inSearch);
        Map<String, Object> pCorp = Collections.singletonMap("CORP_CD", sCorp);

        Set<String> depts = new HashSet<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectDeptKeyList", pCorp)) depts.add(str(m.get("DEPT_CD")));
        Set<String> jobs = new HashSet<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectJobKeyList", pCorp)) jobs.add(str(m.get("JOB_CD")));
        Set<String> used = new HashSet<>();   // 직책에서 쓰는 직무
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectDutyJobList", pCorp)) used.add(str(m.get("JOB_CD")));

        List<Map<String, Object>> jobSave = new ArrayList<>();
        List<Map<String, Object>> jobDel  = new ArrayList<>();
        Set<String> newJob = new HashSet<>();

        for (Map<String, Object> row : inJob == null ? Collections.<Map<String, Object>>emptyList() : inJob) {
            int nType = rowType(row);
            row.put("CORP_CD", sCorp);
            String sCd = str(row.get("JOB_CD"));

            if (nType == DataSet.ROW_TYPE_DELETED) {
                if (used.contains(sCd)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10660", sCd + " " + str(row.get("JOB_NM"))));   // 직책에서 사용 중인 직무라 삭제할 수 없습니다. ({1})
                }
                jobDel.add(row);
                continue;
            }
            if (nType != DataSet.ROW_TYPE_INSERTED && nType != DataSet.ROW_TYPE_UPDATED) continue;

            checkRow(row, "JOB_CD", "직무코드", "JOB_NM", "직무명");
            if (!depts.contains(str(row.get("DEPT_CD")))) fail("부서", sCd + " " + str(row.get("DEPT_CD")));
            if (nType == DataSet.ROW_TYPE_INSERTED && (jobs.contains(sCd) || !newJob.add(sCd))) fail("직무코드", sCd + " 이미 있는 코드");
            jobSave.add(row);
        }

        // 저장 : 신규 · 수정 → 삭제
        commonService.saveAll(PROGRAM_ID, "Job", jobSave, "Job", jobDel);
        int saveCount = jobSave.size() + jobDel.size();

        log.debug("## [ HRM12020M.saveJob ] {} : 직무 {} · 삭제 {}", sCorp, jobSave.size(), jobDel.size());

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
