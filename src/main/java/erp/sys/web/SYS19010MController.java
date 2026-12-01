package erp.sys.web;

import java.util.List;
import java.util.Map;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;
import erp.core.service.CommonService;
import lombok.extern.slf4j.Slf4j;

/**
 * 도움말등록 : 메뉴 화면별 도움말 조회/저장 (공통 서비스 사용)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.11.29    Built1      최초 생성
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "sys/SYS19010M")
public class SYS19010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "SYS19010M";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 화면별 도움말 목록 조회
     * @param inSearch 조회조건 (PROGRAM_TXT, LANG_CD, HELP_YN)
     * @return outSelectHelpList
     */
    @RequestMapping(value = "selectHelpList.do")
    public NexacroResult selectHelpList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectHelpList");

        return result;
    }

    /**
     * 도움말 저장 : 수정 행 mergeHelp, 삭제 행 deleteHelp
     * @param inHelp 도움말 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveHelp.do")
    public NexacroResult saveHelp(@ParamDataSet(name = "inHelp") List<Map<String, Object>> inHelp) throws Exception {

        NexacroResult result = new NexacroResult();

        int saveCount = commonService.mergeList(PROGRAM_ID, "Help", inHelp);

        log.debug("## [ SYS19010M.saveHelp ] saveCount : {}", saveCount);

        commonService.addSaveCount(result, saveCount);

        return result;
    }
}
