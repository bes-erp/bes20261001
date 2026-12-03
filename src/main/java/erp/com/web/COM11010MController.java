package erp.com.web;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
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
import lombok.extern.slf4j.Slf4j;

/**
 * 사용자등록 : 사용자(com_user) · 사용자별 권한(com_user_auth) 조회/저장, 비밀번호 초기화 (공통 서비스 사용)
 * <pre>
 * - 화면 사용자ID 컬럼은 LOGIN_ID : 공통 저장(saveAll)이 행마다 USER_ID 를 로그인 사용자로 채우므로 다른 이름 사용
 * - 사용자는 권한 1개 이상 필수, 같은 권한 중복 불가 (저장 전 DB 값 + 변경분으로 확인)
 * - 신규 사용자 · 비밀번호 초기화 : 프로파일 USER_INIT_PASSWORD 를 암호화(PasswordHasher)하여 저장
 * - 비밀번호 설정 : 관리자가 비밀번호 직접 지정 (팝업 COM11010P, 마이페이지 비밀번호 변경과 같은 규칙)
 *
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.03    Built1      최초 생성
 * 2026.12.03    Built1      비밀번호 설정(setPassword.do) 추가
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM11010M")
public class COM11010MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM11010M";

    // 초기 비밀번호 프로파일
    private static final String PROFILE_INIT_PASSWORD = "USER_INIT_PASSWORD";

    // 비밀번호 규칙 (SYS10000MServiceimpl.changePassword · 화면 SYS90020P · COM11010P 와 같게 유지)
    private static final int     PASSWORD_MIN_LENGTH = 8;
    private static final Pattern PASSWORD_SPECIAL    = Pattern.compile("[!-/:-@\\[-`{-~]");
    private static final Pattern PASSWORD_LETTER     = Pattern.compile("[A-Za-z]");
    private static final Pattern PASSWORD_DIGIT      = Pattern.compile("[0-9]");
    private static final Pattern PASSWORD_REPEAT     = Pattern.compile("(.)\\1");   // 같은 문자 2번 연속

    // 행 상태 (넥사크로 UI Adapter List<Map> 변환 키 · 값)
    private static final String ROW_TYPE_KEY = "DataSetRowType";
    private static final int    ROW_INSERT   = DataSet.ROW_TYPE_INSERTED;
    private static final int    ROW_UPDATE   = DataSet.ROW_TYPE_UPDATED;
    private static final int    ROW_DELETE   = DataSet.ROW_TYPE_DELETED;

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 권한 목록 조회 (조회조건 · 그리드 콤보)
     * @return outSelectAuthList
     */
    @RequestMapping(value = "selectAuthList.do")
    public NexacroResult selectAuthList() throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, new HashMap<String, Object>(), "selectAuthList");

        return result;
    }

    /**
     * 사용자 목록 조회
     * @param inSearch 조회조건 (USER_TXT, AUTH_ID, USE_YN)
     * @return outSelectUserList
     */
    @RequestMapping(value = "selectUserList.do")
    public NexacroResult selectUserList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectUserList");

        return result;
    }

    /**
     * 선택한 사용자의 권한 목록 조회
     * @param inSearch 조회조건 (LOGIN_ID)
     * @return outSelectUserAuthList
     */
    @RequestMapping(value = "selectUserAuthList.do")
    public NexacroResult selectUserAuthList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectUserAuthList");

        return result;
    }

    /**
     * 사용자 · 권한 저장 (한 트랜잭션)
     * - 사용자 : insert/update/deleteUser (삭제 시 권한 지정 · 로그인 유지 토큰도 삭제)
     * - 권한   : insert/update/deleteUserAuth
     * @param inUser     사용자 목록 (변경 행)
     * @param inUserAuth 권한 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveUser.do")
    public NexacroResult saveUser(@ParamDataSet(name = "inUser", required = false) List<Map<String, Object>> inUser,
                                  @ParamDataSet(name = "inUserAuth", required = false) List<Map<String, Object>> inUserAuth) throws Exception {

        NexacroResult result = new NexacroResult();

        // 1. 로그인한 본인은 삭제 불가
        checkSelfDelete(inUser);

        // 2. 권한 1개 이상 · 중복 불가 (DB 값 + 변경분)
        checkUserAuth(inUser, inUserAuth);

        // 3. 신규 사용자 : 초기 비밀번호 암호화
        setInitPassword(inUser);

        // 4. 저장 : 사용자 → 권한
        Map<String, Integer> saveMap = commonService.saveAll(PROGRAM_ID, "User", inUser, "UserAuth", inUserAuth);

        int saveCount = 0;
        for (Integer nCnt : saveMap.values()) {
            saveCount += (nCnt == null ? 0 : nCnt);
        }

        log.debug("## [ COM11010M.saveUser ] saveCount : {}", saveMap);

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 비밀번호 초기화 : 초기 비밀번호(프로파일 USER_INIT_PASSWORD) + 잠금 해제 + 로그인 실패 횟수 0
     * @param inUser 초기화할 사용자 (LOGIN_ID)
     * @return saveCount
     */
    @RequestMapping(value = "resetPassword.do")
    public NexacroResult resetPassword(@ParamDataSet(name = "inUser", required = false) List<Map<String, Object>> inUser) throws Exception {

        NexacroResult result = new NexacroResult();

        String sInitPassword = getInitPassword();

        // 수정 행으로 만들어 공통 저장 사용 (updatePassword, 한 트랜잭션)
        List<Map<String, Object>> rows = new ArrayList<>();

        if (inUser != null) {
            for (Map<String, Object> row : inUser) {
                String sLoginId = toStr(row.get("LOGIN_ID"));
                if (sLoginId.isEmpty()) continue;

                Map<String, Object> map = new HashMap<>();
                map.put("LOGIN_ID", sLoginId);
                map.put("PASSWORD", PasswordHasher.encode(sInitPassword));
                map.put(ROW_TYPE_KEY, ROW_UPDATE);
                rows.add(map);
            }
        }

        int saveCount = commonService.saveList(PROGRAM_ID, "Password", rows);

        log.debug("## [ COM11010M.resetPassword ] saveCount : {}", saveCount);

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /**
     * 비밀번호 설정 : 관리자가 선택한 사용자의 비밀번호 직접 지정 + 잠금 해제 + 실패 횟수 0 + 로그인 유지 토큰 삭제
     * - 규칙 : 8자 이상, 영문 · 숫자 · 특수문자 각 1자 이상, 사용자ID 포함 불가, 같은 문자 연속 불가
     * @param inPassword LOGIN_ID, NEW_PASSWORD (1건)
     * @return saveCount
     */
    @RequestMapping(value = "setPassword.do")
    public NexacroResult setPassword(@ParamDataSet(name = "inPassword") Map<String, Object> inPassword) throws Exception {

        NexacroResult result = new NexacroResult();

        String sLoginId  = toStr(inPassword == null ? null : inPassword.get("LOGIN_ID")).toUpperCase();
        String sPassword = inPassword == null || inPassword.get("NEW_PASSWORD") == null ? "" : String.valueOf(inPassword.get("NEW_PASSWORD"));

        // 1. 규칙 확인 (화면 검증과 별개로 서버에서도 확인)
        if (sLoginId.isEmpty() || sPassword.isEmpty()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
        }
        if (sPassword.length() < PASSWORD_MIN_LENGTH
         || !PASSWORD_LETTER.matcher(sPassword).find()
         || !PASSWORD_DIGIT.matcher(sPassword).find()
         || !PASSWORD_SPECIAL.matcher(sPassword).find()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10130", PASSWORD_MIN_LENGTH));   // 비밀번호는 {1}자 이상이며 영문 · 숫자 · 특수문자를 각각 1자 이상 포함해야 합니다.
        }
        if (sPassword.toUpperCase().contains(sLoginId)) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10150"));   // 사용자ID가 포함된 비밀번호는 사용할 수 없습니다.
        }
        if (PASSWORD_REPEAT.matcher(sPassword).find()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10160"));   // 같은 문자가 연속된 비밀번호는 사용할 수 없습니다.
        }

        // 2. 저장 (updatePassword : 수정 행으로 공통 저장, 한 트랜잭션)
        Map<String, Object> row = new HashMap<>();
        row.put("LOGIN_ID", sLoginId);
        row.put("PASSWORD", PasswordHasher.encode(sPassword));
        row.put(ROW_TYPE_KEY, ROW_UPDATE);

        List<Map<String, Object>> rows = new ArrayList<>();
        rows.add(row);

        int saveCount = commonService.saveList(PROGRAM_ID, "Password", rows);

        log.info("## [ COM11010M.setPassword ] 비밀번호 설정 : {} ({}건)", sLoginId, saveCount);

        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /** 로그인한 본인을 삭제하려 하면 오류 */
    private void checkSelfDelete(List<Map<String, Object>> inUser) {

        if (inUser == null) return;

        String sLoginUser = toStr(SessionUserInfo.getUserId());

        for (Map<String, Object> row : inUser) {
            if (rowType(row) == ROW_DELETE && sLoginUser.equalsIgnoreCase(toStr(row.get("LOGIN_ID")))) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10220"));   // 로그인한 본인 계정은 삭제할 수 없습니다.
            }
        }
    }

    /**
     * 저장 후 권한 확인 : 대상 사용자(신규 · 수정 사용자 + 권한을 변경한 사용자, 삭제 사용자 제외)마다
     * DB 권한 - 삭제 행 + 신규 행 으로 최종 권한을 계산하여
     * - 같은 권한이 두 번 이상 : JM-ALT-10200
     * - 권한 0개               : JM-ALT-10190
     */
    private void checkUserAuth(List<Map<String, Object>> inUser, List<Map<String, Object>> inUserAuth) {

        Set<String> deleteUserSet = new LinkedHashSet<>();
        Set<String> targetUserSet = new LinkedHashSet<>();

        if (inUser != null) {
            for (Map<String, Object> row : inUser) {
                String sLoginId = toStr(row.get("LOGIN_ID")).toUpperCase();
                if (sLoginId.isEmpty()) continue;

                int nType = rowType(row);
                if (nType == ROW_DELETE) deleteUserSet.add(sLoginId);
                if (nType == ROW_INSERT || nType == ROW_UPDATE) targetUserSet.add(sLoginId);
            }
        }

        // 사용자별 권한 변경분 (삭제 · 신규)
        Map<String, List<Map<String, Object>>> authMap = new LinkedHashMap<>();

        if (inUserAuth != null) {
            for (Map<String, Object> row : inUserAuth) {
                String sLoginId = toStr(row.get("LOGIN_ID")).toUpperCase();
                if (sLoginId.isEmpty()) continue;

                targetUserSet.add(sLoginId);
                authMap.computeIfAbsent(sLoginId, k -> new ArrayList<>()).add(row);
            }
        }

        targetUserSet.removeAll(deleteUserSet);

        for (String sLoginId : targetUserSet) {

            // DB 에 저장된 권한
            List<?> dbList = commonService.selectList(PROGRAM_ID + ".selectUserAuthIdList", Collections.singletonMap("LOGIN_ID", sLoginId));

            Set<String> authSet = new LinkedHashSet<>();
            if (dbList != null) {
                for (Object oAuth : dbList) authSet.add(authKey(oAuth));
            }

            List<Map<String, Object>> changeList = authMap.getOrDefault(sLoginId, new ArrayList<>());

            // 삭제 먼저 반영 (같은 권한을 지우고 다시 추가하는 경우 허용)
            for (Map<String, Object> row : changeList) {
                if (rowType(row) == ROW_DELETE) authSet.remove(authKey(row.get("AUTH_ID")));
            }

            for (Map<String, Object> row : changeList) {
                if (rowType(row) != ROW_INSERT) continue;

                String sAuth = authKey(row.get("AUTH_ID"));
                if (!authSet.add(sAuth)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10200", sLoginId, sAuth));   // {1} 사용자에 같은 권한(권한ID {2})이 두 번 지정되었습니다.
                }
            }

            if (authSet.isEmpty()) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10190", sLoginId));   // {1} 사용자는 권한이 1개 이상 있어야 합니다.
            }
        }
    }

    /** 신규 사용자 행에 초기 비밀번호(암호화) 설정 */
    private void setInitPassword(List<Map<String, Object>> inUser) {

        if (inUser == null) return;

        String sInitPassword = null;

        for (Map<String, Object> row : inUser) {
            if (rowType(row) != ROW_INSERT) continue;

            if (sInitPassword == null) sInitPassword = getInitPassword();

            row.put("PASSWORD", PasswordHasher.encode(sInitPassword));
        }
    }

    /** 초기 비밀번호 (프로파일 USER_INIT_PASSWORD), 없으면 JM-ALT-10210 */
    private String getInitPassword() {

        String sValue = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", PROFILE_INIT_PASSWORD));

        if (sValue == null || sValue.trim().isEmpty()) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10210"));   // 초기 비밀번호 프로파일(USER_INIT_PASSWORD)이 등록되지 않았습니다.
        }
        return sValue.trim();
    }

    /** 권한ID 비교용 문자열 (1, 1.0, "1" 모두 같은 값) */
    private String authKey(Object oAuth) {

        String sAuth = toStr(oAuth);
        if (sAuth.isEmpty()) return sAuth;

        try {
            return new BigDecimal(sAuth).stripTrailingZeros().toPlainString();
        } catch (NumberFormatException e) {
            return sAuth;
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

    private String toStr(Object obj) {
        return obj == null ? "" : String.valueOf(obj).trim();
    }
}
