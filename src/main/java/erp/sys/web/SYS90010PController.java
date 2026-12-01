package erp.sys.web;

import java.util.Map;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;
import erp.core.service.CommonService;

/**
 * 도움말 팝업 : 화면(프로그램ID)별 도움말 조회 (공통 서비스 사용)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.11.29    Built1      최초 생성
 * </pre>
 */
@Controller
@RequestMapping(value = "sys/SYS90010P")
public class SYS90010PController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "SYS90010P";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 도움말 조회 (현재 언어, 없으면 국어)
     * @param inSearch 조회조건 (PROGRAM_ID, LANG_CD)
     * @return outSelectHelp
     */
    @RequestMapping(value = "selectHelp.do")
    public NexacroResult selectHelp(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectHelp");

        return result;
    }
}
