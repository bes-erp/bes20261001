package erp.sys.web;

import java.util.HashMap;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.dao.CommonDao;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;

/**
 * 즐겨찾기 : 사용자별 즐겨찾기 메뉴(sys_favorite) 조회 · 추가 · 해제 (Service 없음, SQL : SYS00000MMapperSQL.xml)
 * <pre>
 * - 사용자ID 는 화면에서 받지 않고 로그인 세션에서 사용
 * - 추가 · 해제 후 최신 즐겨찾기 목록을 함께 돌려줌 (화면 · 왼쪽 즐겨찾기 탭 동시 갱신)
 * - 호출 : libUtil.gfn_toggleFavorite (화면 제목 아이콘), Form_Left (즐겨찾기 탭)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.11.30  Built1    최초 생성
 * </pre>
 */
@Controller
@RequestMapping(value = "sys/SYS00000M")
public class SYS00000MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "SYS00000M";

    @Resource(name = "commonService")
    private CommonService commonService;

    @Resource(name = "commonDao")
    private CommonDao commonDao;

    /**
     * 즐겨찾기 목록 조회 (로그인 사용자)
     * @return outSelectFavoriteList (MENU_CD, MENU_NM, PAGE_URL, PROGRAM_ID, SORT_SEQ)
     */
    @RequestMapping(value = "selectFavoriteList.do")
    public NexacroResult selectFavoriteList() throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, userParam(), "selectFavoriteList");

        return result;
    }

    /**
     * 즐겨찾기 추가 · 해제
     * @param inFav MENU_CD (메뉴코드), FAV_YN (Y : 추가, N : 해제)
     * @return outSelectFavoriteList (저장 후 목록)
     */
    @RequestMapping(value = "saveFavorite.do")
    public NexacroResult saveFavorite(@ParamDataSet(name = "inFav") Map<String, Object> inFav) throws Exception {

        String sMenuCd = inFav == null ? null : toStr(inFav.get("MENU_CD"));
        String sFavYn  = inFav == null ? null : toStr(inFav.get("FAV_YN"));

        if (sMenuCd.isEmpty() || !("Y".equals(sFavYn) || "N".equals(sFavYn))) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
        }

        Map<String, Object> param = userParam();
        param.put("MENU_CD", sMenuCd);

        if ("Y".equals(sFavYn)) {
            commonDao.insert(PROGRAM_ID + ".mergeFavorite", param);
        } else {
            commonDao.delete(PROGRAM_ID + ".deleteFavorite", param);
        }

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, userParam(), "selectFavoriteList");

        return result;
    }

    // 조회 · 저장 공통 파라미터 : 세션 사용자ID
    private Map<String, Object> userParam() {
        Map<String, Object> param = new HashMap<>();
        param.put("USER_ID", SessionUserInfo.getUserId());
        return param;
    }

    // null → 빈 문자열, 앞뒤 공백 제거
    private String toStr(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }
}
