package erp.core.log.service.impl;

import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import erp.core.dao.CommonDao;
import erp.core.log.service.LOG10000MService;

/**
 * 로그 서비스 구현 : sys_log 저장, 조회 로그 여부 프로파일 캐시
 * <pre>
 * 2026.11.29  Built1  최초 생성
 * </pre>
 */
@Service("LOG10000MService")
public class LOG10000MServiceimpl implements LOG10000MService {

    // SQL ID 접두어 (LOG10000MMapperSQL.xml namespace)
    private static final String NS = "LOG10000M.";

    // 프로파일 캐시 유지 시간 (ms)
    private static final long CACHE_MS = 60_000L;

    @Resource(name = "commonDao")
    private CommonDao commonDao;

    private volatile boolean bSelectLog;
    private volatile long    lCacheTime;

    @Override
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void insertLog(Map<String, Object> logMap) {
        commonDao.insert(NS + "insertLog", logMap);
    }

    @Override
    public boolean isSelectLog() {

        // 1. 캐시 유효 시간 내면 캐시 값
        long lNow = System.currentTimeMillis();
        if (lNow - lCacheTime < CACHE_MS) return bSelectLog;

        // 2. 프로파일 SYS_LOG_SELECT_YN 조회 (미등록 · 오류 시 N)
        try {
            String sYn = commonDao.selectOne(NS + "selectProfileValue", "SYS_LOG_SELECT_YN");
            bSelectLog = "Y".equalsIgnoreCase(sYn == null ? "" : sYn.trim());
        } catch (Exception e) {
            bSelectLog = false;
        }
        lCacheTime = lNow;

        return bSelectLog;
    }
}
