package erp.com.web;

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
 * 코드등록 : 코드유형 · 코드 조회/저장 (공통 서비스 사용, 프로그램별 Service/Mapper 없음)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.11.29    Built1      최초 생성
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM10010M")
public class COM10010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM10010M";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 코드유형 목록 조회
     * @param inSearch 조회조건 (CODE_TYPE_TXT, CODE_TXT, USE_YN)
     * @return outSelectCodeTypeList
     */
    @RequestMapping(value = "selectCodeTypeList.do")
    public NexacroResult selectCodeTypeList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectCodeTypeList");

        return result;
    }

    /**
     * 코드 목록 조회 (선택한 코드유형)
     * @param inSearch 조회조건 (CODE_TYPE, CODE_TXT, USE_YN)
     * @return outSelectCodeList
     */
    @RequestMapping(value = "selectCodeList.do")
    public NexacroResult selectCodeList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectCodeList");

        return result;
    }

    /**
     * 코드유형 · 코드 저장 (한 트랜잭션, 행 상태별 등록/수정/삭제)
     * @param inCodeType 코드유형 목록 (변경 행)
     * @param inCode     코드 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveCode.do")
    public NexacroResult saveCode(@ParamDataSet(name = "inCodeType", required = false) List<Map<String, Object>> inCodeType,
                                  @ParamDataSet(name = "inCode", required = false) List<Map<String, Object>> inCode) throws Exception {

        NexacroResult result = new NexacroResult();

        // 1. 저장 : 코드유형(insert/update/deleteCodeType) → 코드(insert/update/deleteCode)
        Map<String, Integer> saveMap = commonService.saveAll(PROGRAM_ID, "CodeType", inCodeType, "Code", inCode);

        int saveCount = 0;
        for (Integer nCnt : saveMap.values()) {
            saveCount += (nCnt == null ? 0 : nCnt);
        }

        log.debug("## [ COM10010M.saveCode ] saveCount : {}", saveMap);

        commonService.addSaveCount(result, saveCount);

        return result;
    }
}
