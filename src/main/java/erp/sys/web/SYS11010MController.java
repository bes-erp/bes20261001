package erp.sys.web;

import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;

/**
 * 프로파일 등록 : 시스템 프로파일(sys_profile) 조회 · 저장 (공통 서비스 패턴 A, Service / Mapper 없음)
 * <pre>
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.11.29  Built1    최초 생성
 * </pre>
 */
@Controller
@RequestMapping(value = "sys/SYS11010M")
public class SYS11010MController {

    // SQL 네임스페이스 = 프로그램ID (SYS11010MMapperSQL.xml)
    private static final String PROGRAM_ID = "SYS11010M";

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 프로파일 목록 조회
     * @param inSearch 조회조건 (PROFILE_CD 앞부분 일치, PROFILE_NAME 포함)
     * @return outSelectProfileList
     */
    @RequestMapping(value = "selectProfileList.do")
    public NexacroResult selectProfileList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectProfileList");

        return result;
    }

    /**
     * 프로파일 저장 : 행 상태별 deleteProfile → updateProfile → insertProfile
     * @param inProfile 프로파일 목록 (변경 행, ds_profile:U)
     * @return saveCount
     */
    @RequestMapping(value = "saveProfile.do")
    public NexacroResult saveProfile(@ParamDataSet(name = "inProfile") List<Map<String, Object>> inProfile) throws Exception {

        NexacroResult result = new NexacroResult();

        int saveCount = commonService.saveList(PROGRAM_ID, "Profile", inProfile);

        commonService.addSaveCount(result, saveCount);

        return result;
    }
}
