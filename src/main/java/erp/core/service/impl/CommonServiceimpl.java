package erp.core.service.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.nexacro.java.xapi.data.DataSet;
import com.nexacro.uiadapter.jakarta.core.data.NexacroResult;

import org.springframework.web.context.request.RequestAttributes;
import org.springframework.web.context.request.RequestContextHolder;

import erp.core.dao.CommonDao;
import erp.core.log.SysLogAspect;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.core.util.SessionUserInfo;
import lombok.extern.slf4j.Slf4j;

/**
 * 공통 서비스 구현
 * <pre>
 * 2026.11.28  Built1  최초 생성
 * 2026.11.29  Built1  저장 시 로그인 세션 확인(JM-ERR-10000), 행 상태 확인(JM-ERR-10110) 추가
 * 2026.11.29  Built1  mergeList 추가 (신규 · 수정 행 → merge + 이름)
 * 2026.11.29  Built1  저장 건수를 요청 속성(LOG_INSERT_CNT 등)으로 전달 → sys_log 기록 (SysLogAspect)
 * </pre>
 */
@Slf4j
@Service("commonService")
public class CommonServiceimpl implements CommonService {

    /** 넥사크로 행 상태 : 신규 · 수정 · 삭제 (com.nexacro.java.xapi.data.DataSet ROW_TYPE) */
    private static final int ROW_INSERT = DataSet.ROW_TYPE_INSERTED;
    private static final int ROW_UPDATE = DataSet.ROW_TYPE_UPDATED;
    private static final int ROW_DELETE = DataSet.ROW_TYPE_DELETED;

    /** List<Map> 변환 시 행 상태 키 (넥사크로 UI Adapter) */
    private static final String ROW_TYPE_KEY = "DataSetRowType";

    @Resource(name = "commonDao")
    private CommonDao commonDao;

    @Override
    @Transactional(readOnly = true)
    public List<Map<String, Object>> selectList(String sqlId, Object param) {
        return commonDao.selectList(sqlId, param);
    }

    @Override
    @Transactional(readOnly = true)
    public <T> T selectOne(String sqlId, Object param) {
        return commonDao.selectOne(sqlId, param);
    }

    @Override
    @Transactional(readOnly = true)
    public void select(NexacroResult result, String programId, Object param, String... sqlNames) {

        for (String sqlName : sqlNames) {

            // 1. SQL 실행 (프로그램ID.SQL명)
            List<Map<String, Object>> list = commonDao.selectList(programId + "." + sqlName, param);

            // 2. 출력 Dataset 추가 (out + SQL명)
            result.addDataSet(outName(sqlName), list);

            log.debug("## [ COMMON ] select {}.{} : {}건", programId, sqlName, list.size());
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int saveList(String programId, String name, DataSet ds) {
        return save(programId, name, toRows(ds), false);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int saveList(String programId, String name, List<Map<String, Object>> rows) {
        return save(programId, name, rows, false);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int mergeList(String programId, String name, DataSet ds) {
        return save(programId, name, toRows(ds), true);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int mergeList(String programId, String name, List<Map<String, Object>> rows) {
        return save(programId, name, rows, true);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    @SuppressWarnings("unchecked")
    public Map<String, Integer> saveAll(String programId, Object... nameAndData) {

        Map<String, Integer> countMap = new LinkedHashMap<>();

        for (int i = 0; i + 1 < nameAndData.length; i += 2) {

            String name = String.valueOf(nameAndData[i]);
            Object data = nameAndData[i + 1];

            List<Map<String, Object>> rows = (data instanceof DataSet)
                    ? toRows((DataSet) data)
                    : (List<Map<String, Object>>) data;

            countMap.put(name, save(programId, name, rows, false));
        }
        return countMap;
    }

    @Override
    public void addSaveCount(NexacroResult result, int saveCount) {
        result.addVariable("saveCount", saveCount);
    }

    // 행 상태별 저장 : 삭제 → 수정 → 신규 순서 (키 중복 방지), bMerge 면 수정 · 신규 행은 merge + 이름 SQL
    private int save(String programId, String name, List<Map<String, Object>> rows, boolean bMerge) {

        if (rows == null || rows.isEmpty()) return 0;

        // 로그인 세션 확인 (세션 만료 · 서버 재시작 후 저장 방지) : 없으면 JM-ERR-10000
        String sUserId = SessionUserInfo.getLoginUserRequired().getUserId();

        // 행 상태가 없는 행이 있으면 저장하지 않음
        for (Map<String, Object> row : rows) {
            if (rowType(row) < 0) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ERR-10110"));   // 데이터 행 상태를 확인할 수 없습니다.
            }
        }
        int nDelete = 0, nUpdate = 0, nInsert = 0;
        String sMergeId = programId + ".merge" + name;

        for (int nType : new int[] { ROW_DELETE, ROW_UPDATE, ROW_INSERT }) {
            for (Map<String, Object> row : rows) {

                if (rowType(row) != nType) continue;

                // 세션 사용자 ID 설정 (화면에서 보내지 않음)
                row.put("USER_ID", sUserId);

                if (nType == ROW_DELETE) nDelete += commonDao.delete(programId + ".delete" + name, row);
                if (nType == ROW_UPDATE) nUpdate += commonDao.update(bMerge ? sMergeId : programId + ".update" + name, row);
                if (nType == ROW_INSERT) nInsert += bMerge ? commonDao.update(sMergeId, row) : commonDao.insert(programId + ".insert" + name, row);
            }
        }

        log.debug("## [ COMMON ] save {}.{} : 신규 {} / 수정 {} / 삭제 {}", programId, name, nInsert, nUpdate, nDelete);

        // 로그용 저장 건수 누적 (요청 속성, 여러 Dataset 저장 시 합계)
        addLogCount(SysLogAspect.ATTR_INSERT_CNT, nInsert);
        addLogCount(SysLogAspect.ATTR_UPDATE_CNT, nUpdate);
        addLogCount(SysLogAspect.ATTR_DELETE_CNT, nDelete);

        return nInsert + nUpdate + nDelete;
    }

    // 요청 속성에 건수 누적 (요청이 없는 스레드는 무시)
    private void addLogCount(String sKey, int nCnt) {
        RequestAttributes attrs = RequestContextHolder.getRequestAttributes();
        if (attrs == null) return;
        Object oPrev = attrs.getAttribute(sKey, RequestAttributes.SCOPE_REQUEST);
        int nPrev = (oPrev instanceof Number) ? ((Number) oPrev).intValue() : 0;
        attrs.setAttribute(sKey, nPrev + nCnt, RequestAttributes.SCOPE_REQUEST);
    }

    // DataSet → 행 목록 (삭제된 행 포함, 행 상태 키 설정)
    private List<Map<String, Object>> toRows(DataSet ds) {

        List<Map<String, Object>> rows = new ArrayList<>();
        if (ds == null) return rows;

        int nColCnt = ds.getColumnCount();

        // 현재 행 (신규 · 수정)
        for (int r = 0; r < ds.getRowCount(); r++) {
            Map<String, Object> row = new HashMap<>();
            for (int c = 0; c < nColCnt; c++) {
                row.put(ds.getColumn(c).getName(), ds.getObject(r, c));
            }
            row.put(ROW_TYPE_KEY, ds.getRowType(r));
            rows.add(row);
        }

        // 삭제된 행
        for (int r = 0; r < ds.getRemovedRowCount(); r++) {
            Map<String, Object> row = new HashMap<>();
            for (int c = 0; c < nColCnt; c++) {
                String sCol = ds.getColumn(c).getName();
                row.put(sCol, ds.getRemovedData(r, sCol));
            }
            row.put(ROW_TYPE_KEY, ROW_DELETE);
            rows.add(row);
        }
        return rows;
    }

    // 행 상태 (숫자 · 문자 모두 대응)
    private int rowType(Map<String, Object> row) {
        Object obj = row.get(ROW_TYPE_KEY);
        if (obj instanceof Number) return ((Number) obj).intValue();
        try {
            return obj == null ? -1 : Integer.parseInt(String.valueOf(obj));
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    // 출력 Dataset 이름 : out + SQL명(첫 글자 대문자)
    private String outName(String sqlName) {
        return "out" + Character.toUpperCase(sqlName.charAt(0)) + sqlName.substring(1);
    }
}
