package erp.hrm.web;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.Collections;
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
 * 사업장등록 : 사업장정보(bhrm.hrm_biz_place, 법인 hrm_corp 아래) 조회/저장 (공통 서비스 사용 : 패턴 A, 프로그램별 Service/Mapper 없음)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.10    Built1      최초 생성
 * 2026.12.15    Built1      로그인 회사 법인만 조회 · 저장 (전체 법인 사용자 제외, 프로파일 HRM_ALL_CORP_USER_LIST, JM-ALT-10610)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "hrm/HRM11020M")
public class HRM11020MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "HRM11020M";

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
     * 사업장 목록 조회
     * @param inSearch 조회조건 (CORP_CD, BIZ_TXT, USE_YN)
     * @return outSelectBizPlaceList
     */
    @RequestMapping(value = "selectBizPlaceList.do")
    public NexacroResult selectBizPlaceList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        // 법인 제한 : 로그인 회사 법인으로 고정
        String sLimit = myCorpLimit();
        if (sLimit != null && inSearch != null) inSearch.put("CORP_CD", sLimit);

        commonService.select(result, PROGRAM_ID, inSearch, "selectBizPlaceList");

        return result;
    }

    /**
     * 사업장 저장 (삭제 → 수정 → 신규)
     * - 신규 : 같은 법인 · 사업장코드가 있으면 오류
     * - 본점 : 법인당 1개. 이번 저장에서 본점(Y)이 되는 행은 다른 행 저장 뒤에 저장 (기존 본점을 N 으로 바꾸는 것과 함께 저장 가능)
     * @param inBizPlace 사업장 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveBizPlace.do")
    public NexacroResult saveBizPlace(@ParamDataSet(name = "inBizPlace", required = false) List<Map<String, Object>> inBizPlace) throws Exception {

        NexacroResult result = new NexacroResult();

        List<Map<String, Object>> listHead  = new ArrayList<>();   // 본점이 되는 신규 · 수정 행
        List<Map<String, Object>> listOther = new ArrayList<>();   // 그 밖의 행 (삭제 포함)
        Map<String, Set<String>> mapBatch   = new LinkedHashMap<>();   // 법인별 이번 저장 사업장코드
        Map<String, String> mapNewHead      = new HashMap<>();         // 법인별 이번 저장 본점
        String sLimit                       = myCorpLimit();           // 법인 제한 (전체 법인 사용자면 null)

        if (inBizPlace != null) {
            for (Map<String, Object> row : inBizPlace) {

                int nType      = rowType(row);
                String sCorp   = str(row.get("CORP_CD"));
                String sPlace  = str(row.get("BIZ_PLACE_CD"));
                boolean bSave  = (nType == DataSet.ROW_TYPE_INSERTED || nType == DataSet.ROW_TYPE_UPDATED);
                boolean bHead  = bSave && "Y".equals(str(row.get("HEAD_OFFICE_YN")));

                checkCorp(sLimit, sCorp);   // 다른 법인 저장 불가

                if (!sCorp.isEmpty()) mapBatch.computeIfAbsent(sCorp, k -> new HashSet<>()).add(sPlace);

                // 신규 중복
                if (nType == DataSet.ROW_TYPE_INSERTED) {
                    Integer nCnt = commonService.selectOne(PROGRAM_ID + ".selectBizPlaceCnt", row);
                    if (nCnt != null && nCnt > 0) fail("사업장코드", sCorp + " / " + sPlace + " 이미 등록된 사업장입니다");
                }

                // 이번 저장 안에서 본점 2개
                if (bHead) {
                    String sPrev = mapNewHead.put(sCorp, sPlace);
                    if (sPrev != null && !sPrev.equals(sPlace)) fail("본점여부", sCorp + " 법인 본점이 2개입니다 (" + sPrev + ", " + sPlace + ")");
                }

                (bHead ? listHead : listOther).add(row);
            }
        }

        // 기존 본점 확인 (이번 저장 대상 사업장은 저장 값으로 판단하므로 제외)
        for (Map.Entry<String, String> e : mapNewHead.entrySet()) {
            Map<String, Object> param = new HashMap<>();
            param.put("CORP_CD", e.getKey());
            param.put("EXCLUDE_LIST", new ArrayList<>(mapBatch.getOrDefault(e.getKey(), new HashSet<>())));

            String sOld = commonService.selectOne(PROGRAM_ID + ".selectHeadOffice", param);
            if (sOld != null && !sOld.isEmpty()) fail("본점여부", e.getKey() + " 법인 본점이 이미 있습니다 (" + sOld + ")");
        }

        // 한 트랜잭션 : 그 밖의 행 → 본점 행
        //   (같은 이름을 두 번 넘겨 이름별 건수는 마지막 값만 남음 → 저장 건수는 보낸 변경 행 수)
        commonService.saveAll(PROGRAM_ID, "BizPlace", listOther, "BizPlace", listHead);
        int saveCount = listOther.size() + listHead.size();

        log.debug("## [ HRM11020M.saveBizPlace ] saveCount : {}", saveCount);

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
