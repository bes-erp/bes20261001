package erp.com.web;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.ResolverStyle;
import java.util.Arrays;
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
 * 휴무일등록 : 법인별 휴무일(com_holiday) 조회 · 저장, 법정공휴일 불러오기, 작년 휴무일 복사
 * <pre>
 * - 조회 · 저장 : 공통 서비스 (패턴 A : saveList)
 * - 토 · 일은 휴무일로 등록하지 않음 (기본 휴무) : 화면 + 서버 확인
 * - 법정공휴일 불러오기 · 작년 휴무일 복사 : 목록만 돌려주고 화면에서 새 행으로 추가 → [저장]
 * - 법인 : 프로파일 CORP_ALL_USER_LIST 사용자(기본 ADMIN)는 전체, 그 외는 로그인 사용자 회사(COMPANY_CD)만 (조회 · 저장 모두)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * 2026.12.09  Built1    본인 법인만 (JM-ALT-10440), 휴무일구분 회사휴무 → 연차 · 창립기념일
 * 2026.12.11  Built1    휴무일구분 연차(ANNUAL) 제거 (법인 휴무 관리 목적)
 * 2026.12.11  Built1    엑셀업로드 덮어쓰기 : 신규 행 MERGE_YN = Y 이고 DB 에 같은 날짜가 있으면 수정으로 저장
 * </pre>
 */
@Slf4j
@Controller
@RequestMapping(value = "com/COM10020M")
public class COM10020MController {

    // SQL 네임스페이스 = 프로그램ID
    private static final String PROGRAM_ID = "COM10020M";

    // 행 상태 (공통 저장 행 상태 키 · 값)
    private static final String ROW_TYPE_KEY = "DataSetRowType";
    private static final int    ROW_INSERT   = DataSet.ROW_TYPE_INSERTED;
    private static final int    ROW_UPDATE   = DataSet.ROW_TYPE_UPDATED;
    private static final int    ROW_DELETE   = DataSet.ROW_TYPE_DELETED;

    // 휴무일구분 (공통코드 HOLIDAY_TYPE_CD)
    private static final Set<String> HOLIDAY_TYPES = new HashSet<>(Arrays.asList("LEGAL", "SUBST", "TEMP", "FOUNDING", "ETC"));   // 2026.12.11 연차(ANNUAL) 제거 : 법인 휴무 관리

    private static final DateTimeFormatter YMD = DateTimeFormatter.ofPattern("uuuuMMdd").withResolverStyle(ResolverStyle.STRICT);

    @Resource(name = "commonService")
    private CommonService commonService;

    /**
     * 화면 시작 : 법인 목록 (콤보, 전체법인사용자가 아니면 로그인 사용자 회사만)
     * @return outSelectCorpList
     */
    @RequestMapping(value = "selectInit.do")
    public NexacroResult selectInit() throws Exception {

        NexacroResult result = new NexacroResult();

        Map<String, Object> param = new HashMap<>();
        param.put("MY_CORP_CD", isAllCorpUser() ? null : myCorp());
        commonService.select(result, PROGRAM_ID, param, "selectCorpList");

        return result;
    }

    /**
     * 휴무일 목록 (법인 · 연도)
     * @param inSearch 조회조건 (CORP_CD, YEAR, HOLIDAY_TYPE_CD)
     * @return outSelectHolidayList
     */
    @RequestMapping(value = "selectHolidayList.do")
    public NexacroResult selectHolidayList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        checkYear(inSearch);
        checkCorp(str(inSearch.get("CORP_CD")));
        commonService.select(result, PROGRAM_ID, inSearch, "selectHolidayList");

        return result;
    }

    /**
     * 법정공휴일 불러오기 (연도, 토 · 일 제외)
     * @param inSearch 조회조건 (YEAR)
     * @return outSelectLegalList
     */
    @RequestMapping(value = "selectLegalList.do")
    public NexacroResult selectLegalList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        checkYear(inSearch);
        commonService.select(result, PROGRAM_ID, inSearch, "selectLegalList");

        return result;
    }

    /**
     * 작년 휴무일 복사 : 작년 회사휴무 · 기타 휴무일을 올해 같은 날짜로 (WEEKEND_YN : 올해 토 · 일)
     * @param inSearch 조회조건 (CORP_CD, YEAR = 복사해 올 연도)
     * @return outSelectCopyList
     */
    @RequestMapping(value = "selectCopyList.do")
    public NexacroResult selectCopyList(@ParamDataSet(name = "inSearch") Map<String, Object> inSearch) throws Exception {

        NexacroResult result = new NexacroResult();

        checkYear(inSearch);
        checkCorp(str(inSearch.get("CORP_CD")));
        commonService.select(result, PROGRAM_ID, inSearch, "selectCopyList");

        return result;
    }

    /**
     * 휴무일 저장 (행 상태별 등록 · 수정 · 삭제)
     * @param inHoliday 휴무일 목록 (변경 행)
     * @return saveCount
     */
    @RequestMapping(value = "saveHoliday.do")
    public NexacroResult saveHoliday(@ParamDataSet(name = "inHoliday", required = false) List<Map<String, Object>> inHoliday) throws Exception {

        NexacroResult result = new NexacroResult();

        List<Map<String, Object>> rows = inHoliday == null ? Collections.emptyList() : inHoliday;

        // 1. 확인 · 값 정리 (모든 행 : 본인 법인, 신규 · 수정 행 : 값)
        Map<String, Boolean> corpOk = new HashMap<>();
        Set<String> newKeys = new HashSet<>();
        boolean bAllCorp = isAllCorpUser();

        // 이번 저장에서 삭제하는 날짜 (엑셀 덮어쓰기 MERGE_YN 행을 수정으로 바꾸지 않음 : 삭제 → 등록 순서)
        Set<String> delKeys = new HashSet<>();
        for (Map<String, Object> row : rows) {
            if (rowType(row) == ROW_DELETE) delKeys.add(str(row.get("CORP_CD")) + "|" + str(row.get("HOLIDAY_DATE")).replace("-", ""));
        }

        for (Map<String, Object> row : rows) {
            if (!bAllCorp) checkMyCorp(str(row.get("CORP_CD")));

            int nType = rowType(row);
            if (nType != ROW_INSERT && nType != ROW_UPDATE) continue;

            String sCorp = str(row.get("CORP_CD"));
            String sDate = str(row.get("HOLIDAY_DATE")).replace("-", "");
            String sName = str(row.get("HOLIDAY_NM"));
            String sType = str(row.get("HOLIDAY_TYPE_CD"));
            String sOff  = str(row.get("OFF_YN")).isEmpty() ? "Y" : str(row.get("OFF_YN"));

            // 법인
            if (!corpOk.computeIfAbsent(sCorp, c -> !c.isEmpty() && toInt(commonService.selectOne(PROGRAM_ID + ".selectCorpCnt", Collections.singletonMap("CORP_CD", c))) > 0)) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10430", sCorp));      // 등록되지 않은 법인입니다. ({1})
            }

            // 날짜 형식 · 토 · 일
            LocalDate d = toDate(sDate);
            if (d == null) fail("휴무일자", sDate);
            if (d.getDayOfWeek() == DayOfWeek.SATURDAY || d.getDayOfWeek() == DayOfWeek.SUNDAY) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10410", view(d)));   // {1} 은(는) 토요일 · 일요일이라 휴무일로 등록할 수 없습니다.
            }

            // 휴무일명 · 구분 · 휴무여부
            if (sName.isEmpty())                 fail("휴무일명", view(d));
            if (!HOLIDAY_TYPES.contains(sType))  fail("휴무일구분", view(d));
            if (!"Y".equals(sOff) && !"N".equals(sOff)) fail("휴무", view(d));

            row.put("HOLIDAY_DATE", sDate);
            row.put("OFF_YN", sOff);

            // 신규 : 같은 법인 · 날짜 중복 (이번 저장 안 · DB)
            //       엑셀업로드 행(MERGE_YN = Y)이 DB 에 이미 있으면 덮어쓰기 = 수정으로 저장 (2026.12.11)
            if (nType == ROW_INSERT) {
                String sKey = sCorp + "|" + sDate;
                if (!newKeys.add(sKey)) {
                    throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10420", view(d)));   // {1} 휴무일이 이미 등록되어 있습니다.
                }
                if (toInt(commonService.selectOne(PROGRAM_ID + ".selectHolidayCnt", row)) > 0) {
                    if ("Y".equals(str(row.get("MERGE_YN"))) && !delKeys.contains(sKey)) {
                        row.put(ROW_TYPE_KEY, ROW_UPDATE);
                    } else {
                        throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10420", view(d)));   // {1} 휴무일이 이미 등록되어 있습니다.
                    }
                }
            }
        }

        // 2. 저장
        int saveCount = commonService.saveList(PROGRAM_ID, "Holiday", rows);

        log.debug("## [ COM10020M.saveHoliday ] saveCount : {}", saveCount);
        commonService.addSaveCount(result, saveCount);

        return result;
    }

    /** 조회 법인 확인 : 전체법인사용자가 아니면 로그인 사용자 회사만 */
    private void checkCorp(String sCorp) {
        if (!isAllCorpUser()) checkMyCorp(sCorp);
    }

    /** 로그인 사용자 회사와 같은 법인인지 (다르면 JM-ALT-10440) */
    private void checkMyCorp(String sCorp) {
        String sMy = myCorp();
        if (sMy == null || !sMy.equals(sCorp)) {
            throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10440", sCorp));   // 다른 법인의 휴무일은 조회 · 저장할 수 없습니다. ({1})
        }
    }

    /** 로그인 사용자 회사 (없으면 null) */
    private static String myCorp() {
        String s = SessionUserInfo.getCompanyCd();
        return s == null || s.trim().isEmpty() ? null : s.trim();
    }

    /**
     * 전체 법인 사용자 : 프로파일 CORP_ALL_USER_LIST (사용자ID 쉼표 구분, * 전체) 에 로그인 사용자가 있으면 true
     * - 프로파일이 없으면 ADMIN 만
     */
    private boolean isAllCorpUser() {
        String sUserId = SessionUserInfo.getUserId() == null ? "" : SessionUserInfo.getUserId().trim().toUpperCase();
        if (sUserId.isEmpty()) return false;

        String sList = commonService.selectOne(PROGRAM_ID + ".selectProfileValue", Collections.singletonMap("PROFILE_CD", "CORP_ALL_USER_LIST"));
        if (sList == null) sList = "ADMIN";

        for (String sAllow : sList.toUpperCase().split(",")) {
            String s = sAllow.trim();
            if ("*".equals(s) || sUserId.equals(s)) return true;
        }
        return false;
    }

    /** 연도 확인 (4자리 숫자) */
    private void checkYear(Map<String, Object> inSearch) {
        String sYear = inSearch == null ? "" : str(inSearch.get("YEAR"));
        if (!sYear.matches("^(19|20|21)\\d{2}$")) fail("연도", sYear);
    }

    private void fail(String sItem, String sValue) {
        throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10360", sItem, sValue));   // {1} 값이 올바르지 않습니다. ({2})
    }

    private static LocalDate toDate(String s) {
        try {
            return s.length() == 8 ? LocalDate.parse(s, YMD) : null;
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    /** 2026-01-01(목) */
    private static String view(LocalDate d) {
        return d.toString() + "(" + "월화수목금토일".charAt(d.getDayOfWeek().getValue() - 1) + ")";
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

    private static int toInt(Object o) {
        if (o instanceof Number) return ((Number) o).intValue();
        try {
            return o == null ? 0 : new java.math.BigDecimal(String.valueOf(o)).intValue();
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private static String str(Object o) {
        return o == null ? "" : String.valueOf(o).trim();
    }
}
