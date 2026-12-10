package erp.core.batch.job;

import java.util.Map;

import org.springframework.stereotype.Service;

import erp.core.batch.BatchJob;
import erp.core.batch.BatchResult;
import erp.core.log.LogDetail;

/**
 * 자바 배치 Job 샘플 (배치설정 실행유형 "자바" 테스트 · 새 Job 작성 예시)
 * <pre>
 * - 배치설정 : 실행유형 자바, 실행 대상 sampleBatchJob, 파라미터 예) SLEEP_SEC=3;FAIL_YN=N
 * - SLEEP_SEC : 지정 초만큼 대기 (실행 중 · 제한 시간 확인용, 최대 600)
 * - FAIL_YN   : Y 면 오류를 던져 실패 이력 확인
 * - 새 Job : 이 클래스처럼 BatchJob 구현 + @Service("빈이름"), 실행 이력 · 로그는 엔진이 기록
 * - 실행 로그 예시 : LogDetail.info · debug · warn · error → 로그정보조회 [실행 로그] 탭 (호출 위치 자동)
 *
 * 2026.12.08  Built1  최초 생성
 * 2026.12.09  Built1  실행 로그(LogDetail) 예시 추가
 * </pre>
 */
@Service("sampleBatchJob")
public class SampleBatchJob implements BatchJob {

    @Override
    public BatchResult execute(Map<String, String> params) throws Exception {

        LogDetail.info("샘플 배치 시작", params);   // 매개변수 Map → SLEEP_SEC=3, FAIL_YN=N

        int nSleep = 0;
        try {
            nSleep = Math.min(600, Math.max(0, Integer.parseInt(params.getOrDefault("SLEEP_SEC", "0"))));
        } catch (NumberFormatException e) {
            LogDetail.warn("SLEEP_SEC 가 숫자가 아니라 0초로 처리", LogDetail.kv("SLEEP_SEC", params.get("SLEEP_SEC")));
            nSleep = 0;
        }

        for (int i = 0; i < nSleep; i++) {
            if (Thread.currentThread().isInterrupted()) throw new InterruptedException("중단 요청");
            Thread.sleep(1000L);
            LogDetail.debug("대기 중", LogDetail.kv("경과(초)", i + 1, "전체(초)", nSleep));   // 프로파일 SYS_LOG_DETAIL_LEVEL = DEBUG 일 때만 저장
        }

        if ("Y".equalsIgnoreCase(params.get("FAIL_YN"))) {
            IllegalStateException e = new IllegalStateException("샘플 실패 (FAIL_YN=Y)");
            LogDetail.error("실패 테스트", e);
            throw e;
        }

        return BatchResult.of(0, "샘플 배치 실행 완료 (대기 " + nSleep + "초, 파라미터 " + params.size() + "개)");
    }
}
