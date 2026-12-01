package erp.tpl.service.impl;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.annotation.Resource;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.nexacro.java.xapi.data.DataSet;

import erp.core.dao.CommonDao;
import erp.core.service.CommonService;
import erp.core.util.MessageFinder;
import erp.tpl.service.TPL10000MService;
import lombok.extern.slf4j.Slf4j;

/**
 * 표준 템플릿 서비스 구현 : 업무 로직 + 공통 저장, 프로시저 · 함수 호출 (패턴 C)
 * <pre>
 * - SQL 실행은 CommonDao (Mapper 인터페이스 없음), 반복 저장은 CommonService 재사용
 * - @Transactional : 업무 검증 · 저장 · 후처리 중 하나라도 실패하면 전체 롤백
 *
 * 2026.11.29  Built1  최초 생성
 * </pre>
 */
@Slf4j
@Service("TPL10000MService")
public class TPL10000MServiceimpl implements TPL10000MService {

    // SQL ID 접두어 (TPL10000MMapperSQL.xml namespace)
    private static final String NS = "TPL10000M.";

    @Resource(name = "commonDao")
    private CommonDao commonDao;

    @Resource(name = "commonService")
    private CommonService commonService;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int saveMessageCheck(List<Map<String, Object>> inMessage) {

        // 1. 업무 검증 : 신규 · 수정 행의 메시지(국어)가 같은 분류 · 유형에 이미 있으면 저장 중단
        for (Map<String, Object> row : inMessage) {

            if (isDeleted(row)) continue;

            int nDupCnt = commonDao.selectOne(NS + "selectDupMessageCount", row);

            if (nDupCnt > 0) {
                throw new IllegalArgumentException(MessageFinder.getMessage("JM-ALT-10100", row.get("MESSAGE_TEXT_KO")));   // 동일한 메시지가 이미 등록되어 있습니다. {1}
            }
        }

        // 2. 저장 : 공통 저장 재사용 (세션 USER_ID 자동 설정, 삭제 → 수정 → 신규)
        int saveCount = commonService.saveList("TPL10000M", "Message", inMessage);

        // 3. 후처리 : 필요 시 이력 저장 · 프로시저 호출 등 (같은 트랜잭션)

        return saveCount;
    }

    @Override
    @Transactional(readOnly = true)
    public List<Map<String, Object>> selectDbInfo() {

        // 1. 프로시저 호출 : OUT 값은 넘긴 Map 에 채워짐 (Map 으로 넘겨야 함)
        Map<String, Object> procMap = new HashMap<>();
        commonDao.update(NS + "callDbVersion", procMap);

        // 2. 패키지 함수 호출 (select 방식) : 반환값을 바로 받음
        Object oTimeSelect = commonDao.selectOne(NS + "selectDbTime", null);

        // 3. 패키지 함수 호출 (CALLABLE 방식) : 반환값을 OUT 으로 받음
        Map<String, Object> funcMap = new HashMap<>();
        commonDao.update(NS + "callDbTime", funcMap);

        // 4. 결과 1건 구성 (컬럼 UPPER_SNAKE)
        Map<String, Object> outMap = new HashMap<>();
        outMap.put("DB_VERSION",       procMap.get("DB_VERSION"));
        outMap.put("DB_COMPATIBILITY", procMap.get("DB_COMPATIBILITY"));
        outMap.put("DB_TIME_SELECT",   oTimeSelect);
        outMap.put("DB_TIME_CALL",     funcMap.get("DB_TIME"));

        log.debug("## [ TPL10000M ] selectDbInfo : {}", outMap);

        return Collections.singletonList(outMap);
    }

    // 삭제 행 여부 (행 상태 키 : DataSetRowType)
    private boolean isDeleted(Map<String, Object> row) {
        Object oType = row.get("DataSetRowType");
        return oType != null && String.valueOf(DataSet.ROW_TYPE_DELETED).equals(String.valueOf(oType));
    }
}
