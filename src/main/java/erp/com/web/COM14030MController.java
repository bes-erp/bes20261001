package erp.com.web;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.noti.NotiService;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
 * 결재함 : 내가 결재자인 문서 조회 · 승인 · 반려
 * <pre>
 * - 문서함 (BOX_CD) : WAIT 결재할 문서 (지금 내 차례) · DONE 결재한 문서 (승인 · 반려) · ALL 전체 (내가 결재선에 있는 상신 문서)
 * - 승인 : 내 칸 APPR → 다음 칸 WAIT · 문서 차례 +1, 마지막 칸이면 문서 DONE (완료)
 * - 반려 : 내 칸 REJ (의견 필수 : 화면 NM-ALT-10940 · 서버 JM-ALT-10760) → 문서 REJ (작성자가 고쳐서 다시 상신)
 * - 조건 : 진행중(ING) 문서의 지금 차례 칸 결재자 본인, 모든 SQL 에 상태 조건 → 그 사이 바뀌었으면 0건 (JM-ALT-10740)
 * - 상세(결재선 · 첨부) · 첨부 내려받기는 결재상신 COM14020M 의 selectDocDetail.do · downloadFile.do 사용
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.10  Built1    최초 생성
 * 2026.12.14  Built1    알림 : 승인 → 다음 결재자 [결재 요청] (마지막이면 작성자 [결재 완료]), 반려 → 작성자 [결재 반려]
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM14030M")
public class COM14030MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM14030M";

    // 행 상태 키 (공통 서비스와 같음)
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    // 처리 : 승인 · 반려 (공통코드 APPR_RESULT_CD)
    private static final String ACT_APPR = "APPR";
    private static final String ACT_REJ  = "REJ";

    @Resource(name = "commonService")
    private CommonService commonService;

    @Resource(name = "notiService")
    private NotiService notiService;

    /**
     * 결재함 목록
     * @param inSearch BOX_CD (WAIT · DONE · ALL), SEARCH_TXT (제목 · 양식명 · 작성자)
     * @return outSelectBoxList
     */
    @RequestMapping(value = "selectBoxList.do")
    public NexacroResult selectBoxList(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        param.put("USER_ID", SessionUserInfo.getLoginUserRequired().getUserId());

        commonService.select(result, PROGRAM_ID, param, "selectBoxList");

        return result;
    }

    /**
     * 승인 · 반려
     * @param inProcess DOC_ID, ACTION (APPR · REJ), OPINION (반려는 필수)
     */
    @RequestMapping(value = "processDoc.do")
    public NexacroResult processDoc(@ParamDataSet(name = "inProcess", required = false) Map<String, Object> inProcess) throws Exception {

        NexacroResult result = new NexacroResult();

        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();
        Map<String, Object> in = inProcess == null ? new HashMap<>() : inProcess;

        String sAction  = str(in.get("ACTION")).toUpperCase();
        String sOpinion = str(in.get("OPINION"));
        Map<String, Object> db = COM14020MController.selectDoc(in.get("DOC_ID"), commonService);

        if (!ACT_APPR.equals(sAction) && !ACT_REJ.equals(sAction)) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10740", str(db.get("DOC_TITLE"))));   // 처리할 수 없는 문서입니다. ({1}) 다시 조회해 주세요.
        }
        if (ACT_REJ.equals(sAction) && sOpinion.isEmpty()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10760"));   // 반려 사유를 의견에 입력해 주세요.
        }

        Map<String, Object> row = new HashMap<>();
        row.put(ROW_TYPE_KEY, DataSet.ROW_TYPE_UPDATED);
        row.put("DOC_ID",     db.get("DOC_ID"));
        row.put("CUR_SEQ",    db.get("CUR_SEQ"));
        row.put("TO_RESULT",  sAction);
        row.put("OPINION",    sOpinion.isEmpty() ? null : (sOpinion.length() > 1000 ? sOpinion.substring(0, 1000) : sOpinion));

        // 내 칸 → 다음 칸 (승인) → 문서 (한 트랜잭션, 모두 "진행중 · 지금 차례 · 결재자 본인" 조건)
        Map<String, Integer> counts = commonService.saveAll(PROGRAM_ID,
                "ProcLine", Collections.singletonList(row),
                "ProcNext", ACT_APPR.equals(sAction) ? Collections.singletonList(new HashMap<>(row)) : Collections.emptyList(),
                "ProcDoc",  Collections.singletonList(new HashMap<>(row)));

        if (nz(counts.get("ProcLine")) < 1 || nz(counts.get("ProcDoc")) < 1) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10740", str(db.get("DOC_TITLE"))));   // 처리할 수 없는 문서입니다. ({1}) 다시 조회해 주세요.
        }

        log.debug("## [ COM14030M.processDoc ] {} : DOC_ID {}, 차례 {}, 사용자 : {}", sAction, db.get("DOC_ID"), db.get("CUR_SEQ"), sUserId);

        commonService.addSaveCount(result, 1);

        // 알림 : 승인 → 다음 결재자 [결재 요청] (마지막이면 작성자 [결재 완료]), 반려 → 작성자 [결재 반려]
        notiService.notifyAppr(db.get("DOC_ID"), sUserId);

        return result;
    }

    private static int nz(Integer n) {
        return n == null ? 0 : n;
    }

    private static String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }
}
