package erp.com.web;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import lombok.extern.slf4j.Slf4j;

/**
 * 코드등록 : 코드유형 · 코드 조회/저장 (공통 서비스 사용, 프로그램별 Service/Mapper 없음)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.11.29    Built1      최초 생성
 * 2026.12.01    Built1      생성유형 시스템(S) 코드유형 · 코드 수정 · 삭제 불가 (JM-ALT-10120)
 * 2026.12.02    Built1      JM-ALT-10120 문구 변경 (화면 NM-ALT-10190 과 같은 문구라 메시지 UK01 중복) : 주석 문구만 변경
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

        // 1. 생성유형 시스템(S) 코드유형 · 코드는 수정 · 삭제 불가 (DB 저장값 기준)
        checkSysCodeType(inCodeType, inCode);

        // 2. 저장 : 코드유형(insert/update/deleteCodeType) → 코드(insert/update/deleteCode)
        Map<String, Integer> saveMap = commonService.saveAll(PROGRAM_ID, "CodeType", inCodeType, "Code", inCode);

        int saveCount = 0;
        for (Integer nCnt : saveMap.values()) {
            saveCount += (nCnt == null ? 0 : nCnt);
        }

        log.debug("## [ COM10010M.saveCode ] saveCount : {}", saveMap);

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 저장할 코드유형 · 코드 중 생성유형 시스템(S) 코드유형이 있으면 오류
     * - 신규 코드유형은 DB 에 없으므로 걸리지 않음, 화면에서 생성유형을 바꿔 보내도 DB 값으로 확인
     * @param inCodeType 코드유형 목록 (변경 행)
     * @param inCode     코드 목록 (변경 행)
     */
    private void checkSysCodeType(List<Map<String, Object>> inCodeType, List<Map<String, Object>> inCode) {

        LinkedHashSet<String> codeTypeSet = new LinkedHashSet<>();
        addCodeType(codeTypeSet, inCodeType);
        addCodeType(codeTypeSet, inCode);

        if (codeTypeSet.isEmpty()) return;

        Map<String, Object> param = new HashMap<>();
        param.put("CODE_TYPE_LIST", new ArrayList<>(codeTypeSet));

        // resultType string → 요소가 String 이므로 List<?> 로 받음
        List<?> sysList = commonService.selectList(PROGRAM_ID + ".selectSysCodeTypeList", param);

        if (sysList != null && !sysList.isEmpty()) {
            String codeType = String.valueOf(sysList.get(0));
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10120", codeType));   // 시스템 생성유형인 {1} 코드유형은 수정 · 삭제할 수 없습니다.
        }
    }

    /** 목록의 코드유형(CODE_TYPE) 을 대문자로 모음 */
    private void addCodeType(LinkedHashSet<String> codeTypeSet, List<Map<String, Object>> rows) {

        if (rows == null) return;

        for (Map<String, Object> row : rows) {
            Object codeType = row.get("CODE_TYPE");
            if (codeType != null && !codeType.toString().trim().isEmpty()) {
                codeTypeSet.add(codeType.toString().trim().toUpperCase());
            }
        }
    }
}
