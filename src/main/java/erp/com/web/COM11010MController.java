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
 * - 신규 사용자 · 비밀번호 초기화 : 프로파일 USER_INIT_PASSWORD 값으로 저장
 *   (프로파일등록에서 암호화하여 저장된 값은 그대로 사용, 예전 평문 값이면 암호화하여 저장)
 * - 이메일 · 휴대폰번호 형식 확인 (화면 확인 + 서버 한 번 더), 휴대폰번호는 DB 에 000-0000-0000 형식으로 저장
 *
 * 수정일자        수정자      수정내용
 * ----------    --------    ---------------------------------------------
 * 2026.12.03    Built1      최초 생성
 * 2026.12.03    Built1      비밀번호 설정(setPassword.do) 추가
 * 2026.12.04    Built1      비밀번호 설정(setPassword.do) 삭제 (팝업 COM11010P 삭제)
 * 2026.12.04    Built1      엑셀다운로드(selectExcelList.do : 사용자목록 · 사용자권한 전체) 추가
 * 2026.12.04    Built1      사용하지 않는 권한(권한등록 사용여부 N)은 새로 지정 불가 (JM-ALT-10270)
 * 2026.12.07    Built1      이메일 · 휴대폰번호 형식 확인 (JM-ALT-10280), 초기 비밀번호 : 프로파일 암호화 값 그대로 사용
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

    // 행 상태 (넥사크로 UI Adapter List<Map> 변환 키 · 값)
    private static final String ROW_TYPE_KEY = "DataSetRowType";
    private static final int    ROW_INSERT   = DataSet.ROW_TYPE_INSERTED;
    private static final int    ROW_UPDATE   = DataSet.ROW_TYPE_UPDATED;
    private static final int    ROW_DELETE   = DataSet.ROW_TYPE_DELETED;

    // 형식 확인 : 이메일, 휴대폰번호 (숫자만 11자리, 01 로 시작)
    private static final Pattern EMAIL_PATTERN  = Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");
    private static final Pattern MOBILE_PATTERN = Pattern.compile("^01[0-9]{9}$");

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
     * 엑셀다운로드 : 조회조건에 맞는 사용자 전체 + 사용자별 권한
     * @param inSearch 조회조건 (USER_TXT, AUTH_ID, USE_YN)
     * @return outSelectUserList (사용자목록 시트), outSelectUserAuthExcelList (사용자권한 시트)
     */
    @RequestMapping(value = "selectExcelList.do")
    public NexacroResult selectExcelList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        commonService.select(result, PROGRAM_ID, inSearch, "selectUserList", "selectUserAuthExcelList");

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

        // 2. 이메일 · 휴대폰번호 형식
        checkUserFormat(inUser);

        // 3. 권한 1개 이상 · 중복 불가 (DB 값 + 변경분)
        checkUserAuth(inUser, inUserAuth);

        // 4. 신규 사용자 : 초기 비밀번호
        setInitPassword(inUser);

        // 5. 저장 : 사용자 → 권한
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
                map.put("PASSWORD", toStoredPassword(sInitPassword));
                map.put(ROW_TYPE_KEY, ROW_UPDATE);
                rows.add(map);
            }
        }

        int saveCount = commonService.saveList(PROGRAM_ID, "Password", rows);

        log.debug("## [ COM11010M.resetPassword ] saveCount : {}", saveCount);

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

        // 사용하지 않는 권한 (권한등록 사용여부 N) : 새로 지정 불가
        Set<String> inactiveSet = new LinkedHashSet<>();
        if (!authMap.isEmpty()) {
            List<?> inactiveList = commonService.selectList(PROGRAM_ID + ".selectInactiveAuthIdList", new HashMap<String, Object>());
            if (inactiveList != null) for (Object o : inactiveList) inactiveSet.add(authKey(o));
        }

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
                if (inactiveSet.contains(sAuth)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10270", sLoginId, sAuth));   // 사용하지 않는 권한은 지정할 수 없습니다. ({1} 사용자, 권한ID {2})
                }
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

            row.put("PASSWORD", toStoredPassword(sInitPassword));
        }
    }

    /** 저장할 비밀번호 : 프로파일 값이 이미 암호화된 값이면 그대로, 평문(예전 값)이면 암호화 */
    private String toStoredPassword(String sInitPassword) {
        return PasswordHasher.isEncoded(sInitPassword) ? sInitPassword : PasswordHasher.encode(sInitPassword);
    }

    /**
     * 이메일 · 휴대폰번호 형식 확인 (신규 · 수정 행), 틀리면 JM-ALT-10280
     * - 휴대폰번호 : 숫자만 남겨 01 로 시작하는 11자리인지 확인 (DB 저장은 Mapper 에서 000-0000-0000 형식)
     */
    private void checkUserFormat(List<Map<String, Object>> inUser) {

        if (inUser == null) return;

        for (Map<String, Object> row : inUser) {
            int nType = rowType(row);
            if (nType != ROW_INSERT && nType != ROW_UPDATE) continue;

            String sLoginId = toStr(row.get("LOGIN_ID"));
            String sEmail   = toStr(row.get("EMAIL_ADDRESS"));
            String sMobile  = toStr(row.get("MOBILE_NUMBER")).replaceAll("[^0-9]", "");

            if (!sEmail.isEmpty() && !EMAIL_PATTERN.matcher(sEmail).matches()) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10280", sLoginId, "이메일"));     // {1} 사용자의 {2} 형식이 올바르지 않습니다.
            }
            if (!sMobile.isEmpty() && !MOBILE_PATTERN.matcher(sMobile).matches()) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10280", sLoginId, "휴대폰번호")); // {1} 사용자의 {2} 형식이 올바르지 않습니다.
            }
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
