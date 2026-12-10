package erp.core.noti.web;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.dao.CommonDao;
import erp.core.service.CommonService;
import erp.core.util.SessionUserInfo;

/**
 * 알림 (상단 종 아이콘 · 새 알림 팝업) : 받는 사람은 항상 세션 사용자
 * <pre>
 * - selectNotiNew.do   : 새 알림 팝업 목록 + 안 읽은 건수 (로그인 직후 · NOTI_POLL_SEC 마다, 로그 기록 제외 URL)
 *                        화면 사용자(inUser)와 세션 사용자가 다르면 MISMATCH_YN = Y (같은 브라우저 다른 탭 다른 계정 로그인)
 * - selectNotiList.do  : 종 목록 (최근 NOTI_LIST_DAYS 일, 최대 50건)
 * - updateNotiPopup.do : 팝업 확인 (닫기 · 이동한 알림은 다시 팝업 안 함)
 * - updateNotiRead.do  : 읽음 (알림 눌러 이동 · 모두 읽음)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.10  Built1    최초 생성
 * 2026.12.10  Built1    selectNotiNew : 화면 사용자 · 세션 사용자 다름 확인 (MISMATCH_YN)
 * </pre>
 */
@Controller
@RequestMapping(value = "nti/NTI10000M")
public class NTI10000MController {

    // SQL 네임스페이스 (core/noti/NTI10000MMapperSQL.xml)
    private static final String NS = "NTI10000M.";

    // 종 목록 기간 (프로파일 NOTI_LIST_DAYS, 기본 30일, 1 ~ 365)
    private static final int DEFAULT_LIST_DAYS = 30;

    @Resource(name = "commonService")
    private CommonService commonService;

    @Resource(name = "commonDao")
    private CommonDao commonDao;

    /**
     * 새 알림 팝업 목록 + 안 읽은 건수
     * @return outNotiPopup, outNotiCnt (UNREAD_CNT)
     */
    @RequestMapping(value = "selectNotiNew.do")
    public NexacroResult selectNotiNew(@ParamDataSet(name = "inUser", required = false) Map<String, Object> inUser) throws Exception {

        NexacroResult result = new NexacroResult();
        Map<String, Object> param = param();

        // 화면 사용자와 세션 사용자가 다름 : 같은 브라우저 다른 탭에서 다른 계정으로 로그인 → 화면이 안내 후 로그아웃
        String sScreenUser  = (inUser == null || inUser.get("USER_ID") == null) ? "" : String.valueOf(inUser.get("USER_ID")).trim();
        String sSessionUser = String.valueOf(param.get("USER_ID"));
        if (!sScreenUser.isEmpty() && !sScreenUser.equalsIgnoreCase(sSessionUser)) {
            Map<String, Object> m = new HashMap<>();
            m.put("UNREAD_CNT",      0);
            m.put("MISMATCH_YN",     "Y");
            m.put("SESSION_USER_ID", sSessionUser);
            result.addDataSet("outNotiPopup", new ArrayList<Map<String, Object>>());
            result.addDataSet("outNotiCnt",   Collections.singletonList(m));
            return result;
        }

        result.addDataSet("outNotiPopup", commonService.selectList(NS + "selectNotiPopup", param));
        result.addDataSet("outNotiCnt",   commonService.selectList(NS + "selectNotiCnt",   param));

        return result;
    }

    /**
     * 종 목록
     * @return outNotiList, outNotiCnt
     */
    @RequestMapping(value = "selectNotiList.do")
    public NexacroResult selectNotiList() throws Exception {

        NexacroResult result = new NexacroResult();
        Map<String, Object> param = param();

        result.addDataSet("outNotiList", commonService.selectList(NS + "selectNotiList", param));
        result.addDataSet("outNotiCnt",  commonService.selectList(NS + "selectNotiCnt",  param));

        return result;
    }

    /**
     * 팝업 확인 (닫기 · 이동)
     * @param inNoti NOTI_ID
     */
    @RequestMapping(value = "updateNotiPopup.do")
    public NexacroResult updateNotiPopup(@ParamDataSet(name = "inNoti", required = false) List<Map<String, Object>> inNoti) throws Exception {

        NexacroResult result = new NexacroResult();

        List<Object> ids = ids(inNoti);
        int nCnt = 0;
        if (!ids.isEmpty()) {
            Map<String, Object> param = param();
            param.put("NOTI_ID_LIST", ids);
            nCnt = commonDao.update(NS + "updateNotiPopup", param);
        }

        commonService.addSaveCount(result, nCnt);
        return result;
    }

    /**
     * 읽음 (알림 눌러 이동 · 모두 읽음)
     * @param inNoti NOTI_ID (ALL_YN = Y 이면 내 알림 모두)
     */
    @RequestMapping(value = "updateNotiRead.do")
    public NexacroResult updateNotiRead(@ParamDataSet(name = "inNoti", required = false) List<Map<String, Object>> inNoti) throws Exception {

        NexacroResult result = new NexacroResult();

        boolean bAll = false;
        if (inNoti != null) {
            for (Map<String, Object> m : inNoti) {
                if ("Y".equals(String.valueOf(m.get("ALL_YN")))) bAll = true;
            }
        }

        List<Object> ids = ids(inNoti);
        int nCnt = 0;
        if (bAll || !ids.isEmpty()) {
            Map<String, Object> param = param();
            param.put("ALL_YN",       bAll ? "Y" : "N");
            param.put("NOTI_ID_LIST", ids);
            nCnt = commonDao.update(NS + "updateNotiRead", param);
        }

        commonService.addSaveCount(result, nCnt);
        return result;
    }

    // 세션 사용자 + 목록 기간
    private Map<String, Object> param() {
        Map<String, Object> m = new HashMap<>();
        m.put("USER_ID",   SessionUserInfo.getLoginUserRequired().getUserId());
        m.put("LIST_DAYS", listDays());
        return m;
    }

    // 알림ID 목록 (숫자만, 최대 200개)
    private List<Object> ids(List<Map<String, Object>> rows) {
        List<Object> list = new ArrayList<>();
        if (rows == null) return list;
        for (Map<String, Object> m : rows) {
            Object o = m.get("NOTI_ID");
            if (o == null) continue;
            String s = String.valueOf(o).trim();
            if (s.matches("\\d{1,15}") && list.size() < 200) list.add(Long.valueOf(s));
        }
        return list;
    }

    private int listDays() {
        try {
            String s = commonService.selectOne(NS + "selectProfileValue", "NOTI_LIST_DAYS");
            int n = Integer.parseInt(s == null ? "" : s.trim());
            return (n >= 1 && n <= 365) ? n : DEFAULT_LIST_DAYS;
        } catch (Exception e) {
            return DEFAULT_LIST_DAYS;
        }
    }
}
