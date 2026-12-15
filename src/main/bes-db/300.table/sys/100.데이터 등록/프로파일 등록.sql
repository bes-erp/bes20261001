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

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.02 SESSION_TIMEOUT_MIN : 세션유지시간(분)
--   로그인 후 마지막 요청부터 n분 동안 요청이 없으면 세션 종료 → 다음 요청 시 안내 메시지 후 로그인 화면
--   서버에서만 사용 (init_yn N), 다음 로그인부터 적용, 1 ~ 1440 분 (그 외 · 미등록은 30분)
--   이미 등록된 경우 값(profile_value)은 바꾸지 않음
merge into sys_profile sp
using (select 'SESSION_TIMEOUT_MIN' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '세션유지시간(분)'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '로그인 세션 유지시간(분) : 마지막 요청 후 n분 동안 요청이 없으면 세션 종료 → 다음 요청 시 안내 후 로그인 화면, 다음 로그인부터 적용, 1 ~ 1440 (미등록 · 잘못된 값은 30분)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('SESSION_TIMEOUT_MIN', '세션유지시간(분)', '30', 'N', '로그인 세션 유지시간(분) : 마지막 요청 후 n분 동안 요청이 없으면 세션 종료 → 다음 요청 시 안내 후 로그인 화면, 다음 로그인부터 적용, 1 ~ 1440 (미등록 · 잘못된 값은 30분)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.03 USER_INIT_PASSWORD : 사용자초기비밀번호
--   사용자등록(COM11010M) 신규 사용자 · 비밀번호 초기화에 사용 (서버에서 암호화하여 저장)
--   서버에서만 사용 (init_yn N), 운영에서는 프로파일등록 화면에서 값을 바꿔 사용
--   이미 등록된 경우 값(profile_value)은 바꾸지 않음 → 값 변경은 프로파일등록 화면 또는 아래 update 사용
--   2026.12.07 부터 값은 암호화(PBKDF2-SHA256)하여 저장 → 아래 값은 Test1234! 를 암호화한 값 (프로파일등록 화면에도 암호화된 값만 표시)
--   값 변경은 프로파일등록 화면에서 새 비밀번호(평문)를 입력하고 저장 → 서버에서 비밀번호 정책 확인 후 암호화하여 저장
merge into sys_profile sp
using (select 'USER_INIT_PASSWORD' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '사용자초기비밀번호'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '사용자등록(COM11010M) 신규 사용자 · 비밀번호 초기화 시 초기 비밀번호 (암호화 저장 : 프로파일등록에서 새 값 입력 시 암호화, 원래 값은 볼 수 없음)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('USER_INIT_PASSWORD', '사용자초기비밀번호', 'PBKDF2-SHA256$210000$281CC19F4604D46EEC92CF994511A81A$EF013C467CCC6DBE036BA3F4E11158D1D0120EB3993C558CE3E21121291FD6C6', 'N', '사용자등록(COM11010M) 신규 사용자 · 비밀번호 초기화 시 초기 비밀번호 (암호화 저장 : 프로파일등록에서 새 값 입력 시 암호화, 원래 값은 볼 수 없음)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [변경] 2026.12.07 USER_INIT_PASSWORD 암호화 저장 (이미 등록된 DB 는 이 부분만 실행)
--   profile_value 컬럼 길이 : varchar2(1000) → 암호화 값 118자 이므로 길이 변경(alter) 필요 없음
--   (확인) select column_name, data_type, data_length from all_tab_columns
--           where owner = 'BSYS' and table_name = 'SYS_PROFILE' and column_name = 'PROFILE_VALUE';
--   (참고) 1000 보다 작게 만들어진 DB 만 : alter table bsys.sys_profile modify (profile_value varchar2(1000));
--   아래 update : 평문으로 저장된 값만 Test1234! 암호화 값으로 변경 (이미 암호화된 값은 그대로)
--     평문을 다른 값으로 쓰고 있었다면 실행하지 말고 프로파일등록 화면에서 그 값을 다시 입력 · 저장
--     (평문이 남아 있어도 사용자등록은 저장 시 암호화하여 사용하므로 동작에는 문제 없음)
update sys_profile
   set profile_value = 'PBKDF2-SHA256$210000$281CC19F4604D46EEC92CF994511A81A$EF013C467CCC6DBE036BA3F4E11158D1D0120EB3993C558CE3E21121291FD6C6'
      ,remark        = '사용자등록(COM11010M) 신규 사용자 · 비밀번호 초기화 시 초기 비밀번호 (암호화 저장 : 프로파일등록에서 새 값 입력 시 암호화, 원래 값은 볼 수 없음)'
      ,update_date   = sysdate
      ,update_by     = 'ADMIN'
 where profile_cd    = 'USER_INIT_PASSWORD'
   and profile_value not like 'PBKDF2-SHA256$%'
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.04 공지사항 첨부파일 (공지사항등록 SYS14010M)
--   NOTICE_FILE_PATH   : 서버 저장 폴더 (서버에서만 사용), 상대 경로는 웹 루트(webapp) 기준, 폴더가 없으면 자동 생성
--                        기본 WEB-INF/import/sys (업무 약어 sys · com · hrm 폴더 → 년월 폴더, 브라우저로 직접 열 수 없음, Git 제외)
--                        운영 서버는 백업 대상 폴더로 지정 (예. D:\BES\upload\notice)
--   NOTICE_FILE_MAX_MB : 파일 1개 최대 크기(MB), 화면 안내 · 서버 확인 (init_yn Y, 1 ~ 50, web.xml 50MB · nginx client_max_body_size 55M 이상)
--   NOTICE_FILE_EXT    : 올릴 수 있는 확장자 (쉼표 구분, 소문자), 화면 · 서버 모두 확인 (init_yn Y)
--   이미 등록된 경우 값(profile_value)은 바꾸지 않음 → 값 변경은 프로파일등록 화면에서
merge into sys_profile sp
using (select 'NOTICE_FILE_PATH' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '공지첨부파일저장폴더'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '공지사항 첨부파일 서버 저장 폴더 (절대 경로 또는 웹 루트 기준 상대 경로, 폴더 자동 생성), 파일은 yyyyMM 하위 폴더에 임의 이름으로 저장'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('NOTICE_FILE_PATH', '공지첨부파일저장폴더', 'WEB-INF/import/sys', 'N', '공지사항 첨부파일 서버 저장 폴더 (절대 경로 또는 웹 루트 기준 상대 경로, 폴더 자동 생성), 파일은 yyyyMM 하위 폴더에 임의 이름으로 저장', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 2026.12.04 :: 저장 폴더 기본값 변경 (Tomcat 폴더\bes-upload\notice → 웹 루트\WEB-INF\import\sys), 이전 기본값 그대로인 경우만 변경
update sys_profile
   set profile_value = 'WEB-INF/import/sys'
      ,update_date   = sysdate
      ,update_by     = 'ADMIN'
 where profile_cd    = 'NOTICE_FILE_PATH'
   and profile_value in ('bes-upload/notice', 'WEB-INF/import/notice')
;
merge into sys_profile sp
using (select 'NOTICE_FILE_MAX_MB' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '공지첨부파일최대크기(MB)'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '공지사항 첨부파일 1개 최대 크기(MB), 1 ~ 50 (web.xml 50MB · nginx client_max_body_size 55M 이상), 미등록 · 잘못된 값은 10'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('NOTICE_FILE_MAX_MB', '공지첨부파일최대크기(MB)', '50', 'Y', '공지사항 첨부파일 1개 최대 크기(MB), 1 ~ 50 (web.xml 50MB · nginx client_max_body_size 55M 이상), 미등록 · 잘못된 값은 10', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
merge into sys_profile sp
using (select 'NOTICE_FILE_EXT' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '공지첨부파일확장자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '공지사항 첨부파일로 올릴 수 있는 확장자 (쉼표 구분, 대소문자 무관), 미등록이면 기본 목록 사용'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('NOTICE_FILE_EXT', '공지첨부파일확장자', 'pdf,hwp,hwpx,doc,docx,xls,xlsx,ppt,pptx,txt,csv,zip,jpg,jpeg,png,gif', 'Y', '공지사항 첨부파일로 올릴 수 있는 확장자 (쉼표 구분, 대소문자 무관), 미등록이면 기본 목록 사용', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 화면수정요청(COM13010M) 관리자 (이 부분만 실행해도 됨)
--   REQ_ADMIN_USER_LIST : 관리자 사용자ID (쉼표 구분, * 전체), 로그인 시 화면으로 전달 (init_yn Y)
--   이미 등록된 경우 값(profile_value)은 바꾸지 않음 → 값 변경은 프로파일등록 화면에서
-- ------------------------------------------------------------------------------------------------
-- REQ_ADMIN_USER_LIST : 요청관리자사용자
merge into sys_profile sp
using (select 'REQ_ADMIN_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '요청관리자사용자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '화면수정요청(COM13010M) 관리자 사용자ID, 쉼표(,) 구분, * : 전체 사용자 / 모든 요청 수정 · 삭제, [반려] · [다시 열기], 홈 화면 수정사항 요청 카드 전체 요청'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('REQ_ADMIN_USER_LIST', '요청관리자사용자', 'ADMIN', 'Y', '화면수정요청(COM13010M) 관리자 사용자ID, 쉼표(,) 구분, * : 전체 사용자 / 모든 요청 수정 · 삭제, [반려] · [다시 열기], 홈 화면 수정사항 요청 카드 전체 요청', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 화면수정요청(COM13010M) 개발자 (이 부분만 실행해도 됨)
--   REQ_DEV_USER_LIST : 개발자 사용자ID (쉼표 구분, * 전체), 로그인 시 화면으로 전달 (init_yn Y)
--   값은 프로파일등록 화면에서 팀원 ID 추가 (예 : ADMIN,USER01,USER02) → 다시 로그인
--   이미 등록된 경우 값(profile_value)은 바꾸지 않음
-- ------------------------------------------------------------------------------------------------
-- REQ_DEV_USER_LIST : 요청개발자사용자
merge into sys_profile sp
using (select 'REQ_DEV_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '요청개발자사용자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '화면수정요청(COM13010M) 개발자 사용자ID, 쉼표(,) 구분, * : 전체 사용자 / 접수 요청 [담당하기] → 담당자 = 본인, 완료예정일 · 처리내용 입력, [완료] · [담당취소] (관리자 REQ_ADMIN_USER_LIST 는 자동 포함)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('REQ_DEV_USER_LIST', '요청개발자사용자', 'ADMIN', 'Y', '화면수정요청(COM13010M) 개발자 사용자ID, 쉼표(,) 구분, * : 전체 사용자 / 접수 요청 [담당하기] → 담당자 = 본인, 완료예정일 · 처리내용 입력, [완료] · [담당취소] (관리자 REQ_ADMIN_USER_LIST 는 자동 포함)', sysdate, 'ADMIN', sysdate, 'ADMIN')

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 배치 (배치설정 SYS13010M · 자바 배치 엔진, 이 부분만 실행해도 됨)
--   이미 등록된 경우 값(profile_value)은 바꾸지 않음 → 값 변경은 프로파일등록 화면에서
-- ------------------------------------------------------------------------------------------------
-- BATCH_THREAD_CNT : 배치실행스레드수
merge into sys_profile sp
using (select 'BATCH_THREAD_CNT' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '배치실행스레드수'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '동시에 실행할 수 있는 배치 수 (1 ~ 10, 미등록 · 범위 밖이면 3), 톰캣 재시작 후 적용'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_THREAD_CNT', '배치실행스레드수', '3', 'N', '동시에 실행할 수 있는 배치 수 (1 ~ 10, 미등록 · 범위 밖이면 3), 톰캣 재시작 후 적용', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- BATCH_RUN_KEEP_DAYS : 배치이력보관일수
merge into sys_profile sp
using (select 'BATCH_RUN_KEEP_DAYS' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '배치이력보관일수'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '배치 실행 이력(sys_batch_run) 보관 일수, 지나면 로그 백업 배치(SYS_LOG_BACKUP)가 삭제 (일 단위)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_RUN_KEEP_DAYS', '배치이력보관일수', '90', 'N', '배치 실행 이력(sys_batch_run) 보관 일수, 지나면 로그 백업 배치(SYS_LOG_BACKUP)가 삭제 (일 단위)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 CORP_ALL_USER_LIST : 전체법인사용자 (휴무일등록 COM10020M, 이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------
-- CORP_ALL_USER_LIST : 전체법인사용자
merge into sys_profile sp
using (select 'CORP_ALL_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '전체법인사용자'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '휴무일등록(COM10020M) 등에서 모든 법인을 조회 · 저장할 수 있는 사용자ID, 쉼표(,) 구분, * : 전체 사용자 (그 외 사용자는 로그인 사용자 회사 법인만)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('CORP_ALL_USER_LIST', '전체법인사용자', 'ADMIN', 'N', '휴무일등록(COM10020M) 등에서 모든 법인을 조회 · 저장할 수 있는 사용자ID, 쉼표(,) 구분, * : 전체 사용자 (그 외 사용자는 로그인 사용자 회사 법인만)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 BATCH_CATCHUP_MAX : 배치소급실행최대회수 (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------
merge into sys_profile sp
using (select 'BATCH_CATCHUP_MAX' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '배치소급실행최대회수'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '배치 놓친 실행 "모두 소급 실행" 최대 회수 (1 ~ 1000, 기본 100), 넘는 회차는 건너뜀으로 이력 1줄'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_CATCHUP_MAX', '배치소급실행최대회수', '100', 'N', '배치 놓친 실행 "모두 소급 실행" 최대 회수 (1 ~ 1000, 기본 100), 넘는 회차는 건너뜀으로 이력 1줄', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 화면수정요청 첨부 · 편집기 이미지 (이 부분만 실행해도 됨)
--   이미 등록된 경우 값(profile_value)은 바꾸지 않음 → 값 변경은 프로파일등록 화면에서
-- ------------------------------------------------------------------------------------------------
-- REQ_FILE_PATH : 요청첨부저장폴더
merge into sys_profile sp
using (select 'REQ_FILE_PATH' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '요청첨부저장폴더'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '화면수정요청(COM13010M) 첨부파일 저장 폴더 (절대 경로 또는 웹 루트 기준 상대 경로), 비어 있으면 WEB-INF/import/com'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('REQ_FILE_PATH', '요청첨부저장폴더', 'WEB-INF/import/com', 'N', '화면수정요청(COM13010M) 첨부파일 저장 폴더 (절대 경로 또는 웹 루트 기준 상대 경로), 비어 있으면 WEB-INF/import/com', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- REQ_FILE_MAX_MB : 요청첨부최대크기
merge into sys_profile sp
using (select 'REQ_FILE_MAX_MB' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '요청첨부최대크기'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '화면수정요청 첨부파일 1개 최대 크기 MB (1 ~ 20, 그 외 10)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('REQ_FILE_MAX_MB', '요청첨부최대크기', '10', 'Y', '화면수정요청 첨부파일 1개 최대 크기 MB (1 ~ 20, 그 외 10)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- REQ_FILE_EXT : 요청첨부확장자
merge into sys_profile sp
using (select 'REQ_FILE_EXT' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '요청첨부확장자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '화면수정요청 첨부 가능 확장자 (쉼표 구분)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('REQ_FILE_EXT', '요청첨부확장자', 'pdf,hwp,hwpx,doc,docx,xls,xlsx,ppt,pptx,txt,csv,zip,jpg,jpeg,png,gif', 'Y', '화면수정요청 첨부 가능 확장자 (쉼표 구분)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- EDITOR_IMAGE_PATH : 편집기이미지저장폴더
merge into sys_profile sp
using (select 'EDITOR_IMAGE_PATH' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '편집기이미지저장폴더'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '편집기(요청내용 · 공지 내용) 붙여넣은 이미지 저장 폴더 (절대 경로 또는 웹 루트 기준 상대 경로), 비어 있으면 WEB-INF/import/editor'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('EDITOR_IMAGE_PATH', '편집기이미지저장폴더', 'WEB-INF/import/editor', 'N', '편집기(요청내용 · 공지 내용) 붙여넣은 이미지 저장 폴더 (절대 경로 또는 웹 루트 기준 상대 경로), 비어 있으면 WEB-INF/import/editor', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- EDITOR_IMAGE_MAX_MB : 편집기이미지최대크기
merge into sys_profile sp
using (select 'EDITOR_IMAGE_MAX_MB' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '편집기이미지최대크기'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '편집기 이미지 1개 최대 크기 MB (1 ~ 20, 그 외 10)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('EDITOR_IMAGE_MAX_MB', '편집기이미지최대크기', '10', 'Y', '편집기 이미지 1개 최대 크기 MB (1 ~ 20, 그 외 10)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [변경] 2026.12.09 공지 첨부 최대 크기 10 → 50MB (이 부분만 실행해도 됨, 실행 후 다시 로그인)
-- ------------------------------------------------------------------------------------------------
update sys_profile
   set profile_value = '50'
      ,remark        = '공지사항 첨부파일 1개 최대 크기(MB), 1 ~ 50 (web.xml 50MB · nginx client_max_body_size 55M 이상), 미등록 · 잘못된 값은 10'
      ,update_date   = sysdate
      ,update_by     = 'ADMIN'
 where profile_cd    = 'NOTICE_FILE_MAX_MB';

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 SYS_LOG_DETAIL_LEVEL : 실행로그저장레벨 (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------
merge into sys_profile sp
using (select 'SYS_LOG_DETAIL_LEVEL' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '실행로그저장레벨'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '실행 로그(sys_log_detail) 저장 레벨 : DEBUG · INFO · WARN · ERROR 중 이 레벨 이상만 저장 (기본 INFO, 개발 · 오류 확인 중에만 DEBUG), PL/SQL sys_log_pkg.info_p · 자바 LogDetail.info'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('SYS_LOG_DETAIL_LEVEL', '실행로그저장레벨', 'INFO', 'N', '실행 로그(sys_log_detail) 저장 레벨 : DEBUG · INFO · WARN · ERROR 중 이 레벨 이상만 저장 (기본 INFO, 개발 · 오류 확인 중에만 DEBUG), PL/SQL sys_log_pkg.info_p · 자바 LogDetail.info', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 알림 : NOTI_POLL_SEC · NOTI_LIST_DAYS · NOTI_KEEP_DAYS (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------
-- NOTI_POLL_SEC : 알림확인주기
merge into sys_profile sp
using (select 'NOTI_POLL_SEC' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '알림확인주기'
      ,sp.profile_value = '15'   -- 60 → 15 (2026-12-10, 이미 실행한 경우 다시 실행하면 15 로)
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '새 알림 확인 주기 (초, 10 ~ 3600, 기본 15) : 로그인 중 이 주기마다 새 알림 팝업 · 종 아이콘 건수 갱신 (다음 로그인부터 적용)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('NOTI_POLL_SEC', '알림확인주기', '15', 'Y', '새 알림 확인 주기 (초, 10 ~ 3600, 기본 15) : 로그인 중 이 주기마다 새 알림 팝업 · 종 아이콘 건수 갱신 (다음 로그인부터 적용)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NOTI_LIST_DAYS : 알림목록일수
merge into sys_profile sp
using (select 'NOTI_LIST_DAYS' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '알림목록일수'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '상단 종 아이콘 알림 목록 · 안 읽은 건수 기간 (일, 1 ~ 365, 기본 30)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('NOTI_LIST_DAYS', '알림목록일수', '30', 'Y', '상단 종 아이콘 알림 목록 · 안 읽은 건수 기간 (일, 1 ~ 365, 기본 30)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NOTI_KEEP_DAYS : 알림보관일수
merge into sys_profile sp
using (select 'NOTI_KEEP_DAYS' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '알림보관일수'
      ,sp.init_yn      = 'N'
      ,sp.remark       = '알림(sys_noti) 보관 일수, 지나면 로그 백업 배치(SYS_LOG_BACKUP)가 삭제 (일 단위, 기본 90)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('NOTI_KEEP_DAYS', '알림보관일수', '90', 'N', '알림(sys_noti) 보관 일수, 지나면 로그 백업 배치(SYS_LOG_BACKUP)가 삭제 (일 단위, 기본 90)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.11 전자결재 결재양식(COM14010M) 양식 관리자 · 양식 파일 크기 (이 부분만 실행해도 됨)
--   APPR_FORM_ADMIN_USER_LIST : 엑셀 양식 올리기 · 입력칸 지정 · 저장 · 미사용 양식 보기 (쉼표 구분, * 전체), 로그인 시 화면으로 전달 (init_yn Y)
--   APPR_FORM_MAX_MB          : 올릴 수 있는 양식 파일 크기 MB (1 ~ 20, 기본 5)
--   이미 등록된 경우 값(profile_value)은 바꾸지 않음 → 값 변경은 프로파일등록 화면에서 → 다시 로그인
-- ------------------------------------------------------------------------------------------------
-- APPR_FORM_ADMIN_USER_LIST : 결재양식관리자사용자
merge into sys_profile sp
using (select 'APPR_FORM_ADMIN_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '결재양식관리자사용자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '결재양식(COM14010M) 양식 관리자 사용자ID, 쉼표(,) 구분, * : 전체 사용자 / 엑셀 양식 올리기 · 입력칸 지정 · 저장 · 미사용 양식 보기 (등록 안 되어 있으면 ADMIN)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('APPR_FORM_ADMIN_USER_LIST', '결재양식관리자사용자', 'ADMIN', 'Y', '결재양식(COM14010M) 양식 관리자 사용자ID, 쉼표(,) 구분, * : 전체 사용자 / 엑셀 양식 올리기 · 입력칸 지정 · 저장 · 미사용 양식 보기 (등록 안 되어 있으면 ADMIN)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- APPR_FORM_MAX_MB : 결재양식파일최대크기
merge into sys_profile sp
using (select 'APPR_FORM_MAX_MB' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '결재양식파일최대크기'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '결재양식(COM14010M) 엑셀 양식 파일 최대 크기 MB (1 ~ 20, 그 외 5)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('APPR_FORM_MAX_MB', '결재양식파일최대크기', '5', 'Y', '결재양식(COM14010M) 엑셀 양식 파일 최대 크기 MB (1 ~ 20, 그 외 5)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.14 ORG_EDIT_USER_LIST : 조직도인원수정권한자 (이 부분만 실행, 이미 등록된 경우 값은 바꾸지 않음)
-- ------------------------------------------------------------------------------------------------
merge into sys_profile sp
using (select 'ORG_EDIT_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '조직도인원수정권한자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '조직도등록(HRM11040M) 소속 인원 저장 · 행추가 · 행삭제 · 로그인 계정 연결 가능 사용자ID, 쉼표(,) 구분, * : 전체 사용자 (그 외 사용자는 조회만, 다음 로그인부터 적용)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('ORG_EDIT_USER_LIST', '조직도인원수정권한자', 'ADMIN', 'Y', '조직도등록(HRM11040M) 소속 인원 저장 · 행추가 · 행삭제 · 로그인 계정 연결 가능 사용자ID, 쉼표(,) 구분, * : 전체 사용자 (그 외 사용자는 조회만, 다음 로그인부터 적용)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.15 HRM_ALL_CORP_USER_LIST : 전체법인사용자 (이 부분만 실행, 이미 등록된 경우 값은 바꾸지 않음)
-- ------------------------------------------------------------------------------------------------
merge into sys_profile sp
using (select 'HRM_ALL_CORP_USER_LIST' profile_cd from dual) src
   on (sp.profile_cd = src.profile_cd)
when matched then update set
       sp.profile_name = '전체법인사용자'
      ,sp.init_yn      = 'Y'
      ,sp.remark       = '법인등록 · 사업장등록 · 부서등록(HRM11010M · HRM11020M · HRM11030M)에서 모든 법인을 조회 · 수정할 사용자ID, 쉼표(,) 구분, * : 전체 사용자 (그 외 사용자는 로그인 회사 법인만, 법인 추가 · 삭제 불가, 다음 로그인부터 적용)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
when not matched then insert
      (profile_cd, profile_name, profile_value, init_yn, remark, create_date, create_by, update_date, update_by)
values
      ('HRM_ALL_CORP_USER_LIST', '전체법인사용자', 'ADMIN', 'Y', '법인등록 · 사업장등록 · 부서등록(HRM11010M · HRM11020M · HRM11030M)에서 모든 법인을 조회 · 수정할 사용자ID, 쉼표(,) 구분, * : 전체 사용자 (그 외 사용자는 로그인 회사 법인만, 법인 추가 · 삭제 불가, 다음 로그인부터 적용)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [변경] 2026.12.15 ORG_EDIT_USER_LIST : 조직도 차수 수정 권한으로 설명 변경 (이 부분만 실행, 값은 바꾸지 않음)
-- ------------------------------------------------------------------------------------------------
update sys_profile sp
   set sp.profile_name = '조직도수정권한자'
      ,sp.remark       = '조직도등록(HRM11040M) 새 차수 · 임시저장 · 확정 · 차수삭제 가능 사용자ID, 쉼표(,) 구분, * : 전체 사용자 (그 외 사용자는 조회만, 다음 로그인부터 적용)'
      ,sp.update_date  = sysdate
      ,sp.update_by    = 'ADMIN'
 where sp.profile_cd = 'ORG_EDIT_USER_LIST'
;

commit;
