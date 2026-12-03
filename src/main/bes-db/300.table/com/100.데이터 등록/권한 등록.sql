-- ------------------------------------------------------------------------------------------------
-- 권한 등록 (com_auth · com_auth_menu · com_user_auth)
--   실행 계정 : bsys (실행 후 commit)
--   2026.12.03 :: 최초 작성
--     로그인 메뉴가 사용자 권한 기준으로 바뀌어 (SYS10000M.selectMenuList), 권한이 없는 사용자는 메뉴가 보이지 않음
--     → '시스템관리자' 권한 (전체 화면 메뉴, 메뉴등록 버튼 그대로) 생성 후 모든 사용자에게 부여
--     → 여러 번 실행해도 됨 (권한은 1건만 생성, 메뉴 · 사용자 지정은 merge)
-- ------------------------------------------------------------------------------------------------

-- 1. 시스템관리자 권한 (권한ID : 자동 번호 com_auth_s)
insert into com_auth (auth_name, auth_name_s, user_yn, remark, create_date, create_by, update_date, update_by)
select '시스템관리자', '관리자', 'Y', '시스템 등록 데이터 / 전체 화면 메뉴', sysdate, 'ADMIN', sysdate, 'ADMIN'
  from dual
 where not exists (select 1 from com_auth ca where ca.auth_name = '시스템관리자')
;

-- 2. 시스템관리자 권한 메뉴 : 사용 중인 전체 화면 메뉴 (버튼 = 메뉴등록 값)
merge into com_auth_menu cam
using (select (select min(ca.auth_id) from com_auth ca where ca.auth_name = '시스템관리자') as auth_id
              ,cm.menu_id
              ,nvl(cm.btn_search_yn, 'N')      as btn_search_yn
              ,nvl(cm.btn_search_init_yn, 'N') as btn_search_init_yn
              ,nvl(cm.btn_save_yn, 'N')        as btn_save_yn
              ,nvl(cm.btn_add_row_yn, 'N')     as btn_add_row_yn
              ,nvl(cm.btn_del_row_yn, 'N')     as btn_del_row_yn
              ,nvl(cm.btn_excel_down_yn, 'N')  as btn_excel_down_yn
              ,nvl(cm.btn_excel_up_yn, 'N')    as btn_excel_up_yn
              ,nvl(cm.btn_print_yn, 'N')       as btn_print_yn
              ,nvl(cm.btn_batch_yn, 'N')       as btn_batch_yn
         from com_menu cm
        where cm.child_page_ulr is not null
          and nvl(cm.user_yn, 'Y') = 'Y') src
   on (cam.auth_id = src.auth_id and cam.menu_id = src.menu_id)
when matched then update set
       cam.user_yn            = 'Y'
      ,cam.btn_search_yn      = src.btn_search_yn
      ,cam.btn_search_init_yn = src.btn_search_init_yn
      ,cam.btn_save_yn        = src.btn_save_yn
      ,cam.btn_add_row_yn     = src.btn_add_row_yn
      ,cam.btn_del_row_yn     = src.btn_del_row_yn
      ,cam.btn_excel_down_yn  = src.btn_excel_down_yn
      ,cam.btn_excel_up_yn    = src.btn_excel_up_yn
      ,cam.btn_print_yn       = src.btn_print_yn
      ,cam.btn_batch_yn       = src.btn_batch_yn
      ,cam.update_date        = sysdate
      ,cam.update_by          = 'ADMIN'
when not matched then insert
      (auth_id, menu_id, user_yn, btn_search_yn, btn_search_init_yn, btn_save_yn, btn_add_row_yn, btn_del_row_yn, btn_excel_down_yn, btn_excel_up_yn, btn_print_yn, btn_batch_yn, remark, create_date, create_by, update_date, update_by)
values
      (src.auth_id, src.menu_id, 'Y', src.btn_search_yn, src.btn_search_init_yn, src.btn_save_yn, src.btn_add_row_yn, src.btn_del_row_yn, src.btn_excel_down_yn, src.btn_excel_up_yn, src.btn_print_yn, src.btn_batch_yn, '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
