package erp.core.batch;

import java.util.Map;

/**
 * 자바 배치 Job : 배치설정 실행유형 "자바" 로 실행할 작업
 * <pre>
 * - 구현 클래스를 스프링 빈으로 등록 (@Service("빈이름")) → 배치설정 실행 대상에 빈 이름 입력
 *   예) @Service("sampleBatchJob") public class SampleBatchJob implements BatchJob { ... }
 *   @Component 는 쓰지 않음 : dispatcher-servlet.xml 이 @Service · @Repository 만 빼고 다시 읽어서 빈이 두 번 만들어짐
 * - 이 인터페이스를 구현한 빈만 실행 가능 (아무 클래스나 실행하지 못하게 제한)
 * - 실행 이력 · 로그(sys_batch_run · sys_log)는 배치 엔진이 기록 → Job 에서는 기록하지 않음
 * - 오류는 예외로 던지면 엔진이 실패로 기록 (오류 메시지 저장)
 * - 오래 걸리는 Job 은 Thread.currentThread().isInterrupted() 를 확인 (제한 시간 초과 시 중단 요청)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.08  Built1    최초 생성
 * </pre>
 */
public interface BatchJob {

    /**
     * 배치 실행
     * @param params 배치설정 파라미터 (KEY=VALUE;KEY=VALUE → Map)
     * @return 처리 건수 · 결과 메시지
     */
    BatchResult execute(Map<String, String> params) throws Exception;
}
