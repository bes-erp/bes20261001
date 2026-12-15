package erp.hrm.web;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;
import erp.core.service.CommonService;
import erp.core.util.SessionUserInfo;
import erp.core.util.MessageFinder;
import lombok.extern.slf4j.Slf4j;

/**
 * 법인등록 : 법인정보(bhrm.hrm_corp) 조회/저장 (공통 서비스 사용 : 패턴 A, 프로그램별 Service/Mapper 없음)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.02    Built1      최초 생성
 * 2026.12.02    Built1      업무구분 경로 변경 : com → hrm (패키지 erp.hrm.web, URL hrm/HRM11010M, 매퍼 sqlmap/hrm)
 * 2026.12.15    Built1      로그인 회사 법인만 조회 · 수정, 법인 추가 · 삭제는 전체 법인 사용자만 (프로파일 HRM_ALL_CORP_USER_LIST, JM-ALT-10610 · 10620)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "hrm/HRM11010M")
public class HRM11010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "HRM11010M";

    // 행 상태 키 (넥사크로 UI Adapter)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 법인 목록 조회 (상세 항목 포함, 대표자 주민번호는 마스킹)
     * @param inSearch 조회조건 (CORP_TXT, USE_YN)
     * @return outSelectCorpList
     */
    @RequestMapping(value = "selectCorpList.do")
    public NexacroResult selectCorpList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, putCorpLimit(inSearch, myCorpLimit()), "selectCorpList");

        return result;
    }

    /**
     * 법인 저장 (행 상태별 등록/수정/삭제 : insertCorp / updateCorp / deleteCorp)
     * @param inCorp 법인 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveCorp.do")
    public NexacroResult saveCorp(@ParamDataSet(name = "inCorp", required = false) List<Map<String, Object>> inCorp) throws Exception {

        NexacroResult result = new NexacroResult();

        // 법인 제한 : 다른 법인 수정 불가, 추가 · 삭제는 전체 법인 사용자만
        String sLimit = myCorpLimit();
        if (sLimit != null && inCorp != null) {
            for (Map<String, Object> row : inCorp) {
                int nType = rowType(row);
                if (nType == DataSet.ROW_TYPE_INSERTED || nType == DataSet.ROW_TYPE_DELETED) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10620"));   // 법인 추가 · 삭제 권한이 없습니다.
                }
                if (nType == DataSet.ROW_TYPE_UPDATED) checkCorp(sLimit, String.valueOf(row.get("CORP_CD")));
            }
        }

        int saveCount = commonService.saveList(PROGRAM_ID, "Corp", inCorp);

        log.debug("## [ HRM11010M.saveCorp ] saveCount : {}", saveCount);

        commonService.addSaveCount(result, saveCount);

        return result;
    }    /**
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



    private static int rowType(Map<String, Object> row) {
        Object obj = row.get(ROW_TYPE_KEY);
        if (obj instanceof Number) return ((Number) obj).intValue();
        try {
            return obj == null ? -1 : Integer.parseInt(String.valueOf(obj));
        } catch (NumberFormatException e) {
            return -1;
        }
    }
}
