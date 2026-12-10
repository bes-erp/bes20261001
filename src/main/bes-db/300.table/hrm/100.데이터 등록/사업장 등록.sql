-- ------------------------------------------------------------------------------------------------
-- 사업장 등록 (bhrm.hrm_biz_place) : 테스트용 가상 데이터, 반복 실행 가능 (있으면 수정 · 없으면 등록)
--   선행 : 300.table\hrm\110.hrm_biz_place.pdc, 법인 등록.sql (BT1 · BES), 공통코드 TAX_OFFICE_CD · REGION_CD
--   2026.12.10  Built1  최초 작성
-- ------------------------------------------------------------------------------------------------
conn bsys/bsys@bes;

-- BT1 BT1-01 : 빌트원 본사
merge into hrm_biz_place hbp
using (select 'BT1' corp_cd, 'BT1-01' biz_place_cd from dual) src
   on (hbp.corp_cd = src.corp_cd and hbp.biz_place_cd = src.biz_place_cd)
when matched then update set biz_place_nm = '빌트원 본사', biz_place_nm_eng = 'Built1 Head Office', head_office_yn = 'Y', start_date = to_date('2010-03-02', 'yyyy-mm-dd'), end_date = null, biz_reg_num = '2158147263', ceo_nm = '김민준', open_date = to_date('2010-03-02', 'yyyy-mm-dd'), biz_type = '서비스', biz_item = '소프트웨어 개발 및 공급', tel_num = '024123800', fax_num = '024123801', zip_cd = '05854', addr1 = '서울특별시 송파구 중대로 135', addr2 = '빌트원빌딩 7층', tax_office_cd = '215', region_cd = '01', health_ins_num = '72046318', pension_num = '21581472630', employ_ins_num = '21581472630', industrial_ins_num = '21581472630', sort_order = 10, remark = '테스트 데이터 (가상)', update_date = sysdate, update_by = 'ADMIN'
when not matched then insert (corp_cd, biz_place_cd, biz_place_nm, biz_place_nm_eng, head_office_yn, start_date, end_date, biz_reg_num, ceo_nm, open_date, biz_type, biz_item, tel_num, fax_num, zip_cd, addr1, addr2, tax_office_cd, region_cd, health_ins_num, pension_num, employ_ins_num, industrial_ins_num, sort_order, remark, create_date, create_by, update_date, update_by)
values ('BT1', 'BT1-01', '빌트원 본사', 'Built1 Head Office', 'Y', to_date('2010-03-02', 'yyyy-mm-dd'), null, '2158147263', '김민준', to_date('2010-03-02', 'yyyy-mm-dd'), '서비스', '소프트웨어 개발 및 공급', '024123800', '024123801', '05854', '서울특별시 송파구 중대로 135', '빌트원빌딩 7층', '215', '01', '72046318', '21581472630', '21581472630', '21581472630', 10, '테스트 데이터 (가상)', sysdate, 'ADMIN', sysdate, 'ADMIN');

-- BT1 BT1-02 : 빌트원 부산지점
merge into hrm_biz_place hbp
using (select 'BT1' corp_cd, 'BT1-02' biz_place_cd from dual) src
   on (hbp.corp_cd = src.corp_cd and hbp.biz_place_cd = src.biz_place_cd)
when matched then update set biz_place_nm = '빌트원 부산지점', biz_place_nm_eng = 'Built1 Busan Branch', head_office_yn = 'N', start_date = to_date('2015-04-01', 'yyyy-mm-dd'), end_date = null, biz_reg_num = '6218192635', ceo_nm = '김민준', open_date = to_date('2015-04-01', 'yyyy-mm-dd'), biz_type = '서비스', biz_item = '소프트웨어 유지보수', tel_num = '0517453200', fax_num = '0517453201', zip_cd = '48058', addr1 = '부산광역시 해운대구 센텀중앙로 97', addr2 = '센텀스카이비즈 12층', tax_office_cd = '623', region_cd = '02', health_ins_num = '72146312', pension_num = '62181926350', employ_ins_num = '62181926350', industrial_ins_num = '62181926350', sort_order = 20, remark = '테스트 데이터 (가상)', update_date = sysdate, update_by = 'ADMIN'
when not matched then insert (corp_cd, biz_place_cd, biz_place_nm, biz_place_nm_eng, head_office_yn, start_date, end_date, biz_reg_num, ceo_nm, open_date, biz_type, biz_item, tel_num, fax_num, zip_cd, addr1, addr2, tax_office_cd, region_cd, health_ins_num, pension_num, employ_ins_num, industrial_ins_num, sort_order, remark, create_date, create_by, update_date, update_by)
values ('BT1', 'BT1-02', '빌트원 부산지점', 'Built1 Busan Branch', 'N', to_date('2015-04-01', 'yyyy-mm-dd'), null, '6218192635', '김민준', to_date('2015-04-01', 'yyyy-mm-dd'), '서비스', '소프트웨어 유지보수', '0517453200', '0517453201', '48058', '부산광역시 해운대구 센텀중앙로 97', '센텀스카이비즈 12층', '623', '02', '72146312', '62181926350', '62181926350', '62181926350', 20, '테스트 데이터 (가상)', sysdate, 'ADMIN', sysdate, 'ADMIN');

-- BES BES-01 : BES 본사
merge into hrm_biz_place hbp
using (select 'BES' corp_cd, 'BES-01' biz_place_cd from dual) src
   on (hbp.corp_cd = src.corp_cd and hbp.biz_place_cd = src.biz_place_cd)
when matched then update set biz_place_nm = 'BES 본사', biz_place_nm_eng = 'BES Head Office', head_office_yn = 'Y', start_date = to_date('2018-07-02', 'yyyy-mm-dd'), end_date = null, biz_reg_num = '2158158314', ceo_nm = '박지훈', open_date = to_date('2018-07-02', 'yyyy-mm-dd'), biz_type = '서비스', biz_item = '정보시스템 구축', tel_num = '024123900', fax_num = '024123901', zip_cd = '05854', addr1 = '서울특별시 송파구 중대로 135', addr2 = '빌트원빌딩 8층', tax_office_cd = '215', region_cd = '01', health_ins_num = '72051907', pension_num = '21581583140', employ_ins_num = '21581583140', industrial_ins_num = '21581583140', sort_order = 10, remark = '테스트 데이터 (가상)', update_date = sysdate, update_by = 'ADMIN'
when not matched then insert (corp_cd, biz_place_cd, biz_place_nm, biz_place_nm_eng, head_office_yn, start_date, end_date, biz_reg_num, ceo_nm, open_date, biz_type, biz_item, tel_num, fax_num, zip_cd, addr1, addr2, tax_office_cd, region_cd, health_ins_num, pension_num, employ_ins_num, industrial_ins_num, sort_order, remark, create_date, create_by, update_date, update_by)
values ('BES', 'BES-01', 'BES 본사', 'BES Head Office', 'Y', to_date('2018-07-02', 'yyyy-mm-dd'), null, '2158158314', '박지훈', to_date('2018-07-02', 'yyyy-mm-dd'), '서비스', '정보시스템 구축', '024123900', '024123901', '05854', '서울특별시 송파구 중대로 135', '빌트원빌딩 8층', '215', '01', '72051907', '21581583140', '21581583140', '21581583140', 10, '테스트 데이터 (가상)', sysdate, 'ADMIN', sysdate, 'ADMIN');

commit;

-- 확인
select hbp.*, hbp.rowid from hrm_biz_place hbp order by hbp.corp_cd, hbp.sort_order, hbp.biz_place_cd;
