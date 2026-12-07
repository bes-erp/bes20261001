package erp.core.report;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
* =====================================================================================
* @packageName    		: erp.core.report
* @fileName       		: ReportRegistry.java
* @author         		: Built1
* @date           		: 2026.12.07
* @description    		: 출력 가능한 리포트 목록
*                         - 화면에서 받은 리포트ID 가 여기 없으면 출력하지 않음 (임의 양식 · SQL 실행 방지)
*                         - 리포트 추가 : 아래 static 블록에 한 줄 추가 + 양식(jrxml) 작성
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.12.07        	Built1             최초 생성 (COM11010R01 사용자목록)
*/
public final class ReportRegistry {

    private ReportRegistry() {}

    private static final Map<String, ReportDef> REPORTS = new LinkedHashMap<>();

    static {
        // 사용자등록 (COM11010M) : 사용자 목록
        add(new ReportDef("COM11010R01", "report/com/COM11010R01", "사용자목록",
                          "COM11010M.selectUserList", List.of("USER_TXT", "AUTH_ID", "USE_YN")));
    }

    private static void add(ReportDef def) {
        REPORTS.put(def.reportId(), def);
    }

    /**
     * 리포트 정의 조회
     * @param reportId 리포트ID
     * @return 리포트 정의 (없으면 null)
     */
    public static ReportDef get(String reportId) {
        return reportId == null ? null : REPORTS.get(reportId.trim());
    }
}
