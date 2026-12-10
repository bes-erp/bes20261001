package erp.core.log.service.impl;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import erp.core.dao.CommonDao;
import erp.core.log.LogDetail;
import erp.core.log.service.LOG10000MService;
import lombok.extern.slf4j.Slf4j;

/**
 * 로그 서비스 구현 : sys_log 저장, 조회 로그 여부 프로파일 캐시
 * <pre>
 * 2026.11.29  Built1  최초 생성
 * 2026.12.09  Built1  실행 로그(sys_log_detail) 저장 · 레벨 프로파일 SYS_LOG_DETAIL_LEVEL 캐시
 * </pre>
 */
@Slf4j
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

    // 실행 로그 저장 최소 레벨 (1 DEBUG, 2 INFO, 3 WARN, 4 ERROR)
    private volatile int     nDetailLevel = 2;
    private volatile long    lLevelTime;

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

    @Override
    public Long nextLogId() {
        Number n = commonDao.selectOne(NS + "selectNextLogId");
        return n == null ? null : n.longValue();
    }

    @Override
    public List<Map<String, Object>> filterDetails(List<Map<String, Object>> lines) {

        if (lines == null || lines.isEmpty()) return Collections.emptyList();

        int nMin = detailLevel();
        List<Map<String, Object>> list = new ArrayList<>();
        for (Map<String, Object> m : lines) {
            if (levelNo(m.get("LEVEL_CD")) >= nMin) list.add(m);
        }
        return list;
    }

    @Override
    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public void insertDetails(Long nLogId, List<Map<String, Object>> lines) {

        if (nLogId == null) return;

        for (Map<String, Object> m : filterDetails(lines)) {
            try {
                m.put("LOG_ID",    nLogId);
                m.put("CALLER_NM", cut(m.get("CALLER_NM"), 500));
                m.put("MESSAGE",   cut(m.get("MESSAGE"), 4000));
                m.put("PARAM_TXT", cut(m.get("PARAM_TXT"), 4000));
                commonDao.insert(NS + "insertDetail", m);
            } catch (Exception e) {
                log.warn("## [ SYS_LOG ] 실행 로그 저장 실패 : {}", e.getMessage());
                return;
            }
        }
    }

    // 프로파일 SYS_LOG_DETAIL_LEVEL (1분 캐시, 미등록 · 오류 시 INFO)
    private int detailLevel() {

        long lNow = System.currentTimeMillis();
        if (lNow - lLevelTime < CACHE_MS) return nDetailLevel;

        try {
            nDetailLevel = levelNo(commonDao.selectOne(NS + "selectProfileValue", "SYS_LOG_DETAIL_LEVEL"));
        } catch (Exception e) {
            nDetailLevel = 2;
        }
        lLevelTime = lNow;

        return nDetailLevel;
    }

    private static int levelNo(Object o) {
        String s = o == null ? "" : String.valueOf(o).trim().toUpperCase();
        if (LogDetail.DEBUG.equals(s)) return 1;
        if (LogDetail.WARN.equals(s))  return 3;
        if (LogDetail.ERROR.equals(s)) return 4;
        return 2;
    }

    // varchar2(n byte) : UTF-8 바이트 기준으로 자름
    private static String cut(Object o, int nMaxByte) {
        if (o == null) return null;
        String s = String.valueOf(o);
        int nByte = 0;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            nByte += (c < 0x80) ? 1 : (c < 0x800 ? 2 : 3);
            if (nByte > nMaxByte) return s.substring(0, i);
        }
        return s;
    }
}
