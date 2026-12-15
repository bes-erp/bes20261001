package erp.com.web;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.annotation.ParamDataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
 * 업무담당자등록 : 화면수정요청 알림을 받을 사람 · 보낼 시점
 * <pre>
 * - 업무별 담당자 · 알림 설정 (bcom.com_req_biz_handler) : 공통코드 BIZ_CD 업무마다
 *   담당자 : 개발자 1명 (비우면 담당자 없음)
 *   알림 시점 : 공통코드 NOTI_TIME_CD (IMM 즉시 · HOUR · MIN · SEC) + 숫자, 보내기까지 초 = 숫자 x 코드 attr_num1 (1 ~ 86399 = 23:59:59)
 *              화면은 즉시 / 시간 지정(시간 · 분 · 초) → 시간 지정은 SEC + 총 초로 저장
 *   회사 휴무일 제외 : HOLIDAY_SKIP_YN Y 면 보낼 날이 작성자 회사 휴무일(휴무달력 휴무여부 Y · 토 · 일)일 때 다음 근무일 09:00 으로 미룸
 *                      작성자 회사 = com_user_info_v.company_cd (로그인 세션 COMPANY_CD 와 같은 값)
 * - 화면별 담당자 (bcom.com_req_pgm_handler) : 특정 화면만 다른 개발자 1명 (받는 사람만 바뀌고 알림 시점 · 휴무일은 그 업무 설정)
 * - 담당자 : 개발자(프로파일 REQ_DEV_USER_LIST, 쉼표 구분, * 전체)만 지정 (아니면 JM-ALT-10500)
 * - 저장 : 업무별(담당자 + 알림 설정) · 화면별을 한 번에 (saveHandler.do, 한 트랜잭션)
 *
 * 알림 개발용 (다른 화면 · 기능에서 사용, 이 화면은 알림을 보내지 않음)
 * - findNotiTarget(programId)                    : 받을 사람 + 그 업무 알림 설정 (화면별 담당자 → 없으면 업무 담당자, 둘 다 없으면 null)
 * - selectNotiConfig(bizCd)                       : 업무 알림 설정 (SEND_DELAY_SEC 보내기까지 초 · HOLIDAY_SKIP_YN)
 * - calcSendTime(programId, writerId, 등록시각)   : 보낼 시각 (등록시각 + 알림 시점, 휴무일이면 다음 근무일 09:00)
 * - isHoliday(writerId, yyyymmdd) · isHolidayCorp(corpCd, yyyymmdd) : 작성자(회사) 기준 휴무일 여부
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.09  Built1    최초 생성
 * 2026.12.09  Built1    회사 휴무일 : 작성자 회사(com_user_info_v.company_cd)로 바로 적용 (isHolidaySkip 은 사용자ID, isHolidaySkipCorp 은 회사코드)
 * 2026.12.09  Built1    알림 시점 : 숫자 1 ~ 999 → 보내기까지 초 1 ~ 86399 (화면 시간 · 분 · 초 입력, SEC + 총 초)
 * 2026.12.09  Built1    조회에서 화면 목록 · 개발자 목록 제외 (화면 · 담당자 선택 팝업으로 변경), 화면별 담당자 화면명(PROGRAM_NM)
 * 2026.12.10  Built1    알림 시점 · 회사 휴무일 제외를 업무별로 (com_req_noti_config → com_req_biz_handler), inConfig 제거
 *                       휴무일 처리 : 건너뜀 → 다음 근무일 09:00 으로 미룸 (calcSendTime), isHolidaySkip → isHoliday
 * 2026.12.15  Built1    조회 조건 (inSearch : BIZ_CD 업무 · SEARCH_TXT 담당자 · 화면)
 * 2026.12.15  Built1    calcSendTime : 회사 휴무일 조회가 실패해도 알림 시점(지연)은 지킴
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM13020M")
public class COM13020MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM13020M";

    // 담당자로 고를 수 있는 사람 (화면수정요청 개발자와 같은 프로파일)
    private static final String PROFILE_DEV = COM13010MController.PROFILE_DEV;   // REQ_DEV_USER_LIST

    // 알림 시점 : 즉시 코드 · 보내기까지 초 범위 (최대 23시간 59분 59초)
    private static final String TIME_IMMEDIATE = "IMM";
    private static final long   DELAY_SEC_MIN  = 1;
    private static final long   DELAY_SEC_MAX  = 86399;

    // 휴무일이면 미뤄서 보내는 시각 · 다음 근무일 찾는 최대 일수
    private static final LocalTime WORK_START       = LocalTime.of(9, 0);
    private static final int       HOLIDAY_MAX_DAYS = 60;

    // 행 상태 (공통 서비스와 같은 키 · 값)
    private static final String ROW_TYPE_KEY = "DataSetRowType";
    private static final int    ROW_INSERT   = DataSet.ROW_TYPE_INSERTED;
    private static final int    ROW_UPDATE   = DataSet.ROW_TYPE_UPDATED;
    private static final int    ROW_DELETE   = DataSet.ROW_TYPE_DELETED;

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 조회 : 업무별 담당자 · 알림 설정, 화면별 담당자 (화면 · 담당자 선택은 팝업 COM90010P · COM90020P)
     * @param inSearch 조회 조건 (BIZ_CD 업무 : 빈 값 전체, SEARCH_TXT : 담당자 이름 · ID, 화면ID · 화면명)
     * @return outSelectBizHandlerList, outSelectPgmHandlerList
     */
    @RequestMapping(value = "selectHandler.do")
    public NexacroResult selectHandler(@ParamDataSet(name = "inSearch", required = false) Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        // 로그인 확인 (세션 만료 시 JM-ERR-10000)
        SessionUserInfo.getLoginUserRequired();

        Map<String, Object> param = inSearch == null ? new HashMap<>() : new HashMap<>(inSearch);
        param.put("BIZ_CD",     str(param.get("BIZ_CD")));
        param.put("SEARCH_TXT", str(param.get("SEARCH_TXT")));
        commonService.select(result, PROGRAM_ID, param,
                "selectBizHandlerList", "selectPgmHandlerList");

        return result;
    }

    /**
     * 저장 : 업무별 담당자 · 알림 설정, 화면별 담당자 (한 트랜잭션)
     * <pre>
     * - inBiz : 업무별 (변경 행), merge : 담당자 (비우면 없음) · 알림 시점 · 회사 휴무일 제외
     * - inPgm : 화면별 담당자 (신규 · 수정 · 삭제 행)
     * </pre>
     * @return saveCount
     */
    @RequestMapping(value = "saveHandler.do")
    public NexacroResult saveHandler(@ParamDataSet(name = "inBiz", required = false) List<Map<String, Object>> inBiz
                                   , @ParamDataSet(name = "inPgm", required = false) List<Map<String, Object>> inPgm) throws Exception {

        NexacroResult result = new NexacroResult();

        // 로그인 확인
        SessionUserInfo.getLoginUserRequired();

        // 개발자 목록 (담당자 확인용, 한 번만 읽음)
        DevList devList = new DevList(commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", PROFILE_DEV)));

        // 1. 업무별 : 삭제 행은 무시, 나머지는 수정(merge) - 담당자 · 알림 시점 · 회사 휴무일 제외
        List<Map<String, Object>> bizRows = new ArrayList<>();
        for (Map<String, Object> row : nvl(inBiz)) {
            if (rowType(row) == ROW_DELETE) continue;

            String sBiz = str(row.get("BIZ_CD")).toUpperCase();
            if (sBiz.isEmpty() || toInt(commonService.selectOne(PROGRAM_ID + ".selectBizCnt", Collections.singletonMap("BIZ_CD", sBiz))) == 0) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
            }
            String sHandler = str(row.get("HANDLER_USER_ID")).toUpperCase();
            if (!sHandler.isEmpty()) devList.check(sHandler);

            checkConfig(row);
            row.put("BIZ_CD",          sBiz);
            row.put("HANDLER_USER_ID", sHandler.isEmpty() ? null : sHandler);
            row.put(ROW_TYPE_KEY,      ROW_UPDATE);
            bizRows.add(row);
        }

        // 2. 화면별 담당자 : 신규 화면은 메뉴에 있는 화면 · 중복 확인 (같은 저장에서 지운 화면은 다시 등록 가능)
        List<Map<String, Object>> pgmRows = nvl(inPgm);
        Set<String> deleted = new HashSet<>();
        for (Map<String, Object> row : pgmRows) {
            if (rowType(row) == ROW_DELETE) deleted.add(str(row.get("PROGRAM_ID")).toUpperCase());
        }
        Set<String> programs = programIds();
        Set<String> inserted = new HashSet<>();
        for (Map<String, Object> row : pgmRows) {

            int    nType = rowType(row);
            String sPgm  = str(row.get("PROGRAM_ID")).toUpperCase();
            row.put("PROGRAM_ID", sPgm);
            if (nType == ROW_DELETE) continue;

            String sHandler = str(row.get("HANDLER_USER_ID")).toUpperCase();
            if (sPgm.isEmpty() || sHandler.isEmpty()) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10060"));   // 필수 항목을 입력하시기 바랍니다.
            }
            devList.check(sHandler);
            row.put("HANDLER_USER_ID", sHandler);
            row.put("BIZ_CD",          sPgm.substring(0, Math.min(3, sPgm.length())));

            if (nType == ROW_INSERT) {
                if (!programs.contains(sPgm)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10520", sPgm));   // 메뉴에 없는 화면입니다. ({1})
                }
                boolean bExists = !deleted.contains(sPgm)
                        && toInt(commonService.selectOne(PROGRAM_ID + ".selectPgmHandlerCnt", Collections.singletonMap("PROGRAM_ID", sPgm))) > 0;
                if (bExists || !inserted.add(sPgm)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10530", sPgm));   // 이미 화면별 담당자가 등록된 화면입니다. ({1})
                }
            }
        }

        // 3. 저장 : 화면별(삭제 → 수정 → 신규) · 업무별 (공통 서비스, 한 트랜잭션)
        Map<String, Integer> counts = commonService.saveAll(PROGRAM_ID,
                "PgmHandler", pgmRows,
                "BizHandler", bizRows);

        int saveCount = 0;
        for (Integer n : counts.values()) saveCount += n == null ? 0 : n;

        log.debug("## [ COM13020M.saveHandler ] {}", counts);

        commonService.addSaveCount(result, saveCount);

        return result;
    }


    /* =====================================================================
     * 알림 개발용 static 함수 (다른 컨트롤러 · 서비스에서 commonService 를 넘겨 사용)
     * ===================================================================== */

    /**
     * 알림 받을 사람 + 그 업무 알림 설정 : 화면별 담당자 → 없으면 업무(화면ID 앞 세 글자) 담당자
     * @param sProgramId 요청 대상 화면 (com_request.program_id)
     * @param service    공통 서비스
     * @return HANDLER_USER_ID · HANDLER_USER_NM · EMAIL_ADDRESS · HANDLER_TYPE (PGM 화면별 · BIZ 업무별)
     *         · BIZ_CD · SEND_DELAY_SEC (보내기까지 초, 0 즉시) · HOLIDAY_SKIP_YN, 받을 사람이 없으면 null
     */
    public static Map<String, Object> findNotiTarget(String sProgramId, CommonService service) {
        if (sProgramId == null || sProgramId.trim().isEmpty()) return null;
        return service.selectOne(PROGRAM_ID + ".selectNotiTarget", Collections.singletonMap("PROGRAM_ID", sProgramId.trim()));
    }

    /**
     * 업무 알림 설정 (업무 행이 없으면 기본값 : 즉시 · 휴무일 제외)
     * @param sBizCd  업무 (BIZ_CD, 화면ID 앞 세 글자)
     * @param service 공통 서비스
     * @return SEND_TIME_CD · SEND_TIME_VAL · SEND_DELAY_SEC (보내기까지 초, 0 즉시) · HOLIDAY_SKIP_YN
     */
    public static Map<String, Object> selectNotiConfig(String sBizCd, CommonService service) {
        return service.selectOne(PROGRAM_ID + ".selectBizConfig", Collections.singletonMap("BIZ_CD", sBizCd == null ? "" : sBizCd.trim().toUpperCase()));
    }

    /**
     * 보낼 시각 : 등록 시각 + 업무 알림 시점, 업무 설정 회사 휴무일 제외(Y)이고 그날이 작성자 회사 휴무일이면 다음 근무일 09:00
     * <pre>
     * - 예 : 화면수정요청 등록 시 calcSendTime(화면ID, 요청자ID, LocalDateTime.now(), commonService)
     * - 다음 근무일 : 다음 날부터 토 · 일 · 회사 휴무일(휴무여부 Y)이 아닌 첫날 (최대 60일)
     * </pre>
     * @param sProgramId 요청 대상 화면
     * @param sWriterId  요청 작성자 사용자ID (회사 = com_user_info_v.company_cd)
     * @param dtBase     등록 시각
     * @param service    공통 서비스
     * @return 보낼 시각
     */
    public static LocalDateTime calcSendTime(String sProgramId, String sWriterId, LocalDateTime dtBase, CommonService service) {
        LocalDateTime dtBaseTime = dtBase == null ? LocalDateTime.now() : dtBase;
        String sBiz = sProgramId == null ? "" : sProgramId.trim().toUpperCase();
        Map<String, Object> config = selectNotiConfig(sBiz.length() >= 3 ? sBiz.substring(0, 3) : sBiz, service);

        long nDelay = 0;
        if (config != null && config.get("SEND_DELAY_SEC") instanceof Number) {
            nDelay = Math.max(0, Math.min(DELAY_SEC_MAX, ((Number) config.get("SEND_DELAY_SEC")).longValue()));
        }
        LocalDateTime dtSend = dtBaseTime.plusSeconds(nDelay);

        if (config == null || !"Y".equals(String.valueOf(config.get("HOLIDAY_SKIP_YN")))) return dtSend;

        // 휴무일 조회가 실패해도 알림 시점(지연)은 지킴 : 예전에는 오류 → 바로 보냄
        try {
            String sCorp = writerCorp(sWriterId, service);
            if (!isHolidayCorp(sCorp, dtSend.toLocalDate(), service)) return dtSend;

            LocalDate day = dtSend.toLocalDate();
            for (int i = 0; i < HOLIDAY_MAX_DAYS; i++) {
                day = day.plusDays(1);
                if (!isHolidayCorp(sCorp, day, service)) return LocalDateTime.of(day, WORK_START);
            }
        } catch (Exception e) {
            log.warn("## [ NOTI ] 회사 휴무일 조회 실패 → 휴무일 제외 없이 알림 시점만 : {} - {}", sProgramId, e.getMessage());
        }
        return dtSend;   // 60일 안에 근무일이 없으면 (휴무달력 오류) 원래 시각
    }

    /**
     * 작성자 회사 기준 휴무일 여부 (토 · 일 또는 휴무달력 휴무여부 Y)
     * @param sWriterId 작성자 사용자ID
     * @param sYyyymmdd 날짜 (yyyymmdd)
     * @param service   공통 서비스
     * @return true 면 휴무일
     */
    public static boolean isHoliday(String sWriterId, String sYyyymmdd, CommonService service) {
        if (sYyyymmdd == null || !sYyyymmdd.matches("\\d{8}")) return false;
        return isHolidayCorp(writerCorp(sWriterId, service), LocalDate.parse(sYyyymmdd, DateTimeFormatter.BASIC_ISO_DATE), service);
    }

    /**
     * 회사 기준 휴무일 여부 (토 · 일 또는 휴무달력 휴무여부 Y), 회사코드가 없으면 토 · 일만
     * @param sCorpCd 회사(법인)코드 (세션 SessionUserInfo.getCompanyCd() 등)
     * @param day     날짜
     * @param service 공통 서비스
     * @return true 면 휴무일
     */
    public static boolean isHolidayCorp(String sCorpCd, LocalDate day, CommonService service) {
        if (day == null) return false;
        Map<String, Object> param = new HashMap<>();
        param.put("CORP_CD",   sCorpCd == null ? "" : sCorpCd.trim());
        param.put("BASE_DATE", day.format(DateTimeFormatter.BASIC_ISO_DATE));
        Object oCnt = service.selectOne(PROGRAM_ID + ".selectHolidayOffCnt", param);
        return oCnt instanceof Number && ((Number) oCnt).intValue() > 0;
    }

    // 작성자 회사 (사용자 정보 뷰), 없으면 빈 값
    private static String writerCorp(String sWriterId, CommonService service) {
        if (sWriterId == null || sWriterId.trim().isEmpty()) return "";
        String sCorp = service.selectOne(PROGRAM_ID + ".selectUserCorp", Collections.singletonMap("USER_ID", sWriterId.trim()));
        return sCorp == null ? "" : sCorp;
    }


    /* =====================================================================
     * 내부 함수
     * ===================================================================== */

    // 업무 알림 설정 확인 : 단위 코드 (NOTI_TIME_CD), 즉시가 아니면 숫자 x 코드 초 환산(attr_num1) = 1 ~ 86399 초, 휴무일 Y/N
    private void checkConfig(Map<String, Object> row) {

        String sCd  = str(row.get("SEND_TIME_CD")).toUpperCase();
        Object oSec = sCd.isEmpty() ? null : commonService.selectOne(PROGRAM_ID + ".selectNotiTimeSec", Collections.singletonMap("SEND_TIME_CD", sCd));
        if (!(oSec instanceof Number)) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10510", sCd));   // 알림 시점이 올바르지 않습니다. ({1})
        }

        Long nVal = null;
        if (!TIME_IMMEDIATE.equals(sCd)) {
            String sVal = str(row.get("SEND_TIME_VAL"));
            try {
                nVal = sVal.isEmpty() ? null : Long.valueOf(new java.math.BigDecimal(sVal).longValueExact());
            } catch (NumberFormatException | ArithmeticException e) {
                nVal = null;
            }
            long nDelay = nVal == null ? 0 : nVal * ((Number) oSec).longValue();
            if (nVal == null || nDelay < DELAY_SEC_MIN || nDelay > DELAY_SEC_MAX) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10510", sCd + " " + sVal));   // 알림 시점이 올바르지 않습니다. ({1})
            }
        }

        row.put("SEND_TIME_CD",    sCd);
        row.put("SEND_TIME_VAL",   nVal);
        row.put("HOLIDAY_SKIP_YN", "Y".equals(str(row.get("HOLIDAY_SKIP_YN")).toUpperCase()) ? "Y" : "N");
    }

    // 메뉴에 있는 화면ID 목록 (화면 콤보와 같은 SQL)
    private Set<String> programIds() {
        Set<String> set = new HashSet<>();
        for (Map<String, Object> row : commonService.selectList(PROGRAM_ID + ".selectProgramList", new HashMap<>())) {
            set.add(str(row.get("PROGRAM_ID")).toUpperCase());
        }
        return set;
    }

    // 개발자 목록 (프로파일 값, 쉼표 구분, * 전체)
    private static class DevList {
        private final Set<String> users = new HashSet<>();
        private boolean bAll;

        DevList(Object oValue) {
            if (oValue == null) return;
            for (String s : String.valueOf(oValue).split(",")) {
                String sUser = s.trim().toUpperCase();
                if ("*".equals(sUser)) bAll = true;
                else if (!sUser.isEmpty()) users.add(sUser);
            }
        }

        void check(String sUserId) {
            if (!bAll && !users.contains(sUserId)) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10500", sUserId));   // 담당자는 개발자(프로파일 REQ_DEV_USER_LIST)만 지정할 수 있습니다. ({1})
            }
        }
    }

    private List<Map<String, Object>> nvl(List<Map<String, Object>> rows) {
        return rows == null ? new ArrayList<>() : rows;
    }

    private int rowType(Map<String, Object> row) {
        Object obj = row.get(ROW_TYPE_KEY);
        if (obj instanceof Number) return ((Number) obj).intValue();
        try {
            return obj == null ? -1 : Integer.parseInt(String.valueOf(obj));
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private int toInt(Object o) {
        return o instanceof Number ? ((Number) o).intValue() : 0;
    }

    private String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }
}
