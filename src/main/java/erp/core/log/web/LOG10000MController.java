package erp.core.log.web;

import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.log.SysLogAspect;

/**
 * 화면 열기 로그 : 업무 탭(Form_Mdi)에서 화면을 열 때 호출 (기록은 SysLogAspect 가 처리)
 * <pre>
 * 2026.11.29  Built1  최초 생성
 * </pre>
 */
@Controller
@RequestMapping(value = "log/LOG10000M")
public class LOG10000MController {

    /**
     * 화면 열기 기록 : 프로그램ID 를 연 화면으로 지정 (작업구분 OPEN)
     * @param inLog   PROGRAM_ID (예. COM12010M)
     * @param request 요청 (로그 속성 지정)
     * @return 없음
     */
    @RequestMapping(value = "openProgram.do")
    public NexacroResult openProgram(@ParamDataSet(name = "inLog") Map<String, Object> inLog, HttpServletRequest request) throws Exception {

        Object oProgramId = inLog == null ? null : inLog.get("PROGRAM_ID");
        String sProgramId = oProgramId == null ? "" : String.valueOf(oProgramId).replaceAll("[^A-Za-z0-9_]", "");

        request.setAttribute(SysLogAspect.ATTR_PROGRAM_ID, sProgramId);
        request.setAttribute(SysLogAspect.ATTR_ACTION_CD,  "OPEN");

        return new NexacroResult();
    }
}
