package erp.com.web;

import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;

/**
 * 메뉴 등록 : 메뉴(com_menu) 조회 · 저장 (공통 서비스 패턴 A, Service / Mapper 없음)
 * <pre>
 * - 기존 COM11020MController(com/menu/*) 를 명명 규칙(com/COM11030M/*)에 맞춰 대체
 * - 변경한 메뉴는 다음 로그인부터 프레임 메뉴에 적용 (로그인 시 SYS10000M.selectMenuList 로 조회)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.11.30  Built1    최초 생성
 * 2026.12.07  Built1    1 · 2레벨 메뉴 버튼 N 저장, 메뉴 삭제 시 권한별 메뉴(com_auth_menu)도 함께 삭제 (Mapper)
 * </pre>
 */
@Controller
@RequestMapping(value = "com/COM11030M")
public class COM11030MController {

    // SQL 네임스페이스 = 프로그램ID (COM11030MMapperSQL.xml)
    private static final String PROGRAM_ID = "COM11030M";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 메뉴 목록 조회
     * @param inSearch 조회조건 (MENU_TXT : 메뉴코드 · 메뉴명 · 페이지URL 일부, USE_YN : Y / N / 전체)
     * @return outSelectMenuList
     */
    @RequestMapping(value = "selectMenuList.do")
    public NexacroResult selectMenuList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectMenuList");

        return result;
    }

    /**
     * 메뉴 저장 : 행 상태별 deleteMenu(권한별 메뉴도 함께 삭제) → updateMenu → insertMenu
     * @param inMenu 메뉴 목록 (변경 행, ds_menu:U)
     * @return saveCount
     */
    @RequestMapping(value = "saveMenu.do")
    public NexacroResult saveMenu(@ParamDataSet(name = "inMenu") List<Map<String, Object>> inMenu) throws Exception {

        NexacroResult result = new NexacroResult();

        int saveCount = commonService.saveList(PROGRAM_ID, "Menu", inMenu);

        commonService.addSaveCount(result, saveCount);

        return result;
    }
}
