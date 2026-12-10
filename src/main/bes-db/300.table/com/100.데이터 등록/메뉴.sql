-- 데이터 조회
select cm.*
      ,cm.rowid
  from com_menu cm
 where 1=1
 order by cm.child_menu_seq
         ,cm.menu_id
;


-- ------------------------------------------------------------------------------------------------
-- 데이터 등록 (메뉴.xlsx 기준, 반복 실행 가능)
--   키 : 상위메뉴코드 + 하위메뉴코드 (com_menu_uk01)
--   미등록 메뉴만 등록 (이미 등록된 메뉴는 수정하지 않음 : 기존 데이터 유지)
--   번호 규칙
--     메뉴ID     : 1레벨 업무 x 10000 (SYS 10000, COM 20000, HRM 30000) / 2레벨 + n x 1000 / 3레벨 + m x 10
--     하위메뉴코드 : 1레벨 {업무}_TOP / 2레벨 {업무}_{약어3} / 3레벨 {2레벨코드}_10{메뉴ID 끝 3자리}
--     하위메뉴순서 : 업무 시작값(SYS 10000, COM 20000, HRM 30000) 부터 위에서 아래로 10 씩 증가
--     페이지URL  : {업무}::{프로그램ID}.xfdl (SYS : 메뉴ID 와 같은 번호, COM : 메뉴ID - 11000, HRM : 메뉴ID - 20000)
--   버튼 : 조회 · 초기화 · 저장 · 행추가 · 행삭제 · 엑셀다운로드 · 엑셀업로드 · 출력 · 처리
--   2026.11.30 :: 최초 작성 (메뉴등록 COM11030M 포함)
--   2026.12.02 :: 인사관리(HRM) 메뉴 추가 : 조직관리 · 인사체계 · 인력운영 (법인등록 HRM11010M 포함)
--   2026.12.02 :: HRM 화면 경로 보정 update 추가 (com::HRM → hrm::HRM)
--   2026.12.04 :: 시스템관리 > 공지사항 메뉴 추가 (14000 공지사항, 14010 공지사항등록 SYS14010M), 도움말 · 템플릿 순서 +20 (맨 아래 순서 보정 update)
--   2026.12.08 :: 공통관리 > 요청관리 메뉴 추가 (24000 요청관리, 24010 화면수정요청 COM13010M)
--   2026.12.08 :: 공통관리 > 코드관리 > 휴무일등록 추가 (21020 COM10020M), 공통관리 순서 +10 (맨 아래 순서 보정 update)
--   2026.12.09 :: 공통관리 > 요청관리 > 업무담당자등록 추가 (24020 COM13020M, 순서 20120 : 화면수정요청 다음)
--   2026.12.10 :: 공통관리 > 전자결재 > 결재양식 추가 (25000 전자결재, 25010 결재양식 COM14010M, 순서 20130 · 20140)
--   2026.12.10 :: 공통관리 > 전자결재 > 결재상신 · 결재함 추가 (25020 COM14020M · 25030 COM14030M, 순서 20150 · 20160)
-- ------------------------------------------------------------------------------------------------

-- [시스템관리]
-- 10000 : 시스템관리
merge into com_menu cm
using (select 'BES_ROOT' parent_menu_cd, 'SYS_TOP' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (10000, 'BES_ROOT', 'SYS_TOP', '시스템관리', null, 1, 10000, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 11000 : 기준관리
merge into com_menu cm
using (select 'SYS_TOP' parent_menu_cd, 'SYS_BAS' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (11000, 'SYS_TOP', 'SYS_BAS', '기준관리', null, 2, 10010, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 11010 : 프로파일등록 (sys::SYS11010M.xfdl)
merge into com_menu cm
using (select 'SYS_BAS' parent_menu_cd, 'SYS_BAS_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (11010, 'SYS_BAS', 'SYS_BAS_10010', '프로파일등록', 'sys::SYS11010M.xfdl', 3, 10020, 'Y'
      ,'Y', 'Y', 'N', 'N', 'N', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 12000 : 로그관리
merge into com_menu cm
using (select 'SYS_TOP' parent_menu_cd, 'SYS_LOG' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (12000, 'SYS_TOP', 'SYS_LOG', '로그관리', null, 2, 10030, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 12010 : 로그정보조회 (sys::SYS12010M.xfdl)
merge into com_menu cm
using (select 'SYS_LOG' parent_menu_cd, 'SYS_LOG_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (12010, 'SYS_LOG', 'SYS_LOG_10010', '로그정보조회', 'sys::SYS12010M.xfdl', 3, 10040, 'Y'
      ,'Y', 'Y', 'N', 'N', 'N', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 12020 : 접속이력조회 (sys::SYS12020M.xfdl)
merge into com_menu cm
using (select 'SYS_LOG' parent_menu_cd, 'SYS_LOG_10020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (12020, 'SYS_LOG', 'SYS_LOG_10020', '접속이력조회', 'sys::SYS12020M.xfdl', 3, 10050, 'Y'
      ,'Y', 'Y', 'N', 'N', 'N', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 13000 : 배치관리
merge into com_menu cm
using (select 'SYS_TOP' parent_menu_cd, 'SYS_BAT' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (13000, 'SYS_TOP', 'SYS_BAT', '배치관리', null, 2, 10060, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 13010 : 배치설정 (sys::SYS13010M.xfdl)
merge into com_menu cm
using (select 'SYS_BAT' parent_menu_cd, 'SYS_BAT_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (13010, 'SYS_BAT', 'SYS_BAT_10010', '배치설정', 'sys::SYS13010M.xfdl', 3, 10070, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'Y'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 13020 : 배치이력조회 (sys::SYS13020M.xfdl)
merge into com_menu cm
using (select 'SYS_BAT' parent_menu_cd, 'SYS_BAT_10020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (13020, 'SYS_BAT', 'SYS_BAT_10020', '배치이력조회', 'sys::SYS13020M.xfdl', 3, 10080, 'Y'
      ,'Y', 'Y', 'N', 'N', 'N', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 14000 : 공지사항
merge into com_menu cm
using (select 'SYS_TOP' parent_menu_cd, 'SYS_NTC' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (14000, 'SYS_TOP', 'SYS_NTC', '공지사항', null, 2, 10090, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 14010 : 공지사항등록 (sys::SYS14010M.xfdl)
merge into com_menu cm
using (select 'SYS_NTC' parent_menu_cd, 'SYS_NTC_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (14010, 'SYS_NTC', 'SYS_NTC_10010', '공지사항등록', 'sys::SYS14010M.xfdl', 3, 10100, 'Y'
      ,'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 19000 : 도움말
merge into com_menu cm
using (select 'SYS_TOP' parent_menu_cd, 'SYS_HLP' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (19000, 'SYS_TOP', 'SYS_HLP', '도움말', null, 2, 10110, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 19010 : 도움말등록 (sys::SYS19010M.xfdl)
merge into com_menu cm
using (select 'SYS_HLP' parent_menu_cd, 'SYS_HLP_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (19010, 'SYS_HLP', 'SYS_HLP_10010', '도움말등록', 'sys::SYS19010M.xfdl', 3, 10120, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 90000 : 템플릿
merge into com_menu cm
using (select 'SYS_TOP' parent_menu_cd, 'SYS_TPL' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (90000, 'SYS_TOP', 'SYS_TPL', '템플릿', null, 2, 10130, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 90010 : 템플릿-조회 (tpl::TPL10000M.xfdl)
merge into com_menu cm
using (select 'SYS_TPL' parent_menu_cd, 'SYS_TPL_90010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (90010, 'SYS_TPL', 'SYS_TPL_90010', '템플릿-조회', 'tpl::TPL10000M.xfdl', 3, 10140, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 90020 : 공통기능-테스트 (tpl::TPL90000M.xfdl)
merge into com_menu cm
using (select 'SYS_TPL' parent_menu_cd, 'SYS_TPL_90020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (90020, 'SYS_TPL', 'SYS_TPL_90020', '공통기능-테스트', 'tpl::TPL90000M.xfdl', 3, 10150, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'Y'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [공통관리]
-- 20000 : 공통관리
merge into com_menu cm
using (select 'BES_ROOT' parent_menu_cd, 'COM_TOP' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (20000, 'BES_ROOT', 'COM_TOP', '공통관리', null, 1, 20000, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 21000 : 코드관리
merge into com_menu cm
using (select 'COM_TOP' parent_menu_cd, 'COM_COD' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (21000, 'COM_TOP', 'COM_COD', '코드관리', null, 2, 20010, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 21010 : 코드등록 (com::COM10010M.xfdl)
merge into com_menu cm
using (select 'COM_COD' parent_menu_cd, 'COM_COD_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (21010, 'COM_COD', 'COM_COD_10010', '코드등록', 'com::COM10010M.xfdl', 3, 20020, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 21020 : 휴무일등록 (com::COM10020M.xfdl)
merge into com_menu cm
using (select 'COM_COD' parent_menu_cd, 'COM_COD_10020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (21020, 'COM_COD', 'COM_COD_10020', '휴무일등록', 'com::COM10020M.xfdl', 3, 20030, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'Y'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 22000 : 권한관리
merge into com_menu cm
using (select 'COM_TOP' parent_menu_cd, 'COM_ATH' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (22000, 'COM_TOP', 'COM_ATH', '권한관리', null, 2, 20040, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 22010 : 사용자등록 (com::COM11010M.xfdl)
merge into com_menu cm
using (select 'COM_ATH' parent_menu_cd, 'COM_ATH_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (22010, 'COM_ATH', 'COM_ATH_10010', '사용자등록', 'com::COM11010M.xfdl', 3, 20050, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 22020 : 권한등록 (com::COM11020M.xfdl)
merge into com_menu cm
using (select 'COM_ATH' parent_menu_cd, 'COM_ATH_10020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (22020, 'COM_ATH', 'COM_ATH_10020', '권한등록', 'com::COM11020M.xfdl', 3, 20060, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 22030 : 메뉴등록 (com::COM11030M.xfdl)
merge into com_menu cm
using (select 'COM_ATH' parent_menu_cd, 'COM_ATH_10030' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (22030, 'COM_ATH', 'COM_ATH_10030', '메뉴등록', 'com::COM11030M.xfdl', 3, 20070, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 23000 : 메시지관리
merge into com_menu cm
using (select 'COM_TOP' parent_menu_cd, 'COM_MSG' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (23000, 'COM_TOP', 'COM_MSG', '메시지관리', null, 2, 20080, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 23010 : 메시지등록 (com::COM12010M.xfdl)
merge into com_menu cm
using (select 'COM_MSG' parent_menu_cd, 'COM_MSG_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (23010, 'COM_MSG', 'COM_MSG_10010', '메시지등록', 'com::COM12010M.xfdl', 3, 20090, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- 24000 : 요청관리
merge into com_menu cm
using (select 'COM_TOP' parent_menu_cd, 'COM_REQ' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (24000, 'COM_TOP', 'COM_REQ', '요청관리', null, 2, 20100, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 24010 : 화면수정요청 (com::COM13010M.xfdl)
merge into com_menu cm
using (select 'COM_REQ' parent_menu_cd, 'COM_REQ_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (24010, 'COM_REQ', 'COM_REQ_10010', '화면수정요청', 'com::COM13010M.xfdl', 3, 20110, 'Y'
      ,'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [인사관리]
-- 30000 : 인사관리
merge into com_menu cm
using (select 'BES_ROOT' parent_menu_cd, 'HRM_TOP' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (30000, 'BES_ROOT', 'HRM_TOP', '인사관리', null, 1, 30000, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 31000 : 조직관리
merge into com_menu cm
using (select 'HRM_TOP' parent_menu_cd, 'HRM_ORG' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (31000, 'HRM_TOP', 'HRM_ORG', '조직관리', null, 2, 30010, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 31010 : 법인등록 (hrm::HRM11010M.xfdl)
merge into com_menu cm
using (select 'HRM_ORG' parent_menu_cd, 'HRM_ORG_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (31010, 'HRM_ORG', 'HRM_ORG_10010', '법인등록', 'hrm::HRM11010M.xfdl', 3, 30020, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 31020 : 사업장등록 (hrm::HRM11020M.xfdl)
merge into com_menu cm
using (select 'HRM_ORG' parent_menu_cd, 'HRM_ORG_10020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (31020, 'HRM_ORG', 'HRM_ORG_10020', '사업장등록', 'hrm::HRM11020M.xfdl', 3, 30030, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 31030 : 부서등록 (hrm::HRM11030M.xfdl)
merge into com_menu cm
using (select 'HRM_ORG' parent_menu_cd, 'HRM_ORG_10030' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (31030, 'HRM_ORG', 'HRM_ORG_10030', '부서등록', 'hrm::HRM11030M.xfdl', 3, 30040, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 31040 : 조직도등록 (hrm::HRM11040M.xfdl)
merge into com_menu cm
using (select 'HRM_ORG' parent_menu_cd, 'HRM_ORG_10040' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (31040, 'HRM_ORG', 'HRM_ORG_10040', '조직도등록', 'hrm::HRM11040M.xfdl', 3, 30050, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 32000 : 인사체계
merge into com_menu cm
using (select 'HRM_TOP' parent_menu_cd, 'HRM_WKS' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (32000, 'HRM_TOP', 'HRM_WKS', '인사체계', null, 2, 30060, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 32010 : 직급등록 (hrm::HRM12010M.xfdl)
merge into com_menu cm
using (select 'HRM_WKS' parent_menu_cd, 'HRM_WKS_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (32010, 'HRM_WKS', 'HRM_WKS_10010', '직급등록', 'hrm::HRM12010M.xfdl', 3, 30070, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 32020 : 직무등록 (hrm::HRM12020M.xfdl)
merge into com_menu cm
using (select 'HRM_WKS' parent_menu_cd, 'HRM_WKS_10020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (32020, 'HRM_WKS', 'HRM_WKS_10020', '직무등록', 'hrm::HRM12020M.xfdl', 3, 30080, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 32030 : 직책등록 (hrm::HRM12030M.xfdl)
merge into com_menu cm
using (select 'HRM_WKS' parent_menu_cd, 'HRM_WKS_10030' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (32030, 'HRM_WKS', 'HRM_WKS_10030', '직책등록', 'hrm::HRM12030M.xfdl', 3, 30090, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 33000 : 인력운영
merge into com_menu cm
using (select 'HRM_TOP' parent_menu_cd, 'HRM_HRA' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (33000, 'HRM_TOP', 'HRM_HRA', '인력운영', null, 2, 30100, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 33010 : 인사정보등록 (hrm::HRM13010M.xfdl)
merge into com_menu cm
using (select 'HRM_HRA' parent_menu_cd, 'HRM_HRA_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (33010, 'HRM_HRA', 'HRM_HRA_10010', '인사정보등록', 'hrm::HRM13010M.xfdl', 3, 30110, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 33020 : 발령정보등록 (hrm::HRM13020M.xfdl)
merge into com_menu cm
using (select 'HRM_HRA' parent_menu_cd, 'HRM_HRA_10020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (33020, 'HRM_HRA', 'HRM_HRA_10020', '발령정보등록', 'hrm::HRM13020M.xfdl', 3, 30120, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 33030 : 인사기록카드출력 (hrm::HRM13030M.xfdl)
merge into com_menu cm
using (select 'HRM_HRA' parent_menu_cd, 'HRM_HRA_10030' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (33030, 'HRM_HRA', 'HRM_HRA_10030', '인사기록카드출력', 'hrm::HRM13030M.xfdl', 3, 30130, 'Y'
      ,'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'Y', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- 화면 경로 보정 : 이미 등록된 HRM 화면 경로 com:: → hrm:: (merge 는 신규만 등록하므로 기존 행은 여기서 수정)
update com_menu
   set child_page_ulr = replace(child_page_ulr, 'com::HRM', 'hrm::HRM')
      ,update_date    = sysdate
      ,update_by      = 'ADMIN'
 where child_page_ulr like 'com::HRM%'
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [수정] 2026.12.02 템플릿 메뉴 페이지URL (이 부분만 실행해도 됨)
--   tbl::TBL90010M.xfdl · tbl::TBL90020M.xfdl 은 없는 경로(서비스 tbl 없음, 파일 없음)라 화면이 열리지 않음
--   실제 화면 : bes-ui\tpl\TPL10000M.xfdl (템플릿-조회), TPL90000M.xfdl (공통기능-테스트)
--   위 등록 문장은 이미 있는 메뉴를 수정하지 않으므로 기존 DB 는 아래 update 로 반영 → 다시 로그인
update com_menu
   set child_page_ulr = 'tpl::TPL10000M.xfdl'
      ,update_date    = sysdate
      ,update_by      = 'ADMIN'
 where parent_menu_cd = 'SYS_TPL'
   and child_menu_cd  = 'SYS_TPL_90010'
;

update com_menu
   set child_page_ulr = 'tpl::TPL90000M.xfdl'
      ,update_date    = sysdate
      ,update_by      = 'ADMIN'
 where parent_menu_cd = 'SYS_TPL'
   and child_menu_cd  = 'SYS_TPL_90020'
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.04 공지사항 메뉴 (시스템관리 > 공지사항 > 공지사항등록 SYS14010M)
--   새 메뉴 등록은 위 14000 · 14010 merge 문 (파일 전체 실행 또는 두 문장만 실행)
--   기존 DB 는 메뉴 순서가 겹치므로 아래 update 로 도움말 · 템플릿 순서를 20 씩 뒤로 (여러 번 실행해도 같은 결과)
--   실행 후 com\100.데이터 등록\권한 등록.sql 다시 실행 (시스템관리자 권한에 새 메뉴 추가) → 다시 로그인
update com_menu
   set child_menu_seq = case child_menu_cd
                            when 'SYS_HLP'       then 10110
                            when 'SYS_HLP_10010' then 10120
                            when 'SYS_TPL'       then 10130
                            when 'SYS_TPL_90010' then 10140
                            when 'SYS_TPL_90020' then 10150
                        end
      ,update_date    = sysdate
      ,update_by      = 'ADMIN'
 where child_menu_cd in ('SYS_HLP', 'SYS_HLP_10010', 'SYS_TPL', 'SYS_TPL_90010', 'SYS_TPL_90020')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 요청관리 메뉴 (공통관리 > 요청관리 > 화면수정요청 COM13010M)
--   새 메뉴 등록은 위 24000 · 24010 merge 문 (파일 전체 실행 또는 두 문장만 실행, 순서 20090 · 20100 : 메시지관리 다음, 겹치는 메뉴 없음)
--   실행 후 com\100.데이터 등록\권한 등록.sql 2번 다시 실행 (시스템관리자 권한에 새 메뉴 추가) → 다시 로그인
--   다른 권한(일반 사용자 등)은 권한등록 화면 [신규 메뉴 가져오기] 로 추가 후 저장 (요청은 누구나 등록 가능하게 사용 체크)
-- ------------------------------------------------------------------------------------------------

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 휴무일등록 메뉴 (공통관리 > 코드관리 > 휴무일등록 COM10020M)
--   새 메뉴 등록은 위 21020 merge 문 (파일 전체 실행 또는 한 문장만 실행, 순서 20030 : 코드등록 다음)
--   기존 DB 는 메뉴 순서가 겹치므로 아래 update 로 권한관리 ~ 요청관리 순서를 10 씩 뒤로 (여러 번 실행해도 같은 결과)
--   실행 후 com\100.데이터 등록\권한 등록.sql 2번 다시 실행 (시스템관리자 권한에 새 메뉴 추가) → 다시 로그인
--   다른 권한은 권한등록 화면 [신규 메뉴 가져오기] 로 추가 후 저장
-- ------------------------------------------------------------------------------------------------
update com_menu
   set child_menu_seq = case child_menu_cd
                            when 'COM_COD_10020' then 20030
                            when 'COM_ATH'       then 20040
                            when 'COM_ATH_10010' then 20050
                            when 'COM_ATH_10020' then 20060
                            when 'COM_ATH_10030' then 20070
                            when 'COM_MSG'       then 20080
                            when 'COM_MSG_10010' then 20090
                            when 'COM_REQ'       then 20100
                            when 'COM_REQ_10010' then 20110
                        end
      ,update_date    = sysdate
      ,update_by      = 'ADMIN'
 where child_menu_cd in ('COM_COD_10020', 'COM_ATH', 'COM_ATH_10010', 'COM_ATH_10020', 'COM_ATH_10030', 'COM_MSG', 'COM_MSG_10010', 'COM_REQ', 'COM_REQ_10010')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 업무담당자등록 메뉴 (공통관리 > 요청관리 > 업무담당자등록 COM13020M, 이 부분만 실행해도 됨)
--   순서 20120 : 화면수정요청(20110) 다음, 겹치는 메뉴 없음 (인사관리는 30000 부터)
--   실행 후 com\100.데이터 등록\권한 등록.sql 2번 다시 실행 (시스템관리자 권한에 새 메뉴 추가) → 다시 로그인
--   다른 권한은 권한등록 화면 [신규 메뉴 가져오기] 로 추가 후 저장 (담당자 지정은 관리자 · 개발 리더만 쓰도록 권한 지정)
-- ------------------------------------------------------------------------------------------------
-- 24020 : 업무담당자등록 (com::COM13020M.xfdl)
merge into com_menu cm
using (select 'COM_REQ' parent_menu_cd, 'COM_REQ_10020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (24020, 'COM_REQ', 'COM_REQ_10020', '업무담당자등록', 'com::COM13020M.xfdl', 3, 20120, 'Y'
      ,'Y', 'N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 전자결재 · 결재양식 메뉴 (공통관리 > 전자결재 > 결재양식 COM14010M, 이 부분만 실행해도 됨)
--   순서 20130 · 20140 : 업무담당자등록(20120) 다음, 겹치는 메뉴 없음 (인사관리는 30000 부터)
--   실행 후 com\100.데이터 등록\권한 등록.sql 2번 다시 실행 (시스템관리자 권한에 새 메뉴 추가) → 다시 로그인
--   다른 권한은 권한등록 화면 [신규 메뉴 가져오기] 로 추가 후 저장 (양식 내려받기는 전 직원이 쓰도록)
-- ------------------------------------------------------------------------------------------------
-- 25000 : 전자결재
merge into com_menu cm
using (select 'COM_TOP' parent_menu_cd, 'COM_APR' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (25000, 'COM_TOP', 'COM_APR', '전자결재', null, 2, 20130, 'Y'
      ,'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 25010 : 결재양식 (com::COM14010M.xfdl)
merge into com_menu cm
using (select 'COM_APR' parent_menu_cd, 'COM_APR_10010' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (25010, 'COM_APR', 'COM_APR_10010', '결재양식', 'com::COM14010M.xfdl', 3, 20140, 'Y'
      ,'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 전자결재 결재상신 · 결재함 메뉴 (공통관리 > 전자결재, 이 부분만 실행해도 됨)
--   순서 20150 · 20160 : 결재양식(20140) 다음
--   실행 후 com\100.데이터 등록\권한 등록.sql 2번 다시 실행 + commit (시스템관리자 권한에 새 메뉴) → 다시 로그인
-- ------------------------------------------------------------------------------------------------
-- 25020 : 결재상신 (com::COM14020M.xfdl)
merge into com_menu cm
using (select 'COM_APR' parent_menu_cd, 'COM_APR_10020' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (25020, 'COM_APR', 'COM_APR_10020', '결재상신', 'com::COM14020M.xfdl', 3, 20150, 'Y'
      ,'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- 25030 : 결재함 (com::COM14030M.xfdl)
merge into com_menu cm
using (select 'COM_APR' parent_menu_cd, 'COM_APR_10030' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (25030, 'COM_APR', 'COM_APR_10030', '결재함', 'com::COM14030M.xfdl', 3, 20160, 'Y'
      ,'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;
