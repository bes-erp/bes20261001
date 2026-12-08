-- ------------------------------------------------------------------------------------------------
-- 배치 등록 (배치설정 SYS13010M · 자바 배치 엔진)
--   실행 계정 : bsys (실행 후 commit)
--   2026.12.08 :: 최초 작성
--   실행 순서 : 170.sys_batch.pdc · 171.sys_batch_run.pdc → 100.sys_log_pkg-oracle.pkg (컴파일) → 이 파일
--   반복 실행 가능 (이미 등록된 배치는 값을 바꾸지 않음 → 값 변경은 배치설정 화면에서)
-- ------------------------------------------------------------------------------------------------

-- ------------------------------------------------------------------------------------------------
-- 1. 기존 오라클 스케줄러 Job 삭제 (SYS_LOG_BACKUP_JOB : 매일 02:10 로그 백업)
--    자바 배치 엔진으로 옮기므로 삭제 (그대로 두면 로그 백업이 두 번 실행됨)
--    Job 이 없으면 아무것도 하지 않음
-- ------------------------------------------------------------------------------------------------
declare
    l_cnt  number;
begin
    select count(*) into l_cnt from user_scheduler_jobs where job_name = 'SYS_LOG_BACKUP_JOB';

    if l_cnt > 0 then
        dbms_scheduler.drop_job(job_name => 'SYS_LOG_BACKUP_JOB', force => true);
        dbms_output.put_line('SYS_LOG_BACKUP_JOB 삭제');
    else
        dbms_output.put_line('SYS_LOG_BACKUP_JOB 없음');
    end if;
end;
/

-- 확인 : 0 건이면 정상
select job_name, enabled, state from user_scheduler_jobs where job_name = 'SYS_LOG_BACKUP_JOB';


-- ------------------------------------------------------------------------------------------------
-- 2. 배치 등록
-- ------------------------------------------------------------------------------------------------
-- SYS_LOG_BACKUP : 로그 백업 · 정리 (매일 02:10, 기존 오라클 Job 과 같은 시각)
merge into sys_batch sb
using (select 'SYS_LOG_BACKUP' batch_id from dual) src
   on (sb.batch_id = src.batch_id)
when not matched then insert
      (batch_id, batch_name, batch_type_cd, exec_target, exec_param
      ,schedule_cd, interval_val, run_time, week_days, month_days, start_date, end_date
      ,misfire_cd, timeout_min, use_yn, remark, create_date, create_by, update_date, update_by)
values
      ('SYS_LOG_BACKUP', '로그 백업 · 정리', 'PROC', 'bsys.sys_log_pkg.backup_log_p', null
      ,'DAILY', null, '02:10', null, null, trunc(sysdate), null
      ,'RUN', 60, 'Y'
      ,'sys_log → sys_log_bak 이동 (SYS_LOG_BACKUP_DAYS), 백업 삭제 (SYS_LOG_BAK_DELETE_DAYS), 배치 실행 이력 삭제 (BATCH_RUN_KEEP_DAYS)'
      ,sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- 3. 메뉴 버튼 : 배치설정(SYS_BAT_10010) 조회 · 초기화 · 저장 · 신규(행추가) · 삭제(행삭제) · 즉시 실행(처리)
-- ------------------------------------------------------------------------------------------------
update com_menu cm
   set cm.btn_search_yn      = 'Y'
      ,cm.btn_search_init_yn = 'Y'
      ,cm.btn_save_yn        = 'Y'
      ,cm.btn_add_row_yn     = 'Y'
      ,cm.btn_del_row_yn     = 'Y'
      ,cm.btn_excel_down_yn  = 'N'
      ,cm.btn_excel_up_yn    = 'N'
      ,cm.btn_print_yn       = 'N'
      ,cm.btn_batch_yn       = 'Y'
      ,cm.update_date        = sysdate
      ,cm.update_by          = 'ADMIN'
 where cm.child_menu_cd = 'SYS_BAT_10010'
;

commit;


-- ------------------------------------------------------------------------------------------------
-- 데이터 조회
-- ------------------------------------------------------------------------------------------------
select sb.* from sys_batch sb order by sb.batch_id;
select sbr.* from sys_batch_run sbr order by sbr.run_id desc;
select sl.* from sys_log sl where sl.log_type_cd = 'BATCH' order by sl.log_id desc;
