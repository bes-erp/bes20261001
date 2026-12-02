package erp.sys.web;

import java.util.Collections;
import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;

/**
 * 프로파일 등록 : 시스템 프로파일(sys_profile) 조회 · 저장 (공통 서비스 패턴 A, Service / Mapper 없음)
 * <pre>
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.11.29  Built1    최초 생성
 * 2026.12.02  Built1    저장 권한 확인 : 프로파일 PROFILE_EDIT_USER_LIST 사용자만 저장 (아니면 JM-ALT-10180)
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

        // 1. 수정 권한 확인 (화면에서 버튼을 막아도 서버에서 한 번 더 확인)
        checkEditUser();

        // 2. 저장
        int saveCount = commonService.saveList(PROGRAM_ID, "Profile", inProfile);

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 프로파일 수정 권한 확인 : 로그인 사용자가 프로파일 PROFILE_EDIT_USER_LIST 에 없으면 오류
     * - 프로파일 값 : 사용자ID 쉼표(,) 구분, * : 전체 사용자 (화면 gfn_isProfileUser 와 같은 기준)
     */
    private void checkEditUser() {

        String sUserId = SessionUserInfo.getUserId() == null ? "" : SessionUserInfo.getUserId().trim().toUpperCase();
        String sList   = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", "PROFILE_EDIT_USER_LIST"));

        if (!sUserId.isEmpty() && sList != null) {
            for (String sAllow : sList.toUpperCase().split(",")) {
                String s = sAllow.trim();
                if ("*".equals(s) || sUserId.equals(s)) return;
            }
        }

        throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10180"));   // 프로파일을 수정할 권한이 없습니다.
    }
}
