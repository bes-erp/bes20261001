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
--     메뉴ID     : 1레벨 업무 x 10000 (SYS 10000, COM 20000) / 2레벨 + n x 1000 / 3레벨 + m x 10
--     하위메뉴코드 : 1레벨 {업무}_TOP / 2레벨 {업무}_{약어3} / 3레벨 {2레벨코드}_10{메뉴ID 끝 3자리}
--     하위메뉴순서 : 업무 시작값(SYS 10000, COM 20000) 부터 위에서 아래로 10 씩 증가
--     페이지URL  : {업무}::{프로그램ID}.xfdl (SYS : 메뉴ID 와 같은 번호, COM : 메뉴ID - 11000)
--   버튼 : 조회 · 초기화 · 저장 · 행추가 · 행삭제 · 엑셀다운로드 · 엑셀업로드 · 출력 · 처리
--   2026.11.30 :: 최초 작성 (메뉴등록 COM11030M 포함)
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
-- 19000 : 도움말
merge into com_menu cm
using (select 'SYS_TOP' parent_menu_cd, 'SYS_HLP' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (19000, 'SYS_TOP', 'SYS_HLP', '도움말', null, 2, 10090, 'Y'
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
      (19010, 'SYS_HLP', 'SYS_HLP_10010', '도움말등록', 'sys::SYS19010M.xfdl', 3, 10100, 'Y'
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
      (90000, 'SYS_TOP', 'SYS_TPL', '템플릿', null, 2, 10110, 'Y'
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
      (90010, 'SYS_TPL', 'SYS_TPL_90010', '템플릿-조회', 'tpl::TPL10000M.xfdl', 3, 10120, 'Y'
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
      (90020, 'SYS_TPL', 'SYS_TPL_90020', '공통기능-테스트', 'tpl::TPL90000M.xfdl', 3, 10130, 'Y'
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
-- 22000 : 권한관리
merge into com_menu cm
using (select 'COM_TOP' parent_menu_cd, 'COM_ATH' child_menu_cd from dual) src
   on (cm.parent_menu_cd = src.parent_menu_cd and cm.child_menu_cd = src.child_menu_cd)
when not matched then insert
      (menu_id, parent_menu_cd, child_menu_cd, child_menu_nm, child_page_ulr, child_menu_level, child_menu_seq, user_yn
      ,btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn
      ,remark, create_date, create_by, update_date, update_by)
values
      (22000, 'COM_TOP', 'COM_ATH', '권한관리', null, 2, 20030, 'Y'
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
      (22010, 'COM_ATH', 'COM_ATH_10010', '사용자등록', 'com::COM11010M.xfdl', 3, 20040, 'Y'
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
      (22020, 'COM_ATH', 'COM_ATH_10020', '권한등록', 'com::COM11020M.xfdl', 3, 20050, 'Y'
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
      (22030, 'COM_ATH', 'COM_ATH_10030', '메뉴등록', 'com::COM11030M.xfdl', 3, 20060, 'Y'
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
      (23000, 'COM_TOP', 'COM_MSG', '메시지관리', null, 2, 20070, 'Y'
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
      (23010, 'COM_MSG', 'COM_MSG_10010', '메시지등록', 'com::COM12010M.xfdl', 3, 20080, 'Y'
      ,'Y', 'Y', 'Y', 'Y', 'Y', 'Y', 'N', 'N', 'N'
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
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
