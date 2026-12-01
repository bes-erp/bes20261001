package erp.core.service;

import java.util.List;
import java.util.Map;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

/**
 * 공통 서비스 : 조회 · 저장을 여러 건(여러 Dataset) 단위로 처리
 * <pre>
 * [이름 규칙]
 * - SQL ID         : "프로그램ID.SQL명"            예) COM12010M.selectMessageList
 * - 출력 Dataset   : "out" + SQL명(첫 글자 대문자)  예) outSelectMessageList
 * - 저장 SQL       : insert / update / delete + 이름  예) insertMessage, updateMessage, deleteMessage
 * - MERGE 저장     : merge / delete + 이름            예) mergeMessage(신규 · 수정 행), deleteMessage
 * - 사용자 ID      : 저장 행마다 세션 사용자 ID 를 USER_ID 로 자동 설정
 *
 * 2026.11.28  Built1  최초 생성
 * 2026.11.29  Built1  mergeList 추가 (신규 · 수정 행을 merge + 이름 SQL 하나로 저장)
 * </pre>
 */
public interface CommonService {

    /** 목록 조회 (SQL ID : 프로그램ID.SQL명) */
    List<Map<String, Object>> selectList(String sqlId, Object param);

    /** 단건 조회 (SQL ID : 프로그램ID.SQL명) */
    <T> T selectOne(String sqlId, Object param);

    /**
     * 여러 SQL 을 같은 조건으로 조회하여 각각 출력 Dataset 으로 추가 (out + SQL명)
     * 예) select(result, "COM12010M", inSearch, "selectMessageList", "selectCodeList")
     *     → outSelectMessageList, outSelectCodeList
     */
    void select(NexacroResult result, String programId, Object param, String... sqlNames);

    /** 한 Dataset 의 신규 · 수정 · 삭제 행 저장, 저장 건수 반환 */
    int saveList(String programId, String name, DataSet ds);

    /** 한 Dataset(List) 의 신규 · 수정 · 삭제 행 저장, 저장 건수 반환 (행 상태 키 : DataSetRowType) */
    int saveList(String programId, String name, List<Map<String, Object>> rows);

    /** 한 Dataset 저장 : 삭제 행 delete + 이름, 신규 · 수정 행 merge + 이름 SQL 실행, 저장 건수 반환 */
    int mergeList(String programId, String name, DataSet ds);

    /** 한 Dataset(List) 저장 : 삭제 행 delete + 이름, 신규 · 수정 행 merge + 이름 SQL 실행, 저장 건수 반환 */
    int mergeList(String programId, String name, List<Map<String, Object>> rows);

    /**
     * 여러 Dataset 을 한 트랜잭션으로 저장 (이름, 데이터 순서로 반복), 이름별 저장 건수 반환
     * 예) saveAll("COM11020M", "Menu", inMenu, "MenuAuth", inMenuAuth)
     */
    Map<String, Integer> saveAll(String programId, Object... nameAndData);

    /** 저장 건수를 출력 변수로 추가 (saveCount) */
    void addSaveCount(NexacroResult result, int saveCount);
}
