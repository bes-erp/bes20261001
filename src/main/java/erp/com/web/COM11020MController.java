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
 * 권한등록 : 권한(com_auth) · 권한별 메뉴(com_auth_menu) 조회/저장 (공통 서비스 사용, 프로그램별 Service/Mapper 없음)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.03    Built1      최초 생성
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM11020M")
public class COM11020MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM11020M";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 권한 목록 조회
     * @param inSearch 조회조건 (AUTH_TXT, USE_YN)
     * @return outSelectAuthList
     */
    @RequestMapping(value = "selectAuthList.do")
    public NexacroResult selectAuthList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectAuthList");

        return result;
    }

    /**
     * 메뉴 목록 조회 (전체 메뉴 + 선택한 권한의 사용 · 버튼 지정)
     * @param inSearch 조회조건 (AUTH_ID)
     * @return outSelectAuthMenuList
     */
    @RequestMapping(value = "selectAuthMenuList.do")
    public NexacroResult selectAuthMenuList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectAuthMenuList");

        return result;
    }

    /**
     * 권한 · 메뉴 저장 (한 트랜잭션)
     * - 권한   : insert/update/deleteAuth (삭제 시 권한별 메뉴도 함께 삭제)
     * - 메뉴   : updateAuthMenu (MERGE : 사용 Y → 등록/수정, 사용 N → 삭제)
     * @param inAuth     권한 목록 (변경 행)
     * @param inAuthMenu 메뉴 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveAuth.do")
    public NexacroResult saveAuth(@ParamDataSet(name = "inAuth", required = false) List<Map<String, Object>> inAuth,
                                  @ParamDataSet(name = "inAuthMenu", required = false) List<Map<String, Object>> inAuthMenu) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Integer> saveMap = commonService.saveAll(PROGRAM_ID, "Auth", inAuth, "AuthMenu", inAuthMenu);

        int saveCount = 0;
        for (Integer nCnt : saveMap.values()) {
            saveCount += (nCnt == null ? 0 : nCnt);
        }

        log.debug("## [ COM11020M.saveAuth ] saveCount : {}", saveMap);

        commonService.addSaveCount(result, saveCount);

        return result;
    }
}
