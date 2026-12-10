-- ------------------------------------------------------------------------------------------------
-- 배치 실행 로그 테스트 (sys_log_pkg.info_p · debug_p · warn_p · error_p → 로그정보조회 [실행 로그] 탭)
--   실행 계정 : bsys
--   2026.12.09 :: 최초 작성
--   순서 : 1 테스트 패키지 컴파일 → 2 테스트 배치 등록 → 3 배치설정에서 [즉시 실행] → 4 결과 조회
--   테스트 배치는 "사용 안 함" 으로 등록 (스케줄로 자동 실행 안 됨, [즉시 실행] 만)
--   다 쓴 뒤 맨 아래 5 정리
-- ------------------------------------------------------------------------------------------------


-- ------------------------------------------------------------------------------------------------
-- 1. 테스트 패키지 (배치 엔진 표준 형식 : p_param, o_cnt, o_msg)
--    파라미터 : CNT=반복 건수 (기본 5, 최대 1000), FAIL_YN=Y 면 오류, LONG_YN=Y 면 4000바이트 넘는 매개변수(잘림 확인)
-- ------------------------------------------------------------------------------------------------
create or replace package bsys.sys_batch_test_pkg
is
    procedure run_p
        (p_param                       in  varchar2
        ,o_cnt                         out number
        ,o_msg                         out varchar2
        );
end sys_batch_test_pkg;
/
create or replace package body bsys.sys_batch_test_pkg
is
    -- 파라미터 KEY=VALUE;KEY=VALUE 에서 값 하나
    function param_f
        (p_param                       in  varchar2
        ,p_key                         in  varchar2
        ) return varchar2
    is
    begin
        return trim(regexp_substr(p_param, '(^|;)\s*' || p_key || '\s*=([^;]*)', 1, 1, 'i', 2));
    end param_f;

    procedure run_p
        (p_param                       in  varchar2
        ,o_cnt                         out number
        ,o_msg                         out varchar2
        )
    is
        l_cnt                          number;
        l_fail_yn                      varchar2(1);
        l_long_yn                      varchar2(1);
        l_sum                          number := 0;
    begin
        l_cnt     := least(greatest(nvl(to_number(param_f(p_param, 'CNT') default null on conversion error), 5), 0), 1000);
        l_fail_yn := upper(nvl(param_f(p_param, 'FAIL_YN'), 'N'));
        l_long_yn := upper(nvl(param_f(p_param, 'LONG_YN'), 'N'));

        bsys.sys_log_pkg.info_p('테스트 시작', 'p_param=' || p_param || ', CNT=' || l_cnt || ', FAIL_YN=' || l_fail_yn || ', LONG_YN=' || l_long_yn);

        -- 건별 로그 : DEBUG (프로파일 SYS_LOG_DETAIL_LEVEL = DEBUG 일 때만 저장)
        for i in 1 .. l_cnt loop
            l_sum := l_sum + i;
            bsys.sys_log_pkg.debug_p('1건 처리', 'i=' || i || ', 누계=' || l_sum);
        end loop;

        bsys.sys_log_pkg.info_p('반복 끝', '처리 건수=' || l_cnt || ', 합계=' || l_sum);
        bsys.sys_log_pkg.warn_p('경고 테스트 (주황으로 보이면 정상)', 'sysdate=' || to_char(sysdate, 'yyyy-mm-dd hh24:mi:ss'));

        -- 긴 매개변수 : 4000바이트에서 잘려 저장 (오류 없음)
        if l_long_yn = 'Y' then
            bsys.sys_log_pkg.info_p('긴 매개변수 테스트 (한글 3000자)', rpad('가', 3000, '나'));
        end if;

        -- 오류 테스트 : error_p 가 오류 메시지 · 오류 줄을 자동으로 붙임, 배치 결과 실패
        if l_fail_yn = 'Y' then
            raise_application_error(-20001, '테스트 오류 (FAIL_YN=Y)');
        end if;

        o_cnt := l_cnt;
        o_msg := '로그 테스트 완료 (' || l_cnt || '건, 합계 ' || l_sum || ')';
        bsys.sys_log_pkg.info_p('테스트 종료', 'o_cnt=' || o_cnt || ', o_msg=' || o_msg);
    exception
        when others then
            bsys.sys_log_pkg.error_p('테스트 실패', 'p_param=' || p_param);
            raise;
    end run_p;

end sys_batch_test_pkg;
/


-- ------------------------------------------------------------------------------------------------
-- 2. 테스트 배치 등록 (사용 안 함 : [즉시 실행] 으로만 실행)
-- ------------------------------------------------------------------------------------------------
merge into sys_batch sb
using (select 'TEST_BATCH_LOG' batch_id from dual) src
   on (sb.batch_id = src.batch_id)
when not matched then insert
      (batch_id, batch_name, batch_type_cd, exec_target, exec_param
      ,schedule_cd, interval_val, run_time, week_days, month_days, start_date, end_date
      ,misfire_cd, timeout_min, use_yn, remark, create_date, create_by, update_date, update_by)
values
      ('TEST_BATCH_LOG', '실행 로그 테스트', 'PROC', 'bsys.sys_batch_test_pkg.run_p', 'CNT=5;FAIL_YN=N;LONG_YN=N'
      ,'DAILY', null, '03:00', null, null, trunc(sysdate), null
      ,'SKIP', 10, 'N'
      ,'실행 로그 테스트용 (배치로그테스트.sql), 사용 안 함 → [즉시 실행] 만. 파라미터 CNT · FAIL_YN · LONG_YN'
      ,sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- 3. 테스트 (화면)
--   ① 배치설정 → TEST_BATCH_LOG 선택 → [즉시 실행] → 최근 실행 이력 성공
--   ② 로그정보조회 → 로그구분 배치 조회 → TEST_BATCH_LOG 행 → [실행 로그] 탭
--      기대 : 프로시저 호출(엔진) · 테스트 시작 · 반복 끝 · 경고(주황) · 테스트 종료 · 실행 완료(엔진) = 6줄
--   ③ DEBUG : 아래 update 로 레벨 DEBUG → 1분 뒤 [즉시 실행] → "1건 처리" 5줄 추가 (끝나면 INFO 로 되돌리기)
--   ④ 오류 : 파라미터 FAIL_YN=Y 로 저장 → [즉시 실행] → 결과 실패, ERROR 줄에 ORA-20001 · 오류 줄 위치
--   ⑤ 긴 값 : LONG_YN=Y → 매개변수가 잘려서 저장 (오류 없이)
-- ------------------------------------------------------------------------------------------------
--update sys_profile set profile_value = 'DEBUG' where profile_cd = 'SYS_LOG_DETAIL_LEVEL'; commit;
--update sys_profile set profile_value = 'INFO'  where profile_cd = 'SYS_LOG_DETAIL_LEVEL'; commit;


-- ------------------------------------------------------------------------------------------------
-- 4. 결과 조회 (SQL 로 확인)
-- ------------------------------------------------------------------------------------------------
-- 최근 TEST_BATCH_LOG 실행 로그 5건과 실행 로그 줄 수
select sl.log_id, to_char(sl.start_date, 'yyyy-mm-dd hh24:mi:ss') start_date, sl.result_cd, sl.process_cnt, sl.error_msg
      ,(select count(*) from sys_log_detail d where d.log_id = sl.log_id) detail_cnt
  from sys_log sl
 where sl.program_id = 'TEST_BATCH_LOG'
 order by sl.log_id desc
 fetch first 5 rows only;

-- 가장 최근 실행의 실행 로그
select to_char(d.log_date, 'hh24:mi:ss.ff3') log_time, d.level_cd, d.src_cd, d.caller_nm, d.message, d.param_txt
  from sys_log_detail d
 where d.log_id = (select max(sl.log_id) from sys_log sl where sl.program_id = 'TEST_BATCH_LOG')
 order by d.log_date, d.detail_id;

-- 실행 이력 (배치이력조회와 같음)
select sbr.run_id, sbr.status_cd, sbr.process_cnt, sbr.result_msg, sbr.error_msg
  from sys_batch_run sbr
 where sbr.batch_id = 'TEST_BATCH_LOG'
 order by sbr.run_id desc
 fetch first 5 rows only;


-- ------------------------------------------------------------------------------------------------
-- 4-1. 배치 엔진 없이 PL/SQL Developer 에서 바로 테스트 (Test 창 또는 SQL 창에서 블록 실행)
--      → 로그정보조회에 프로그램ID TEST_DIRECT 로 1건 + 실행 로그
-- ------------------------------------------------------------------------------------------------
--declare
--    l_cnt number;
--    l_msg varchar2(4000);
--begin
--    bsys.sys_log_pkg.start_log_p('TEST_DIRECT', '직접 실행 테스트');
--    bsys.sys_batch_test_pkg.run_p('CNT=3', l_cnt, l_msg);
--    bsys.sys_log_pkg.end_log_p;
--exception
--    when others then
--        bsys.sys_log_pkg.end_log_p('F', sqlerrm);
--        raise;
--end;
--/


-- ------------------------------------------------------------------------------------------------
-- 5. 정리 (테스트 끝난 뒤, 필요하면 주석 풀고 실행)
-- ------------------------------------------------------------------------------------------------
--delete from sys_batch where batch_id = 'TEST_BATCH_LOG';
--commit;
--drop package bsys.sys_batch_test_pkg;
