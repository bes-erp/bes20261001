package erp.sys.web;

import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.PasswordHasher;
import erp.core.util.SessionUserInfo;
import erp.sys.service.impl.SYS10000MServiceimpl;

/**
 * 프로파일 등록 : 시스템 프로파일(sys_profile) 조회 · 저장 (공통 서비스 패턴 A, Service / Mapper 없음)
 * <pre>
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.11.29  Built1    최초 생성
 * 2026.12.02  Built1    저장 권한 확인 : 프로파일 PROFILE_EDIT_USER_LIST 사용자만 저장 (아니면 JM-ALT-10180)
 * 2026.12.07  Built1    암호화 프로파일(USER_INIT_PASSWORD) : 값을 암호화(PasswordHasher)하여 저장, 화면에는 암호화된 값만 표시
 * </pre>
 */
@Controller
@RequestMapping(value = "sys/SYS11010M")
public class SYS11010MController {

    // SQL 네임스페이스 = 프로그램ID (SYS11010MMapperSQL.xml)
    private static final String PROGRAM_ID = "SYS11010M";

    // 암호화하여 저장하는 프로파일 (복호화 불가 : 화면에는 암호화된 값만 표시, 새 값을 입력하면 저장 시 암호화)
    private static final Set<String> ENCRYPT_PROFILE_SET = Set.of("USER_INIT_PASSWORD");

    // 행 상태 (넥사크로 UI Adapter List<Map> 변환 키 · 값)
    private static final String ROW_TYPE_KEY = "DataSetRowType";
    private static final int    ROW_INSERT   = DataSet.ROW_TYPE_INSERTED;
    private static final int    ROW_UPDATE   = DataSet.ROW_TYPE_UPDATED;

    // 비밀번호 정책 (로그인 비밀번호 변경 SYS10000M 과 같은 기준)
    private static final Pattern PASSWORD_SPECIAL = Pattern.compile("[!-/:-@\\[-`{-~]");
    private static final Pattern PASSWORD_LETTER  = Pattern.compile("[A-Za-z]");
    private static final Pattern PASSWORD_DIGIT   = Pattern.compile("[0-9]");
    private static final Pattern PASSWORD_REPEAT  = Pattern.compile("(.)\\1");   // 같은 문자 2번 연속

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

        // 2. 암호화 프로파일 : 새로 입력한 값(평문)은 비밀번호 정책 확인 후 암호화
        encryptProfileValue(inProfile);

        // 3. 저장
        int saveCount = commonService.saveList(PROGRAM_ID, "Profile", inProfile);

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 암호화 프로파일(ENCRYPT_PROFILE_SET) 값 암호화 (신규 · 수정 행)
     * - 이미 암호화된 값(조회한 값 그대로)은 그대로 저장, 새로 입력한 평문만 암호화
     * - 평문은 비밀번호 정책 확인 : 8자 이상 영문 · 숫자 · 특수문자 각 1자 이상 (JM-ALT-10130), 같은 문자 연속 불가 (JM-ALT-10160)
     */
    private void encryptProfileValue(List<Map<String, Object>> inProfile) {

        if (inProfile == null) return;

        for (Map<String, Object> row : inProfile) {
            int nType = rowType(row);
            if (nType != ROW_INSERT && nType != ROW_UPDATE) continue;

            String sCd = row.get("PROFILE_CD") == null ? "" : String.valueOf(row.get("PROFILE_CD")).trim().toUpperCase();
            if (!ENCRYPT_PROFILE_SET.contains(sCd)) continue;

            String sValue = row.get("PROFILE_VALUE") == null ? "" : String.valueOf(row.get("PROFILE_VALUE")).trim();
            if (sValue.isEmpty() || PasswordHasher.isEncoded(sValue)) continue;   // 빈 값은 필수 확인(화면 · DB not null)에 맡김

            if (sValue.length() < SYS10000MServiceimpl.PASSWORD_MIN_LENGTH
                    || !PASSWORD_LETTER.matcher(sValue).find()
                    || !PASSWORD_DIGIT.matcher(sValue).find()
                    || !PASSWORD_SPECIAL.matcher(sValue).find()) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10130", SYS10000MServiceimpl.PASSWORD_MIN_LENGTH));   // 비밀번호는 {1}자 이상이며 영문 · 숫자 · 특수문자를 각각 1자 이상 포함해야 합니다.
            }
            if (PASSWORD_REPEAT.matcher(sValue).find()) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10160"));   // 같은 문자가 연속된 비밀번호는 사용할 수 없습니다.
            }

            row.put("PROFILE_VALUE", PasswordHasher.encode(sValue));
        }
    }

    /** 행 상태 (숫자 · 문자 모두 대응) */
    private int rowType(Map<String, Object> row) {

        Object obj = row.get(ROW_TYPE_KEY);
        if (obj instanceof Number) return ((Number) obj).intValue();

        try {
            return obj == null ? -1 : Integer.parseInt(String.valueOf(obj));
        } catch (NumberFormatException e) {
            return -1;
        }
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
