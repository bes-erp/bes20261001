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
 * 사원 선택 팝업 (공통) : 조직도 재직 사원 검색
 * <pre>
 * - 조건 : 검색어 (성명 · 사번 · 부서명), 법인은 로그인 사용자와 같은 법인 (사원 정보가 없으면 전체)
 * - 재직(WORK) 사원만, 본인 제외 (EXCLUDE_SELF Y)
 * - 돌려주는 값 : 사번 · 성명 · 부서 · 직위 · 직책 · 사용자ID (휴대폰 등 개인정보는 조회하지 않음)
 * - 사용 : 결재상신(COM14020M) 화면 양식의 업무 대행자 · 대리자 칸
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.15  Built1    최초 생성
 * </pre>
 */
@Controller
@RequestMapping(value = "com/COM90040P")
public class COM90040PController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM90040P";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 사원 목록 조회
     * @param inSearch 조회조건 (SEARCH_TXT, EXCLUDE_SELF)
     * @return outSelectEmpList (EMP_NO, EMP_NM, DEPT_NM, POS_NM, DUTY_NM, USER_ID)
     */
    @RequestMapping(value = "selectEmpList.do")
    public NexacroResult selectEmpList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();   // 로그인 확인

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        param.put("USER_ID", sUserId);
        param.put("EXCLUDE_SELF", "N".equals(String.valueOf(param.get("EXCLUDE_SELF"))) ? "N" : "Y");
        commonService.select(result, PROGRAM_ID, param, "selectEmpList");

        return result;
    }
}
