package erp.core.dao;

import org.egovframe.rte.psl.dataaccess.EgovAbstractMapper;
import org.springframework.stereotype.Repository;

/**
 * 공통 DAO : 프로그램별 Mapper 인터페이스 없이 SQL ID 로 MyBatis 실행
 * <pre>
 * - SQL ID 형식 : "프로그램ID.SQL ID"  (MapperSQL.xml namespace = 프로그램ID)
 *   예) commonDao.selectList("COM12010M.selectMessageList", paramMap)
 * - selectOne · selectList · insert · update · delete 는 EgovAbstractMapper 제공 메소드 사용
 * - SqlSessionFactory 는 context-mapper.xml 의 "sqlSession" 빈 자동 연결
 *
 * 2026.11.28  Built1  최초 생성
 * </pre>
 */
@Repository("commonDao")
public class CommonDao extends EgovAbstractMapper {

}
