package erp.core.report;

import java.util.List;

/**
* =====================================================================================
* @packageName    		: erp.core.report
* @fileName       		: ReportDef.java
* @author         		: Built1
* @date           		: 2026.12.07
* @description    		: 리포트(재스퍼) 정의 : 리포트ID · 양식 경로 · 제목 · 조회 SQL · 받을 조회조건
*                         - 등록 : ReportRegistry (등록하지 않은 리포트ID 는 출력 불가)
*                         - 양식 : src/main/resources/{template}.jrxml (Jaspersoft Studio 7.x 로 작성)
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.12.07        	Built1             최초 생성
*
* @param reportId    리포트ID (프로그램ID 뒤 R + 순번, 예 : COM11010R01)
* @param template    양식 경로 (classpath 기준, 확장자 제외, 예 : report/com/COM11010R01)
* @param title       리포트 제목 (파일 이름 · 양식 파라미터 P_TITLE)
* @param sqlId       조회 SQL ID (프로그램ID.SQL명, 예 : COM11010M.selectUserList)
* @param paramNames  화면에서 받을 조회조건 이름 (이 목록에 없는 값은 SQL 에 넘기지 않음)
*/
public record ReportDef(String reportId, String template, String title, String sqlId, List<String> paramNames) {
}
