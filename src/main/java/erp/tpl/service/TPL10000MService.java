package erp.tpl.service;

import java.util.List;
import java.util.Map;

/**
 * 표준 템플릿 서비스 : 업무 로직이 있는 저장 · 프로시저 호출 예제 (패턴 C)
 * <pre>
 * 2026.11.29  Built1  최초 생성
 * </pre>
 */
public interface TPL10000MService {

    /** 중복 메시지 확인 후 저장, 저장 건수 반환 */
    int saveMessageCheck(List<Map<String, Object>> inMessage);

    /** 프로시저(OUT) · 패키지 함수 호출 예제, 1건 목록 반환 */
    List<Map<String, Object>> selectDbInfo();
}
