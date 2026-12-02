-- 데이터 조회
select sp.*
      ,sp.rowid
  from sys_profile sp
 where 1=1
 order by sp.profile_cd
;


-- ------------------------------------------------------------------------------------------------
-- 데이터 등록 (프로파일 등록.xlsx 기준, 반복 실행 가능)
--   미등록 시 등록, 등록되어 있으면 명칭 · 서버초기화대상여부 · 비고만 수정 (운영 중 바꾼 프로파일값은 유지)
--   2026.11.30 : init_yn(서버초기화대상여부) 추가 - Y : 로그인 시 화면(gds_profile)으로 전달
-- ------------------------------------------------------------------------------------------------

-- MDI_TAB_MAX_CNT : 매뉴탭상한갯수
merge into sys_profile sp
using (select 'MDI_TAB_MAX_CNT' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '매뉴탭상한갯수'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = ''
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('MDI_TAB_MAX_CNT', '매뉴탭상한갯수', '7', 'Y', '', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- LOGIN_TOKEN_DAYS : 로그인유지토큰만료일수
merge into sys_profile sp
using (select 'LOGIN_TOKEN_DAYS' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '로그인유지토큰만료일수'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '로그인 유지 토큰(sys_token) 만료 일수 (발급일 + n일)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('LOGIN_TOKEN_DAYS', '로그인유지토큰만료일수', '7', 'N', '로그인 유지 토큰(sys_token) 만료 일수 (발급일 + n일)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- LOGIN_TOKEN_AUTO_DEL_YN : 만료토큰자동삭제여부
merge into sys_profile sp
using (select 'LOGIN_TOKEN_AUTO_DEL_YN' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '만료토큰자동삭제여부'
      ,sp.init_yn      = 'N'
      ,sp.remark       = 'Y : 로그인 · 토큰 발급 시 만료된 토큰 자동 삭제, N : 삭제 안 함'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('LOGIN_TOKEN_AUTO_DEL_YN', '만료토큰자동삭제여부', 'Y', 'N', 'Y : 로그인 · 토큰 발급 시 만료된 토큰 자동 삭제, N : 삭제 안 함', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- LOGIN_TOKEN_USER_LIST : 로그인유지허용사용자
merge into sys_profile sp
using (select 'LOGIN_TOKEN_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '로그인유지허용사용자'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '로그인 유지(토큰 저장) 허용 사용자ID, 쉼표(,) 구분 (예: ADMIN,USER01), * : 전체 사용자, 빈 값 : 사용 안 함'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('LOGIN_TOKEN_USER_LIST', '로그인유지허용사용자', 'ADMIN', 'N', '로그인 유지(토큰 저장) 허용 사용자ID, 쉼표(,) 구분 (예: ADMIN,USER01), * : 전체 사용자, 빈 값 : 사용 안 함', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- MSG_NUM_SHOW_USER_LIST : 메시지번호표시사용자
merge into sys_profile sp
using (select 'MSG_NUM_SHOW_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '메시지번호표시사용자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '메시지 팝업 하단 메시지번호 표시 사용자ID, 쉼표(,) 구분 (예: ADMIN,USER01), * : 전체 사용자, 빈 값 : 표시 안 함'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('MSG_NUM_SHOW_USER_LIST', '메시지번호표시사용자', 'ADMIN', 'Y', '메시지 팝업 하단 메시지번호 표시 사용자ID, 쉼표(,) 구분 (예: ADMIN,USER01), * : 전체 사용자, 빈 값 : 표시 안 함', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- PGM_ID_SHOW_USER_LIST : 프로그램ID표시사용자
merge into sys_profile sp
using (select 'PGM_ID_SHOW_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '프로그램ID표시사용자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '화면 제목 옆 프로그램ID 표시 사용자ID, 쉼표(,) 구분 (예: ADMIN,USER01), * : 전체 사용자, 빈 값 : 표시 안 함'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('PGM_ID_SHOW_USER_LIST', '프로그램ID표시사용자', 'ADMIN', 'Y', '화면 제목 옆 프로그램ID 표시 사용자ID, 쉼표(,) 구분 (예: ADMIN,USER01), * : 전체 사용자, 빈 값 : 표시 안 함', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- SYS_LOG_BACKUP_DAYS : 로그백업일수
merge into sys_profile sp
using (select 'SYS_LOG_BACKUP_DAYS' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '로그백업일수'
      ,sp.init_yn      = 'N'
      ,sp.remark       = 'sys_log 에서 n일 지난 로그를 sys_log_bak(백업)으로 이동 (일 단위)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('SYS_LOG_BACKUP_DAYS', '로그백업일수', '30', 'N', 'sys_log 에서 n일 지난 로그를 sys_log_bak(백업)으로 이동 (일 단위)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- SYS_LOG_BAK_DELETE_DAYS : 백업로그삭제일수
merge into sys_profile sp
using (select 'SYS_LOG_BAK_DELETE_DAYS' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '백업로그삭제일수'
      ,sp.init_yn      = 'N'
      ,sp.remark       = 'sys_log_bak 에 백업된 지 n일 지난 로그 삭제 (일 단위)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('SYS_LOG_BAK_DELETE_DAYS', '백업로그삭제일수', '365', 'N', 'sys_log_bak 에 백업된 지 n일 지난 로그 삭제 (일 단위)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- SYS_LOG_SELECT_YN : 조회로그저장여부
merge into sys_profile sp
using (select 'SYS_LOG_SELECT_YN' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '조회로그저장여부'
      ,sp.init_yn      = 'N'
      ,sp.remark       = 'Y : 조회 작업도 sys_log 에 저장, N : 저장 · 삭제 등 처리 작업만 저장 (조회는 건수가 많음)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('SYS_LOG_SELECT_YN', '조회로그저장여부', 'N', 'N', 'Y : 조회 작업도 sys_log 에 저장, N : 저장 · 삭제 등 처리 작업만 저장 (조회는 건수가 많음)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- HOME_DAYS : 홈조회일수
merge into sys_profile sp
using (select 'HOME_DAYS' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '홈조회일수'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '홈 화면 일자별 추이 · 화면별 사용량 · 자주 쓰는 화면 조회 일수 (최근 n일)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('HOME_DAYS', '홈조회일수', '7', 'Y', '홈 화면 일자별 추이 · 화면별 사용량 · 자주 쓰는 화면 조회 일수 (최근 n일)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- HOME_ADMIN_USER_LIST : 홈관리자사용자
merge into sys_profile sp
using (select 'HOME_ADMIN_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '홈관리자사용자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '홈 화면 관리자 영역(최근 오류) 표시 사용자ID, 쉼표(,) 구분, * : 전체 사용자'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('HOME_ADMIN_USER_LIST', '홈관리자사용자', 'ADMIN', 'Y', '홈 화면 관리자 영역(최근 오류) 표시 사용자ID, 쉼표(,) 구분, * : 전체 사용자', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- ------------------------------------------------------------------------------------------------
-- PROFILE_EDIT_USER_LIST : 프로파일수정권한자
merge into sys_profile sp
using (select 'PROFILE_EDIT_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '프로파일수정권한자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '프로파일등록(SYS11010M) 저장 · 행추가 · 행삭제 가능 사용자ID, 쉼표(,) 구분, * : 전체 사용자 (그 외 사용자는 조회 · 엑셀다운로드만)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('PROFILE_EDIT_USER_LIST', '프로파일수정권한자', 'ADMIN', 'Y', '프로파일등록(SYS11010M) 저장 · 행추가 · 행삭제 가능 사용자ID, 쉼표(,) 구분, * : 전체 사용자 (그 외 사용자는 조회 · 엑셀다운로드만)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;
