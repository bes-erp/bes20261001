package erp.com.web;

import java.util.List;
import java.util.Map;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;
import erp.core.msg.web.MSG10000MController;
import erp.core.service.CommonService;
import lombok.extern.slf4j.Slf4j;

/**
 * 메시지 등록 : 메시지 데이터 조회/저장 (공통 서비스 사용, 프로그램별 Service/Mapper 없음)
 * <pre>
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.11.04    Built1      최초 생성
 * 2026.11.10    Built1      데이터 저장 기능 추가
 * 2026.11.16    Built1      사용자 ID 를 화면 전달값 대신 서버 세션으로 변경
 * 2026.11.19    Built1      메시지 저장 후 서버 메모리 메시지 데이터 갱신
 * 2026.11.28    Built1      공통 서비스(CommonService) 방식으로 변경 : COM12000MService / Impl / Mapper 삭제
 * 2026.11.29    Built1      프로그램ID 변경 : COM12000M → COM12010M
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM12010M")
public class COM12010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM12010M";

    @Resource(name = "commonService")
    private CommonService commonService;

    // 메시지 데이터 갱신용 Controller
    @Resource
    private MSG10000MController msgController;

    /**
     * 메시지 목록 조회
     * @param inSearch 조회조건 (MESSAGE_CLASS_CD, MESSAGE_TYPE_CD, MESSAGE_TEXT_KO)
     * @return outSelectMessageList
     */
    @RequestMapping(value = "selectMessageList.do")
    public NexacroResult selectMessageList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        // 1. 조회 SQL 이 늘어나면 이름만 추가 : out + SQL 이름 Dataset 으로 반환
        commonService.select(result, PROGRAM_ID, inSearch, "selectMessageList");

        return result;
    }

    /**
     * 메시지 저장 (행 상태별 등록/수정/삭제)
     * @param inMessage 메시지 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveMessage.do")
    public NexacroResult saveMessage(@ParamDataSet(name = "inMessage") List<Map<String, Object>> inMessage) throws Exception {

        NexacroResult result = new NexacroResult();

        // 1. 저장 : COM12010M.deleteMessage → updateMessage → insertMessage
        int saveCount = commonService.saveList(PROGRAM_ID, "Message", inMessage);

        log.debug("## [ COM12010M.saveMessage ] saveCount : {}", saveCount);

        // 2. 저장된 경우 서버 메모리 메시지 갱신
        if (saveCount > 0) {
            msgController.reloadMessage();
        }

        commonService.addSaveCount(result, saveCount);

        return result;
    }
}
