package erp.core.home.web;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.SessionUserInfo;

/**
 * 홈 화면(Form_Work) 집계 조회 : sys_log 기준 요약 · 일자별 추이 · 화면별 사용량 · 최근 오류 · 자주 쓰는 화면, 공지사항(sys_notice)
 * <pre>
 * - 공통 서비스 select 로 여러 SQL 을 한 번에 조회 (출력 Dataset = out + SQL명)
 * - 조회 일수 : 프로파일 HOME_DAYS (기본 7), 관리자 영역(최근 오류) : 프로파일 HOME_ADMIN_USER_LIST
 * - 영역별 새로고침 : inHome.SECTION (KPI, DAILY, TOP, ERROR, MY, NOTICE, 빈 값 = 전체)
 * - 로그인 팝업 공지 : inHome.SECTION = POPUP (로그인 직후 1번, 전체 조회에는 포함하지 않음)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.11.29  Built1    최초 생성
 * 2026.12.04  Built1    공지사항 카드(NOTICE : selectNoticeList) · 로그인 팝업 공지(POPUP : selectPopupNoticeList) 추가
 * </pre>
 */
@Controller
@RequestMapping(value = "home/HOM10000M")
public class HOM10000MController {

    // SQL 네임스페이스 = 프로그램ID (HOM10000MMapperSQL.xml)
    private static final String PROGRAM_ID = "HOM10000M";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 홈 화면 데이터 조회
     * @param inHome SECTION (생략 시 전체)
     * @return outSelectKpi, outSelectDailyList, outSelectProgramTopList, outSelectErrorList(관리자), outSelectMyProgramList, outSelectNoticeList
     *         (SECTION = POPUP : outSelectPopupNoticeList 만)
     */
    @RequestMapping(value = "selectHomeData.do")
    public NexacroResult selectHomeData(@ParamDataSet(name = "inHome") Map<String, Object> inHome) throws Exception {

        NexacroResult result = new NexacroResult();

        // 1. 조회 조건 : 세션 사용자 (화면에서 보내지 않음)
        Map<String, Object> param = new HashMap<>();
        param.put("USER_ID", SessionUserInfo.getLoginUserRequired().getUserId());

        String sSection = inHome == null || inHome.get("SECTION") == null ? "" : String.valueOf(inHome.get("SECTION")).trim();

        // 2. 영역별 SQL 선택 (최근 오류는 관리자만)
        List<String> sqlNames = new ArrayList<>();
        if (isSection(sSection, "KPI"))   sqlNames.add("selectKpi");
        if (isSection(sSection, "DAILY")) sqlNames.add("selectDailyList");
        if (isSection(sSection, "TOP"))   sqlNames.add("selectProgramTopList");
        if (isSection(sSection, "ERROR") && isAdmin(param)) sqlNames.add("selectErrorList");
        if (isSection(sSection, "MY"))    sqlNames.add("selectMyProgramList");
        if (isSection(sSection, "NOTICE")) sqlNames.add("selectNoticeList");

        // 로그인 팝업 공지 : 요청할 때만 (전체 조회에 포함하지 않음)
        if ("POPUP".equalsIgnoreCase(sSection)) sqlNames.add("selectPopupNoticeList");

        // 3. 여러 SQL 한 번에 조회 → out + SQL명 Dataset
        if (!sqlNames.isEmpty()) {
            commonService.select(result, PROGRAM_ID, param, sqlNames.toArray(new String[0]));
        }

        return result;
    }

    // 요청 영역 포함 여부 (빈 값 = 전체)
    private boolean isSection(String sSection, String sName) {
        return sSection.isEmpty() || sSection.equalsIgnoreCase(sName);
    }

    // 관리자 여부 : 프로파일 HOME_ADMIN_USER_LIST (쉼표 구분, * 전체)
    private boolean isAdmin(Map<String, Object> param) {
        String sList = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", "HOME_ADMIN_USER_LIST");
        if (sList == null) return false;

        String sUserId = String.valueOf(param.get("USER_ID")).trim().toUpperCase();
        for (String sItem : sList.split(",")) {
            String sAllow = sItem.trim().toUpperCase();
            if ("*".equals(sAllow) || sAllow.equals(sUserId)) return true;
        }
        return false;
    }
}
