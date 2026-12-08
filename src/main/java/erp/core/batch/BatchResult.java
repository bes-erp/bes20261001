package erp.core.batch;

/**
 * 배치 실행 결과 : 처리 건수 · 결과 메시지 (실행 이력 · 로그에 기록)
 * <pre>
 * 2026.12.08  Built1  최초 생성
 * </pre>
 */
public class BatchResult {

    private final long   processCnt;
    private final String message;

    public BatchResult(long processCnt, String message) {
        this.processCnt = processCnt;
        this.message    = message;
    }

    public static BatchResult of(long processCnt, String message) {
        return new BatchResult(processCnt, message);
    }

    public long getProcessCnt() {
        return processCnt;
    }

    public String getMessage() {
        return message;
    }
}
