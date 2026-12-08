package erp.core.batch.job;

import java.util.Map;

import org.springframework.stereotype.Service;

import erp.core.batch.BatchJob;
import erp.core.batch.BatchResult;

/**
 * 자바 배치 Job 샘플 (배치설정 실행유형 "자바" 테스트 · 새 Job 작성 예시)
 * <pre>
 * - 배치설정 : 실행유형 자바, 실행 대상 sampleBatchJob, 파라미터 예) SLEEP_SEC=3;FAIL_YN=N
 * - SLEEP_SEC : 지정 초만큼 대기 (실행 중 · 제한 시간 확인용, 최대 600)
 * - FAIL_YN   : Y 면 오류를 던져 실패 이력 확인
 * - 새 Job : 이 클래스처럼 BatchJob 구현 + @Service("빈이름"), 실행 이력 · 로그는 엔진이 기록
 *
 * 2026.12.08  Built1  최초 생성
 * </pre>
 */
@Service("sampleBatchJob")
public class SampleBatchJob implements BatchJob {

    @Override
    public BatchResult execute(Map<String, String> params) throws Exception {

        int nSleep = 0;
        try {
            nSleep = Math.min(600, Math.max(0, Integer.parseInt(params.getOrDefault("SLEEP_SEC", "0"))));
        } catch (NumberFormatException e) {
            nSleep = 0;
        }

        for (int i = 0; i < nSleep; i++) {
            if (Thread.currentThread().isInterrupted()) throw new InterruptedException("중단 요청");
            Thread.sleep(1000L);
        }

        if ("Y".equalsIgnoreCase(params.get("FAIL_YN"))) {
            throw new IllegalStateException("샘플 실패 (FAIL_YN=Y)");
        }

        return BatchResult.of(0, "샘플 배치 실행 완료 (대기 " + nSleep + "초, 파라미터 " + params.size() + "개)");
    }
}
