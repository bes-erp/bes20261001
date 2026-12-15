-- ------------------------------------------------------------------------------------------------
-- 조직도 등록 : 빌트원(BT1) 부서 · 사원 (테스트용 가상 데이터, 반복 실행 가능 : 없는 것만 등록, 이미 있으면 그대로 둠)
--   선행 : 300.table\hrm\120.hrm_dept.pdc · 130.hrm_emp.pdc, 법인 등록.sql (BT1), 공통코드 HRM_POS_CD · HRM_DUTY_CD · HRM_EMP_STATUS_CD
--   부서 22개 (CEO > 실 · 부문 > 사업부 > 팀), 사원 52명 (2026.12.14 화면에서 수정한 값 기준), 이름 · 연락처는 가상
--   2026.12.14  Built1  최초 작성
--   2026.12.14  Built1  비고(테스트 데이터 (가상)) 빼기 : 비고는 비워 둠 (이미 등록했으면 맨 아래 [변경] 블록)
--   2026.12.15  Built1  사원을 지금 데이터(화면에서 수정한 값)로 맞춤 : 52명 (BT0016 · 0017 · 0018 · 0020 · 0023 · 0049 삭제분 제외), 계정 연결 7명
--                       다시 실행해도 덮어쓰지 않게 부서 · 사원 모두 '없으면 등록'만 (있으면 수정 안 함)
-- ------------------------------------------------------------------------------------------------
conn bsys/bsys@bes;

-- 부서
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D0000' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D0000', 'CEO', null, 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D1000' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D1000', '경영기획실', 'D0000', 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D1100' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D1100', '경영지원팀', 'D1000', 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D1200' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D1200', '솔루션영업팀', 'D1000', 20, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D1300' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D1300', 'ERP사업팀', 'D1000', 30, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2000' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2000', '컨설팅사업부문', 'D0000', 20, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2100' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2100', 'ERP사업부', 'D2000', 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2110' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2110', '신성장팀', 'D2100', 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2120' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2120', 'ERP 1팀', 'D2100', 20, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2130' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2130', 'ERP 2팀', 'D2100', 30, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2200' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2200', 'HR/SI사업부', 'D2000', 20, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2210' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2210', 'HR/SI 2팀', 'D2200', 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2300' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2300', '기술사업부', 'D2000', 30, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2310' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2310', 'EBS기술팀', 'D2300', 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2320' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2320', 'WEB기술팀', 'D2300', 20, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D2400' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D2400', '유틸리티팀', 'D2000', 40, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D3000' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D3000', '유지운영부문', 'D0000', 30, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D3100' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D3100', '공공사업부', 'D3000', 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D3110' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D3110', '공공 1팀', 'D3100', 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D3120' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D3120', '공공 2팀', 'D3100', 20, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D3200' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D3200', 'C/S사업부', 'D3000', 20, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_dept hd using (select 'BT1' corp_cd, 'D3210' dept_cd from dual) src on (hd.corp_cd = src.corp_cd and hd.dept_cd = src.dept_cd) when not matched then insert (corp_cd, dept_cd, dept_nm, upper_dept_cd, sort_order, start_date, end_date, remark, create_date, create_by, update_date, update_by) values ('BT1', 'D3210', 'Apps/Tech팀', 'D3200', 10, to_date('2010-03-02', 'yyyy-mm-dd'), null, null, sysdate, 'ADMIN', sysdate, 'ADMIN');

-- 사원
merge into hrm_emp he using (select 'BT0001' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0001', '운영자', 'BT1', 'D0000', 'P90', 'CEO', 'WORK', to_date('2012-05-11', 'yyyy-mm-dd'), null, null, 'bt0001@built1.co.kr', '01052019931', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0002' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0002', '임나윤', 'BT1', 'D1000', 'P70', 'EXEC', 'WORK', to_date('2015-11-03', 'yyyy-mm-dd'), null, null, 'bt0002@built1.co.kr', '01028189758', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0003' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0003', '최하린', 'BT1', 'D1000', 'P30', 'MEMBER', 'WORK', to_date('2024-01-04', 'yyyy-mm-dd'), null, null, 'bt0003@built1.co.kr', '01096763928', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0004' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0004', '강시우', 'BT1', 'D1100', 'P50', 'TEAM', 'WORK', to_date('2011-09-14', 'yyyy-mm-dd'), null, null, 'bt0004@built1.co.kr', '01042850489', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0005' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0005', '배시은', 'BT1', 'D1100', 'P10', 'MEMBER', 'WORK', to_date('2018-01-22', 'yyyy-mm-dd'), null, null, 'bt0005@built1.co.kr', '01028291537', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0006' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0006', '류주원', 'BT1', 'D1100', 'P40', 'MEMBER', 'WORK', to_date('2019-11-07', 'yyyy-mm-dd'), null, null, 'bt0006@built1.co.kr', '01062153546', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0007' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0007', '허서윤', 'BT1', 'D1100', 'P20', 'MEMBER', 'WORK', to_date('2025-12-07', 'yyyy-mm-dd'), null, null, 'bt0007@built1.co.kr', '01059404960', 40, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0008' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0008', '서하은', 'BT1', 'D1200', 'P40', 'TEAM', 'WORK', to_date('2011-05-28', 'yyyy-mm-dd'), null, null, 'bt0008@built1.co.kr', '01065133531', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0009' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0009', '양가은', 'BT1', 'D1200', 'P30', 'MEMBER', 'WORK', to_date('2018-03-07', 'yyyy-mm-dd'), null, null, 'bt0009@built1.co.kr', '01074196569', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0010' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0010', '양준우', 'BT1', 'D1200', 'P30', 'MEMBER', 'WORK', to_date('2017-09-09', 'yyyy-mm-dd'), null, null, 'bt0010@built1.co.kr', '01068284140', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0011' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0011', '전예준', 'BT1', 'D1300', 'P40', 'TEAM', 'WORK', to_date('2021-10-24', 'yyyy-mm-dd'), null, null, 'bt0011@built1.co.kr', '01047693540', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0012' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0012', '오하준', 'BT1', 'D1300', 'P30', 'MEMBER', 'WORK', to_date('2024-06-06', 'yyyy-mm-dd'), null, null, 'bt0012@built1.co.kr', '01044631328', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0013' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0013', '전지유', 'BT1', 'D1300', 'P10', 'MEMBER', 'WORK', to_date('2024-06-12', 'yyyy-mm-dd'), null, null, 'bt0013@built1.co.kr', '01099237364', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0014' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0014', '김규만', 'BT1', 'D2000', 'P70', 'DIV', 'WORK', to_date('2000-01-01', 'yyyy-mm-dd'), null, null, 'bt0014@built1.co.kr', '01052072516', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0015' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0015', '이강호', 'BT1', 'D2100', 'P60', 'DEPT', 'WORK', to_date('2000-01-01', 'yyyy-mm-dd'), null, null, 'bt0015@built1.co.kr', '01054121079', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0019' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0019', '김형권', 'BT1', 'D2120', 'P60', 'TEAM', 'WORK', to_date('2018-08-13', 'yyyy-mm-dd'), null, null, 'bt0019@built1.co.kr', '01097199639', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0021' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0021', '석은호', 'BT1', 'D2120', 'P60', 'MEMBER', 'WORK', to_date('2022-07-04', 'yyyy-mm-dd'), null, null, 'bt0021@built1.co.kr', '01055090624', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0022' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0022', '허용운', 'BT1', 'D2120', 'P50', 'MEMBER', 'WORK', to_date('2018-09-06', 'yyyy-mm-dd'), null, null, 'bt0022@built1.co.kr', '01092294698', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0024' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0024', '강정기', 'BT1', 'D2130', 'P60', 'TEAM', 'WORK', to_date('2000-01-01', 'yyyy-mm-dd'), null, null, 'bt0024@built1.co.kr', '01046761634', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0025' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0025', '손다은', 'BT1', 'D2130', 'P20', 'MEMBER', 'WORK', to_date('2023-01-01', 'yyyy-mm-dd'), null, null, 'bt0025@built1.co.kr', '01092098029', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0026' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0026', '하수진', 'BT1', 'D2130', 'P20', 'MEMBER', 'WORK', to_date('2023-01-01', 'yyyy-mm-dd'), null, null, 'bt0026@built1.co.kr', '01081440983', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0027' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0027', '이찬슬', 'BT1', 'D2130', 'P10', 'MEMBER', 'WORK', to_date('2025-01-01', 'yyyy-mm-dd'), null, null, 'bt0027@built1.co.kr', '01023018151', 40, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0028' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0028', '손주원', 'BT1', 'D2200', 'P60', 'DEPT', 'WORK', to_date('2023-02-19', 'yyyy-mm-dd'), null, null, 'bt0028@built1.co.kr', '01021886316', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0029' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0029', '문시우', 'BT1', 'D2210', 'P40', 'TEAM', 'WORK', to_date('2025-09-27', 'yyyy-mm-dd'), null, null, 'bt0029@built1.co.kr', '01038159047', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0030' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0030', '오시은', 'BT1', 'D2210', 'P20', 'MEMBER', 'WORK', to_date('2026-11-21', 'yyyy-mm-dd'), null, null, 'bt0030@built1.co.kr', '01067246005', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0031' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0031', '전시은', 'BT1', 'D2210', 'P40', 'MEMBER', 'WORK', to_date('2018-02-19', 'yyyy-mm-dd'), null, null, 'bt0031@built1.co.kr', '01080323288', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0032' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0032', '황유진', 'BT1', 'D2300', 'P60', 'DEPT', 'WORK', to_date('2020-06-22', 'yyyy-mm-dd'), null, null, 'bt0032@built1.co.kr', '01026458081', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0033' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0033', '양유나', 'BT1', 'D2310', 'P50', 'TEAM', 'WORK', to_date('2015-10-14', 'yyyy-mm-dd'), null, null, 'bt0033@built1.co.kr', '01073113972', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0034' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0034', '최하윤', 'BT1', 'D2310', 'P10', 'MEMBER', 'WORK', to_date('2024-04-18', 'yyyy-mm-dd'), null, null, 'bt0034@built1.co.kr', '01037939789', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0035' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0035', '임하린', 'BT1', 'D2310', 'P20', 'MEMBER', 'WORK', to_date('2022-02-25', 'yyyy-mm-dd'), null, null, 'bt0035@built1.co.kr', '01022077435', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0036' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0036', '정시우', 'BT1', 'D2310', 'P20', 'MEMBER', 'WORK', to_date('2017-02-28', 'yyyy-mm-dd'), null, null, 'bt0036@built1.co.kr', '01036869761', 40, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0037' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0037', '문태윤', 'BT1', 'D2320', 'P40', 'TEAM', 'WORK', to_date('2018-03-09', 'yyyy-mm-dd'), null, null, 'bt0037@built1.co.kr', '01066575352', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0038' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0038', '장시우', 'BT1', 'D2320', 'P10', 'MEMBER', 'WORK', to_date('2018-11-15', 'yyyy-mm-dd'), null, null, 'bt0038@built1.co.kr', '01047657641', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0039' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0039', '황현우', 'BT1', 'D2320', 'P10', 'MEMBER', 'WORK', to_date('2022-06-21', 'yyyy-mm-dd'), null, null, 'bt0039@built1.co.kr', '01084737342', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0040' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0040', '박수아', 'BT1', 'D2320', 'P30', 'MEMBER', 'WORK', to_date('2019-01-02', 'yyyy-mm-dd'), null, null, 'bt0040@built1.co.kr', '01047428455', 40, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0041' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0041', '백지후', 'BT1', 'D2400', 'P40', 'TEAM', 'WORK', to_date('2021-11-10', 'yyyy-mm-dd'), null, null, 'bt0041@built1.co.kr', '01077035630', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0042' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0042', '권나윤', 'BT1', 'D2400', 'P20', 'MEMBER', 'WORK', to_date('2020-02-09', 'yyyy-mm-dd'), null, null, 'bt0042@built1.co.kr', '01080436792', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0043' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0043', '윤지호', 'BT1', 'D2400', 'P30', 'MEMBER', 'WORK', to_date('2018-06-20', 'yyyy-mm-dd'), null, null, 'bt0043@built1.co.kr', '01065301063', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0044' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0044', '최하은', 'BT1', 'D3000', 'P80', 'DIV', 'WORK', to_date('2012-04-14', 'yyyy-mm-dd'), null, null, 'bt0044@built1.co.kr', '01056835865', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0045' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0045', '백민재', 'BT1', 'D3100', 'P60', 'DEPT', 'WORK', to_date('2013-05-24', 'yyyy-mm-dd'), null, null, 'bt0045@built1.co.kr', '01028800972', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0046' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0046', '장다은', 'BT1', 'D3110', 'P50', 'TEAM', 'WORK', to_date('2025-12-12', 'yyyy-mm-dd'), null, null, 'bt0046@built1.co.kr', '01053790084', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0047' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0047', '심시우', 'BT1', 'D3110', 'P20', 'MEMBER', 'WORK', to_date('2019-01-23', 'yyyy-mm-dd'), null, null, 'bt0047@built1.co.kr', '01093498394', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0048' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0048', '류유나', 'BT1', 'D3110', 'P10', 'MEMBER', 'WORK', to_date('2022-11-16', 'yyyy-mm-dd'), null, null, 'bt0048@built1.co.kr', '01054567351', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0050' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0050', '백민준', 'BT1', 'D3120', 'P40', 'TEAM', 'WORK', to_date('2015-01-03', 'yyyy-mm-dd'), null, null, 'bt0050@built1.co.kr', '01097178847', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0051' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0051', '김채원', 'BT1', 'D3120', 'P10', 'MEMBER', 'WORK', to_date('2020-10-07', 'yyyy-mm-dd'), null, null, 'bt0051@built1.co.kr', '01022283097', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0052' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0052', '윤은서', 'BT1', 'D3120', 'P40', 'MEMBER', 'WORK', to_date('2019-05-01', 'yyyy-mm-dd'), null, null, 'bt0052@built1.co.kr', '01081864056', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0053' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0053', '양주원', 'BT1', 'D3200', 'P60', 'DEPT', 'WORK', to_date('2019-01-25', 'yyyy-mm-dd'), null, null, 'bt0053@built1.co.kr', '01037295192', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0054' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0054', '황하준', 'BT1', 'D3210', 'P50', 'TEAM', 'WORK', to_date('2024-06-26', 'yyyy-mm-dd'), null, null, 'bt0054@built1.co.kr', '01034719425', 10, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0055' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0055', '정하윤', 'BT1', 'D3210', 'P10', 'MEMBER', 'WORK', to_date('2025-08-13', 'yyyy-mm-dd'), null, null, 'bt0055@built1.co.kr', '01046065878', 20, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0056' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0056', '황서윤', 'BT1', 'D3210', 'P20', 'MEMBER', 'WORK', to_date('2025-01-13', 'yyyy-mm-dd'), null, null, 'bt0056@built1.co.kr', '01045783987', 30, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0057' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0057', '배유진', 'BT1', 'D3210', 'P20', 'MEMBER', 'WORK', to_date('2018-02-16', 'yyyy-mm-dd'), null, null, 'bt0057@built1.co.kr', '01041959950', 40, null, sysdate, 'ADMIN', sysdate, 'ADMIN');
merge into hrm_emp he using (select 'BT0058' emp_no from dual) src on (he.emp_no = src.emp_no) when not matched then insert (emp_no, emp_nm, corp_cd, dept_cd, pos_cd, duty_cd, status_cd, join_date, retire_date, user_id, email_address, mobile_number, sort_order, remark, create_date, create_by, update_date, update_by) values ('BT0058', '오예린', 'BT1', 'D3210', 'P20', 'MEMBER', 'WORK', to_date('2024-07-01', 'yyyy-mm-dd'), null, null, 'bt0058@built1.co.kr', '01055345299', 50, null, sysdate, 'ADMIN', sysdate, 'ADMIN');

commit;

-- 확인 : 조직도 (부서 · 인원 수)
select lpad(' ', (level - 1) * 4) || hd.dept_nm as dept_tree
      ,hd.dept_cd
      ,(select count(*) from hrm_emp he where he.corp_cd = hd.corp_cd and he.dept_cd = hd.dept_cd) as emp_cnt
  from hrm_dept hd
 where hd.corp_cd = 'BT1'
 start with hd.upper_dept_cd is null
 connect by prior hd.dept_cd = hd.upper_dept_cd and prior hd.corp_cd = hd.corp_cd
 order siblings by hd.sort_order, hd.dept_cd
;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.14 기존 로그인 계정 연결 (이 부분만 실행해도 됨, 2026.12.15 지금 데이터 기준으로 변경)
--   있는 사용자만 연결 (없으면 건너뜀), 이미 계정이 연결된 사원 · 다른 사원에 연결된 계정은 건너뜀 (덮어쓰지 않음)
--   사원 · 계정을 바꾸려면 아래 emp_no · user_id 를 고치거나 조직도등록 화면 사용자ID 돋보기로 연결
-- ------------------------------------------------------------------------------------------------
conn bsys/bsys@bes;

-- BT0001 (운영자) ← ADMIN
update hrm_emp he
   set he.user_id     = (select cu.user_id from com_user cu where upper(cu.user_id) = 'ADMIN')
      ,he.update_date = sysdate
      ,he.update_by   = 'ADMIN'
 where he.emp_no = 'BT0001'
   and he.user_id is null
   and exists (select 1 from com_user cu where upper(cu.user_id) = 'ADMIN')
   and not exists (select 1 from hrm_emp x where upper(x.user_id) = 'ADMIN')
;
-- BT0014 (김규만) ← TEST02
update hrm_emp he
   set he.user_id     = (select cu.user_id from com_user cu where upper(cu.user_id) = 'TEST02')
      ,he.update_date = sysdate
      ,he.update_by   = 'ADMIN'
 where he.emp_no = 'BT0014'
   and he.user_id is null
   and exists (select 1 from com_user cu where upper(cu.user_id) = 'TEST02')
   and not exists (select 1 from hrm_emp x where upper(x.user_id) = 'TEST02')
;
-- BT0015 (이강호) ← TEST01
update hrm_emp he
   set he.user_id     = (select cu.user_id from com_user cu where upper(cu.user_id) = 'TEST01')
      ,he.update_date = sysdate
      ,he.update_by   = 'ADMIN'
 where he.emp_no = 'BT0015'
   and he.user_id is null
   and exists (select 1 from com_user cu where upper(cu.user_id) = 'TEST01')
   and not exists (select 1 from hrm_emp x where upper(x.user_id) = 'TEST01')
;
-- BT0024 (강정기) ← DIMS
update hrm_emp he
   set he.user_id     = (select cu.user_id from com_user cu where upper(cu.user_id) = 'DIMS')
      ,he.update_date = sysdate
      ,he.update_by   = 'ADMIN'
 where he.emp_no = 'BT0024'
   and he.user_id is null
   and exists (select 1 from com_user cu where upper(cu.user_id) = 'DIMS')
   and not exists (select 1 from hrm_emp x where upper(x.user_id) = 'DIMS')
;
-- BT0025 (손다은) ← MOON
update hrm_emp he
   set he.user_id     = (select cu.user_id from com_user cu where upper(cu.user_id) = 'MOON')
      ,he.update_date = sysdate
      ,he.update_by   = 'ADMIN'
 where he.emp_no = 'BT0025'
   and he.user_id is null
   and exists (select 1 from com_user cu where upper(cu.user_id) = 'MOON')
   and not exists (select 1 from hrm_emp x where upper(x.user_id) = 'MOON')
;
-- BT0026 (하수진) ← JEMMA
update hrm_emp he
   set he.user_id     = (select cu.user_id from com_user cu where upper(cu.user_id) = 'JEMMA')
      ,he.update_date = sysdate
      ,he.update_by   = 'ADMIN'
 where he.emp_no = 'BT0026'
   and he.user_id is null
   and exists (select 1 from com_user cu where upper(cu.user_id) = 'JEMMA')
   and not exists (select 1 from hrm_emp x where upper(x.user_id) = 'JEMMA')
;
-- BT0027 (이찬슬) ← TEST
update hrm_emp he
   set he.user_id     = (select cu.user_id from com_user cu where upper(cu.user_id) = 'TEST')
      ,he.update_date = sysdate
      ,he.update_by   = 'ADMIN'
 where he.emp_no = 'BT0027'
   and he.user_id is null
   and exists (select 1 from com_user cu where upper(cu.user_id) = 'TEST')
   and not exists (select 1 from hrm_emp x where upper(x.user_id) = 'TEST')
;

commit;

-- 확인 : 계정이 연결된 사원 (없는 계정은 빠짐)
select he.emp_no, he.emp_nm, hd.dept_nm, he.duty_cd, he.user_id
  from hrm_emp he
  join hrm_dept hd on hd.corp_cd = he.corp_cd and hd.dept_cd = he.dept_cd
 where he.user_id is not null
 order by he.emp_no
;

-- 참고 : 로그인 계정 목록 (연결할 계정 고를 때)
select cu.user_id, cu.user_name, cu.user_yn from com_user cu order by cu.user_id;

-- ------------------------------------------------------------------------------------------------
-- [변경] 2026.12.14 비고의 "테스트 데이터 (가상)" 빼기 (이미 등록했으면 이 부분만 실행, bsys)
-- ------------------------------------------------------------------------------------------------
update hrm_dept set remark = null where remark = '테스트 데이터 (가상)';
update hrm_emp  set remark = null where remark = '테스트 데이터 (가상)';

commit;

-- 확인 (0건)
select 'DEPT' gb, count(*) cnt from hrm_dept where remark = '테스트 데이터 (가상)'
union all
select 'EMP'  gb, count(*) cnt from hrm_emp  where remark = '테스트 데이터 (가상)';

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.15 조직도 1차 (확정) : 지금 조직으로 법인마다 최초 차수 만들기 (이 부분만 실행, 차수가 이미 있는 법인은 건너뜀)
--   선행 : 300.table\hrm\140.hrm_org_ver.pdc · 150.hrm_org_ver_dept.pdc · 160.hrm_org_ver_emp.pdc (system)
-- ------------------------------------------------------------------------------------------------
insert into hrm_org_ver (corp_cd, ver_no, ver_nm, apply_date, status_cd, src_ver_no, confirm_date, confirm_by, remark, create_date, create_by, update_date, update_by)
select hc.corp_cd, 1, '1차 조직도 (최초)', trunc(sysdate), 'CONF', null, sysdate, 'ADMIN', '시스템 등록 : 지금 조직으로 만든 최초 차수', sysdate, 'ADMIN', sysdate, 'ADMIN'
  from hrm_corp hc
 where exists (select 1 from hrm_dept hd where hd.corp_cd = hc.corp_cd)
   and not exists (select 1 from hrm_org_ver v where v.corp_cd = hc.corp_cd)
;

insert into hrm_org_ver_dept (corp_cd, ver_no, dept_cd, dept_nm, upper_dept_cd, sort_order, create_date, create_by, update_date, update_by)
select hd.corp_cd, 1, hd.dept_cd, hd.dept_nm, hd.upper_dept_cd, hd.sort_order, sysdate, 'ADMIN', sysdate, 'ADMIN'
  from hrm_dept hd
 where (hd.end_date is null or hd.end_date >= trunc(sysdate))
   and exists (select 1 from hrm_org_ver v where v.corp_cd = hd.corp_cd and v.ver_no = 1)
   and not exists (select 1 from hrm_org_ver_dept x where x.corp_cd = hd.corp_cd and x.ver_no = 1)
;

insert into hrm_org_ver_emp (corp_cd, ver_no, emp_no, emp_nm, dept_cd, pos_cd, duty_cd, status_cd, join_date, user_id, email_address, mobile_number, sort_order, create_date, create_by, update_date, update_by)
select he.corp_cd, 1, he.emp_no, he.emp_nm, he.dept_cd, he.pos_cd, he.duty_cd, he.status_cd, he.join_date, he.user_id, he.email_address, he.mobile_number, he.sort_order, sysdate, 'ADMIN', sysdate, 'ADMIN'
  from hrm_emp he
 where exists (select 1 from hrm_org_ver v where v.corp_cd = he.corp_cd and v.ver_no = 1)
   and not exists (select 1 from hrm_org_ver_emp x where x.corp_cd = he.corp_cd and x.ver_no = 1)
;

commit;

-- 확인 : 법인별 차수 · 부서 수 · 사원 수
select v.corp_cd, v.ver_no, v.ver_nm, v.status_cd
      ,(select count(*) from hrm_org_ver_dept d where d.corp_cd = v.corp_cd and d.ver_no = v.ver_no) as dept_cnt
      ,(select count(*) from hrm_org_ver_emp e where e.corp_cd = v.corp_cd and e.ver_no = v.ver_no) as emp_cnt
  from hrm_org_ver v
 order by v.corp_cd, v.ver_no
;
