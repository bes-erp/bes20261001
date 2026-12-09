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
 * 사용자 선택 팝업 (공통) : 사용 중인 사용자 검색
 * <pre>
 * - 조건 : 검색어 (사용자ID · 이름), DEV_ONLY Y 면 개발자(프로파일 REQ_DEV_USER_LIST, * 전체)만
 * - 비밀번호 등 민감한 값은 돌려주지 않음 (사용자ID · 이름 · 이메일)
 * - 사용 : 업무담당자등록(COM13020M) 업무별 · 화면별 담당자
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.09  Built1    최초 생성
 * </pre>
 */
@Controller
@RequestMapping(value = "com/COM90020P")
public class COM90020PController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM90020P";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 사용자 목록 조회
     * @param inSearch 조회조건 (SEARCH_TXT, DEV_ONLY)
     * @return outSelectUserList (USER_ID, USER_NM, EMAIL_ADDRESS)
     */
    @RequestMapping(value = "selectUserList.do")
    public NexacroResult selectUserList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        SessionUserInfo.getLoginUserRequired();   // 로그인 확인

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        param.put("DEV_ONLY", "Y".equals(String.valueOf(param.get("DEV_ONLY"))) ? "Y" : "N");
        commonService.select(result, PROGRAM_ID, param, "selectUserList");

        return result;
    }
}
