package erp.core.exh;

import erp.core.util.MessageFinder;

/**
* =====================================================================================
* @packageName    		: erp.core.exh
* @fileName       		: DbException.java
* @author         		: Built1
* @date           		: 2026.11.07
* @description    		: 데이테베이스 오류내역을 사용자 메시지로 전환하는 클래스
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.11.07        	Built1             최초 생성
* 2026.11.29        	Built1             한글 메시지 → 메시지번호(JM-ERR-10010~10090) 적용, ORA-00933 · ORA-01400 추가
*/
public class DbException extends RuntimeException {
	
	private static final long serialVersionUID = 1L;

	/**
	 * @description    		: 부모 클래스(DataAccessException)의 생성자를 호출
	 * @param e
	 */
	public DbException(Exception e) {
        super(getErrorMessage(e));
    }
	
	/**
	* @methodName     		: getErrorMessage
	* @author         		: built1
	* @date           		: 2026.11.07
	* @description    		: 데이테베이스 오류내역을 사용자 메시지로 전환하는 함수
	* @param 				: e(데이터베이스 억세스 오류)
	* @return
	*/
	private static String getErrorMessage(Exception e) {

        String sMessage = e.getMessage();

        if (sMessage != null) {
            if (sMessage.contains("ORA-00001")) return MessageFinder.getMessage("JM-ERR-10010");   // 이미 등록된 데이터입니다.
            if (sMessage.contains("ORA-00904")) return MessageFinder.getMessage("JM-ERR-10020");   // 테이블과 불일치하는 컬럼이 존재합니다.
            if (sMessage.contains("ORA-00923")) return MessageFinder.getMessage("JM-ERR-10030");   // FROM 절이 존재하지 않습니다.
            if (sMessage.contains("ORA-00933")) return MessageFinder.getMessage("JM-ERR-10040");   // SQL 명령어가 정상적으로 처리되지 않습니다.
            if (sMessage.contains("ORA-00942")) return MessageFinder.getMessage("JM-ERR-10050");   // 테이블 또는 뷰가 존재하지 않습니다.
            if (sMessage.contains("ORA-01400")
             || sMessage.contains("ORA-01407")) return MessageFinder.getMessage("JM-ERR-10060");   // 필수 항목을 입력하시기 바랍니다.
            if (sMessage.contains("ORA-02292")) return MessageFinder.getMessage("JM-ERR-10070");   // 참조 데이터가 존재하여 삭제할 수 없습니다.
            if (sMessage.contains("ORA-12899")) return MessageFinder.getMessage("JM-ERR-10080");   // 입력 가능한 길이를 초과하였습니다.
        }

        return MessageFinder.getMessage("JM-ERR-10090");   // 시스템 오류가 발생하였습니다. 관리자에게 문의하시기 바랍니다.
    }
}
