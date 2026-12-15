-- 코드유형 및 코드
select t.*
      ,t.rowid
  from bcom.com_code_type t
 where 1=1
;

select t.*
      ,t.rowid
  from bcom.com_code t
 where 1=1
;

-- ------------------------------------------------------------------------------------------------
-- 데이터 등록 (코드유형 & 코드.xlsx 기준, 반복 실행 가능)
--   키 : 코드유형 (com_code_type_pk) / 코드유형 + 코드 (com_code_pk)
--   미등록 코드유형 · 코드만 등록 (이미 등록된 행은 수정하지 않음 : 기존 데이터 유지)
--   정렬순서 : 코드유형별 1000 부터 10 씩 증가
--   2026.12.02 :: 최초 작성 (관할세무서 TAX_OFFICE_CD 133건 포함, 세무서코드 : 국세청 세무관서 기준)
--   2026.12.02 :: 지역 REGION_CD 코드유형 · 코드 16건 추가 (광역 시 · 도, 01 서울 ~ 16 제주)
--   2026.12.11 :: 결재선 직급 APPR_LINE_POS 코드유형 · 코드 5건 추가 (팀장 · 부서장 · 본부장 · 임원 · 대표이사, 맨 아래 블록)
--   2026.12.14 :: 결재결과 SKIP 전결 추가, 결재선 직급 = 조직도 직책 (HRM_DUTY_CD 중 팀원 제외 : 팀장 · 부서장 · 본부장 · 임원 · 대표이사, 맨 아래 블록)
-- ------------------------------------------------------------------------------------------------

-- [코드유형]
-- GENDER_CD : 성별코드
merge into com_code_type cct
using (select 'GENDER_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('GENDER_CD', '성별코드', '성별', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- CREATE_TYPE_CD : 생성유형코드
merge into com_code_type cct
using (select 'CREATE_TYPE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('CREATE_TYPE_CD', '생성유형코드', '생성유형', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- MESSAGE_TYPE_CD : 메시지유형코드
merge into com_code_type cct
using (select 'MESSAGE_TYPE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('MESSAGE_TYPE_CD', '메시지유형코드', '메시지유형', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- MESSAGE_CLASS_CD : 메시지분류큐드
merge into com_code_type cct
using (select 'MESSAGE_CLASS_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('MESSAGE_CLASS_CD', '메시지분류큐드', '메시지분류', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- YN_CD : 사용여부
merge into com_code_type cct
using (select 'YN_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('YN_CD', '사용여부', '사용여부', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REPEAT_TYPE_CD : 반복주기코드
merge into com_code_type cct
using (select 'REPEAT_TYPE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('REPEAT_TYPE_CD', '반복주기코드', '반복주기', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD : 관할세무서코드
merge into com_code_type cct
using (select 'TAX_OFFICE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '관할세무서코드', '관할세무서코드', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD : 지역코드
merge into com_code_type cct
using (select 'REGION_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '지역코드', '지역', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] GENDER_CD
-- GENDER_CD M : 남성
merge into com_code cc
using (select 'GENDER_CD' code_type, 'M' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('GENDER_CD', 'M', '남성', '남', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- GENDER_CD F : 여성
merge into com_code cc
using (select 'GENDER_CD' code_type, 'F' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('GENDER_CD', 'F', '여성', '여', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] CREATE_TYPE_CD
-- CREATE_TYPE_CD S : 시스템
merge into com_code cc
using (select 'CREATE_TYPE_CD' code_type, 'S' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('CREATE_TYPE_CD', 'S', '시스템', '시스템', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- CREATE_TYPE_CD U : 사용자
merge into com_code cc
using (select 'CREATE_TYPE_CD' code_type, 'U' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('CREATE_TYPE_CD', 'U', '사용자', '사용자', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] MESSAGE_TYPE_CD
-- MESSAGE_TYPE_CD A : 알림
merge into com_code cc
using (select 'MESSAGE_TYPE_CD' code_type, 'A' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('MESSAGE_TYPE_CD', 'A', '알림', '알림', to_date('19000101', 'yyyymmdd'), null, 1000
      ,'Alert', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- MESSAGE_TYPE_CD C : 확인
merge into com_code cc
using (select 'MESSAGE_TYPE_CD' code_type, 'C' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('MESSAGE_TYPE_CD', 'C', '확인', '확인', to_date('19000101', 'yyyymmdd'), null, 1010
      ,'Confirm', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- MESSAGE_TYPE_CD I : 정보
merge into com_code cc
using (select 'MESSAGE_TYPE_CD' code_type, 'I' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('MESSAGE_TYPE_CD', 'I', '정보', '정보', to_date('19000101', 'yyyymmdd'), null, 1020
      ,'Information', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- MESSAGE_TYPE_CD E : 오류
merge into com_code cc
using (select 'MESSAGE_TYPE_CD' code_type, 'E' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('MESSAGE_TYPE_CD', 'E', '오류', '오류', to_date('19000101', 'yyyymmdd'), null, 1030
      ,'Error', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- MESSAGE_TYPE_CD W : 경고
merge into com_code cc
using (select 'MESSAGE_TYPE_CD' code_type, 'W' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('MESSAGE_TYPE_CD', 'W', '경고', '경고', to_date('19000101', 'yyyymmdd'), null, 1040
      ,'Warning', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] MESSAGE_CLASS_CD
-- MESSAGE_CLASS_CD NM : 화면
merge into com_code cc
using (select 'MESSAGE_CLASS_CD' code_type, 'NM' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('MESSAGE_CLASS_CD', 'NM', '화면', '화면', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- MESSAGE_CLASS_CD JM : 서버
merge into com_code cc
using (select 'MESSAGE_CLASS_CD' code_type, 'JM' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('MESSAGE_CLASS_CD', 'JM', '서버', '서버', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] YN_CD
-- YN_CD Y : 예
merge into com_code cc
using (select 'YN_CD' code_type, 'Y' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('YN_CD', 'Y', '예', '예', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- YN_CD N : 아니오
merge into com_code cc
using (select 'YN_CD' code_type, 'N' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('YN_CD', 'N', '아니오', '아니오', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] REPEAT_TYPE_CD
-- REPEAT_TYPE_CD MI : 분단위
merge into com_code cc
using (select 'REPEAT_TYPE_CD' code_type, 'MI' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REPEAT_TYPE_CD', 'MI', '분단위', '분', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REPEAT_TYPE_CD HR : 시간단위
merge into com_code cc
using (select 'REPEAT_TYPE_CD' code_type, 'HR' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REPEAT_TYPE_CD', 'HR', '시간단위', '시간', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REPEAT_TYPE_CD DY : 일단위
merge into com_code cc
using (select 'REPEAT_TYPE_CD' code_type, 'DY' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REPEAT_TYPE_CD', 'DY', '일단위', '일', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REPEAT_TYPE_CD WK : 주단위
merge into com_code cc
using (select 'REPEAT_TYPE_CD' code_type, 'WK' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REPEAT_TYPE_CD', 'WK', '주단위', '주', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REPEAT_TYPE_CD MO : 월단위
merge into com_code cc
using (select 'REPEAT_TYPE_CD' code_type, 'MO' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REPEAT_TYPE_CD', 'MO', '월단위', '월', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REPEAT_TYPE_CD YR : 년단위
merge into com_code cc
using (select 'REPEAT_TYPE_CD' code_type, 'YR' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REPEAT_TYPE_CD', 'YR', '년단위', '년', to_date('19000101', 'yyyymmdd'), null, 1050
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REPEAT_TYPE_CD OT : 기타
merge into com_code cc
using (select 'REPEAT_TYPE_CD' code_type, 'OT' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REPEAT_TYPE_CD', 'OT', '기타', '기타', to_date('19000101', 'yyyymmdd'), to_date('20251231', 'yyyymmdd'), 1060
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] TAX_OFFICE_CD
-- TAX_OFFICE_CD 101 : 종로세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '101' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '101', '종로세무서', '종로', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 104 : 남대문세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '104' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '104', '남대문세무서', '남대문', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 105 : 마포세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '105' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '105', '마포세무서', '마포', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 106 : 용산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '106' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '106', '용산세무서', '용산', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 107 : 영등포세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '107' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '107', '영등포세무서', '영등포', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 108 : 동작세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '108' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '108', '동작세무서', '동작', to_date('19000101', 'yyyymmdd'), null, 1050
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 109 : 강서세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '109' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '109', '강서세무서', '강서', to_date('19000101', 'yyyymmdd'), null, 1060
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 110 : 서대문세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '110' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '110', '서대문세무서', '서대문', to_date('19000101', 'yyyymmdd'), null, 1070
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 113 : 구로세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '113' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '113', '구로세무서', '구로', to_date('19000101', 'yyyymmdd'), null, 1080
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 114 : 반포세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '114' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '114', '반포세무서', '반포', to_date('19000101', 'yyyymmdd'), null, 1090
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 117 : 양천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '117' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '117', '양천세무서', '양천', to_date('19000101', 'yyyymmdd'), null, 1100
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 119 : 금천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '119' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '119', '금천세무서', '금천', to_date('19000101', 'yyyymmdd'), null, 1110
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 120 : 삼성세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '120' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '120', '삼성세무서', '삼성', to_date('19000101', 'yyyymmdd'), null, 1120
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 121 : 인천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '121' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '121', '인천세무서', '인천', to_date('19000101', 'yyyymmdd'), null, 1130
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 122 : 부평세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '122' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '122', '부평세무서', '부평', to_date('19000101', 'yyyymmdd'), null, 1140
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 123 : 안양세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '123' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '123', '안양세무서', '안양', to_date('19000101', 'yyyymmdd'), null, 1150
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 124 : 수원세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '124' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '124', '수원세무서', '수원', to_date('19000101', 'yyyymmdd'), null, 1160
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 125 : 평택세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '125' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '125', '평택세무서', '평택', to_date('19000101', 'yyyymmdd'), null, 1170
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 126 : 이천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '126' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '126', '이천세무서', '이천', to_date('19000101', 'yyyymmdd'), null, 1180
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 127 : 의정부세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '127' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '127', '의정부세무서', '의정부', to_date('19000101', 'yyyymmdd'), null, 1190
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 128 : 고양세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '128' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '128', '고양세무서', '고양', to_date('19000101', 'yyyymmdd'), null, 1200
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 129 : 성남세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '129' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '129', '성남세무서', '성남', to_date('19000101', 'yyyymmdd'), null, 1210
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 130 : 부천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '130' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '130', '부천세무서', '부천', to_date('19000101', 'yyyymmdd'), null, 1220
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 131 : 남동세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '131' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '131', '남동세무서', '남동', to_date('19000101', 'yyyymmdd'), null, 1230
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 132 : 남양주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '132' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '132', '남양주세무서', '남양주', to_date('19000101', 'yyyymmdd'), null, 1240
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 134 : 안산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '134' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '134', '안산세무서', '안산', to_date('19000101', 'yyyymmdd'), null, 1250
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 135 : 동수원세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '135' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '135', '동수원세무서', '동수원', to_date('19000101', 'yyyymmdd'), null, 1260
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 137 : 서인천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '137' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '137', '서인천세무서', '서인천', to_date('19000101', 'yyyymmdd'), null, 1270
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 138 : 동안양세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '138' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '138', '동안양세무서', '동안양', to_date('19000101', 'yyyymmdd'), null, 1280
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 140 : 시흥세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '140' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '140', '시흥세무서', '시흥', to_date('19000101', 'yyyymmdd'), null, 1290
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 141 : 파주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '141' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '141', '파주세무서', '파주', to_date('19000101', 'yyyymmdd'), null, 1300
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 142 : 용인세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '142' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '142', '용인세무서', '용인', to_date('19000101', 'yyyymmdd'), null, 1310
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 143 : 화성세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '143' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '143', '화성세무서', '화성', to_date('19000101', 'yyyymmdd'), null, 1320
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 144 : 분당세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '144' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '144', '분당세무서', '분당', to_date('19000101', 'yyyymmdd'), null, 1330
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 145 : 관악세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '145' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '145', '관악세무서', '관악', to_date('19000101', 'yyyymmdd'), null, 1340
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 146 : 중랑세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '146' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '146', '중랑세무서', '중랑', to_date('19000101', 'yyyymmdd'), null, 1350
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 147 : 은평세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '147' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '147', '은평세무서', '은평', to_date('19000101', 'yyyymmdd'), null, 1360
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 149 : 구리세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '149' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '149', '구리세무서', '구리', to_date('19000101', 'yyyymmdd'), null, 1370
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 150 : 연수세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '150' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '150', '연수세무서', '연수', to_date('19000101', 'yyyymmdd'), null, 1380
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 151 : 동화성세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '151' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '151', '동화성세무서', '동화성', to_date('19000101', 'yyyymmdd'), null, 1390
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 152 : 남부천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '152' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '152', '남부천세무서', '남부천', to_date('19000101', 'yyyymmdd'), null, 1400
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 153 : 동안산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '153' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '153', '동안산세무서', '동안산', to_date('19000101', 'yyyymmdd'), null, 1410
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 154 : 계양세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '154' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '154', '계양세무서', '계양', to_date('19000101', 'yyyymmdd'), null, 1420
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 201 : 중부세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '201' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '201', '중부세무서', '중부', to_date('19000101', 'yyyymmdd'), null, 1430
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 204 : 동대문세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '204' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '204', '동대문세무서', '동대문', to_date('19000101', 'yyyymmdd'), null, 1440
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 206 : 성동세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '206' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '206', '성동세무서', '성동', to_date('19000101', 'yyyymmdd'), null, 1450
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 209 : 성북세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '209' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '209', '성북세무서', '성북', to_date('19000101', 'yyyymmdd'), null, 1460
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 210 : 도봉세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '210' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '210', '도봉세무서', '도봉', to_date('19000101', 'yyyymmdd'), null, 1470
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 211 : 강남세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '211' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '211', '강남세무서', '강남', to_date('19000101', 'yyyymmdd'), null, 1480
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 212 : 강동세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '212' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '212', '강동세무서', '강동', to_date('19000101', 'yyyymmdd'), null, 1490
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 214 : 서초세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '214' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '214', '서초세무서', '서초', to_date('19000101', 'yyyymmdd'), null, 1500
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 215 : 송파세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '215' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '215', '송파세무서', '송파', to_date('19000101', 'yyyymmdd'), null, 1510
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 217 : 노원세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '217' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '217', '노원세무서', '노원', to_date('19000101', 'yyyymmdd'), null, 1520
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 220 : 역삼세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '220' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '220', '역삼세무서', '역삼', to_date('19000101', 'yyyymmdd'), null, 1530
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 221 : 춘천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '221' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '221', '춘천세무서', '춘천', to_date('19000101', 'yyyymmdd'), null, 1540
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 222 : 삼척세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '222' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '222', '삼척세무서', '삼척', to_date('19000101', 'yyyymmdd'), null, 1550
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 223 : 홍천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '223' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '223', '홍천세무서', '홍천', to_date('19000101', 'yyyymmdd'), null, 1560
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 224 : 원주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '224' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '224', '원주세무서', '원주', to_date('19000101', 'yyyymmdd'), null, 1570
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 225 : 영월세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '225' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '225', '영월세무서', '영월', to_date('19000101', 'yyyymmdd'), null, 1580
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 226 : 강릉세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '226' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '226', '강릉세무서', '강릉', to_date('19000101', 'yyyymmdd'), null, 1590
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 227 : 속초세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '227' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '227', '속초세무서', '속초', to_date('19000101', 'yyyymmdd'), null, 1600
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 230 : 잠실세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '230' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '230', '잠실세무서', '잠실', to_date('19000101', 'yyyymmdd'), null, 1610
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 231 : 포천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '231' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '231', '포천세무서', '포천', to_date('19000101', 'yyyymmdd'), null, 1620
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 232 : 동고양세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '232' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '232', '동고양세무서', '동고양', to_date('19000101', 'yyyymmdd'), null, 1630
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 233 : 경기광주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '233' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '233', '경기광주세무서', '경기광주', to_date('19000101', 'yyyymmdd'), null, 1640
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 234 : 김포세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '234' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '234', '김포세무서', '김포', to_date('19000101', 'yyyymmdd'), null, 1650
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 235 : 광명세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '235' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '235', '광명세무서', '광명', to_date('19000101', 'yyyymmdd'), null, 1660
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 236 : 기흥세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '236' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '236', '기흥세무서', '기흥', to_date('19000101', 'yyyymmdd'), null, 1670
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 301 : 청주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '301' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '301', '청주세무서', '청주', to_date('19000101', 'yyyymmdd'), null, 1680
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 302 : 영동세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '302' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '302', '영동세무서', '영동', to_date('19000101', 'yyyymmdd'), null, 1690
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 303 : 충주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '303' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '303', '충주세무서', '충주', to_date('19000101', 'yyyymmdd'), null, 1700
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 304 : 제천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '304' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '304', '제천세무서', '제천', to_date('19000101', 'yyyymmdd'), null, 1710
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 305 : 대전세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '305' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '305', '대전세무서', '대전', to_date('19000101', 'yyyymmdd'), null, 1720
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 307 : 공주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '307' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '307', '공주세무서', '공주', to_date('19000101', 'yyyymmdd'), null, 1730
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 308 : 논산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '308' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '308', '논산세무서', '논산', to_date('19000101', 'yyyymmdd'), null, 1740
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 310 : 홍성세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '310' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '310', '홍성세무서', '홍성', to_date('19000101', 'yyyymmdd'), null, 1750
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 311 : 예산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '311' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '311', '예산세무서', '예산', to_date('19000101', 'yyyymmdd'), null, 1760
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 312 : 천안세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '312' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '312', '천안세무서', '천안', to_date('19000101', 'yyyymmdd'), null, 1770
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 313 : 보령세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '313' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '313', '보령세무서', '보령', to_date('19000101', 'yyyymmdd'), null, 1780
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 314 : 서대전세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '314' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '314', '서대전세무서', '서대전', to_date('19000101', 'yyyymmdd'), null, 1790
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 316 : 서산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '316' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '316', '서산세무서', '서산', to_date('19000101', 'yyyymmdd'), null, 1800
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 317 : 동청주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '317' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '317', '동청주세무서', '동청주', to_date('19000101', 'yyyymmdd'), null, 1810
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 318 : 북대전세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '318' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '318', '북대전세무서', '북대전', to_date('19000101', 'yyyymmdd'), null, 1820
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 319 : 아산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '319' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '319', '아산세무서', '아산', to_date('19000101', 'yyyymmdd'), null, 1830
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 320 : 세종세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '320' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '320', '세종세무서', '세종', to_date('19000101', 'yyyymmdd'), null, 1840
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 401 : 군산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '401' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '401', '군산세무서', '군산', to_date('19000101', 'yyyymmdd'), null, 1850
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 402 : 전주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '402' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '402', '전주세무서', '전주', to_date('19000101', 'yyyymmdd'), null, 1860
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 403 : 익산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '403' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '403', '익산세무서', '익산', to_date('19000101', 'yyyymmdd'), null, 1870
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 404 : 정읍세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '404' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '404', '정읍세무서', '정읍', to_date('19000101', 'yyyymmdd'), null, 1880
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 407 : 남원세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '407' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '407', '남원세무서', '남원', to_date('19000101', 'yyyymmdd'), null, 1890
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 408 : 광주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '408' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '408', '광주세무서', '광주', to_date('19000101', 'yyyymmdd'), null, 1900
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 409 : 북광주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '409' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '409', '북광주세무서', '북광주', to_date('19000101', 'yyyymmdd'), null, 1910
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 410 : 서광주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '410' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '410', '서광주세무서', '서광주', to_date('19000101', 'yyyymmdd'), null, 1920
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 411 : 목포세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '411' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '411', '목포세무서', '목포', to_date('19000101', 'yyyymmdd'), null, 1930
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 412 : 나주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '412' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '412', '나주세무서', '나주', to_date('19000101', 'yyyymmdd'), null, 1940
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 415 : 해남세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '415' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '415', '해남세무서', '해남', to_date('19000101', 'yyyymmdd'), null, 1950
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 416 : 순천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '416' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '416', '순천세무서', '순천', to_date('19000101', 'yyyymmdd'), null, 1960
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 417 : 여수세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '417' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '417', '여수세무서', '여수', to_date('19000101', 'yyyymmdd'), null, 1970
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 418 : 북전주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '418' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '418', '북전주세무서', '북전주', to_date('19000101', 'yyyymmdd'), null, 1980
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 419 : 광산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '419' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '419', '광산세무서', '광산', to_date('19000101', 'yyyymmdd'), null, 1990
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 502 : 동대구세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '502' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '502', '동대구세무서', '동대구', to_date('19000101', 'yyyymmdd'), null, 2000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 503 : 서대구세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '503' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '503', '서대구세무서', '서대구', to_date('19000101', 'yyyymmdd'), null, 2010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 504 : 북대구세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '504' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '504', '북대구세무서', '북대구', to_date('19000101', 'yyyymmdd'), null, 2020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 505 : 경주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '505' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '505', '경주세무서', '경주', to_date('19000101', 'yyyymmdd'), null, 2030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 506 : 포항세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '506' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '506', '포항세무서', '포항', to_date('19000101', 'yyyymmdd'), null, 2040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 507 : 영덕세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '507' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '507', '영덕세무서', '영덕', to_date('19000101', 'yyyymmdd'), null, 2050
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 508 : 안동세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '508' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '508', '안동세무서', '안동', to_date('19000101', 'yyyymmdd'), null, 2060
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 510 : 김천세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '510' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '510', '김천세무서', '김천', to_date('19000101', 'yyyymmdd'), null, 2070
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 511 : 상주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '511' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '511', '상주세무서', '상주', to_date('19000101', 'yyyymmdd'), null, 2080
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 512 : 영주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '512' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '512', '영주세무서', '영주', to_date('19000101', 'yyyymmdd'), null, 2090
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 513 : 구미세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '513' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '513', '구미세무서', '구미', to_date('19000101', 'yyyymmdd'), null, 2100
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 514 : 남대구세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '514' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '514', '남대구세무서', '남대구', to_date('19000101', 'yyyymmdd'), null, 2110
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 515 : 경산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '515' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '515', '경산세무서', '경산', to_date('19000101', 'yyyymmdd'), null, 2120
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 516 : 수성세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '516' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '516', '수성세무서', '수성', to_date('19000101', 'yyyymmdd'), null, 2130
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 602 : 중부산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '602' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '602', '중부산세무서', '중부산', to_date('19000101', 'yyyymmdd'), null, 2140
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 603 : 서부산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '603' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '603', '서부산세무서', '서부산', to_date('19000101', 'yyyymmdd'), null, 2150
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 605 : 부산진세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '605' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '605', '부산진세무서', '부산진', to_date('19000101', 'yyyymmdd'), null, 2160
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 606 : 북부산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '606' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '606', '북부산세무서', '북부산', to_date('19000101', 'yyyymmdd'), null, 2170
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 607 : 동래세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '607' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '607', '동래세무서', '동래', to_date('19000101', 'yyyymmdd'), null, 2180
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 608 : 마산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '608' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '608', '마산세무서', '마산', to_date('19000101', 'yyyymmdd'), null, 2190
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 609 : 창원세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '609' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '609', '창원세무서', '창원', to_date('19000101', 'yyyymmdd'), null, 2200
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 610 : 울산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '610' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '610', '울산세무서', '울산', to_date('19000101', 'yyyymmdd'), null, 2210
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 611 : 거창세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '611' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '611', '거창세무서', '거창', to_date('19000101', 'yyyymmdd'), null, 2220
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 612 : 통영세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '612' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '612', '통영세무서', '통영', to_date('19000101', 'yyyymmdd'), null, 2230
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 613 : 진주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '613' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '613', '진주세무서', '진주', to_date('19000101', 'yyyymmdd'), null, 2240
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 615 : 김해세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '615' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '615', '김해세무서', '김해', to_date('19000101', 'yyyymmdd'), null, 2250
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 616 : 제주세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '616' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '616', '제주세무서', '제주', to_date('19000101', 'yyyymmdd'), null, 2260
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 617 : 수영세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '617' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '617', '수영세무서', '수영', to_date('19000101', 'yyyymmdd'), null, 2270
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 620 : 동울산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '620' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '620', '동울산세무서', '동울산', to_date('19000101', 'yyyymmdd'), null, 2280
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 621 : 금정세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '621' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '621', '금정세무서', '금정', to_date('19000101', 'yyyymmdd'), null, 2290
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 623 : 해운대세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '623' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '623', '해운대세무서', '해운대', to_date('19000101', 'yyyymmdd'), null, 2300
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 624 : 양산세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '624' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '624', '양산세무서', '양산', to_date('19000101', 'yyyymmdd'), null, 2310
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- TAX_OFFICE_CD 625 : 부산강서세무서
merge into com_code cc
using (select 'TAX_OFFICE_CD' code_type, '625' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('TAX_OFFICE_CD', '625', '부산강서세무서', '부산강서', to_date('19000101', 'yyyymmdd'), null, 2320
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] REGION_CD
-- REGION_CD 01 : 서울특별시
merge into com_code cc
using (select 'REGION_CD' code_type, '01' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '01', '서울특별시', '서울', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 02 : 부산광역시
merge into com_code cc
using (select 'REGION_CD' code_type, '02' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '02', '부산광역시', '부산', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 03 : 대구광역시
merge into com_code cc
using (select 'REGION_CD' code_type, '03' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '03', '대구광역시', '대구', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 04 : 인천광역시
merge into com_code cc
using (select 'REGION_CD' code_type, '04' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '04', '인천광역시', '인천', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 05 : 전남광주통합특별시
merge into com_code cc
using (select 'REGION_CD' code_type, '05' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '05', '전남광주통합특별시', '전남광주', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 06 : 대전광역시
merge into com_code cc
using (select 'REGION_CD' code_type, '06' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '06', '대전광역시', '대전', to_date('19000101', 'yyyymmdd'), null, 1050
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 07 : 울산광역시
merge into com_code cc
using (select 'REGION_CD' code_type, '07' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '07', '울산광역시', '울산', to_date('19000101', 'yyyymmdd'), null, 1060
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 08 : 세종특별자치시
merge into com_code cc
using (select 'REGION_CD' code_type, '08' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '08', '세종특별자치시', '세종', to_date('19000101', 'yyyymmdd'), null, 1070
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 09 : 경기도
merge into com_code cc
using (select 'REGION_CD' code_type, '09' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '09', '경기도', '경기', to_date('19000101', 'yyyymmdd'), null, 1080
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 10 : 강원특별자치도
merge into com_code cc
using (select 'REGION_CD' code_type, '10' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '10', '강원특별자치도', '강원', to_date('19000101', 'yyyymmdd'), null, 1090
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 11 : 충청북도
merge into com_code cc
using (select 'REGION_CD' code_type, '11' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '11', '충청북도', '충북', to_date('19000101', 'yyyymmdd'), null, 1100
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 12 : 충청남도
merge into com_code cc
using (select 'REGION_CD' code_type, '12' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '12', '충청남도', '충남', to_date('19000101', 'yyyymmdd'), null, 1110
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 13 : 전북특별자치도
merge into com_code cc
using (select 'REGION_CD' code_type, '13' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '13', '전북특별자치도', '전북', to_date('19000101', 'yyyymmdd'), null, 1120
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 14 : 경상북도
merge into com_code cc
using (select 'REGION_CD' code_type, '14' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '14', '경상북도', '경북', to_date('19000101', 'yyyymmdd'), null, 1130
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 15 : 경상남도
merge into com_code cc
using (select 'REGION_CD' code_type, '15' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '15', '경상남도', '경남', to_date('19000101', 'yyyymmdd'), null, 1140
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REGION_CD 16 : 제주특별자치도
merge into com_code cc
using (select 'REGION_CD' code_type, '16' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REGION_CD', '16', '제주특별자치도', '제주', to_date('19000101', 'yyyymmdd'), null, 1150
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 요청관리 코드 (화면수정요청 COM13010M · 홈 화면수정사항요청 카드, 이 부분만 실행해도 됨)
--   REQ_TYPE_CD     : 요청유형 (SCR 화면수정, 이후 다른 요청 유형 추가)
--   REQ_STATUS_CD   : 요청상태 (1 접수 · 2 처리중 · 3 완료 · 4 반려, 홈 카드 색 besHomeSt1 ~ 4 와 같은 번호)
--   REQ_PRIORITY_CD : 우선순위 (H 높음 · M 보통 · L 낮음)
-- ------------------------------------------------------------------------------------------------

-- [코드유형]
-- REQ_TYPE_CD : 요청유형코드
merge into com_code_type cct
using (select 'REQ_TYPE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('REQ_TYPE_CD', '요청유형코드', '요청유형', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REQ_STATUS_CD : 요청상태코드
merge into com_code_type cct
using (select 'REQ_STATUS_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('REQ_STATUS_CD', '요청상태코드', '요청상태', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REQ_PRIORITY_CD : 요청우선순위코드
merge into com_code_type cct
using (select 'REQ_PRIORITY_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('REQ_PRIORITY_CD', '요청우선순위코드', '우선순위', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] REQ_TYPE_CD
-- REQ_TYPE_CD SCR : 화면수정
merge into com_code cc
using (select 'REQ_TYPE_CD' code_type, 'SCR' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REQ_TYPE_CD', 'SCR', '화면수정', '화면수정', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] REQ_STATUS_CD
-- REQ_STATUS_CD 1 : 접수
merge into com_code cc
using (select 'REQ_STATUS_CD' code_type, '1' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REQ_STATUS_CD', '1', '접수', '접수', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REQ_STATUS_CD 2 : 처리중
merge into com_code cc
using (select 'REQ_STATUS_CD' code_type, '2' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REQ_STATUS_CD', '2', '처리중', '처리중', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REQ_STATUS_CD 3 : 완료
merge into com_code cc
using (select 'REQ_STATUS_CD' code_type, '3' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REQ_STATUS_CD', '3', '완료', '완료', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REQ_STATUS_CD 4 : 반려
merge into com_code cc
using (select 'REQ_STATUS_CD' code_type, '4' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REQ_STATUS_CD', '4', '반려', '반려', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] REQ_PRIORITY_CD
-- REQ_PRIORITY_CD H : 높음
merge into com_code cc
using (select 'REQ_PRIORITY_CD' code_type, 'H' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REQ_PRIORITY_CD', 'H', '높음', '높음', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REQ_PRIORITY_CD M : 보통
merge into com_code cc
using (select 'REQ_PRIORITY_CD' code_type, 'M' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REQ_PRIORITY_CD', 'M', '보통', '보통', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- REQ_PRIORITY_CD L : 낮음
merge into com_code cc
using (select 'REQ_PRIORITY_CD' code_type, 'L' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REQ_PRIORITY_CD', 'L', '낮음', '낮음', to_date('19000101', 'yyyymmdd'), null, 1020

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 배치 코드유형 · 코드 5종 (배치설정 SYS13010M · 배치이력조회 SYS13020M, 이 부분만 실행해도 됨)
--   기존 REPEAT_TYPE_CD(반복주기)는 "한 번만" 이 없고 값이 달라 배치 전용 BATCH_SCHEDULE_CD 를 따로 둠
-- ------------------------------------------------------------------------------------------------
-- BATCH_TYPE_CD : 배치실행유형코드
merge into com_code_type cct
using (select 'BATCH_TYPE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_TYPE_CD', '배치실행유형코드', '배치실행유형', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_SCHEDULE_CD : 배치주기코드
merge into com_code_type cct
using (select 'BATCH_SCHEDULE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_SCHEDULE_CD', '배치주기코드', '배치주기', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_STATUS_CD : 배치실행상태코드
merge into com_code_type cct
using (select 'BATCH_STATUS_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_STATUS_CD', '배치실행상태코드', '배치상태', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_RUN_TYPE_CD : 배치실행구분코드
merge into com_code_type cct
using (select 'BATCH_RUN_TYPE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_RUN_TYPE_CD', '배치실행구분코드', '배치실행구분', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_MISFIRE_CD : 배치놓친실행처리코드
merge into com_code_type cct
using (select 'BATCH_MISFIRE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_MISFIRE_CD', '배치놓친실행처리코드', '놓친실행처리', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] BATCH_TYPE_CD
-- BATCH_TYPE_CD PROC : PL/SQL 프로시저
merge into com_code cc
using (select 'BATCH_TYPE_CD' code_type, 'PROC' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_TYPE_CD', 'PROC', 'PL/SQL 프로시저', 'PL/SQL', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_TYPE_CD JAVA : 자바
merge into com_code cc
using (select 'BATCH_TYPE_CD' code_type, 'JAVA' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_TYPE_CD', 'JAVA', '자바', '자바', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] BATCH_SCHEDULE_CD
-- BATCH_SCHEDULE_CD ONCE : 한 번만
merge into com_code cc
using (select 'BATCH_SCHEDULE_CD' code_type, 'ONCE' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_SCHEDULE_CD', 'ONCE', '한 번만', '한 번만', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_SCHEDULE_CD MINUTE : N분마다
merge into com_code cc
using (select 'BATCH_SCHEDULE_CD' code_type, 'MINUTE' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_SCHEDULE_CD', 'MINUTE', 'N분마다', 'N분', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_SCHEDULE_CD HOUR : N시간마다
merge into com_code cc
using (select 'BATCH_SCHEDULE_CD' code_type, 'HOUR' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_SCHEDULE_CD', 'HOUR', 'N시간마다', 'N시간', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_SCHEDULE_CD DAILY : 매일
merge into com_code cc
using (select 'BATCH_SCHEDULE_CD' code_type, 'DAILY' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_SCHEDULE_CD', 'DAILY', '매일', '매일', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_SCHEDULE_CD WEEKLY : 매주
merge into com_code cc
using (select 'BATCH_SCHEDULE_CD' code_type, 'WEEKLY' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_SCHEDULE_CD', 'WEEKLY', '매주', '매주', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_SCHEDULE_CD MONTHLY : 매월
merge into com_code cc
using (select 'BATCH_SCHEDULE_CD' code_type, 'MONTHLY' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_SCHEDULE_CD', 'MONTHLY', '매월', '매월', to_date('19000101', 'yyyymmdd'), null, 1050
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] BATCH_STATUS_CD
-- BATCH_STATUS_CD R : 실행중
merge into com_code cc
using (select 'BATCH_STATUS_CD' code_type, 'R' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_STATUS_CD', 'R', '실행중', '실행중', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_STATUS_CD S : 성공
merge into com_code cc
using (select 'BATCH_STATUS_CD' code_type, 'S' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_STATUS_CD', 'S', '성공', '성공', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_STATUS_CD F : 실패
merge into com_code cc
using (select 'BATCH_STATUS_CD' code_type, 'F' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_STATUS_CD', 'F', '실패', '실패', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_STATUS_CD K : 건너뜀
merge into com_code cc
using (select 'BATCH_STATUS_CD' code_type, 'K' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_STATUS_CD', 'K', '건너뜀', '건너뜀', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] BATCH_RUN_TYPE_CD
-- BATCH_RUN_TYPE_CD SCHEDULE : 스케줄
merge into com_code cc
using (select 'BATCH_RUN_TYPE_CD' code_type, 'SCHEDULE' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_RUN_TYPE_CD', 'SCHEDULE', '스케줄', '스케줄', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_RUN_TYPE_CD MANUAL : 수동
merge into com_code cc
using (select 'BATCH_RUN_TYPE_CD' code_type, 'MANUAL' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_RUN_TYPE_CD', 'MANUAL', '수동', '수동', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_RUN_TYPE_CD MISFIRE : 놓친 실행
merge into com_code cc
using (select 'BATCH_RUN_TYPE_CD' code_type, 'MISFIRE' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_RUN_TYPE_CD', 'MISFIRE', '놓친 실행', '놓친 실행', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] BATCH_MISFIRE_CD
-- BATCH_MISFIRE_CD RUN : 재시작 후 1회 실행
merge into com_code cc
using (select 'BATCH_MISFIRE_CD' code_type, 'RUN' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_MISFIRE_CD', 'RUN', '재시작 후 1회 실행', '1회 실행', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_MISFIRE_CD SKIP : 건너뛰기
merge into com_code cc
using (select 'BATCH_MISFIRE_CD' code_type, 'SKIP' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_MISFIRE_CD', 'SKIP', '건너뛰기', '건너뛰기', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 휴무일구분 코드 (휴무일등록 COM10020M, 이 부분만 실행해도 됨)
--   LEGAL · SUBST · TEMP : 법정 · 대체 · 임시공휴일 (직접 등록), ANNUAL 연차 (행추가 기본값), FOUNDING · ETC : [n년 휴무일 불러오기] 대상
--   2026.12.15 : 법정공휴일 기준 데이터(com_legal_holiday) · [법정공휴일 불러오기] 삭제
--   2026.12.09 : 회사휴무(COMPANY) 삭제, 연차(ANNUAL) · 창립기념일(FOUNDING) 추가 (com_holiday 를 만든 뒤 실행)
-- ------------------------------------------------------------------------------------------------
-- HOLIDAY_TYPE_CD : 휴무일구분코드
merge into com_code_type cct
using (select 'HOLIDAY_TYPE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('HOLIDAY_TYPE_CD', '휴무일구분코드', '휴무일구분', to_date('19000101', 'yyyymmdd'), null, 'S', null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] HOLIDAY_TYPE_CD
-- HOLIDAY_TYPE_CD LEGAL : 법정공휴일
merge into com_code cc
using (select 'HOLIDAY_TYPE_CD' code_type, 'LEGAL' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '법정공휴일'
      ,cc.code_nm_s   = '법정'
      ,cc.sort_order  = 1000
      ,cc.remark      = '신정 · 설날 · 삼일절 · 어린이날 등'
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HOLIDAY_TYPE_CD', 'LEGAL', '법정공휴일', '법정', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'신정 · 설날 · 삼일절 · 어린이날 등', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HOLIDAY_TYPE_CD SUBST : 대체공휴일
merge into com_code cc
using (select 'HOLIDAY_TYPE_CD' code_type, 'SUBST' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '대체공휴일'
      ,cc.code_nm_s   = '대체'
      ,cc.sort_order  = 1010
      ,cc.remark      = null
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HOLIDAY_TYPE_CD', 'SUBST', '대체공휴일', '대체', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HOLIDAY_TYPE_CD TEMP : 임시공휴일
merge into com_code cc
using (select 'HOLIDAY_TYPE_CD' code_type, 'TEMP' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '임시공휴일'
      ,cc.code_nm_s   = '임시'
      ,cc.sort_order  = 1020
      ,cc.remark      = '선거일 · 정부 지정 임시공휴일'
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HOLIDAY_TYPE_CD', 'TEMP', '임시공휴일', '임시', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'선거일 · 정부 지정 임시공휴일', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HOLIDAY_TYPE_CD ANNUAL : 연차
merge into com_code cc
using (select 'HOLIDAY_TYPE_CD' code_type, 'ANNUAL' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '연차'
      ,cc.code_nm_s   = '연차'
      ,cc.sort_order  = 1030
      ,cc.remark      = '회사 지정 전사 연차일 (휴무일 행추가 기본값)'
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HOLIDAY_TYPE_CD', 'ANNUAL', '연차', '연차', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'회사 지정 전사 연차일 (휴무일 행추가 기본값)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HOLIDAY_TYPE_CD FOUNDING : 창립기념일
merge into com_code cc
using (select 'HOLIDAY_TYPE_CD' code_type, 'FOUNDING' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '창립기념일'
      ,cc.code_nm_s   = '창립'
      ,cc.sort_order  = 1040
      ,cc.remark      = '작년 휴무일 복사 대상'
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HOLIDAY_TYPE_CD', 'FOUNDING', '창립기념일', '창립', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'작년 휴무일 복사 대상', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HOLIDAY_TYPE_CD ETC : 기타
merge into com_code cc
using (select 'HOLIDAY_TYPE_CD' code_type, 'ETC' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '기타'
      ,cc.code_nm_s   = '기타'
      ,cc.sort_order  = 1050
      ,cc.remark      = '작년 휴무일 복사 대상'
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HOLIDAY_TYPE_CD', 'ETC', '기타', '기타', to_date('19000101', 'yyyymmdd'), null, 1050
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'작년 휴무일 복사 대상', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [변경] 2026.12.09 회사휴무(COMPANY) 삭제 → 연차(ANNUAL) · 창립기념일(FOUNDING) 추가
--   이미 저장된 회사휴무 휴무일은 연차로 바꾼 뒤 코드 삭제 (여러 번 실행해도 같은 결과)
update com_holiday
   set holiday_type_cd = 'ANNUAL'
      ,update_date     = sysdate
      ,update_by       = 'ADMIN'
 where holiday_type_cd = 'COMPANY'
;

delete from com_code
 where code_type = 'HOLIDAY_TYPE_CD'
   and code      = 'COMPANY'
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 배치 실행 중지 · 기간 정지 · 재기동 · 놓친 실행 모두 소급 (배치설정 SYS13010M, 이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------
-- BATCH_STATUS_CD X : 정지
merge into com_code cc
using (select 'BATCH_STATUS_CD' code_type, 'X' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '정지'
      ,cc.code_nm_s   = '정지'
      ,cc.sort_order  = 1040
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_STATUS_CD', 'X', '정지', '정지', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'실행 중지 · 기간 정지 (이력 주황)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_STATUS_CD Z : 재기동
merge into com_code cc
using (select 'BATCH_STATUS_CD' code_type, 'Z' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '재기동'
      ,cc.code_nm_s   = '재기동'
      ,cc.sort_order  = 1050
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_STATUS_CD', 'Z', '재기동', '재기동', to_date('19000101', 'yyyymmdd'), null, 1050
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'기간 정지 해제 (이력 파랑)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_RUN_TYPE_CD PAUSE : 기간 정지
merge into com_code cc
using (select 'BATCH_RUN_TYPE_CD' code_type, 'PAUSE' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '기간 정지'
      ,cc.code_nm_s   = '기간 정지'
      ,cc.sort_order  = 1030
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_RUN_TYPE_CD', 'PAUSE', '기간 정지', '기간 정지', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_RUN_TYPE_CD RESUME : 재기동
merge into com_code cc
using (select 'BATCH_RUN_TYPE_CD' code_type, 'RESUME' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '재기동'
      ,cc.code_nm_s   = '재기동'
      ,cc.sort_order  = 1040
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_RUN_TYPE_CD', 'RESUME', '재기동', '재기동', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_MISFIRE_CD RUN : 마지막 1회 실행
merge into com_code cc
using (select 'BATCH_MISFIRE_CD' code_type, 'RUN' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '마지막 1회 실행'
      ,cc.code_nm_s   = '1회 실행'
      ,cc.sort_order  = 1000
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_MISFIRE_CD', 'RUN', '마지막 1회 실행', '1회 실행', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'서버가 꺼졌거나 기간 정지 동안 지난 회차 중 마지막 1회만 실행', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_MISFIRE_CD ALL : 모두 소급 실행 (최대 100회)
merge into com_code cc
using (select 'BATCH_MISFIRE_CD' code_type, 'ALL' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '모두 소급 실행 (최대 100회)'
      ,cc.code_nm_s   = '모두 소급'
      ,cc.sort_order  = 1010
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_MISFIRE_CD', 'ALL', '모두 소급 실행 (최대 100회)', '모두 소급', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'지난 회차를 오래된 순서대로 모두 실행 (프로파일 BATCH_CATCHUP_MAX, 기본 100회)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BATCH_MISFIRE_CD SKIP : 건너뛰기
merge into com_code cc
using (select 'BATCH_MISFIRE_CD' code_type, 'SKIP' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '건너뛰기'
      ,cc.code_nm_s   = '건너뛰기'
      ,cc.sort_order  = 1020
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BATCH_MISFIRE_CD', 'SKIP', '건너뛰기', '건너뛰기', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'지난 회차는 실행하지 않고 다음 회차부터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 업무구분코드 BIZ_CD (이 부분만 실행해도 됨)
--   프로그램 · 메뉴 · 소스 폴더 · DB 계정의 앞 세 글자 (SYS 시스템관리 · COM 공통관리 · HRM 인사관리)
--   속성 : attr_chr1 최상위 메뉴코드 (com_menu.child_menu_cd) · attr_chr2 소스 폴더 (bes-ui · sqlmap · java) · attr_chr3 DB 계정
--   새 업무가 생기면 코드등록 화면에서 BIZ_CD 에 행 추가 (정렬순서 10 단위)
-- ------------------------------------------------------------------------------------------------

-- [코드유형]
-- BIZ_CD : 업무구분코드
merge into com_code_type cct
using (select 'BIZ_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('BIZ_CD', '업무구분코드', '업무구분', to_date('19000101', 'yyyymmdd'), null, 'S', '프로그램 · 메뉴 · 소스 폴더 · DB 계정 앞 세 글자 (attr_chr1 최상위 메뉴코드, attr_chr2 소스 폴더, attr_chr3 DB 계정)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] BIZ_CD
-- BIZ_CD SYS : 시스템관리
merge into com_code cc
using (select 'BIZ_CD' code_type, 'SYS' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BIZ_CD', 'SYS', '시스템관리', '시스템', to_date('19000101', 'yyyymmdd'), null, 1000
      ,'SYS_TOP', 'sys', 'bsys', null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BIZ_CD COM : 공통관리
merge into com_code cc
using (select 'BIZ_CD' code_type, 'COM' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BIZ_CD', 'COM', '공통관리', '공통', to_date('19000101', 'yyyymmdd'), null, 1010
      ,'COM_TOP', 'com', 'bcom', null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- BIZ_CD HRM : 인사관리
merge into com_code cc
using (select 'BIZ_CD' code_type, 'HRM' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('BIZ_CD', 'HRM', '인사관리', '인사', to_date('19000101', 'yyyymmdd'), null, 1020
      ,'HRM_TOP', 'hrm', 'bhrm', null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 알림시점코드 NOTI_TIME_CD (업무담당자등록 COM13020M 알림 설정, 이 부분만 실행해도 됨)
--   요청 알림을 언제 보낼지 : 즉시 · 시간 · 분 · 초 (저장 : 단위 + 숫자, 화면은 즉시 / 시간 지정(시간 · 분 · 초) → SEC + 총 초)
--   속성 : attr_num1 초 환산 (즉시 0 · 시간 3600 · 분 60 · 초 1) → 보내기까지 초 = 숫자 x attr_num1
--   단위를 늘리려면 코드등록 화면에서 NOTI_TIME_CD 에 행 추가 (attr_num1 초 환산 필수, 정렬순서 10 단위)
-- ------------------------------------------------------------------------------------------------

-- [코드유형]
-- NOTI_TIME_CD : 알림시점코드
merge into com_code_type cct
using (select 'NOTI_TIME_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('NOTI_TIME_CD', '알림시점코드', '알림시점', to_date('19000101', 'yyyymmdd'), null, 'S', '요청 알림 시점 단위 (attr_num1 초 환산 : 즉시 0 · 시간 3600 · 분 60 · 초 1)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] NOTI_TIME_CD
-- NOTI_TIME_CD IMM : 즉시
merge into com_code cc
using (select 'NOTI_TIME_CD' code_type, 'IMM' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('NOTI_TIME_CD', 'IMM', '즉시', '즉시', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,0, null, null, null, null
      ,null, null, null, null, null
      ,'등록하자마자 보냄 (숫자 없음)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- NOTI_TIME_CD HOUR : 시간
merge into com_code cc
using (select 'NOTI_TIME_CD' code_type, 'HOUR' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('NOTI_TIME_CD', 'HOUR', '시간', '시간', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,3600, null, null, null, null
      ,null, null, null, null, null
      ,'N시간 뒤', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- NOTI_TIME_CD MIN : 분
merge into com_code cc
using (select 'NOTI_TIME_CD' code_type, 'MIN' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('NOTI_TIME_CD', 'MIN', '분', '분', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,60, null, null, null, null
      ,null, null, null, null, null
      ,'N분 뒤', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- NOTI_TIME_CD SEC : 초
merge into com_code cc
using (select 'NOTI_TIME_CD' code_type, 'SEC' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('NOTI_TIME_CD', 'SEC', '초', '초', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,1, null, null, null, null
      ,null, null, null, null, null
      ,'N초 뒤', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 REQ_STATUS_CD 5 확인완료 : 요청자가 완료 결과를 [확인 완료] (화면수정요청 COM13010M, 이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------
merge into com_code cc
using (select 'REQ_STATUS_CD' code_type, '5' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '확인완료'
      ,cc.code_nm_s   = '확인완료'
      ,cc.sort_order  = 1040
      ,cc.remark      = '요청자가 완료 결과 확인 ([확인 완료]), [재요청] 은 처리중(2) 으로'
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('REQ_STATUS_CD', '5', '확인완료', '확인완료', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'요청자가 완료 결과 확인 ([확인 완료]), [재요청] 은 처리중(2) 으로', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 전자결재 : 결재상태 APPR_STATUS_CD · 결재결과 APPR_RESULT_CD (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------
-- [코드유형] APPR_STATUS_CD
merge into com_code_type cct
using (select 'APPR_STATUS_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('APPR_STATUS_CD', '결재상태코드', '결재상태', to_date('19000101', 'yyyymmdd'), null, 'S', '전자결재 문서 상태 (결재상신 COM14020M · 결재함 COM14030M)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] APPR_STATUS_CD
-- APPR_STATUS_CD TMP : 임시저장
merge into com_code cc
using (select 'APPR_STATUS_CD' code_type, 'TMP' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_STATUS_CD', 'TMP', '임시저장', '임시저장', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'작성 중 (작성자만 보임, 고치기 · 삭제 가능)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_STATUS_CD ING : 진행중
merge into com_code cc
using (select 'APPR_STATUS_CD' code_type, 'ING' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_STATUS_CD', 'ING', '진행중', '진행중', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'상신 후 결재 중 (다음 결재자 차례)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_STATUS_CD DONE : 완료
merge into com_code cc
using (select 'APPR_STATUS_CD' code_type, 'DONE' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_STATUS_CD', 'DONE', '완료', '완료', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'마지막 결재자 승인', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_STATUS_CD REJ : 반려
merge into com_code cc
using (select 'APPR_STATUS_CD' code_type, 'REJ' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_STATUS_CD', 'REJ', '반려', '반려', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'결재자가 반려 (작성자가 고쳐서 다시 상신 가능)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_STATUS_CD RET : 회수
merge into com_code cc
using (select 'APPR_STATUS_CD' code_type, 'RET' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_STATUS_CD', 'RET', '회수', '회수', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'작성자가 회수 (아무도 결재하기 전, 고쳐서 다시 상신 가능)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드유형] APPR_RESULT_CD
merge into com_code_type cct
using (select 'APPR_RESULT_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('APPR_RESULT_CD', '결재결과코드', '결재결과', to_date('19000101', 'yyyymmdd'), null, 'S', '전자결재 결재선 칸 결과 (차례 전이면 빈 값)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] APPR_RESULT_CD
-- APPR_RESULT_CD SUBMIT : 상신
merge into com_code cc
using (select 'APPR_RESULT_CD' code_type, 'SUBMIT' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_RESULT_CD', 'SUBMIT', '상신', '상신', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'1번 작성자 칸 (상신함)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_RESULT_CD WAIT : 대기
merge into com_code cc
using (select 'APPR_RESULT_CD' code_type, 'WAIT' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_RESULT_CD', 'WAIT', '대기', '대기', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'지금 결재할 차례', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_RESULT_CD APPR : 승인
merge into com_code cc
using (select 'APPR_RESULT_CD' code_type, 'APPR' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_RESULT_CD', 'APPR', '승인', '승인', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'승인함', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_RESULT_CD REJ : 반려
merge into com_code cc
using (select 'APPR_RESULT_CD' code_type, 'REJ' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_RESULT_CD', 'REJ', '반려', '반려', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'반려함', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [변경] 2026.12.11 (이 부분만 실행)
--   1) BATCH_TYPE_CD PROC 이름 : PL/SQL 프로시저 → PL/SQL (배치설정 실행유형)
--   2) HOLIDAY_TYPE_CD ANNUAL(연차) 사용 종료 : 휴무일등록은 법인 휴무 관리 목적 (개인 연차 아님)
--      · 이미 등록된 연차 휴무일은 기타(ETC)로 바꿈
-- ------------------------------------------------------------------------------------------------
update com_code cc
   set cc.code_nm     = 'PL/SQL'
      ,cc.code_nm_s   = 'PL/SQL'
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
 where cc.code_type = 'BATCH_TYPE_CD'
   and cc.code      = 'PROC'
;

update com_code cc
   set cc.end_date    = to_date('20261210', 'yyyymmdd')
      ,cc.remark      = '2026.12.11 사용 종료 (법인 휴무 관리 목적, 개인 연차 아님)'
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
 where cc.code_type = 'HOLIDAY_TYPE_CD'
   and cc.code      = 'ANNUAL'
;

update com_holiday ch
   set ch.holiday_type_cd = 'ETC'
      ,ch.update_date     = sysdate
      ,ch.update_by       = 'ADMIN'
 where ch.holiday_type_cd = 'ANNUAL'
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.11 전자결재 : 결재선 직급 APPR_LINE_POS (이 부분만 실행해도 됨)
--   결재상신(COM14020M) [결재선 · 첨부] 에 이 순서(정렬순서)대로 나오고, 체크한 직급만 결재선이 됨 (1번 작성 = 본인은 항상)
--   속성1(attr_chr1) Y : 새 문서에서 처음부터 체크, 직급을 더 넣거나 순서 · 이름을 바꾸려면 공통코드 화면에서
--   이름(code_nm)이 결재선 칸 이름으로 저장됨 (이미 상신한 문서는 그대로)
-- ------------------------------------------------------------------------------------------------
-- [코드유형] APPR_LINE_POS
merge into com_code_type cct
using (select 'APPR_LINE_POS' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('APPR_LINE_POS', '결재선직급코드', '결재선직급', to_date('19000101', 'yyyymmdd'), null, 'U', '전자결재 결재상신에서 체크하는 결재선 (정렬순서 = 결재 순서, 속성1 Y = 처음부터 체크)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] APPR_LINE_POS
-- APPR_LINE_POS TEAM : 팀장
merge into com_code cc
using (select 'APPR_LINE_POS' code_type, 'TEAM' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_LINE_POS', 'TEAM', '팀장', '팀장', to_date('19000101', 'yyyymmdd'), null, 1000
      ,'Y', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'처음부터 체크', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_LINE_POS DEPT : 부서장
merge into com_code cc
using (select 'APPR_LINE_POS' code_type, 'DEPT' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_LINE_POS', 'DEPT', '부서장', '부서장', to_date('19000101', 'yyyymmdd'), null, 1010
      ,'N', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_LINE_POS DIV : 본부장
merge into com_code cc
using (select 'APPR_LINE_POS' code_type, 'DIV' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_LINE_POS', 'DIV', '본부장', '본부장', to_date('19000101', 'yyyymmdd'), null, 1020
      ,'N', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_LINE_POS EXEC : 임원
merge into com_code cc
using (select 'APPR_LINE_POS' code_type, 'EXEC' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_LINE_POS', 'EXEC', '임원', '임원', to_date('19000101', 'yyyymmdd'), null, 1030
      ,'N', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'이사 · 상무 · 전무', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- APPR_LINE_POS CEO : 대표이사
merge into com_code cc
using (select 'APPR_LINE_POS' code_type, 'CEO' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_LINE_POS', 'CEO', '대표이사', '대표이사', to_date('19000101', 'yyyymmdd'), null, 1040
      ,'N', null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.14 전자결재 : 결재선 직급 생성유형 · 설명, 결재결과 SKIP 전결 (이 부분만 실행해도 됨)
--   (오전에 넣었던 관리팀담당 · 관리팀장은 조직도 직책에 없어 뺌 → 아래 [변경] 2026.12.14 오후 블록)
--   결재양식(COM14010M) 목록에 이 직급들이 체크 칸으로 나옴 (직급을 추가하면 칸도 자동으로 늘어남)
--   속성1(attr_chr1) Y : 결재양식 [신규] 때 처음부터 체크
--   SKIP 전결 : 전결 직급보다 위 칸 (결재하지 않음, 결재칸에 "전결")
--   APPR_LINE_POS 생성유형 : 시스템(S) → 사용자(U) (코드등록 화면에서 고칠 수 있게)
-- ------------------------------------------------------------------------------------------------
-- 코드유형 : 사용자(U) 생성유형으로 (코드등록 화면에서 직급 추가 · 이름 · 정렬순서를 바꿀 수 있게, 시스템(S)은 수정 · 삭제 불가)
--   APPR_STATUS_CD · APPR_RESULT_CD 는 프로그램이 코드 값을 쓰므로 시스템(S) 그대로
update com_code_type cct
   set cct.create_type_cd = 'U'
      ,cct.remark      = '전자결재 결재선 직급 : 결재양식에서 양식별로 체크 (정렬순서 = 결재 순서, 속성1 Y = 새 양식에 처음부터 체크)'
      ,cct.update_date = sysdate
      ,cct.update_by   = 'ADMIN'
 where cct.code_type = 'APPR_LINE_POS'
;

-- [코드] APPR_RESULT_CD 추가
-- APPR_RESULT_CD SKIP : 전결
merge into com_code cc
using (select 'APPR_RESULT_CD' code_type, 'SKIP' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('APPR_RESULT_CD', 'SKIP', '전결', '전결', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'전결 직급보다 위 칸 (결재하지 않음)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (5건, 결재 순서대로)
select cc.code, cc.code_nm, cc.sort_order, cc.attr_chr1
  from com_code cc
 where cc.code_type = 'APPR_LINE_POS'
 order by cc.sort_order;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.14 인사 : 직급 HRM_POS_CD · 직책 HRM_DUTY_CD · 재직상태 HRM_EMP_STATUS_CD (조직도등록 HRM11040M, 이 부분만 실행해도 됨)
--   직책 코드는 결재선 직급(APPR_LINE_POS : TEAM · DEPT · DIV · EXEC · CEO)과 같게 → 결재선 자동 지정에 사용 예정
-- ------------------------------------------------------------------------------------------------
-- [코드유형] HRM_POS_CD
merge into com_code_type cct
using (select 'HRM_POS_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', '직급코드', '직급', to_date('19000101', 'yyyymmdd'), null, 'S', '사원 직급 (조직도등록 HRM11040M · 인사정보등록, 직급등록 화면 개발 전 공통코드로 사용)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- HRM_POS_CD P10 : 사원
merge into com_code cc
using (select 'HRM_POS_CD' code_type, 'P10' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', 'P10', '사원', '사원', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_POS_CD P20 : 대리
merge into com_code cc
using (select 'HRM_POS_CD' code_type, 'P20' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', 'P20', '대리', '대리', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_POS_CD P30 : 과장
merge into com_code cc
using (select 'HRM_POS_CD' code_type, 'P30' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', 'P30', '과장', '과장', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_POS_CD P40 : 차장
merge into com_code cc
using (select 'HRM_POS_CD' code_type, 'P40' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', 'P40', '차장', '차장', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_POS_CD P50 : 부장
merge into com_code cc
using (select 'HRM_POS_CD' code_type, 'P50' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', 'P50', '부장', '부장', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_POS_CD P60 : 이사
merge into com_code cc
using (select 'HRM_POS_CD' code_type, 'P60' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', 'P60', '이사', '이사', to_date('19000101', 'yyyymmdd'), null, 1050
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_POS_CD P70 : 상무
merge into com_code cc
using (select 'HRM_POS_CD' code_type, 'P70' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', 'P70', '상무', '상무', to_date('19000101', 'yyyymmdd'), null, 1060
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_POS_CD P80 : 전무
merge into com_code cc
using (select 'HRM_POS_CD' code_type, 'P80' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', 'P80', '전무', '전무', to_date('19000101', 'yyyymmdd'), null, 1070
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_POS_CD P90 : 대표이사
merge into com_code cc
using (select 'HRM_POS_CD' code_type, 'P90' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_POS_CD', 'P90', '대표이사', '대표이사', to_date('19000101', 'yyyymmdd'), null, 1080
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드유형] HRM_DUTY_CD
merge into com_code_type cct
using (select 'HRM_DUTY_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('HRM_DUTY_CD', '직책코드', '직책', to_date('19000101', 'yyyymmdd'), null, 'S', '사원 직책 (결재선 직급 APPR_LINE_POS 와 같은 코드 + 팀원 MEMBER)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- HRM_DUTY_CD MEMBER : 팀원
merge into com_code cc
using (select 'HRM_DUTY_CD' code_type, 'MEMBER' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_DUTY_CD', 'MEMBER', '팀원', '팀원', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_DUTY_CD TEAM : 팀장
merge into com_code cc
using (select 'HRM_DUTY_CD' code_type, 'TEAM' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_DUTY_CD', 'TEAM', '팀장', '팀장', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_DUTY_CD DEPT : 부서장
merge into com_code cc
using (select 'HRM_DUTY_CD' code_type, 'DEPT' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_DUTY_CD', 'DEPT', '부서장', '부서장', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_DUTY_CD DIV : 본부장
merge into com_code cc
using (select 'HRM_DUTY_CD' code_type, 'DIV' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_DUTY_CD', 'DIV', '본부장', '본부장', to_date('19000101', 'yyyymmdd'), null, 1030
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_DUTY_CD EXEC : 임원
merge into com_code cc
using (select 'HRM_DUTY_CD' code_type, 'EXEC' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_DUTY_CD', 'EXEC', '임원', '임원', to_date('19000101', 'yyyymmdd'), null, 1040
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_DUTY_CD CEO : 대표이사
merge into com_code cc
using (select 'HRM_DUTY_CD' code_type, 'CEO' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_DUTY_CD', 'CEO', '대표이사', '대표이사', to_date('19000101', 'yyyymmdd'), null, 1050
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드유형] HRM_EMP_STATUS_CD
merge into com_code_type cct
using (select 'HRM_EMP_STATUS_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('HRM_EMP_STATUS_CD', '재직상태코드', '재직상태', to_date('19000101', 'yyyymmdd'), null, 'S', '사원 재직 상태 (퇴직은 조직도에서 기본 숨김)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- HRM_EMP_STATUS_CD WORK : 재직
merge into com_code cc
using (select 'HRM_EMP_STATUS_CD' code_type, 'WORK' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_EMP_STATUS_CD', 'WORK', '재직', '재직', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_EMP_STATUS_CD LEAVE : 휴직
merge into com_code cc
using (select 'HRM_EMP_STATUS_CD' code_type, 'LEAVE' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_EMP_STATUS_CD', 'LEAVE', '휴직', '휴직', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_EMP_STATUS_CD RETIRE : 퇴직
merge into com_code cc
using (select 'HRM_EMP_STATUS_CD' code_type, 'RETIRE' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_EMP_STATUS_CD', 'RETIRE', '퇴직', '퇴직', to_date('19000101', 'yyyymmdd'), null, 1020
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인
select cc.code_type, cc.code, cc.code_nm, cc.sort_order from com_code cc where cc.code_type in ('HRM_POS_CD', 'HRM_DUTY_CD', 'HRM_EMP_STATUS_CD') order by cc.code_type, cc.sort_order;


-- ------------------------------------------------------------------------------------------------
-- [변경] 2026.12.14 오후 전자결재 : 결재선 직급 = 조직도 직책 (이 부분만 실행해도 됨)
--   결재선 직급(APPR_LINE_POS)은 조직도 직책(HRM_DUTY_CD)과 같은 코드 (팀원 MEMBER 제외)
--     → 결재상신에서 작성자 부서부터 위로 올라가며 그 직책인 사원을 결재자로 자동 지정
--   순서 (정렬순서 = 결재 순서) : 팀장 TEAM 1000 → 부서장 DEPT 1010 → 본부장 DIV 1020 → 임원 EXEC 1030 → 대표이사 CEO 1040
--   오전에 넣은 관리팀담당 MGMT_STAFF · 관리팀장 MGMT_LEAD 삭제 (조직도 직책에 없음), 결재양식에 체크한 것도 뺌
--   직책을 추가하면 HRM_DUTY_CD 와 APPR_LINE_POS 에 같은 코드로 같이 넣어야 결재자를 찾음
-- ------------------------------------------------------------------------------------------------
delete from com_code cc
 where cc.code_type = 'APPR_LINE_POS'
   and cc.code in ('MGMT_STAFF', 'MGMT_LEAD')
;

update com_code cc
   set cc.sort_order  = decode(cc.code, 'TEAM', 1000, 'DEPT', 1010, 'DIV', 1020, 'EXEC', 1030, 'CEO', 1040)
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
 where cc.code_type = 'APPR_LINE_POS'
   and cc.code in ('TEAM', 'DEPT', 'DIV', 'EXEC', 'CEO')
;

update com_code_type cct
   set cct.remark      = '전자결재 결재선 직급 = 조직도 직책 HRM_DUTY_CD (팀원 제외) : 결재양식에서 양식별로 체크, 결재상신에서 조직도로 결재자 자동 (정렬순서 = 결재 순서, 속성1 Y = 새 양식에 처음부터 체크)'
      ,cct.update_date = sysdate
      ,cct.update_by   = 'ADMIN'
 where cct.code_type = 'APPR_LINE_POS'
;

-- 결재양식 : 관리팀 직급 체크 · 전결 빼기 (com_appr_form 컬럼은 160.com_appr_form.pdc [변경] 2026.12.14 먼저 실행)
update com_appr_form caf
   set caf.appr_pos_list = nvl(trim(both ',' from replace(replace(',' || caf.appr_pos_list || ',', ',MGMT_STAFF,', ','), ',MGMT_LEAD,', ',')), 'TEAM')
      ,caf.final_pos_cd  = case when caf.final_pos_cd in ('MGMT_STAFF', 'MGMT_LEAD') then null else caf.final_pos_cd end
      ,caf.update_date   = sysdate
      ,caf.update_by     = 'ADMIN'
 where caf.appr_pos_list like '%MGMT_%'
    or caf.final_pos_cd in ('MGMT_STAFF', 'MGMT_LEAD')
;

commit;

-- 확인 : 결재선 직급 5건 · 조직도 직책 (같은 코드가 나란히 나와야 함)
select ap.code, ap.code_nm, ap.sort_order, du.code as duty_cd, du.code_nm as duty_nm
  from com_code ap
  left outer join com_code du
    on du.code_type = 'HRM_DUTY_CD'
   and du.code      = ap.code
 where ap.code_type = 'APPR_LINE_POS'
 order by ap.sort_order;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.15 고용구분 코드 (직급등록 HRM12010M 직급분류, 이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------
-- [코드유형] HRM_EMP_TYPE_CD
merge into com_code_type cct
using (select 'HRM_EMP_TYPE_CD' code_type from dual) src
   on (cct.code_type = src.code_type)
when not matched then insert
      (code_type, code_type_nm, code_type_nm_s, start_date, end_date, create_type_cd, remark, create_date, create_by, update_date, update_by)
values
      ('HRM_EMP_TYPE_CD', '고용구분코드', '고용구분', to_date('19000101', 'yyyymmdd'), null, 'S', '직급분류(hrm_grade) 고용구분 : 승진심사 · 평가 기준', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [코드] HRM_EMP_TYPE_CD
-- HRM_EMP_TYPE_CD REGULAR : 정규직
merge into com_code cc
using (select 'HRM_EMP_TYPE_CD' code_type, 'REGULAR' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '정규직'
      ,cc.code_nm_s   = '정규'
      ,cc.sort_order  = 1000
      ,cc.remark      = null
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_EMP_TYPE_CD', 'REGULAR', '정규직', '정규', to_date('19000101', 'yyyymmdd'), null, 1000
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- HRM_EMP_TYPE_CD NONREG : 비정규직
merge into com_code cc
using (select 'HRM_EMP_TYPE_CD' code_type, 'NONREG' code from dual) src
   on (cc.code_type = src.code_type and cc.code = src.code)
when matched then update set
       cc.code_nm     = '비정규직'
      ,cc.code_nm_s   = '비정규'
      ,cc.sort_order  = 1010
      ,cc.remark      = '계약직 · 파견 · 인턴 등'
      ,cc.update_date = sysdate
      ,cc.update_by   = 'ADMIN'
when not matched then insert
      (code_type, code, code_nm, code_nm_s, start_date, end_date, sort_order
      ,attr_chr1, attr_chr2, attr_chr3, attr_chr4, attr_chr5
      ,attr_num1, attr_num2, attr_num3, attr_num4, attr_num5
      ,attr_date1, attr_date2, attr_date3, attr_date4, attr_date5
      ,remark, create_date, create_by, update_date, update_by)
values
      ('HRM_EMP_TYPE_CD', 'NONREG', '비정규직', '비정규', to_date('19000101', 'yyyymmdd'), null, 1010
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,null, null, null, null, null
      ,'계약직 · 파견 · 인턴 등', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (2건)
select cc.code, cc.code_nm, cc.sort_order from com_code cc where cc.code_type = 'HRM_EMP_TYPE_CD' order by cc.sort_order;
