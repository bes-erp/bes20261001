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
 * 직급등록 : 직급분류(bhrm.hrm_grade) · 직급(bhrm.hrm_pos) 조회 · 저장 (공통 서비스 : 패턴 A)
 * <pre>
 * - 직급분류 : 고용구분(정규직 · 비정규직, 공통코드 HRM_EMP_TYPE_CD)으로 직급을 묶음 (승진심사 · 평가 기준)
 * - 조회 : 법인 · 고용구분 · 사용여부 → 직급분류(outSelectGradeList) + 직급(outSelectPosList, 화면에서 분류별로 걸러 봄)
 * - 저장 (한 트랜잭션) : 직급 삭제 → 직급분류 삭제 → 직급분류 신규 · 수정 → 직급 신규 · 수정
 *   · 코드 형식 · 법인 안 중복, 이름 · 유효시작일 필수, 종료일은 시작일 이후, 고용구분은 공통코드
 *   · 직급분류 삭제 : 직급이 남아 있으면 불가 (JM-ALT-10650)
 * - 법인 : 전체 법인 사용자(프로파일 HRM_ALL_CORP_USER_LIST)가 아니면 로그인 회사 법인만 (JM-ALT-10610)
 *
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.15    Built1      최초 생성
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "hrm/HRM12010M")
public class HRM12010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "HRM12010M";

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
     * 직급 조회 : 직급분류 + 직급
     * @param inSearch 조회조건 (CORP_CD 필수, EMP_TYPE_CD, USE_YN)
     * @return outSelectGradeList, outSelectPosList
     */
    @RequestMapping(value = "selectGrade.do")
    public NexacroResult selectGrade(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        checkCorp(inSearch);
        commonService.select(result, PROGRAM_ID, inSearch, "selectGradeList", "selectPosList");

        return result;
    }

    /**
     * 직급 저장
     * @param inSearch 법인 (CORP_CD)
     * @param inGrade  직급분류 변경 행
     * @param inPos    직급 변경 행
     * @return saveCount
     */
    @RequestMapping(value = "saveGrade.do")
    public NexacroResult saveGrade(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch
                                 , @ParamDataSet(name = "inGrade", required = false) List<Map<String, Object>> inGrade
                                 , @ParamDataSet(name = "inPos", required = false) List<Map<String, Object>> inPos) throws Exception {

        NexacroResult result = new NexacroResult();

        String sCorp = checkCorp(inSearch);
        Map<String, Object> pCorp = Collections.singletonMap("CORP_CD", sCorp);

        // 1. 저장 후 모양 : DB + 변경 (직급분류코드 집합, 직급코드 → 직급분류코드)
        Set<String> grades = new HashSet<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectGradeKeyList", pCorp)) grades.add(str(m.get("GRADE_CD")));
        Map<String, String> posMap = new HashMap<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectPosKeyList", pCorp)) posMap.put(str(m.get("POS_CD")), str(m.get("GRADE_CD")));

        Set<String> empTypes = new HashSet<>();
        for (Map<String, Object> m : commonService.selectList(PROGRAM_ID + ".selectEmpTypeList", pCorp)) empTypes.add(str(m.get("CODE")));

        List<Map<String, Object>> gradeSave = new ArrayList<>();
        List<Map<String, Object>> gradeDel  = new ArrayList<>();
        List<Map<String, Object>> posSave   = new ArrayList<>();
        List<Map<String, Object>> posDel    = new ArrayList<>();

        // 2. 직급분류
        Set<String> newGrade = new HashSet<>();
        for (Map<String, Object> row : inGrade == null ? Collections.<Map<String, Object>>emptyList() : inGrade) {
            int nType = rowType(row);
            row.put("CORP_CD", sCorp);
            String sCd = str(row.get("GRADE_CD"));

            if (nType == DataSet.ROW_TYPE_DELETED) {
                grades.remove(sCd);
                gradeDel.add(row);
                continue;
            }
            if (nType != DataSet.ROW_TYPE_INSERTED && nType != DataSet.ROW_TYPE_UPDATED) continue;

            checkRow(row, "GRADE_CD", "직급분류코드", "GRADE_NM", "직급분류명");
            if (!empTypes.contains(str(row.get("EMP_TYPE_CD")))) fail("고용구분", sCd + " " + str(row.get("EMP_TYPE_CD")));
            if (nType == DataSet.ROW_TYPE_INSERTED && (grades.contains(sCd) || !newGrade.add(sCd))) fail("직급분류코드", sCd + " 이미 있는 코드");
            grades.add(sCd);
            gradeSave.add(row);
        }

        // 3. 직급
        Set<String> newPos = new HashSet<>();
        for (Map<String, Object> row : inPos == null ? Collections.<Map<String, Object>>emptyList() : inPos) {
            int nType = rowType(row);
            row.put("CORP_CD", sCorp);
            String sCd = str(row.get("POS_CD"));

            if (nType == DataSet.ROW_TYPE_DELETED) {
                posMap.remove(sCd);
                posDel.add(row);
                continue;
            }
            if (nType != DataSet.ROW_TYPE_INSERTED && nType != DataSet.ROW_TYPE_UPDATED) continue;

            checkRow(row, "POS_CD", "직급코드", "POS_NM", "직급명");
            if (nType == DataSet.ROW_TYPE_INSERTED && (posMap.containsKey(sCd) || !newPos.add(sCd))) fail("직급코드", sCd + " 이미 있는 코드");
            posMap.put(sCd, str(row.get("GRADE_CD")));
            posSave.add(row);
        }

        // 4. 직급의 분류는 있어야 함, 직급이 남은 분류는 삭제 불가
        for (Map.Entry<String, String> e : posMap.entrySet()) {
            if (!grades.contains(e.getValue())) fail("직급분류", e.getKey() + " → " + e.getValue());
        }
        for (Map<String, Object> row : gradeDel) {
            String sCd = str(row.get("GRADE_CD"));
            if (posMap.containsValue(sCd)) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10650", sCd + " " + str(row.get("GRADE_NM"))));   // 직급이 있는 직급분류는 삭제할 수 없습니다. ({1})
            }
        }

        // 5. 저장 : 직급 삭제 → 분류 삭제 → 분류 신규 · 수정 → 직급 신규 · 수정
        commonService.saveAll(PROGRAM_ID, "Pos", posDel, "Grade", gradeDel, "Grade", gradeSave, "Pos", posSave);
        int saveCount = posDel.size() + gradeDel.size() + gradeSave.size() + posSave.size();

        log.debug("## [ HRM12010M.saveGrade ] {} : 분류 {} · 삭제 {}, 직급 {} · 삭제 {}", sCorp, gradeSave.size(), gradeDel.size(), posSave.size(), posDel.size());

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
