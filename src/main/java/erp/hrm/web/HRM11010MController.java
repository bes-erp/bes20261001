package erp.hrm.web;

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
 * 법인등록 : 법인정보(bhrm.hrm_corp) 조회/저장 (공통 서비스 사용 : 패턴 A, 프로그램별 Service/Mapper 없음)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.02    Built1      최초 생성
 * 2026.12.02    Built1      업무구분 경로 변경 : com → hrm (패키지 erp.hrm.web, URL hrm/HRM11010M, 매퍼 sqlmap/hrm)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "hrm/HRM11010M")
public class HRM11010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "HRM11010M";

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

        commonService.select(result, PROGRAM_ID, inSearch, "selectCorpList");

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

        int saveCount = commonService.saveList(PROGRAM_ID, "Corp", inCorp);

        log.debug("## [ HRM11010M.saveCorp ] saveCount : {}", saveCount);

        commonService.addSaveCount(result, saveCount);

        return result;
    }
}
