package erp.tpl.web;

import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.msg.web.MSG10000MController;
import erp.core.service.CommonService;
import erp.core.util.SessionUserInfo;
import erp.tpl.service.TPL10000MService;
import lombok.extern.slf4j.Slf4j;

/**
 * 표준 템플릿(조회 · 저장) 서버 예제 : 메시지 등록(sys_message) 기준
 * <pre>
 * [서버 작성 패턴]
 *  A. 단순 조회 · 저장   : Controller → CommonService (select / saveList)         → XML
 *  B. MERGE 저장         : Controller → CommonService (mergeList)                  → XML (mergeXxx)
 *  C. 업무 로직 · 프로시저 : Controller → 프로그램 Service(impl) → CommonDao / CommonService → XML
 *  - Mapper 인터페이스는 만들지 않음 (SQL ID = "TPL10000M.SQL명")
 *  - 사용자 ID 는 화면에서 보내지 않음 (공통 저장 시 세션 USER_ID 자동 설정)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.11.29  Built1    최초 생성 (COM12010M 기준 표준 템플릿)
 * 2026.11.29  Built1    selectDbInfo : 로그인 + 관리자(프로파일 HOME_ADMIN_USER_LIST)만 조회, 그 외 빈 결과 (보안 점검)
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "tpl/TPL10000M")
public class TPL10000MController {

    // SQL 네임스페이스 = 프로그램ID (TPL10000MMapperSQL.xml)
    private static final String PROGRAM_ID = "TPL10000M";

    @Resource(name = "commonService")
    private CommonService commonService;

    // 패턴 C : 업무 로직이 있을 때만 프로그램 서비스 사용
    @Resource(name = "TPL10000MService")
    private TPL10000MService service;

    // 메시지 저장 후 서버 메모리 메시지 갱신
    @Resource
    private MSG10000MController msgController;

    /**
     * [패턴 A] 메시지 목록 조회
     *  - 조회 SQL 이 늘어나면 이름만 추가 : select(result, PROGRAM_ID, inSearch, "selectMessageList", "selectXxxList")
     *  - 출력 Dataset = out + SQL명 (outSelectMessageList)
     * @param inSearch 조회조건 (MESSAGE_CLASS_CD, MESSAGE_TYPE_CD, MESSAGE_TEXT_KO)
     * @return outSelectMessageList
     */
    @RequestMapping(value = "selectMessageList.do")
    public NexacroResult selectMessageList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectMessageList");

        return result;
    }

    /**
     * [패턴 A] 메시지 저장 : 행 상태별 deleteMessage → updateMessage → insertMessage
     * @param inMessage 메시지 목록 (변경 행, ds_message:U)
     * @return saveCount
     */
    @RequestMapping(value = "saveMessage.do")
    public NexacroResult saveMessage(@ParamDataSet(name = "inMessage") List<Map<String, Object>> inMessage) throws Exception {

        int saveCount = commonService.saveList(PROGRAM_ID, "Message", inMessage);

        return afterSave(saveCount);
    }

    /**
     * [패턴 B] 메시지 MERGE 저장 : 삭제 행 deleteMessage, 신규 · 수정 행 mergeMessage
     * @param inMessage 메시지 목록 (변경 행, ds_message:U)
     * @return saveCount
     */
    @RequestMapping(value = "mergeMessage.do")
    public NexacroResult mergeMessage(@ParamDataSet(name = "inMessage") List<Map<String, Object>> inMessage) throws Exception {

        int saveCount = commonService.mergeList(PROGRAM_ID, "Message", inMessage);

        return afterSave(saveCount);
    }

    /**
     * [패턴 C] 업무 로직 포함 저장 : 중복 메시지 확인 후 저장 (TPL10000MServiceimpl)
     * @param inMessage 메시지 목록 (변경 행, ds_message:U)
     * @return saveCount
     */
    @RequestMapping(value = "saveMessageCheck.do")
    public NexacroResult saveMessageCheck(@ParamDataSet(name = "inMessage") List<Map<String, Object>> inMessage) throws Exception {

        int saveCount = service.saveMessageCheck(inMessage);

        return afterSave(saveCount);
    }

    /**
     * [패턴 C] 프로시저 · 패키지 함수 호출 예제 : DB 버전(프로시저 OUT), DB 시간(함수)
     * @return outSelectDbInfo (DB_VERSION, DB_COMPATIBILITY, DB_TIME_SELECT, DB_TIME_CALL)
     */
    @RequestMapping(value = "selectDbInfo.do")
    public NexacroResult selectDbInfo() throws Exception {

        NexacroResult result = new NexacroResult();

        // 보안 : DB 정보는 로그인한 관리자(프로파일 HOME_ADMIN_USER_LIST)만 조회, 그 외 빈 결과
        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();   // 미로그인 : JM-ERR-10000

        if (!isAdmin(sUserId)) {
            log.warn("## [ TPL10000M ] selectDbInfo 권한 없음 : {}", sUserId);
            return result;
        }

        result.addDataSet("outSelectDbInfo", service.selectDbInfo());

        return result;
    }

    // 관리자 여부 : 프로파일 HOME_ADMIN_USER_LIST (쉼표 구분, * 전체)
    private boolean isAdmin(String sUserId) {

        String sList = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", "HOME_ADMIN_USER_LIST");

        if (sList == null || sUserId == null) return false;

        for (String sItem : sList.split(",")) {
            String sAllow = sItem.trim().toUpperCase();
            if ("*".equals(sAllow) || sAllow.equals(sUserId.trim().toUpperCase())) return true;
        }

        return false;
    }

    // 저장 후 공통 처리 : 메시지 메모리 갱신, 저장 건수(saveCount) 반환
    private NexacroResult afterSave(int saveCount) throws Exception {

        log.debug("## [ TPL10000M ] saveCount : {}", saveCount);

        if (saveCount > 0) {
            msgController.reloadMessage();
        }

        NexacroResult result = new NexacroResult();
        commonService.addSaveCount(result, saveCount);

        return result;
    }
}
