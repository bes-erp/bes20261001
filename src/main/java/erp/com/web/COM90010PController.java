package erp.com.web;

import java.util.HashMap;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.SessionUserInfo;

/**
 * 화면 선택 팝업 (공통) : 메뉴에 등록된 화면(프로그램ID) 검색
 * <pre>
 * - 화면 = 메뉴 페이지URL 의 프로그램ID (예 : com::COM13010M.xfdl → COM13010M), 같은 화면이 여러 메뉴에 있으면 순서가 앞선 메뉴 1건
 * - 조건 : 업무(BIZ_CD = 화면ID 앞 세 글자), 검색어 (화면ID · 화면명 · 메뉴 위치)
 * - 사용 : 화면수정요청(COM13010M), 업무담당자등록(COM13020M)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.09  Built1    최초 생성
 * </pre>
 */
@Controller
@RequestMapping(value = "com/COM90010P")
public class COM90010PController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM90010P";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 화면 목록 조회
     * @param inSearch 조회조건 (BIZ_CD, SEARCH_TXT)
     * @return outSelectProgramList (PROGRAM_ID, PROGRAM_NM, BIZ_CD, BIZ_NM, MENU_PATH)
     */
    @RequestMapping(value = "selectProgramList.do")
    public NexacroResult selectProgramList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        SessionUserInfo.getLoginUserRequired();   // 로그인 확인

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        commonService.select(result, PROGRAM_ID, param, "selectProgramList");

        return result;
    }
}
