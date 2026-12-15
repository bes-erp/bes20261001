-- 데이터 조회
select sm.*
      ,sm.rowid
  from sys_message sm
 where 1=1
 order by sm.message_num
;


-- ------------------------------------------------------------------------------------------------
-- 데이터 등록 (메시지 등록.xlsx 기준, 반복 실행 가능)
--   메시지번호 : {분류}-{유형}-{순번}
--     분류 : NM 화면(Nexacro) 메시지, JM 서버(Java) 메시지
--     유형 : ALT 알림(A), CNF 확인(C), INF 정보(I), WRN 경고(W), ERR 오류(E)
--     순번 : 10000 부터 10 단위 증가 (JM-ALT-10041 은 화면 자동 채번으로 생성되어 사용 중인 번호)
--   번호를 고정해서 등록 (화면 등록 시 자동 채번 번호와 다를 수 있으므로 이 스크립트 기준)
--   소스에서 메시지번호 사용 시 뒤에 // 국어 문구 주석 (예: "NM-ALT-10050"   // 공통 사용자정보(gds_user)가 생성되지 않았습니다.)
--   기존 메시지 : 미등록 시에만 등록 (기존 데이터 유지)
--   신규 메시지 : 미등록 시 등록, 등록되어 있으면 수정
--   마침표(.) 뒤 공백은 메시지 팝업에서 줄바꿈 처리됨
-- ------------------------------------------------------------------------------------------------

-- [기존] 화면 메시지
-- NM-CNF-10000 : 선택된 데이터를 삭제하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10000' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10000', 'C', '선택된 데이터를 삭제하시겠습니까?', 'Would you like to delete the selected data?', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10000 : 정상적으로 저장 되었습니다.
merge into sys_message sm
using (select 'NM-ALT-10000' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10000', 'A', '정상적으로 저장 되었습니다.', 'It was saved normally.', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10010 : {1} 항목은 필수입니다.
merge into sys_message sm
using (select 'NM-ALT-10010' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10010', 'A', '{1} 항목은 필수입니다.', 'Item {1} is required.', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10020 : 변경된 데이터가 존재하지 않습니다.
merge into sys_message sm
using (select 'NM-ALT-10020' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10020', 'A', '변경된 데이터가 존재하지 않습니다.', 'There is no changed data.', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10030 : 조회 조건에 일치하는 데이터가 존재하지 않습니다.
merge into sys_message sm
using (select 'NM-ALT-10030' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10030', 'A', '조회 조건에 일치하는 데이터가 존재하지 않습니다.', 'No data matching the search criteria exists.', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10040 : 공통 메시지정보(gds_message)가 생성되지 않았습니다.
merge into sys_message sm
using (select 'NM-ALT-10040' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10040', 'A', '공통 메시지정보(gds_message)가 생성되지 않았습니다.', 'Common message information (gds_message) was not generated.', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10050 : 공통 사용자정보(gds_user)가 생성되지 않았습니다.
merge into sys_message sm
using (select 'NM-ALT-10050' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10050', 'A', '공통 사용자정보(gds_user)가 생성되지 않았습니다.', 'Common user information (gds_user) was not created.', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [신규] 화면 메시지
-- NM-CNF-10010 : 로그아웃 하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10010' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '로그아웃 하시겠습니까?'
      ,sm.message_text_en = 'Would you like to log out?'
      ,sm.message_text_zh = '确定要退出登录吗？'
      ,sm.message_text_ja = 'ログアウトしますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Top'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10010', 'C', '로그아웃 하시겠습니까?', 'Would you like to log out?', '确定要退出登录吗？', 'ログアウトしますか？', '기', '시스템 등록 데이터 / 사용: Form_Top', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10020 : 저장하지 않은 변경사항이 있습니다. 다시 조회하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10020' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '저장하지 않은 변경사항이 있습니다. 다시 조회하시겠습니까?'
      ,sm.message_text_en = 'There are unsaved changes. Would you like to search again?'
      ,sm.message_text_zh = '有未保存的更改。确定要重新查询吗？'
      ,sm.message_text_ja = '保存されていない変更があります。再検索しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10020', 'C', '저장하지 않은 변경사항이 있습니다. 다시 조회하시겠습니까?', 'There are unsaved changes. Would you like to search again?', '有未保存的更改。确定要重新查询吗？', '保存されていない変更があります。再検索しますか？', '기', '시스템 등록 데이터 / 사용: COM11020M', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10030 : 변경된 데이터를 저장하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10030' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '변경된 데이터를 저장하시겠습니까?'
      ,sm.message_text_en = 'Would you like to save the changed data?'
      ,sm.message_text_zh = '确定要保存已更改的数据吗？'
      ,sm.message_text_ja = '変更されたデータを保存しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M (변경된 메뉴정보를 저장하시겠습니까? → 공통화)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10030', 'C', '변경된 데이터를 저장하시겠습니까?', 'Would you like to save the changed data?', '确定要保存已更改的数据吗？', '変更されたデータを保存しますか？', '기', '시스템 등록 데이터 / 사용: COM11020M (변경된 메뉴정보를 저장하시겠습니까? → 공통화)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10040 : 화면을 종료하시겠습니까? 변경사항을 확인하시기 바랍니다.
merge into sys_message sm
using (select 'NM-CNF-10040' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '화면을 종료하시겠습니까? 변경사항을 확인하시기 바랍니다.'
      ,sm.message_text_en = 'Do you want to exit the screen? Please check your changes.'
      ,sm.message_text_zh = '确定要退出画面吗？请确认更改内容。'
      ,sm.message_text_ja = '画面を終了しますか？変更内容を確認してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: libUtil (F5 · 새로고침 시 변경사항 존재)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10040', 'C', '화면을 종료하시겠습니까? 변경사항을 확인하시기 바랍니다.', 'Do you want to exit the screen? Please check your changes.', '确定要退出画面吗？请确认更改内容。', '画面を終了しますか？変更内容を確認してください。', '기', '시스템 등록 데이터 / 사용: libUtil (F5 · 새로고침 시 변경사항 존재)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10050 : 변경사항이 존재합니다. 화면을 닫으시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10050' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '변경사항이 존재합니다. 화면을 닫으시겠습니까?'
      ,sm.message_text_en = 'There are unsaved changes. Do you want to close the screen?'
      ,sm.message_text_zh = '存在未保存的更改。确定要关闭画面吗？'
      ,sm.message_text_ja = '変更内容があります。画面を閉じますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Mdi (업무 탭 닫기 시 변경사항 존재)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10050', 'C', '변경사항이 존재합니다. 화면을 닫으시겠습니까?', 'There are unsaved changes. Do you want to close the screen?', '存在未保存的更改。确定要关闭画面吗？', '変更内容があります。画面を閉じますか？', '기', '시스템 등록 데이터 / 사용: Form_Mdi (업무 탭 닫기 시 변경사항 존재)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10060 : 변경사항이 존재합니다. 계속하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10060' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '변경사항이 존재합니다. 계속하시겠습니까?'
      ,sm.message_text_en = 'There are unsaved changes. Do you want to continue?'
      ,sm.message_text_zh = '存在未保存的更改。确定要继续吗？'
      ,sm.message_text_ja = '変更内容があります。続行しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10010M (코드유형 행 이동 · 행추가 시 코드 변경사항 존재)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10060', 'C', '변경사항이 존재합니다. 계속하시겠습니까?', 'There are unsaved changes. Do you want to continue?', '存在未保存的更改。确定要继续吗？', '変更内容があります。続行しますか？', '기', '시스템 등록 데이터 / 사용: COM10010M (코드유형 행 이동 · 행추가 시 코드 변경사항 존재)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10060 : 삭제할 데이터를 선택하세요.
merge into sys_message sm
using (select 'NM-ALT-10060' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '삭제할 데이터를 선택하세요.'
      ,sm.message_text_en = 'Please select the data to delete.'
      ,sm.message_text_zh = '请选择要删除的数据。'
      ,sm.message_text_ja = '削除するデータを選択してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M (삭제할 메뉴를 선택하세요. → 공통화)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10060', 'A', '삭제할 데이터를 선택하세요.', 'Please select the data to delete.', '请选择要删除的数据。', '削除するデータを選択してください。', '기', '시스템 등록 데이터 / 사용: COM11020M (삭제할 메뉴를 선택하세요. → 공통화)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10070 : {1}행의 {2} 항목은 필수입니다.
merge into sys_message sm
using (select 'NM-ALT-10070' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1}행의 {2} 항목은 필수입니다.'
      ,sm.message_text_en = 'Item {2} in row {1} is required.'
      ,sm.message_text_zh = '第{1}行的{2}项为必填项。'
      ,sm.message_text_ja = '{1}行目の{2}は必須項目です。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M (상위 메뉴 코드, 메뉴 코드, 메뉴명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10070', 'A', '{1}행의 {2} 항목은 필수입니다.', 'Item {2} in row {1} is required.', '第{1}行的{2}项为必填项。', '{1}行目の{2}は必須項目です。', '기', '시스템 등록 데이터 / 사용: COM11020M (상위 메뉴 코드, 메뉴 코드, 메뉴명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10080 : {1}행의 입력 길이가 DB 컬럼 크기를 초과했습니다.
merge into sys_message sm
using (select 'NM-ALT-10080' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1}행의 입력 길이가 DB 컬럼 크기를 초과했습니다.'
      ,sm.message_text_en = 'The input length in row {1} exceeds the DB column size.'
      ,sm.message_text_zh = '第{1}行的输入长度超过了数据库列的大小。'
      ,sm.message_text_ja = '{1}行目の入力長がDBカラムのサイズを超えています。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10080', 'A', '{1}행의 입력 길이가 DB 컬럼 크기를 초과했습니다.', 'The input length in row {1} exceeds the DB column size.', '第{1}行的输入长度超过了数据库列的大小。', '{1}行目の入力長がDBカラムのサイズを超えています。', '기', '시스템 등록 데이터 / 사용: COM11020M', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10090 : {1}행의 {2} 항목은 0 이상의 정수여야 합니다.
merge into sys_message sm
using (select 'NM-ALT-10090' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1}행의 {2} 항목은 0 이상의 정수여야 합니다.'
      ,sm.message_text_en = 'Item {2} in row {1} must be an integer of 0 or greater.'
      ,sm.message_text_zh = '第{1}行的{2}项必须是大于等于0的整数。'
      ,sm.message_text_ja = '{1}行目の{2}は0以上の整数である必要があります。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M (메뉴 레벨과 표시 순서)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10090', 'A', '{1}행의 {2} 항목은 0 이상의 정수여야 합니다.', 'Item {2} in row {1} must be an integer of 0 or greater.', '第{1}行的{2}项必须是大于等于0的整数。', '{1}行目の{2}は0以上の整数である必要があります。', '기', '시스템 등록 데이터 / 사용: COM11020M (메뉴 레벨과 표시 순서)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10100 : {1}행의 {2} 항목을 확인하세요.
merge into sys_message sm
using (select 'NM-ALT-10100' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1}행의 {2} 항목을 확인하세요.'
      ,sm.message_text_en = 'Please check item {2} in row {1}.'
      ,sm.message_text_zh = '请确认第{1}行的{2}项。'
      ,sm.message_text_ja = '{1}行目の{2}を確認してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M (사용 여부)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10100', 'A', '{1}행의 {2} 항목을 확인하세요.', 'Please check item {2} in row {1}.', '请确认第{1}行的{2}项。', '{1}行目の{2}を確認してください。', '기', '시스템 등록 데이터 / 사용: COM11020M (사용 여부)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10110 : {1}행의 메뉴 코드는 자기 자신을 상위 메뉴로 지정할 수 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10110' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1}행의 메뉴 코드는 자기 자신을 상위 메뉴로 지정할 수 없습니다.'
      ,sm.message_text_en = 'The menu code in row {1} cannot be set as its own parent menu.'
      ,sm.message_text_zh = '第{1}行的菜单代码不能将自身指定为上级菜单。'
      ,sm.message_text_ja = '{1}行目のメニューコードは自身を上位メニューに指定できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10110', 'A', '{1}행의 메뉴 코드는 자기 자신을 상위 메뉴로 지정할 수 없습니다.', 'The menu code in row {1} cannot be set as its own parent menu.', '第{1}行的菜单代码不能将自身指定为上级菜单。', '{1}行目のメニューコードは自身を上位メニューに指定できません。', '기', '시스템 등록 데이터 / 사용: COM11020M', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10120 : 중복된 {1}입니다. {2}
merge into sys_message sm
using (select 'NM-ALT-10120' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '중복된 {1}입니다. {2}'
      ,sm.message_text_en = 'Duplicate {1}. {2}'
      ,sm.message_text_zh = '{1}重复。{2}'
      ,sm.message_text_ja = '{1}が重複しています。{2}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M (메뉴 코드, 코드값)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10120', 'A', '중복된 {1}입니다. {2}', 'Duplicate {1}. {2}', '{1}重复。{2}', '{1}が重複しています。{2}', '기', '시스템 등록 데이터 / 사용: COM11020M (메뉴 코드, 코드값)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10130 : {1} 항목은 필수입니다. [예시] {2}
merge into sys_message sm
using (select 'NM-ALT-10130' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 항목은 필수입니다. [예시] {2}'
      ,sm.message_text_en = 'Item {1} is required. [Example] {2}'
      ,sm.message_text_zh = '{1}项为必填项。[示例] {2}'
      ,sm.message_text_ja = '{1}は必須項目です。[例] {2}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: TPL90000M (배치작업명·스크립트·시작일자·반복주기·설명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10130', 'A', '{1} 항목은 필수입니다. [예시] {2}', 'Item {1} is required. [Example] {2}', '{1}项为必填项。[示例] {2}', '{1}は必須項目です。[例] {2}', '기', '시스템 등록 데이터 / 사용: TPL90000M (배치작업명·스크립트·시작일자·반복주기·설명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10140 : 배치작업 생성 요청은 응답되었으나 처리 결과 데이터가 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10140' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '배치작업 생성 요청은 응답되었으나 처리 결과 데이터가 없습니다.'
      ,sm.message_text_en = 'The batch job creation request was answered, but there is no result data.'
      ,sm.message_text_zh = '批处理作业创建请求已响应，但没有处理结果数据。'
      ,sm.message_text_ja = 'バッチジョブ作成要求は応答されましたが、処理結果データがありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: TPL90000M'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10140', 'A', '배치작업 생성 요청은 응답되었으나 처리 결과 데이터가 없습니다.', 'The batch job creation request was answered, but there is no result data.', '批处理作业创建请求已响应，但没有处理结果数据。', 'バッチジョブ作成要求は応答されましたが、処理結果データがありません。', '기', '시스템 등록 데이터 / 사용: TPL90000M', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10150 : {1} 코드유형은 하위 코드가 있어 삭제할 수 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10150' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 코드유형은 하위 코드가 있어 삭제할 수 없습니다.'
      ,sm.message_text_en = 'Code type {1} cannot be deleted because it has codes.'
      ,sm.message_text_zh = '代码类型{1}存在下级代码，无法删除。'
      ,sm.message_text_ja = 'コードタイプ{1}は下位コードがあるため削除できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10010M ({1} 코드유형)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10150', 'A', '{1} 코드유형은 하위 코드가 있어 삭제할 수 없습니다.', 'Code type {1} cannot be deleted because it has codes.', '代码类型{1}存在下级代码，无法删除。', 'コードタイプ{1}は下位コードがあるため削除できません。', '기', '시스템 등록 데이터 / 사용: COM10010M ({1} 코드유형)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10160 : 등록된 도움말이 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10160' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '등록된 도움말이 없습니다.'
      ,sm.message_text_en = 'There is no registered help.'
      ,sm.message_text_zh = '没有已登记的帮助。'
      ,sm.message_text_ja = '登録されたヘルプがありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: libUtil.gfn_openHelp, SYS90010P (도움말 팝업)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10160', 'A', '등록된 도움말이 없습니다.', 'There is no registered help.', '没有已登记的帮助。', '登録されたヘルプがありません。', '기', '시스템 등록 데이터 / 사용: libUtil.gfn_openHelp, SYS90010P (도움말 팝업)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10170 : 시작일자가 종료일자보다 늦을 수 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10170' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '시작일자가 종료일자보다 늦을 수 없습니다.'
      ,sm.message_text_en = 'The start date cannot be later than the end date.'
      ,sm.message_text_zh = '开始日期不能晚于结束日期。'
      ,sm.message_text_ja = '開始日は終了日より後にできません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS12010M (조회기간 검증)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10170', 'A', '시작일자가 종료일자보다 늦을 수 없습니다.', 'The start date cannot be later than the end date.', '开始日期不能晚于结束日期。', '開始日は終了日より後にできません。', '기', '시스템 등록 데이터 / 사용: SYS12010M (조회기간 검증)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10180 : 조회 기간은 최대 {1}일까지 지정할 수 있습니다.
merge into sys_message sm
using (select 'NM-ALT-10180' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '조회 기간은 최대 {1}일까지 지정할 수 있습니다.'
      ,sm.message_text_en = 'The search period can be up to {1} days.'
      ,sm.message_text_zh = '查询期间最多可指定{1}天。'
      ,sm.message_text_ja = '照会期間は最大{1}日まで指定できます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS12010M (조회기간 검증, {1} 최대 일수)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10180', 'A', '조회 기간은 최대 {1}일까지 지정할 수 있습니다.', 'The search period can be up to {1} days.', '查询期间最多可指定{1}天。', '照会期間は最大{1}日まで指定できます。', '기', '시스템 등록 데이터 / 사용: SYS12010M (조회기간 검증, {1} 최대 일수)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10190 : {1} 코드유형은 시스템 생성유형이라 수정 · 삭제할 수 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10190' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 코드유형은 시스템 생성유형이라 수정 · 삭제할 수 없습니다.'
      ,sm.message_text_en = 'Code type {1} is a system type and cannot be modified or deleted.'
      ,sm.message_text_zh = '代码类型{1}为系统生成类型，无法修改或删除。'
      ,sm.message_text_ja = 'コードタイプ{1}はシステム生成タイプのため、変更・削除できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10010M ({1} 코드유형)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10190', 'A', '{1} 코드유형은 시스템 생성유형이라 수정 · 삭제할 수 없습니다.', 'Code type {1} is a system type and cannot be modified or deleted.', '代码类型{1}为系统生成类型，无法修改或删除。', 'コードタイプ{1}はシステム生成タイプのため、変更・削除できません。', '기', '시스템 등록 데이터 / 사용: COM10010M ({1} 코드유형)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-INF-10000 : 개발 예정입니다.
merge into sys_message sm
using (select 'NM-INF-10000' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'I'
      ,sm.message_text_ko = '개발 예정입니다.'
      ,sm.message_text_en = 'This feature is under development.'
      ,sm.message_text_zh = '该功能正在开发中。'
      ,sm.message_text_ja = '開発予定です。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Top (즐겨찾기·설정 등 미구현 기능)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-INF-10000', 'I', '개발 예정입니다.', 'This feature is under development.', '该功能正在开发中。', '開発予定です。', '기', '시스템 등록 데이터 / 사용: Form_Top (즐겨찾기·설정 등 미구현 기능)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-INF-10010 : 엑셀다운로드 기능 연결 후 테스트할 예정입니다.
merge into sys_message sm
using (select 'NM-INF-10010' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'I'
      ,sm.message_text_ko = '엑셀다운로드 기능 연결 후 테스트할 예정입니다.'
      ,sm.message_text_en = 'Excel download will be tested after the feature is connected.'
      ,sm.message_text_zh = 'Excel下载功能连接后将进行测试。'
      ,sm.message_text_ja = 'Excelダウンロード機能の接続後にテストする予定です。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM12010M, COM11020M'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-INF-10010', 'I', '엑셀다운로드 기능 연결 후 테스트할 예정입니다.', 'Excel download will be tested after the feature is connected.', 'Excel下载功能连接后将进行测试。', 'Excelダウンロード機能の接続後にテストする予定です。', '기', '시스템 등록 데이터 / 사용: COM12010M, COM11020M', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-WRN-10000 : 화면은 최대 {1}개 까지 오픈 가능합니다.
merge into sys_message sm
using (select 'NM-WRN-10000' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'W'
      ,sm.message_text_ko = '화면은 최대 {1}개 까지 오픈 가능합니다.'
      ,sm.message_text_en = 'Up to {1} screens can be opened.'
      ,sm.message_text_zh = '最多可打开{1}个画面。'
      ,sm.message_text_ja = '画面は最大{1}個まで開くことができます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Mdi (프로파일 MDI_TAB_MAX_CNT)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-WRN-10000', 'W', '화면은 최대 {1}개 까지 오픈 가능합니다.', 'Up to {1} screens can be opened.', '最多可打开{1}个画面。', '画面は最大{1}個まで開くことができます。', '기', '시스템 등록 데이터 / 사용: Form_Mdi (프로파일 MDI_TAB_MAX_CNT)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-WRN-10010 : 로그인 결과가 없습니다.
merge into sys_message sm
using (select 'NM-WRN-10010' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'W'
      ,sm.message_text_ko = '로그인 결과가 없습니다.'
      ,sm.message_text_en = 'There is no login result.'
      ,sm.message_text_zh = '没有登录结果。'
      ,sm.message_text_ja = 'ログイン結果がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000M'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-WRN-10010', 'W', '로그인 결과가 없습니다.', 'There is no login result.', '没有登录结果。', 'ログイン結果がありません。', '기', '시스템 등록 데이터 / 사용: SYS10000M', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-WRN-10020 : 로그인에 실패했습니다.
merge into sys_message sm
using (select 'NM-WRN-10020' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'W'
      ,sm.message_text_ko = '로그인에 실패했습니다.'
      ,sm.message_text_en = 'Login failed.'
      ,sm.message_text_zh = '登录失败。'
      ,sm.message_text_ja = 'ログインに失敗しました。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000M'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-WRN-10020', 'W', '로그인에 실패했습니다.', 'Login failed.', '登录失败。', 'ログインに失敗しました。', '기', '시스템 등록 데이터 / 사용: SYS10000M', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-WRN-10030 : 사용 가능한 메뉴정보가 없습니다.
merge into sys_message sm
using (select 'NM-WRN-10030' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'W'
      ,sm.message_text_ko = '사용 가능한 메뉴정보가 없습니다.'
      ,sm.message_text_en = 'There is no available menu information.'
      ,sm.message_text_zh = '没有可用的菜单信息。'
      ,sm.message_text_ja = '利用可能なメニュー情報がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000M'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-WRN-10030', 'W', '사용 가능한 메뉴정보가 없습니다.', 'There is no available menu information.', '没有可用的菜单信息。', '利用可能なメニュー情報がありません。', '기', '시스템 등록 데이터 / 사용: SYS10000M', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10000 : 서버에 연결할 수 없습니다. 웹 서버 상태를 확인 바랍니다.
merge into sys_message sm
using (select 'NM-ERR-10000' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '서버에 연결할 수 없습니다. 웹 서버 상태를 확인 바랍니다.'
      ,sm.message_text_en = 'Unable to connect to the server. Please check the web server status.'
      ,sm.message_text_zh = '无法连接到服务器。请检查Web服务器状态。'
      ,sm.message_text_ja = 'サーバーに接続できません。Webサーバーの状態を確認してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000M (서버 미실행 · 통신 실패)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10000', 'E', '서버에 연결할 수 없습니다. 웹 서버 상태를 확인 바랍니다.', 'Unable to connect to the server. Please check the web server status.', '无法连接到服务器。请检查Web服务器状态。', 'サーバーに接続できません。Webサーバーの状態を確認してください。', '기', '시스템 등록 데이터 / 사용: SYS10000M (서버 미실행 · 통신 실패)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10010 : 데이터베이스에 연결할 수 없습니다. DB 서버 상태를 확인 바랍니다.
merge into sys_message sm
using (select 'NM-ERR-10010' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '데이터베이스에 연결할 수 없습니다. DB 서버 상태를 확인 바랍니다.'
      ,sm.message_text_en = 'Unable to connect to the database. Please check the DB server status.'
      ,sm.message_text_zh = '无法连接到数据库。请检查DB服务器状态。'
      ,sm.message_text_ja = 'データベースに接続できません。DBサーバーの状態を確認してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000M (DB 접속 오류)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10010', 'E', '데이터베이스에 연결할 수 없습니다. DB 서버 상태를 확인 바랍니다.', 'Unable to connect to the database. Please check the DB server status.', '无法连接到数据库。请检查DB服务器状态。', 'データベースに接続できません。DBサーバーの状態を確認してください。', '기', '시스템 등록 데이터 / 사용: SYS10000M (DB 접속 오류)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10020 : 서버 응답 시간이 초과되었습니다. 잠시 후 다시 시도해주세요.
merge into sys_message sm
using (select 'NM-ERR-10020' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '서버 응답 시간이 초과되었습니다. 잠시 후 다시 시도해주세요.'
      ,sm.message_text_en = 'The server response timed out. Please try again later.'
      ,sm.message_text_zh = '服务器响应超时。请稍后重试。'
      ,sm.message_text_ja = 'サーバーの応答がタイムアウトしました。しばらくしてから再試行してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000M (응답 시간 초과)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10020', 'E', '서버 응답 시간이 초과되었습니다. 잠시 후 다시 시도해주세요.', 'The server response timed out. Please try again later.', '服务器响应超时。请稍后重试。', 'サーバーの応答がタイムアウトしました。しばらくしてから再試行してください。', '기', '시스템 등록 데이터 / 사용: SYS10000M (응답 시간 초과)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10030 : 처리 중 오류가 발생했습니다. {1}
merge into sys_message sm
using (select 'NM-ERR-10030' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '처리 중 오류가 발생했습니다. {1}'
      ,sm.message_text_en = 'An error occurred during processing. {1}'
      ,sm.message_text_zh = '处理过程中发生错误。{1}'
      ,sm.message_text_ja = '処理中にエラーが発生しました。{1}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M, COM12010M, TPL10000M ({1} 서버 오류 메시지)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10030', 'E', '처리 중 오류가 발생했습니다. {1}', 'An error occurred during processing. {1}', '处理过程中发生错误。{1}', '処理中にエラーが発生しました。{1}', '기', '시스템 등록 데이터 / 사용: COM11020M, COM12010M, TPL10000M ({1} 서버 오류 메시지)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10040 : 전역 Dataset(gds_user_info, gds_profile, gds_menu)을 찾을 수 없습니다.
merge into sys_message sm
using (select 'NM-ERR-10040' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '전역 Dataset(gds_user_info, gds_profile, gds_menu)을 찾을 수 없습니다.'
      ,sm.message_text_en = 'Global datasets (gds_user_info, gds_profile, gds_menu) cannot be found.'
      ,sm.message_text_zh = '找不到全局Dataset(gds_user_info, gds_profile, gds_menu)。'
      ,sm.message_text_ja = 'グローバルDataset(gds_user_info, gds_profile, gds_menu)が見つかりません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000M'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10040', 'E', '전역 Dataset(gds_user_info, gds_profile, gds_menu)을 찾을 수 없습니다.', 'Global datasets (gds_user_info, gds_profile, gds_menu) cannot be found.', '找不到全局Dataset(gds_user_info, gds_profile, gds_menu)。', 'グローバルDataset(gds_user_info, gds_profile, gds_menu)が見つかりません。', '기', '시스템 등록 데이터 / 사용: SYS10000M', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10050 : 메인 프레임을 찾을 수 없습니다.
merge into sys_message sm
using (select 'NM-ERR-10050' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '메인 프레임을 찾을 수 없습니다.'
      ,sm.message_text_en = 'The main frame cannot be found.'
      ,sm.message_text_zh = '找不到主框架。'
      ,sm.message_text_ja = 'メインフレームが見つかりません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000M, Form_Top'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10050', 'E', '메인 프레임을 찾을 수 없습니다.', 'The main frame cannot be found.', '找不到主框架。', 'メインフレームが見つかりません。', '기', '시스템 등록 데이터 / 사용: SYS10000M, Form_Top', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10060 : MdiFrame을 찾을 수 없습니다.
merge into sys_message sm
using (select 'NM-ERR-10060' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = 'MdiFrame을 찾을 수 없습니다.'
      ,sm.message_text_en = 'MdiFrame cannot be found.'
      ,sm.message_text_zh = '找不到MdiFrame。'
      ,sm.message_text_ja = 'MdiFrameが見つかりません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Top, Form_Left'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10060', 'E', 'MdiFrame을 찾을 수 없습니다.', 'MdiFrame cannot be found.', '找不到MdiFrame。', 'MdiFrameが見つかりません。', '기', '시스템 등록 데이터 / 사용: Form_Top, Form_Left', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10070 : 업무 FrameSet을 찾을 수 없습니다.
merge into sys_message sm
using (select 'NM-ERR-10070' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '업무 FrameSet을 찾을 수 없습니다.'
      ,sm.message_text_en = 'The work FrameSet cannot be found.'
      ,sm.message_text_zh = '找不到业务FrameSet。'
      ,sm.message_text_ja = '業務FrameSetが見つかりません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Mdi'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10070', 'E', '업무 FrameSet을 찾을 수 없습니다.', 'The work FrameSet cannot be found.', '找不到业务FrameSet。', '業務FrameSetが見つかりません。', '기', '시스템 등록 데이터 / 사용: Form_Mdi', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10080 : 업무 프레임 ID가 중복됩니다.
merge into sys_message sm
using (select 'NM-ERR-10080' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '업무 프레임 ID가 중복됩니다.'
      ,sm.message_text_en = 'The work frame ID is duplicated.'
      ,sm.message_text_zh = '业务框架ID重复。'
      ,sm.message_text_ja = '業務フレームIDが重複しています。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Mdi'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10080', 'E', '업무 프레임 ID가 중복됩니다.', 'The work frame ID is duplicated.', '业务框架ID重复。', '業務フレームIDが重複しています。', '기', '시스템 등록 데이터 / 사용: Form_Mdi', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10090 : 업무 탭 초기화 함수를 찾을 수 없습니다.
merge into sys_message sm
using (select 'NM-ERR-10090' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '업무 탭 초기화 함수를 찾을 수 없습니다.'
      ,sm.message_text_en = 'The work tab initialization function cannot be found.'
      ,sm.message_text_zh = '找不到业务标签初始化函数。'
      ,sm.message_text_ja = '業務タブ初期化関数が見つかりません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Top'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10090', 'E', '업무 탭 초기화 함수를 찾을 수 없습니다.', 'The work tab initialization function cannot be found.', '找不到业务标签初始化函数。', '業務タブ初期化関数が見つかりません。', '기', '시스템 등록 데이터 / 사용: Form_Top', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ERR-10100 : 업무 화면 초기화에 실패했습니다.
merge into sys_message sm
using (select 'NM-ERR-10100' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '업무 화면 초기화에 실패했습니다.'
      ,sm.message_text_en = 'Failed to initialize the work screen.'
      ,sm.message_text_zh = '业务画面初始化失败。'
      ,sm.message_text_ja = '業務画面の初期化に失敗しました。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Top'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ERR-10100', 'E', '업무 화면 초기화에 실패했습니다.', 'Failed to initialize the work screen.', '业务画面初始化失败。', '業務画面の初期化に失敗しました。', '기', '시스템 등록 데이터 / 사용: Form_Top', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- [기존] 서버 메시지
-- JM-ALT-10000 : 데이터맵 저장시 키 값이 존재하지 않습니다.
merge into sys_message sm
using (select 'JM-ALT-10000' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10000', 'A', '데이터맵 저장시 키 값이 존재하지 않습니다.', 'The key value does not exist when saving the data map.', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10010 : 변수명은 필수입니다.
merge into sys_message sm
using (select 'JM-ALT-10010' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10010', 'A', '변수명은 필수입니다.', 'Variable names are required.', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10040 : Oracle TIMESTAMP 변환 중 오류가 발생하였습니다.
merge into sys_message sm
using (select 'JM-ALT-10040' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10040', 'A', 'Oracle TIMESTAMP 변환 중 오류가 발생하였습니다.', 'An error occurred during Oracle TIMESTAMP conversion.', '중', '일', '기', '시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10041 : 사용자정보가 등록되지 않았습니다. 관리자에게 문의해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10041' message_num from dual) src
   on (sm.message_num = src.message_num)
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10041', 'A', '사용자정보가 등록되지 않았습니다. 관리자에게 문의해 주세요.', 'User information is not registered. Please contact the administrator.', '未登记用户信息。请联系管理员。', 'ユーザー情報が登録されていません。管理者にお問い合わせください。', '기', '시스템 등록 데이터 / 사용: SYS10000MController (사용자정보 없음)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;


-- [신규] 서버 메시지 (Java 하드코딩 문구 → 메시지번호, 소스에 // 국어 문구 주석)
-- JM-ALT-10050 : 사용자ID 또는 비밀번호가 올바르지 않습니다.
merge into sys_message sm
using (select 'JM-ALT-10050' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '사용자ID 또는 비밀번호가 올바르지 않습니다.'
      ,sm.message_text_en = 'The user ID or password is incorrect.'
      ,sm.message_text_zh = '用户名或密码不正确。'
      ,sm.message_text_ja = 'ユーザーIDまたはパスワードが正しくありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MController, SYS10000MServiceimpl (로그인 실패 공통)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10050', 'A', '사용자ID 또는 비밀번호가 올바르지 않습니다.', 'The user ID or password is incorrect.', '用户名或密码不正确。', 'ユーザーIDまたはパスワードが正しくありません。', '기', '시스템 등록 데이터 / 사용: SYS10000MController, SYS10000MServiceimpl (로그인 실패 공통)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10060 : 저장된 로그인 정보가 만료되었습니다. 비밀번호를 입력해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10060' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '저장된 로그인 정보가 만료되었습니다. 비밀번호를 입력해 주세요.'
      ,sm.message_text_en = 'The saved login information has expired. Please enter your password.'
      ,sm.message_text_zh = '已保存的登录信息已过期。请输入密码。'
      ,sm.message_text_ja = '保存されたログイン情報の有効期限が切れました。パスワードを入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (로그인 유지 토큰 만료 · 불일치 · 허용 안 됨)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10060', 'A', '저장된 로그인 정보가 만료되었습니다. 비밀번호를 입력해 주세요.', 'The saved login information has expired. Please enter your password.', '已保存的登录信息已过期。请输入密码。', '保存されたログイン情報の有効期限が切れました。パスワードを入力してください。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (로그인 유지 토큰 만료 · 불일치 · 허용 안 됨)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10070 : 종료된 사용자 계정입니다.
merge into sys_message sm
using (select 'JM-ALT-10070' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '종료된 사용자 계정입니다.'
      ,sm.message_text_en = 'This user account has been terminated.'
      ,sm.message_text_zh = '该用户账户已停用。'
      ,sm.message_text_ja = '終了したユーザーアカウントです。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (USER_YN = N)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10070', 'A', '종료된 사용자 계정입니다.', 'This user account has been terminated.', '该用户账户已停用。', '終了したユーザーアカウントです。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (USER_YN = N)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10080 : 사용자 계정이 잠겼습니다. 관리자에게 문의해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10080' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '사용자 계정이 잠겼습니다. 관리자에게 문의해 주세요.'
      ,sm.message_text_en = 'The user account is locked. Please contact the administrator.'
      ,sm.message_text_zh = '用户账户已被锁定。请联系管理员。'
      ,sm.message_text_ja = 'ユーザーアカウントがロックされています。管理者にお問い合わせください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (LOCK_YN = Y)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10080', 'A', '사용자 계정이 잠겼습니다. 관리자에게 문의해 주세요.', 'The user account is locked. Please contact the administrator.', '用户账户已被锁定。请联系管理员。', 'ユーザーアカウントがロックされています。管理者にお問い合わせください。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (LOCK_YN = Y)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10090 : 세션이 만료되었습니다. 다시 로그인해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10090' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '세션이 만료되었습니다. 다시 로그인해 주세요.'
      ,sm.message_text_en = 'Your session has expired. Please log in again.'
      ,sm.message_text_zh = '会话已过期。请重新登录。'
      ,sm.message_text_ja = 'セッションの有効期限が切れました。再度ログインしてください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MController.getSessionUser'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10090', 'A', '세션이 만료되었습니다. 다시 로그인해 주세요.', 'Your session has expired. Please log in again.', '会话已过期。请重新登录。', 'セッションの有効期限が切れました。再度ログインしてください。', '기', '시스템 등록 데이터 / 사용: SYS10000MController.getSessionUser', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10100 : 동일한 메시지가 이미 등록되어 있습니다. {1}
merge into sys_message sm
using (select 'JM-ALT-10100' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '동일한 메시지가 이미 등록되어 있습니다. {1}'
      ,sm.message_text_en = 'The same message is already registered. {1}'
      ,sm.message_text_zh = '已登记相同的消息。{1}'
      ,sm.message_text_ja = '同じメッセージが既に登録されています。{1}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: TPL10000MServiceimpl (템플릿 패턴 C 업무 검증, {1} 메시지)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10100', 'A', '동일한 메시지가 이미 등록되어 있습니다. {1}', 'The same message is already registered. {1}', '已登记相同的消息。{1}', '同じメッセージが既に登録されています。{1}', '기', '시스템 등록 데이터 / 사용: TPL10000MServiceimpl (템플릿 패턴 C 업무 검증, {1} 메시지)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10110 : 조회 기간이 올바르지 않습니다. (최대 {1}일)
merge into sys_message sm
using (select 'JM-ALT-10110' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '조회 기간이 올바르지 않습니다. (최대 {1}일)'
      ,sm.message_text_en = 'The search period is invalid. (Up to {1} days)'
      ,sm.message_text_zh = '查询期间不正确。（最多{1}天）'
      ,sm.message_text_ja = '照会期間が正しくありません。（最大{1}日）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS12010MController (조회기간 서버 검증, {1} 최대 일수)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10110', 'A', '조회 기간이 올바르지 않습니다. (최대 {1}일)', 'The search period is invalid. (Up to {1} days)', '查询期间不正确。（最多{1}天）', '照会期間が正しくありません。（最大{1}日）', '기', '시스템 등록 데이터 / 사용: SYS12010MController (조회기간 서버 검증, {1} 최대 일수)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10120 : 시스템 생성유형인 {1} 코드유형은 수정 · 삭제할 수 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10120' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '시스템 생성유형인 {1} 코드유형은 수정 · 삭제할 수 없습니다.'
      ,sm.message_text_en = 'Code type {1} is a system type and cannot be modified or deleted.'
      ,sm.message_text_zh = '代码类型{1}为系统生成类型，无法修改或删除。'
      ,sm.message_text_ja = 'コードタイプ{1}はシステム生成タイプのため、変更・削除できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10010MController ({1} 코드유형)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10120', 'A', '시스템 생성유형인 {1} 코드유형은 수정 · 삭제할 수 없습니다.', 'Code type {1} is a system type and cannot be modified or deleted.', '代码类型{1}为系统生成类型，无法修改或删除。', 'コードタイプ{1}はシステム生成タイプのため、変更・削除できません。', '기', '시스템 등록 데이터 / 사용: COM10010MController ({1} 코드유형)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10000 : 로그인 세션이 존재하지 않습니다. 다시 로그인해 주세요.
merge into sys_message sm
using (select 'JM-ERR-10000' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '로그인 세션이 존재하지 않습니다. 다시 로그인해 주세요.'
      ,sm.message_text_en = 'The login session does not exist. Please log in again.'
      ,sm.message_text_zh = '登录会话不存在。请重新登录。'
      ,sm.message_text_ja = 'ログインセッションが存在しません。再度ログインしてください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SessionUserInfo.getLoginUserRequired, CommonServiceimpl (저장 시 세션 확인)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10000', 'E', '로그인 세션이 존재하지 않습니다. 다시 로그인해 주세요.', 'The login session does not exist. Please log in again.', '登录会话不存在。请重新登录。', 'ログインセッションが存在しません。再度ログインしてください。', '기', '시스템 등록 데이터 / 사용: SessionUserInfo.getLoginUserRequired, CommonServiceimpl (저장 시 세션 확인)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10010 : 이미 등록된 데이터입니다.
merge into sys_message sm
using (select 'JM-ERR-10010' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '이미 등록된 데이터입니다.'
      ,sm.message_text_en = 'This data is already registered.'
      ,sm.message_text_zh = '该数据已登记。'
      ,sm.message_text_ja = '既に登録されているデータです。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: DbException (ORA-00001)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10010', 'E', '이미 등록된 데이터입니다.', 'This data is already registered.', '该数据已登记。', '既に登録されているデータです。', '기', '시스템 등록 데이터 / 사용: DbException (ORA-00001)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10020 : 테이블과 불일치하는 컬럼이 존재합니다.
merge into sys_message sm
using (select 'JM-ERR-10020' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '테이블과 불일치하는 컬럼이 존재합니다.'
      ,sm.message_text_en = 'There is a column that does not match the table.'
      ,sm.message_text_zh = '存在与表不一致的列。'
      ,sm.message_text_ja = 'テーブルと一致しないカラムが存在します。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: DbException (ORA-00904)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10020', 'E', '테이블과 불일치하는 컬럼이 존재합니다.', 'There is a column that does not match the table.', '存在与表不一致的列。', 'テーブルと一致しないカラムが存在します。', '기', '시스템 등록 데이터 / 사용: DbException (ORA-00904)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10030 : FROM 절이 존재하지 않습니다.
merge into sys_message sm
using (select 'JM-ERR-10030' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = 'FROM 절이 존재하지 않습니다.'
      ,sm.message_text_en = 'The FROM clause does not exist.'
      ,sm.message_text_zh = '不存在FROM子句。'
      ,sm.message_text_ja = 'FROM句が存在しません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: DbException (ORA-00923)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10030', 'E', 'FROM 절이 존재하지 않습니다.', 'The FROM clause does not exist.', '不存在FROM子句。', 'FROM句が存在しません。', '기', '시스템 등록 데이터 / 사용: DbException (ORA-00923)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10040 : SQL 명령어가 정상적으로 처리되지 않습니다.
merge into sys_message sm
using (select 'JM-ERR-10040' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = 'SQL 명령어가 정상적으로 처리되지 않습니다.'
      ,sm.message_text_en = 'The SQL command was not processed properly.'
      ,sm.message_text_zh = 'SQL命令未正常处理。'
      ,sm.message_text_ja = 'SQLコマンドが正常に処理されません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: DbException (ORA-00933)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10040', 'E', 'SQL 명령어가 정상적으로 처리되지 않습니다.', 'The SQL command was not processed properly.', 'SQL命令未正常处理。', 'SQLコマンドが正常に処理されません。', '기', '시스템 등록 데이터 / 사용: DbException (ORA-00933)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10050 : 테이블 또는 뷰가 존재하지 않습니다.
merge into sys_message sm
using (select 'JM-ERR-10050' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '테이블 또는 뷰가 존재하지 않습니다.'
      ,sm.message_text_en = 'The table or view does not exist.'
      ,sm.message_text_zh = '表或视图不存在。'
      ,sm.message_text_ja = 'テーブルまたはビューが存在しません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: DbException (ORA-00942)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10050', 'E', '테이블 또는 뷰가 존재하지 않습니다.', 'The table or view does not exist.', '表或视图不存在。', 'テーブルまたはビューが存在しません。', '기', '시스템 등록 데이터 / 사용: DbException (ORA-00942)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10060 : 필수 항목을 입력하시기 바랍니다.
merge into sys_message sm
using (select 'JM-ERR-10060' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '필수 항목을 입력하시기 바랍니다.'
      ,sm.message_text_en = 'Please enter the required items.'
      ,sm.message_text_zh = '请输入必填项。'
      ,sm.message_text_ja = '必須項目を入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: DbException (ORA-01400, ORA-01407)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10060', 'E', '필수 항목을 입력하시기 바랍니다.', 'Please enter the required items.', '请输入必填项。', '必須項目を入力してください。', '기', '시스템 등록 데이터 / 사용: DbException (ORA-01400, ORA-01407)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10070 : 참조 데이터가 존재하여 삭제할 수 없습니다.
merge into sys_message sm
using (select 'JM-ERR-10070' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '참조 데이터가 존재하여 삭제할 수 없습니다.'
      ,sm.message_text_en = 'Cannot delete because referenced data exists.'
      ,sm.message_text_zh = '存在引用数据，无法删除。'
      ,sm.message_text_ja = '参照データが存在するため削除できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: DbException (ORA-02292)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10070', 'E', '참조 데이터가 존재하여 삭제할 수 없습니다.', 'Cannot delete because referenced data exists.', '存在引用数据，无法删除。', '参照データが存在するため削除できません。', '기', '시스템 등록 데이터 / 사용: DbException (ORA-02292)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10080 : 입력 가능한 길이를 초과하였습니다.
merge into sys_message sm
using (select 'JM-ERR-10080' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '입력 가능한 길이를 초과하였습니다.'
      ,sm.message_text_en = 'The input length has been exceeded.'
      ,sm.message_text_zh = '超出了可输入的长度。'
      ,sm.message_text_ja = '入力可能な長さを超えました。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: DbException (ORA-12899)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10080', 'E', '입력 가능한 길이를 초과하였습니다.', 'The input length has been exceeded.', '超出了可输入的长度。', '入力可能な長さを超えました。', '기', '시스템 등록 데이터 / 사용: DbException (ORA-12899)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10090 : 시스템 오류가 발생하였습니다. 관리자에게 문의하시기 바랍니다.
merge into sys_message sm
using (select 'JM-ERR-10090' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '시스템 오류가 발생하였습니다. 관리자에게 문의하시기 바랍니다.'
      ,sm.message_text_en = 'A system error has occurred. Please contact the administrator.'
      ,sm.message_text_zh = '发生系统错误。请联系管理员。'
      ,sm.message_text_ja = 'システムエラーが発生しました。管理者にお問い合わせください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: DbException (그 외 DB 오류)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10090', 'E', '시스템 오류가 발생하였습니다. 관리자에게 문의하시기 바랍니다.', 'A system error has occurred. Please contact the administrator.', '发生系统错误。请联系管理员。', 'システムエラーが発生しました。管理者にお問い合わせください。', '기', '시스템 등록 데이터 / 사용: DbException (그 외 DB 오류)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10100 : 비밀번호 암호화 처리 중 오류가 발생하였습니다.
merge into sys_message sm
using (select 'JM-ERR-10100' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '비밀번호 암호화 처리 중 오류가 발생하였습니다.'
      ,sm.message_text_en = 'An error occurred while encrypting the password.'
      ,sm.message_text_zh = '密码加密处理时发生错误。'
      ,sm.message_text_ja = 'パスワードの暗号化処理中にエラーが発生しました。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: PasswordHasher'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10100', 'E', '비밀번호 암호화 처리 중 오류가 발생하였습니다.', 'An error occurred while encrypting the password.', '密码加密处理时发生错误。', 'パスワードの暗号化処理中にエラーが発生しました。', '기', '시스템 등록 데이터 / 사용: PasswordHasher', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10110 : 데이터 행 상태를 확인할 수 없습니다.
merge into sys_message sm
using (select 'JM-ERR-10110' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '데이터 행 상태를 확인할 수 없습니다.'
      ,sm.message_text_en = 'The data row status cannot be determined.'
      ,sm.message_text_zh = '无法确认数据行状态。'
      ,sm.message_text_ja = 'データ行の状態を確認できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: CommonServiceimpl (저장 행 상태 DataSetRowType 없음)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10110', 'E', '데이터 행 상태를 확인할 수 없습니다.', 'The data row status cannot be determined.', '无法确认数据行状态。', 'データ行の状態を確認できません。', '기', '시스템 등록 데이터 / 사용: CommonServiceimpl (저장 행 상태 DataSetRowType 없음)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10120 : 메뉴정보 Dataset이 없습니다.
merge into sys_message sm
using (select 'JM-ERR-10120' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '메뉴정보 Dataset이 없습니다.'
      ,sm.message_text_en = 'The menu information dataset does not exist.'
      ,sm.message_text_zh = '菜单信息数据集不存在。'
      ,sm.message_text_ja = 'メニュー情報のデータセットがありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MServiceimpl'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10120', 'E', '메뉴정보 Dataset이 없습니다.', 'The menu information dataset does not exist.', '菜单信息数据集不存在。', 'メニュー情報のデータセットがありません。', '기', '시스템 등록 데이터 / 사용: COM11020MServiceimpl', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10130 : 삭제할 메뉴 ID가 없습니다.
merge into sys_message sm
using (select 'JM-ERR-10130' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '삭제할 메뉴 ID가 없습니다.'
      ,sm.message_text_en = 'There is no menu ID to delete.'
      ,sm.message_text_zh = '没有要删除的菜单ID。'
      ,sm.message_text_ja = '削除するメニューIDがありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MServiceimpl'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10130', 'E', '삭제할 메뉴 ID가 없습니다.', 'There is no menu ID to delete.', '没有要删除的菜单ID。', '削除するメニューIDがありません。', '기', '시스템 등록 데이터 / 사용: COM11020MServiceimpl', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10140 : 메뉴 삭제 대상이 없거나 중복되었습니다.
merge into sys_message sm
using (select 'JM-ERR-10140' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '메뉴 삭제 대상이 없거나 중복되었습니다.'
      ,sm.message_text_en = 'The menu to delete does not exist or is duplicated.'
      ,sm.message_text_zh = '要删除的菜单不存在或重复。'
      ,sm.message_text_ja = '削除対象のメニューが存在しないか重複しています。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MServiceimpl'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10140', 'E', '메뉴 삭제 대상이 없거나 중복되었습니다.', 'The menu to delete does not exist or is duplicated.', '要删除的菜单不存在或重复。', '削除対象のメニューが存在しないか重複しています。', '기', '시스템 등록 데이터 / 사용: COM11020MServiceimpl', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10150 : 수정할 메뉴 ID가 없습니다.
merge into sys_message sm
using (select 'JM-ERR-10150' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '수정할 메뉴 ID가 없습니다.'
      ,sm.message_text_en = 'There is no menu ID to update.'
      ,sm.message_text_zh = '没有要修改的菜单ID。'
      ,sm.message_text_ja = '修正するメニューIDがありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MServiceimpl'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10150', 'E', '수정할 메뉴 ID가 없습니다.', 'There is no menu ID to update.', '没有要修改的菜单ID。', '修正するメニューIDがありません。', '기', '시스템 등록 데이터 / 사용: COM11020MServiceimpl', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10160 : 메뉴 저장 처리 건수가 올바르지 않습니다.
merge into sys_message sm
using (select 'JM-ERR-10160' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '메뉴 저장 처리 건수가 올바르지 않습니다.'
      ,sm.message_text_en = 'The number of saved menu records is incorrect.'
      ,sm.message_text_zh = '菜单保存处理件数不正确。'
      ,sm.message_text_ja = 'メニュー保存の処理件数が正しくありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MServiceimpl'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10160', 'E', '메뉴 저장 처리 건수가 올바르지 않습니다.', 'The number of saved menu records is incorrect.', '菜单保存处理件数不正确。', 'メニュー保存の処理件数が正しくありません。', '기', '시스템 등록 데이터 / 사용: COM11020MServiceimpl', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10170 : 메뉴 필수값이 누락되었습니다. {1}
merge into sys_message sm
using (select 'JM-ERR-10170' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '메뉴 필수값이 누락되었습니다. {1}'
      ,sm.message_text_en = 'A required menu value is missing. {1}'
      ,sm.message_text_zh = '缺少菜单必填值。{1}'
      ,sm.message_text_ja = 'メニューの必須値が不足しています。{1}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MServiceimpl ({1} 컬럼명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10170', 'E', '메뉴 필수값이 누락되었습니다. {1}', 'A required menu value is missing. {1}', '缺少菜单必填值。{1}', 'メニューの必須値が不足しています。{1}', '기', '시스템 등록 데이터 / 사용: COM11020MServiceimpl ({1} 컬럼명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.01 마이페이지 : 비밀번호 변경(SYS90020P) · 사용자정보 수정(SYS90030P)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10260 : 새 비밀번호와 비밀번호 확인이 일치하지 않습니다.
merge into sys_message sm
using (select 'NM-ALT-10260' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '새 비밀번호와 비밀번호 확인이 일치하지 않습니다.'
      ,sm.message_text_en = 'The new password and confirmation do not match.'
      ,sm.message_text_zh = '新密码与确认密码不一致。'
      ,sm.message_text_ja = '新しいパスワードと確認用パスワードが一致しません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS90020P'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10260', 'A', '새 비밀번호와 비밀번호 확인이 일치하지 않습니다.', 'The new password and confirmation do not match.', '新密码与确认密码不一致。', '新しいパスワードと確認用パスワードが一致しません。', '기', '시스템 등록 데이터 / 사용: SYS90020P', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10270 : 프로파일 수정 권한이 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10270' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '프로파일 수정 권한이 없습니다.'
      ,sm.message_text_en = 'You do not have permission to modify profiles.'
      ,sm.message_text_zh = '没有修改配置文件的权限。'
      ,sm.message_text_ja = 'プロファイルを変更する権限がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS11010M (권한 없는 버튼 클릭 시 풍선 도움말)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10270', 'A', '프로파일 수정 권한이 없습니다.', 'You do not have permission to modify profiles.', '没有修改配置文件的权限。', 'プロファイルを変更する権限がありません。', '기', '시스템 등록 데이터 / 사용: SYS11010M (권한 없는 버튼 클릭 시 풍선 도움말)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10200 : 비밀번호는 {1}자 이상이며 영문 · 숫자 · 특수문자를 각각 1자 이상 포함하여 입력해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10200' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '비밀번호는 {1}자 이상이며 영문 · 숫자 · 특수문자를 각각 1자 이상 포함하여 입력해 주세요.'
      ,sm.message_text_en = 'Please enter at least {1} characters including at least one letter, one number and one special character.'
      ,sm.message_text_zh = '密码请至少输入{1}个字符，并至少包含一个字母、一个数字和一个特殊字符。'
      ,sm.message_text_ja = 'パスワードは{1}文字以上で、英字・数字・記号をそれぞれ1文字以上含めて入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS90020P ({1} 최소 길이)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10200', 'A', '비밀번호는 {1}자 이상이며 영문 · 숫자 · 특수문자를 각각 1자 이상 포함하여 입력해 주세요.', 'Please enter at least {1} characters including at least one letter, one number and one special character.', '密码请至少输入{1}个字符，并至少包含一个字母、一个数字和一个特殊字符。', 'パスワードは{1}文字以上で、英字・数字・記号をそれぞれ1文字以上含めて入力してください。', '기', '시스템 등록 데이터 / 사용: SYS90020P ({1} 최소 길이)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10210 : 새 비밀번호가 현재 비밀번호와 같습니다.
merge into sys_message sm
using (select 'NM-ALT-10210' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '새 비밀번호가 현재 비밀번호와 같습니다.'
      ,sm.message_text_en = 'The new password is the same as the current password.'
      ,sm.message_text_zh = '新密码与当前密码相同。'
      ,sm.message_text_ja = '新しいパスワードが現在のパスワードと同じです。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS90020P'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10210', 'A', '새 비밀번호가 현재 비밀번호와 같습니다.', 'The new password is the same as the current password.', '新密码与当前密码相同。', '新しいパスワードが現在のパスワードと同じです。', '기', '시스템 등록 데이터 / 사용: SYS90020P', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10220 : 비밀번호가 변경되었습니다. 새 비밀번호로 다시 로그인해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10220' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '비밀번호가 변경되었습니다. 새 비밀번호로 다시 로그인해 주세요.'
      ,sm.message_text_en = 'Your password has been changed. Please log in again with the new password.'
      ,sm.message_text_zh = '密码已更改。请使用新密码重新登录。'
      ,sm.message_text_ja = 'パスワードが変更されました。新しいパスワードで再度ログインしてください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Top (비밀번호 변경 후 로그인 화면 전환)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10220', 'A', '비밀번호가 변경되었습니다. 새 비밀번호로 다시 로그인해 주세요.', 'Your password has been changed. Please log in again with the new password.', '密码已更改。请使用新密码重新登录。', 'パスワードが変更されました。新しいパスワードで再度ログインしてください。', '기', '시스템 등록 데이터 / 사용: Form_Top (비밀번호 변경 후 로그인 화면 전환)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10230 : 이메일 형식이 올바르지 않습니다.
merge into sys_message sm
using (select 'NM-ALT-10230' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이메일 형식이 올바르지 않습니다.'
      ,sm.message_text_en = 'The email format is invalid.'
      ,sm.message_text_zh = '电子邮件格式不正确。'
      ,sm.message_text_ja = 'メールアドレスの形式が正しくありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS90030P'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10230', 'A', '이메일 형식이 올바르지 않습니다.', 'The email format is invalid.', '电子邮件格式不正确。', 'メールアドレスの形式が正しくありません。', '기', '시스템 등록 데이터 / 사용: SYS90030P', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10070 : 비밀번호를 변경하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10070' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '비밀번호를 변경하시겠습니까?'
      ,sm.message_text_en = 'Would you like to change your password?'
      ,sm.message_text_zh = '确定要更改密码吗？'
      ,sm.message_text_ja = 'パスワードを変更しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS90020P'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10070', 'C', '비밀번호를 변경하시겠습니까?', 'Would you like to change your password?', '确定要更改密码吗？', 'パスワードを変更しますか？', '기', '시스템 등록 데이터 / 사용: SYS90020P', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10170 : 현재 비밀번호가 올바르지 않습니다.
merge into sys_message sm
using (select 'JM-ALT-10170' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '현재 비밀번호가 올바르지 않습니다.'
      ,sm.message_text_en = 'The current password is incorrect.'
      ,sm.message_text_zh = '当前密码不正确。'
      ,sm.message_text_ja = '現在のパスワードが正しくありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10170', 'A', '현재 비밀번호가 올바르지 않습니다.', 'The current password is incorrect.', '当前密码不正确。', '現在のパスワードが正しくありません。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10180 : 프로파일을 수정할 권한이 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10180' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '프로파일을 수정할 권한이 없습니다.'
      ,sm.message_text_en = 'You are not authorized to modify profiles.'
      ,sm.message_text_zh = '无权修改配置文件。'
      ,sm.message_text_ja = 'プロファイルの変更権限がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS11010MController (프로파일 PROFILE_EDIT_USER_LIST, 국어 문구는 NM-ALT-10270 과 다르게 : UK01)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10180', 'A', '프로파일을 수정할 권한이 없습니다.', 'You are not authorized to modify profiles.', '无权修改配置文件。', 'プロファイルの変更権限がありません。', '기', '시스템 등록 데이터 / 사용: SYS11010MController (프로파일 PROFILE_EDIT_USER_LIST, 국어 문구는 NM-ALT-10270 과 다르게 : UK01)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10130 : 비밀번호는 {1}자 이상이며 영문 · 숫자 · 특수문자를 각각 1자 이상 포함해야 합니다.
merge into sys_message sm
using (select 'JM-ALT-10130' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '비밀번호는 {1}자 이상이며 영문 · 숫자 · 특수문자를 각각 1자 이상 포함해야 합니다.'
      ,sm.message_text_en = 'The password must be at least {1} characters and include at least one letter, one number and one special character.'
      ,sm.message_text_zh = '密码必须至少为{1}个字符，并至少包含一个字母、一个数字和一个特殊字符。'
      ,sm.message_text_ja = 'パスワードは{1}文字以上で、英字・数字・記号をそれぞれ1文字以上含める必要があります。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MServiceimpl ({1} 최소 길이)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10130', 'A', '비밀번호는 {1}자 이상이며 영문 · 숫자 · 특수문자를 각각 1자 이상 포함해야 합니다.', 'The password must be at least {1} characters and include at least one letter, one number and one special character.', '密码必须至少为{1}个字符，并至少包含一个字母、一个数字和一个特殊字符。', 'パスワードは{1}文字以上で、英字・数字・記号をそれぞれ1文字以上含める必要があります。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl ({1} 최소 길이)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10140 : 새 비밀번호는 현재 비밀번호와 다르게 입력해야 합니다.
merge into sys_message sm
using (select 'JM-ALT-10140' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '새 비밀번호는 현재 비밀번호와 다르게 입력해야 합니다.'
      ,sm.message_text_en = 'The new password must be different from the current password.'
      ,sm.message_text_zh = '新密码必须与当前密码不同。'
      ,sm.message_text_ja = '新しいパスワードは現在のパスワードと異なるものを入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10140', 'A', '새 비밀번호는 현재 비밀번호와 다르게 입력해야 합니다.', 'The new password must be different from the current password.', '新密码必须与当前密码不同。', '新しいパスワードは現在のパスワードと異なるものを入力してください。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10240 : 비밀번호에 사용자ID를 포함할 수 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10240' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '비밀번호에 사용자ID를 포함할 수 없습니다.'
      ,sm.message_text_en = 'The password cannot contain your user ID.'
      ,sm.message_text_zh = '密码中不能包含用户ID。'
      ,sm.message_text_ja = 'パスワードにユーザーIDを含めることはできません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS90020P'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10240', 'A', '비밀번호에 사용자ID를 포함할 수 없습니다.', 'The password cannot contain your user ID.', '密码中不能包含用户ID。', 'パスワードにユーザーIDを含めることはできません。', '기', '시스템 등록 데이터 / 사용: SYS90020P', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10250 : 같은 문자를 연속으로 입력할 수 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10250' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '같은 문자를 연속으로 입력할 수 없습니다.'
      ,sm.message_text_en = 'The same character cannot be entered consecutively.'
      ,sm.message_text_zh = '不能连续输入相同的字符。'
      ,sm.message_text_ja = '同じ文字を連続して入力することはできません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS90020P'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10250', 'A', '같은 문자를 연속으로 입력할 수 없습니다.', 'The same character cannot be entered consecutively.', '不能连续输入相同的字符。', '同じ文字を連続して入力することはできません。', '기', '시스템 등록 데이터 / 사용: SYS90020P', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10150 : 사용자ID가 포함된 비밀번호는 사용할 수 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10150' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '사용자ID가 포함된 비밀번호는 사용할 수 없습니다.'
      ,sm.message_text_en = 'A password containing the user ID cannot be used.'
      ,sm.message_text_zh = '不能使用包含用户ID的密码。'
      ,sm.message_text_ja = 'ユーザーIDを含むパスワードは使用できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10150', 'A', '사용자ID가 포함된 비밀번호는 사용할 수 없습니다.', 'A password containing the user ID cannot be used.', '不能使用包含用户ID的密码。', 'ユーザーIDを含むパスワードは使用できません。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10160 : 같은 문자가 연속된 비밀번호는 사용할 수 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10160' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '같은 문자가 연속된 비밀번호는 사용할 수 없습니다.'
      ,sm.message_text_en = 'A password with consecutive identical characters cannot be used.'
      ,sm.message_text_zh = '不能使用包含连续相同字符的密码。'
      ,sm.message_text_ja = '同じ文字が連続するパスワードは使用できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10160', 'A', '같은 문자가 연속된 비밀번호는 사용할 수 없습니다.', 'A password with consecutive identical characters cannot be used.', '不能使用包含连续相同字符的密码。', '同じ文字が連続するパスワードは使用できません。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [수정] 2026.12.02 메시지번호 중복 정리 (위 내용과 동일, 이 부분만 실행해도 됨)
--   마이페이지 메시지가 코드등록 메시지와 같은 번호를 사용하여 번호 변경
--     NM-ALT-10190 (새 비밀번호 확인 불일치) → NM-ALT-10260
--     JM-ALT-10120 (현재 비밀번호 불일치)     → JM-ALT-10170
--   NM-ALT-10190 · JM-ALT-10120 은 코드등록(시스템 생성유형 수정 · 삭제 불가) 문구로 원복
--   JM-ALT-10120 문구 변경 : NM-ALT-10190 과 같은 문구라 UK01(유형 + 국어 문구) 중복 → 문구 순서 변경
--   실행 순서 유지 (기존 번호 문구를 먼저 바꿔야 새 번호 등록 시 UK01 오류가 나지 않음)
--   NM-ALT-10270 : JM-ALT-10180 문구 변경(프로파일 수정 권한이 없습니다. → 프로파일을 수정할 권한이 없습니다.) 뒤에 다시 등록
--                  (기존 DB 는 JM-ALT-10180 이 같은 문구라 위 [신규] 등록 시 UK01 오류)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10190 : {1} 코드유형은 시스템 생성유형이라 수정 · 삭제할 수 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10190' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 코드유형은 시스템 생성유형이라 수정 · 삭제할 수 없습니다.'
      ,sm.message_text_en = 'Code type {1} is a system type and cannot be modified or deleted.'
      ,sm.message_text_zh = '代码类型{1}为系统生成类型，无法修改或删除。'
      ,sm.message_text_ja = 'コードタイプ{1}はシステム生成タイプのため、変更・削除できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10010M ({1} 코드유형)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10190', 'A', '{1} 코드유형은 시스템 생성유형이라 수정 · 삭제할 수 없습니다.', 'Code type {1} is a system type and cannot be modified or deleted.', '代码类型{1}为系统生成类型，无法修改或删除。', 'コードタイプ{1}はシステム生成タイプのため、変更・削除できません。', '기', '시스템 등록 데이터 / 사용: COM10010M ({1} 코드유형)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10120 : 시스템 생성유형인 {1} 코드유형은 수정 · 삭제할 수 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10120' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '시스템 생성유형인 {1} 코드유형은 수정 · 삭제할 수 없습니다.'
      ,sm.message_text_en = 'Code type {1} is a system type and cannot be modified or deleted.'
      ,sm.message_text_zh = '代码类型{1}为系统生成类型，无法修改或删除。'
      ,sm.message_text_ja = 'コードタイプ{1}はシステム生成タイプのため、変更・削除できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10010MController ({1} 코드유형)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10120', 'A', '시스템 생성유형인 {1} 코드유형은 수정 · 삭제할 수 없습니다.', 'Code type {1} is a system type and cannot be modified or deleted.', '代码类型{1}为系统生成类型，无法修改或删除。', 'コードタイプ{1}はシステム生成タイプのため、変更・削除できません。', '기', '시스템 등록 데이터 / 사용: COM10010MController ({1} 코드유형)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10260 : 새 비밀번호와 비밀번호 확인이 일치하지 않습니다.
merge into sys_message sm
using (select 'NM-ALT-10260' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '새 비밀번호와 비밀번호 확인이 일치하지 않습니다.'
      ,sm.message_text_en = 'The new password and confirmation do not match.'
      ,sm.message_text_zh = '新密码与确认密码不一致。'
      ,sm.message_text_ja = '新しいパスワードと確認用パスワードが一致しません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS90020P'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10260', 'A', '새 비밀번호와 비밀번호 확인이 일치하지 않습니다.', 'The new password and confirmation do not match.', '新密码与确认密码不一致。', '新しいパスワードと確認用パスワードが一致しません。', '기', '시스템 등록 데이터 / 사용: SYS90020P', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10170 : 현재 비밀번호가 올바르지 않습니다.
merge into sys_message sm
using (select 'JM-ALT-10170' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '현재 비밀번호가 올바르지 않습니다.'
      ,sm.message_text_en = 'The current password is incorrect.'
      ,sm.message_text_zh = '当前密码不正确。'
      ,sm.message_text_ja = '現在のパスワードが正しくありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10170', 'A', '현재 비밀번호가 올바르지 않습니다.', 'The current password is incorrect.', '当前密码不正确。', '現在のパスワードが正しくありません。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10270 : 프로파일 수정 권한이 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10270' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '프로파일 수정 권한이 없습니다.'
      ,sm.message_text_en = 'You do not have permission to modify profiles.'
      ,sm.message_text_zh = '没有修改配置文件的权限。'
      ,sm.message_text_ja = 'プロファイルを変更する権限がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS11010M (권한 없는 버튼 클릭 시 풍선 도움말)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10270', 'A', '프로파일 수정 권한이 없습니다.', 'You do not have permission to modify profiles.', '没有修改配置文件的权限。', 'プロファイルを変更する権限がありません。', '기', '시스템 등록 데이터 / 사용: SYS11010M (권한 없는 버튼 클릭 시 풍선 도움말)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.02 법인등록(HRM11010M) 저장 검증 (이 부분만 실행해도 됨)
--   NM-ALT-10280 : 법인등록번호 · 사업자번호 · 대표자 주민번호 형식 확인 ({1} 항목명, {2} [예시] 형식)
--   법인코드 중복은 기존 NM-ALT-10120 (중복된 {1}입니다. {2}) 사용
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10280 : {1} 형식이 올바르지 않습니다. {2}
merge into sys_message sm
using (select 'NM-ALT-10280' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 형식이 올바르지 않습니다. {2}'
      ,sm.message_text_en = 'The format of {1} is invalid. {2}'
      ,sm.message_text_zh = '{1}格式不正确。{2}'
      ,sm.message_text_ja = '{1}の形式が正しくありません。{2}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11010M ({1} 항목명, {2} [예시] 형식)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10280', 'A', '{1} 형식이 올바르지 않습니다. {2}', 'The format of {1} is invalid. {2}', '{1}格式不正确。{2}', '{1}の形式が正しくありません。{2}', '기', '시스템 등록 데이터 / 사용: HRM11010M ({1} 항목명, {2} [예시] 형식)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.02 엑셀 다운로드 · 업로드 (libGrid.js gfn_excelExport · gfn_excelImport)
--   NM-ALT-10280 은 법인등록(HRM11010M) 메시지와 번호가 겹쳐 엑셀 메시지를 NM-ALT-10320 으로 변경
-- ------------------------------------------------------------------------------------------------

-- NM-INF-10020 : 엑셀 파일에서 {1}건을 불러왔습니다. 확인 후 저장해 주세요.
merge into sys_message sm
using (select 'NM-INF-10020' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'I'
      ,sm.message_text_ko = '엑셀 파일에서 {1}건을 불러왔습니다. 확인 후 저장해 주세요.'
      ,sm.message_text_en = 'Loaded {1} rows from the Excel file. Please check and save.'
      ,sm.message_text_zh = '已从Excel文件读取{1}条数据。请确认后保存。'
      ,sm.message_text_ja = 'Excelファイルから{1}件を読み込みました。確認後に保存してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport ({1} 건수)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-INF-10020', 'I', '엑셀 파일에서 {1}건을 불러왔습니다. 확인 후 저장해 주세요.', 'Loaded {1} rows from the Excel file. Please check and save.', '已从Excel文件读取{1}条数据。请确认后保存。', 'Excelファイルから{1}件を読み込みました。確認後に保存してください。', '기', '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport ({1} 건수)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10320 : 엑셀 첫 줄의 제목과 맞는 항목이 없습니다. 엑셀다운로드한 파일을 양식으로 사용해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10320' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 첫 줄의 제목과 맞는 항목이 없습니다. 엑셀다운로드한 파일을 양식으로 사용해 주세요.'
      ,sm.message_text_en = 'No column matches the titles in the first row of the Excel file. Please use a file downloaded with Excel Download as the template.'
      ,sm.message_text_zh = 'Excel第一行的标题与项目不匹配。请使用通过Excel下载的文件作为模板。'
      ,sm.message_text_ja = 'Excelの1行目のタイトルと一致する項目がありません。Excelダウンロードしたファイルを様式として使用してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10320', 'A', '엑셀 첫 줄의 제목과 맞는 항목이 없습니다. 엑셀다운로드한 파일을 양식으로 사용해 주세요.', 'No column matches the titles in the first row of the Excel file. Please use a file downloaded with Excel Download as the template.', 'Excel第一行的标题与项目不匹配。请使用通过Excel下载的文件作为模板。', 'Excelの1行目のタイトルと一致する項目がありません。Excelダウンロードしたファイルを様式として使用してください。', '기', '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10290 : 엑셀 파일에 불러올 데이터가 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10290' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 파일에 불러올 데이터가 없습니다.'
      ,sm.message_text_en = 'There is no data to load in the Excel file.'
      ,sm.message_text_zh = 'Excel文件中没有可读取的数据。'
      ,sm.message_text_ja = 'Excelファイルに読み込むデータがありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10290', 'A', '엑셀 파일에 불러올 데이터가 없습니다.', 'There is no data to load in the Excel file.', 'Excel文件中没有可读取的数据。', 'Excelファイルに読み込むデータがありません。', '기', '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10300 : 다운로드할 데이터가 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10300' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '다운로드할 데이터가 없습니다.'
      ,sm.message_text_en = 'There is no data to download.'
      ,sm.message_text_zh = '没有可下载的数据。'
      ,sm.message_text_ja = 'ダウンロードするデータがありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: libGrid.js gfn_excelExport'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10300', 'A', '다운로드할 데이터가 없습니다.', 'There is no data to download.', '没有可下载的数据。', 'ダウンロードするデータがありません。', '기', '시스템 등록 데이터 / 사용: libGrid.js gfn_excelExport', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10310 : 엑셀 파일을 읽을 수 없습니다. 파일명에 특수문자( [ ] ( ) ; 등)가 없는지, xlsx 파일인지 확인해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10310' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 파일을 읽을 수 없습니다. 파일명에 특수문자( [ ] ( ) ; 등)가 없는지, xlsx 파일인지 확인해 주세요.'
      ,sm.message_text_en = 'Unable to read the Excel file. Check that the file name has no special characters ( [ ] ( ) ; etc.) and that it is an xlsx file.'
      ,sm.message_text_zh = '无法读取Excel文件。请确认文件名中没有特殊字符（[ ] ( ) ; 等）且为xlsx文件。'
      ,sm.message_text_ja = 'Excelファイルを読み込めません。ファイル名に特殊文字（[ ] ( ) ; など）がないか、xlsxファイルか確認してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport (XENI 오류)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10310', 'A', '엑셀 파일을 읽을 수 없습니다. 파일명에 특수문자( [ ] ( ) ; 등)가 없는지, xlsx 파일인지 확인해 주세요.', 'Unable to read the Excel file. Check that the file name has no special characters ( [ ] ( ) ; etc.) and that it is an xlsx file.', '无法读取Excel文件。请确认文件名中没有特殊字符（[ ] ( ) ; 等）且为xlsx文件。', 'Excelファイルを読み込めません。ファイル名に特殊文字（[ ] ( ) ; など）がないか、xlsxファイルか確認してください。', '기', '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport (XENI 오류)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.03 권한등록(COM11020M) (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10330 : 권한을 저장한 뒤 메뉴를 지정할 수 있습니다.
merge into sys_message sm
using (select 'NM-ALT-10330' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '권한을 저장한 뒤 메뉴를 지정할 수 있습니다.'
      ,sm.message_text_en = 'You can assign menus after saving the authority.'
      ,sm.message_text_zh = '保存权限后才能指定菜单。'
      ,sm.message_text_ja = '権限を保存した後にメニューを指定できます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M 신규 권한 선택 시 메뉴 목록 안내'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10330', 'A', '권한을 저장한 뒤 메뉴를 지정할 수 있습니다.', 'You can assign menus after saving the authority.', '保存权限后才能指定菜单。', '権限を保存した後にメニューを指定できます。', '기', '시스템 등록 데이터 / 사용: COM11020M 신규 권한 선택 시 메뉴 목록 안내', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.03 사용자등록(COM11010M) (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10340 : {1} 사용자에 권한을 1개 이상 등록해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10340' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 사용자에 권한을 1개 이상 등록해 주세요.'
      ,sm.message_text_en = 'Please register at least one authority for user {1}.'
      ,sm.message_text_zh = '请为用户{1}登记至少一个权限。'
      ,sm.message_text_ja = 'ユーザー{1}に権限を1つ以上登録してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010M 저장 검증 ({1} 사용자ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10340', 'A', '{1} 사용자에 권한을 1개 이상 등록해 주세요.', 'Please register at least one authority for user {1}.', '请为用户{1}登记至少一个权限。', 'ユーザー{1}に権限を1つ以上登録してください。', '기', '시스템 등록 데이터 / 사용: COM11010M 저장 검증 ({1} 사용자ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10350 : 비밀번호를 초기화할 사용자를 선택해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10350' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '비밀번호를 초기화할 사용자를 선택해 주세요.'
      ,sm.message_text_en = 'Please select the users whose password will be reset.'
      ,sm.message_text_zh = '请选择要重置密码的用户。'
      ,sm.message_text_ja = 'パスワードを初期化するユーザーを選択してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010M 비밀번호 초기화 (저장된 사용자만)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10350', 'A', '비밀번호를 초기화할 사용자를 선택해 주세요.', 'Please select the users whose password will be reset.', '请选择要重置密码的用户。', 'パスワードを初期化するユーザーを選択してください。', '기', '시스템 등록 데이터 / 사용: COM11010M 비밀번호 초기화 (저장된 사용자만)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10360 : 비밀번호를 초기화했습니다. ({1}명)
merge into sys_message sm
using (select 'NM-ALT-10360' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '비밀번호를 초기화했습니다. ({1}명)'
      ,sm.message_text_en = 'The password has been reset. ({1} users)'
      ,sm.message_text_zh = '密码已重置。（{1}名）'
      ,sm.message_text_ja = 'パスワードを初期化しました。（{1}名）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010M 비밀번호 초기화 완료 ({1} 인원)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10360', 'A', '비밀번호를 초기화했습니다. ({1}명)', 'The password has been reset. ({1} users)', '密码已重置。（{1}名）', 'パスワードを初期化しました。（{1}名）', '기', '시스템 등록 데이터 / 사용: COM11010M 비밀번호 초기화 완료 ({1} 인원)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10080 : 선택한 사용자 {1}명의 비밀번호를 초기화하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10080' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '선택한 사용자 {1}명의 비밀번호를 초기화하시겠습니까?'
      ,sm.message_text_en = 'Reset the password of the {1} selected users?'
      ,sm.message_text_zh = '要重置所选{1}名用户的密码吗？'
      ,sm.message_text_ja = '選択したユーザー{1}名のパスワードを初期化しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010M 비밀번호 초기화 확인 ({1} 인원)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10080', 'C', '선택한 사용자 {1}명의 비밀번호를 초기화하시겠습니까?', 'Reset the password of the {1} selected users?', '要重置所选{1}名用户的密码吗？', '選択したユーザー{1}名のパスワードを初期化しますか？', '기', '시스템 등록 데이터 / 사용: COM11010M 비밀번호 초기화 확인 ({1} 인원)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10190 : {1} 사용자는 권한이 1개 이상 있어야 합니다.
merge into sys_message sm
using (select 'JM-ALT-10190' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 사용자는 권한이 1개 이상 있어야 합니다.'
      ,sm.message_text_en = 'User {1} must have at least one authority.'
      ,sm.message_text_zh = '用户{1}必须至少拥有一个权限。'
      ,sm.message_text_ja = 'ユーザー{1}には権限が1つ以上必要です。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010MController 저장 검증 ({1} 사용자ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10190', 'A', '{1} 사용자는 권한이 1개 이상 있어야 합니다.', 'User {1} must have at least one authority.', '用户{1}必须至少拥有一个权限。', 'ユーザー{1}には権限が1つ以上必要です。', '기', '시스템 등록 데이터 / 사용: COM11010MController 저장 검증 ({1} 사용자ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10200 : {1} 사용자에 같은 권한(권한ID {2})이 두 번 지정되었습니다.
merge into sys_message sm
using (select 'JM-ALT-10200' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 사용자에 같은 권한(권한ID {2})이 두 번 지정되었습니다.'
      ,sm.message_text_en = 'The same authority (ID {2}) is assigned twice to user {1}.'
      ,sm.message_text_zh = '同一权限（权限ID {2}）被重复指定给用户{1}。'
      ,sm.message_text_ja = 'ユーザー{1}に同じ権限（権限ID {2}）が二重に指定されています。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010MController 저장 검증 ({1} 사용자ID, {2} 권한ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10200', 'A', '{1} 사용자에 같은 권한(권한ID {2})이 두 번 지정되었습니다.', 'The same authority (ID {2}) is assigned twice to user {1}.', '同一权限（权限ID {2}）被重复指定给用户{1}。', 'ユーザー{1}に同じ権限（権限ID {2}）が二重に指定されています。', '기', '시스템 등록 데이터 / 사용: COM11010MController 저장 검증 ({1} 사용자ID, {2} 권한ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10210 : 초기 비밀번호 프로파일(USER_INIT_PASSWORD)이 등록되지 않았습니다.
merge into sys_message sm
using (select 'JM-ALT-10210' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '초기 비밀번호 프로파일(USER_INIT_PASSWORD)이 등록되지 않았습니다.'
      ,sm.message_text_en = 'The initial password profile (USER_INIT_PASSWORD) is not registered.'
      ,sm.message_text_zh = '未登记初始密码配置文件（USER_INIT_PASSWORD）。'
      ,sm.message_text_ja = '初期パスワードのプロファイル（USER_INIT_PASSWORD）が登録されていません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010MController 신규 사용자 · 비밀번호 초기화'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10210', 'A', '초기 비밀번호 프로파일(USER_INIT_PASSWORD)이 등록되지 않았습니다.', 'The initial password profile (USER_INIT_PASSWORD) is not registered.', '未登记初始密码配置文件（USER_INIT_PASSWORD）。', '初期パスワードのプロファイル（USER_INIT_PASSWORD）が登録されていません。', '기', '시스템 등록 데이터 / 사용: COM11010MController 신규 사용자 · 비밀번호 초기화', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10220 : 로그인한 본인 계정은 삭제할 수 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10220' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '로그인한 본인 계정은 삭제할 수 없습니다.'
      ,sm.message_text_en = 'You cannot delete the account you are logged in with.'
      ,sm.message_text_zh = '不能删除当前登录的本人账户。'
      ,sm.message_text_ja = 'ログイン中の本人アカウントは削除できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010MController 사용자 삭제'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10220', 'A', '로그인한 본인 계정은 삭제할 수 없습니다.', 'You cannot delete the account you are logged in with.', '不能删除当前登录的本人账户。', 'ログイン中の本人アカウントは削除できません。', '기', '시스템 등록 데이터 / 사용: COM11010MController 사용자 삭제', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [삭제] 2026.12.04 사용자등록(COM11010M) 비밀번호 설정 팝업(COM11010P) 삭제 (이 부분만 실행해도 됨)
--   2026.12.03 에 추가한 NM-ALT-10370 (저장한 사용자만 비밀번호를 설정할 수 있습니다.) · NM-ALT-10380 (비밀번호를 설정했습니다.) 삭제
--   등록하지 않았으면 0건 삭제 (오류 없음), 두 번호는 다음 메시지에 다시 사용 가능
-- ------------------------------------------------------------------------------------------------
delete from sys_message
 where message_num in ('NM-ALT-10370', 'NM-ALT-10380')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.04 권한등록(COM11020M) 엑셀업로드 (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-CNF-10090 : 엑셀 파일의 권한 {1}건, 메뉴 {2}건을 저장하시겠습니까? 같은 권한명은 엑셀 내용으로 덮어씁니다.
merge into sys_message sm
using (select 'NM-CNF-10090' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '엑셀 파일의 권한 {1}건, 메뉴 {2}건을 저장하시겠습니까? 같은 권한명은 엑셀 내용으로 덮어씁니다.'
      ,sm.message_text_en = 'Save {1} authorities and {2} menus from the Excel file? Authorities with the same name will be overwritten.'
      ,sm.message_text_zh = '要保存Excel文件中的权限{1}条、菜单{2}条吗？同名权限将被Excel内容覆盖。'
      ,sm.message_text_ja = 'Excelファイルの権限{1}件、メニュー{2}件を保存しますか？同じ権限名はExcelの内容で上書きします。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M 엑셀업로드 저장 확인 ({1} 권한 건수, {2} 메뉴 건수)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10090', 'C', '엑셀 파일의 권한 {1}건, 메뉴 {2}건을 저장하시겠습니까? 같은 권한명은 엑셀 내용으로 덮어씁니다.', 'Save {1} authorities and {2} menus from the Excel file? Authorities with the same name will be overwritten.', '要保存Excel文件中的权限{1}条、菜单{2}条吗？同名权限将被Excel内容覆盖。', 'Excelファイルの権限{1}件、メニュー{2}件を保存しますか？同じ権限名はExcelの内容で上書きします。', '기', '시스템 등록 데이터 / 사용: COM11020M 엑셀업로드 저장 확인 ({1} 권한 건수, {2} 메뉴 건수)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10230 : 권한목록에 없는 권한명입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10230' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '권한목록에 없는 권한명입니다. ({1})'
      ,sm.message_text_en = 'The authority name is not in the authority list. ({1})'
      ,sm.message_text_zh = '权限列表中没有该权限名。（{1}）'
      ,sm.message_text_ja = '権限一覧にない権限名です。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MController 엑셀업로드 ({1} 권한명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10230', 'A', '권한목록에 없는 권한명입니다. ({1})', 'The authority name is not in the authority list. ({1})', '权限列表中没有该权限名。（{1}）', '権限一覧にない権限名です。（{1}）', '기', '시스템 등록 데이터 / 사용: COM11020MController 엑셀업로드 ({1} 권한명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10240 : 메뉴에 등록되지 않은 프로그램ID입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10240' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '메뉴에 등록되지 않은 프로그램ID입니다. ({1})'
      ,sm.message_text_en = 'The program ID is not registered in the menu. ({1})'
      ,sm.message_text_zh = '该程序ID未在菜单中登记。（{1}）'
      ,sm.message_text_ja = 'メニューに登録されていないプログラムIDです。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MController 엑셀업로드 ({1} 프로그램ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10240', 'A', '메뉴에 등록되지 않은 프로그램ID입니다. ({1})', 'The program ID is not registered in the menu. ({1})', '该程序ID未在菜单中登记。（{1}）', 'メニューに登録されていないプログラムIDです。（{1}）', '기', '시스템 등록 데이터 / 사용: COM11020MController 엑셀업로드 ({1} 프로그램ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10250 : 엑셀에 같은 권한명이 두 번 이상 있습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10250' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀에 같은 권한명이 두 번 이상 있습니다. ({1})'
      ,sm.message_text_en = 'The same authority name appears more than once in the Excel file. ({1})'
      ,sm.message_text_zh = 'Excel中有重复的权限名。（{1}）'
      ,sm.message_text_ja = 'Excelに同じ権限名が2回以上あります。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MController 엑셀업로드 ({1} 권한명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10250', 'A', '엑셀에 같은 권한명이 두 번 이상 있습니다. ({1})', 'The same authority name appears more than once in the Excel file. ({1})', 'Excel中有重复的权限名。（{1}）', 'Excelに同じ権限名が2回以上あります。（{1}）', '기', '시스템 등록 데이터 / 사용: COM11020MController 엑셀업로드 ({1} 권한명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10260 : 엑셀 파일을 찾을 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10260' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 파일을 찾을 수 없습니다. ({1})'
      ,sm.message_text_en = 'The Excel file could not be found. ({1})'
      ,sm.message_text_zh = '找不到Excel文件。（{1}）'
      ,sm.message_text_ja = 'Excelファイルが見つかりません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020MController.readExcelSheet ({1} 파일 경로)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10260', 'A', '엑셀 파일을 찾을 수 없습니다. ({1})', 'The Excel file could not be found. ({1})', '找不到Excel文件。（{1}）', 'Excelファイルが見つかりません。（{1}）', '기', '시스템 등록 데이터 / 사용: COM11020MController.readExcelSheet ({1} 파일 경로)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10370 : 엑셀 파일에서 {1} 시트를 읽을 수 없습니다. 시트 이름과 파일(xlsx, 파일명 특수문자 없음)을 확인해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10370' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 파일에서 {1} 시트를 읽을 수 없습니다. 시트 이름과 파일(xlsx, 파일명 특수문자 없음)을 확인해 주세요.'
      ,sm.message_text_en = 'Unable to read the {1} sheet from the Excel file. Check the sheet name and the file (xlsx, no special characters in the file name).'
      ,sm.message_text_zh = '无法从Excel文件读取{1}工作表。请确认工作表名称和文件（xlsx，文件名无特殊字符）。'
      ,sm.message_text_ja = 'Excelファイルから{1}シートを読み込めません。シート名とファイル（xlsx、ファイル名に特殊文字なし）を確認してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M 엑셀업로드 ({1} 시트명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10370', 'A', '엑셀 파일에서 {1} 시트를 읽을 수 없습니다. 시트 이름과 파일(xlsx, 파일명 특수문자 없음)을 확인해 주세요.', 'Unable to read the {1} sheet from the Excel file. Check the sheet name and the file (xlsx, no special characters in the file name).', '无法从Excel文件读取{1}工作表。请确认工作表名称和文件（xlsx，文件名无特殊字符）。', 'Excelファイルから{1}シートを読み込めません。シート名とファイル（xlsx、ファイル名に特殊文字なし）を確認してください。', '기', '시스템 등록 데이터 / 사용: COM11020M 엑셀업로드 ({1} 시트명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.04 공지사항(SYS14010M 등록 · SYS14010P 팝업 · 홈 공지사항 · 로그인 팝업) (이 부분만 실행해도 됨)
--   삭제 확인 NM-CNF-10000, 필수 NM-ALT-10010, 게시기간 NM-ALT-10170, 다른 공지 선택 시 첨부 변경 NM-CNF-10060 은 기존 메시지 사용
--   번호는 2026.12.04 권한등록 엑셀 메시지(NM-ALT-10370 · JM-ALT-10260) 뒤 간격을 두고 NM-ALT-10400 · JM-ALT-10300 · JM-ERR-10180 부터 사용
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-10400 : 첨부파일은 {1}MB 이하만 올릴 수 있습니다. ({2})
merge into sys_message sm
using (select 'NM-ALT-10400' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '첨부파일은 {1}MB 이하만 올릴 수 있습니다. ({2})'
      ,sm.message_text_en = 'Attachments must be {1}MB or smaller. ({2})'
      ,sm.message_text_zh = '附件不能超过{1}MB。（{2}）'
      ,sm.message_text_ja = '添付ファイルは{1}MB以下のみアップロードできます。（{2}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010M 파일추가 ({1} 최대 MB, {2} 파일명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10400', 'A', '첨부파일은 {1}MB 이하만 올릴 수 있습니다. ({2})', 'Attachments must be {1}MB or smaller. ({2})', '附件不能超过{1}MB。（{2}）', '添付ファイルは{1}MB以下のみアップロードできます。（{2}）', '기', '시스템 등록 데이터 / 사용: SYS14010M 파일추가 ({1} 최대 MB, {2} 파일명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10410 : 올릴 수 없는 파일 형식입니다. ({1}) 가능한 형식 : {2}
merge into sys_message sm
using (select 'NM-ALT-10410' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '올릴 수 없는 파일 형식입니다. ({1}) 가능한 형식 : {2}'
      ,sm.message_text_en = 'This file type cannot be uploaded. ({1}) Allowed types: {2}'
      ,sm.message_text_zh = '无法上传该文件格式。（{1}）可用格式：{2}'
      ,sm.message_text_ja = 'アップロードできないファイル形式です。（{1}）使用可能な形式：{2}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010M 파일추가 ({1} 파일명, {2} 프로파일 NOTICE_FILE_EXT)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10410', 'A', '올릴 수 없는 파일 형식입니다. ({1}) 가능한 형식 : {2}', 'This file type cannot be uploaded. ({1}) Allowed types: {2}', '无法上传该文件格式。（{1}）可用格式：{2}', 'アップロードできないファイル形式です。（{1}）使用可能な形式：{2}', '기', '시스템 등록 데이터 / 사용: SYS14010M 파일추가 ({1} 파일명, {2} 프로파일 NOTICE_FILE_EXT)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10420 : 공지사항은 저장했지만 첨부파일 {1}개를 올리지 못했습니다. {2}
merge into sys_message sm
using (select 'NM-ALT-10420' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '공지사항은 저장했지만 첨부파일 {1}개를 올리지 못했습니다. {2}'
      ,sm.message_text_en = 'The notice was saved, but {1} attachment(s) could not be uploaded. {2}'
      ,sm.message_text_zh = '公告已保存，但有{1}个附件未能上传。{2}'
      ,sm.message_text_ja = 'お知らせは保存しましたが、添付ファイル{1}件をアップロードできませんでした。{2}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010M 저장 후 첨부파일 올리기 실패 ({1} 건수, {2} 파일명 · 사유)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10420', 'A', '공지사항은 저장했지만 첨부파일 {1}개를 올리지 못했습니다. {2}', 'The notice was saved, but {1} attachment(s) could not be uploaded. {2}', '公告已保存，但有{1}个附件未能上传。{2}', 'お知らせは保存しましたが、添付ファイル{1}件をアップロードできませんでした。{2}', '기', '시스템 등록 데이터 / 사용: SYS14010M 저장 후 첨부파일 올리기 실패 ({1} 건수, {2} 파일명 · 사유)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10430 : 게시 중인 공지사항이 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10430' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '게시 중인 공지사항이 없습니다.'
      ,sm.message_text_en = 'There are no notices currently posted.'
      ,sm.message_text_zh = '没有正在发布的公告。'
      ,sm.message_text_ja = '掲載中のお知らせはありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010P 공지사항 팝업, Form_Work 홈 공지사항 더보기'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10430', 'A', '게시 중인 공지사항이 없습니다.', 'There are no notices currently posted.', '没有正在发布的公告。', '掲載中のお知らせはありません。', '기', '시스템 등록 데이터 / 사용: SYS14010P 공지사항 팝업, Form_Work 홈 공지사항 더보기', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10440 : 첨부파일을 선택해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10440' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '첨부파일을 선택해 주세요.'
      ,sm.message_text_en = 'Please select an attachment.'
      ,sm.message_text_zh = '请选择附件。'
      ,sm.message_text_ja = '添付ファイルを選択してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010M 파일삭제 · 내려받기, SYS14010P 내려받기'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10440', 'A', '첨부파일을 선택해 주세요.', 'Please select an attachment.', '请选择附件。', '添付ファイルを選択してください。', '기', '시스템 등록 데이터 / 사용: SYS14010M 파일삭제 · 내려받기, SYS14010P 내려받기', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10450 : 저장하지 않은 첨부파일은 내려받을 수 없습니다. 저장한 뒤 내려받아 주세요.
merge into sys_message sm
using (select 'NM-ALT-10450' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '저장하지 않은 첨부파일은 내려받을 수 없습니다. 저장한 뒤 내려받아 주세요.'
      ,sm.message_text_en = 'Unsaved attachments cannot be downloaded. Please save first.'
      ,sm.message_text_zh = '未保存的附件无法下载。请保存后再下载。'
      ,sm.message_text_ja = '保存していない添付ファイルはダウンロードできません。保存してからダウンロードしてください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010M 내려받기 (추가만 하고 저장 전 파일)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10450', 'A', '저장하지 않은 첨부파일은 내려받을 수 없습니다. 저장한 뒤 내려받아 주세요.', 'Unsaved attachments cannot be downloaded. Please save first.', '未保存的附件无法下载。请保存后再下载。', '保存していない添付ファイルはダウンロードできません。保存してからダウンロードしてください。', '기', '시스템 등록 데이터 / 사용: SYS14010M 내려받기 (추가만 하고 저장 전 파일)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10300 : 첨부파일 크기가 {1}MB를 넘습니다. ({2})
merge into sys_message sm
using (select 'JM-ALT-10300' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '첨부파일 크기가 {1}MB를 넘습니다. ({2})'
      ,sm.message_text_en = 'The attachment exceeds {1}MB. ({2})'
      ,sm.message_text_zh = '附件大小超过{1}MB。（{2}）'
      ,sm.message_text_ja = '添付ファイルのサイズが{1}MBを超えています。（{2}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010MController.saveNoticeFile ({1} 최대 MB, {2} 파일명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10300', 'A', '첨부파일 크기가 {1}MB를 넘습니다. ({2})', 'The attachment exceeds {1}MB. ({2})', '附件大小超过{1}MB。（{2}）', '添付ファイルのサイズが{1}MBを超えています。（{2}）', '기', '시스템 등록 데이터 / 사용: SYS14010MController.saveNoticeFile ({1} 최대 MB, {2} 파일명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10310 : 허용되지 않은 첨부파일 형식입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10310' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '허용되지 않은 첨부파일 형식입니다. ({1})'
      ,sm.message_text_en = 'The attachment file type is not allowed. ({1})'
      ,sm.message_text_zh = '不允许的附件格式。（{1}）'
      ,sm.message_text_ja = '許可されていない添付ファイル形式です。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010MController.saveNoticeFile ({1} 파일명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10310', 'A', '허용되지 않은 첨부파일 형식입니다. ({1})', 'The attachment file type is not allowed. ({1})', '不允许的附件格式。（{1}）', '許可されていない添付ファイル形式です。（{1}）', '기', '시스템 등록 데이터 / 사용: SYS14010MController.saveNoticeFile ({1} 파일명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10320 : 첨부파일을 찾을 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10320' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '첨부파일을 찾을 수 없습니다. ({1})'
      ,sm.message_text_en = 'The attachment could not be found. ({1})'
      ,sm.message_text_zh = '找不到附件。（{1}）'
      ,sm.message_text_ja = '添付ファイルが見つかりません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010MController.downloadNoticeFile ({1} 파일명 또는 번호)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10320', 'A', '첨부파일을 찾을 수 없습니다. ({1})', 'The attachment could not be found. ({1})', '找不到附件。（{1}）', '添付ファイルが見つかりません。（{1}）', '기', '시스템 등록 데이터 / 사용: SYS14010MController.downloadNoticeFile ({1} 파일명 또는 번호)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10330 : 공지사항을 찾을 수 없습니다. 다시 조회해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10330' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '공지사항을 찾을 수 없습니다. 다시 조회해 주세요.'
      ,sm.message_text_en = 'The notice could not be found. Please search again.'
      ,sm.message_text_zh = '找不到公告。请重新查询。'
      ,sm.message_text_ja = 'お知らせが見つかりません。もう一度検索してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010MController.saveNoticeFile (삭제된 공지 · 잘못된 공지ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10330', 'A', '공지사항을 찾을 수 없습니다. 다시 조회해 주세요.', 'The notice could not be found. Please search again.', '找不到公告。请重新查询。', 'お知らせが見つかりません。もう一度検索してください。', '기', '시스템 등록 데이터 / 사용: SYS14010MController.saveNoticeFile (삭제된 공지 · 잘못된 공지ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ERR-10180 : 첨부파일 저장 폴더를 사용할 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ERR-10180' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'E'
      ,sm.message_text_ko = '첨부파일 저장 폴더를 사용할 수 없습니다. ({1})'
      ,sm.message_text_en = 'The attachment storage folder cannot be used. ({1})'
      ,sm.message_text_zh = '无法使用附件保存文件夹。（{1}）'
      ,sm.message_text_ja = '添付ファイルの保存フォルダを使用できません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010MController (프로파일 NOTICE_FILE_PATH, {1} 폴더)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ERR-10180', 'E', '첨부파일 저장 폴더를 사용할 수 없습니다. ({1})', 'The attachment storage folder cannot be used. ({1})', '无法使用附件保存文件夹。（{1}）', '添付ファイルの保存フォルダを使用できません。（{1}）', '기', '시스템 등록 데이터 / 사용: SYS14010MController (프로파일 NOTICE_FILE_PATH, {1} 폴더)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.04 사용자등록(COM11010M) 사용하지 않는 권한 지정 불가 (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- JM-ALT-10270 : 사용하지 않는 권한은 지정할 수 없습니다. ({1} 사용자, 권한ID {2})
merge into sys_message sm
using (select 'JM-ALT-10270' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '사용하지 않는 권한은 지정할 수 없습니다. ({1} 사용자, 권한ID {2})'
      ,sm.message_text_en = 'An authority that is not in use cannot be assigned. (user {1}, authority ID {2})'
      ,sm.message_text_zh = '不能指定未使用的权限。（用户{1}，权限ID {2}）'
      ,sm.message_text_ja = '使用していない権限は指定できません。（ユーザー{1}、権限ID {2}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010MController 저장 검증 ({1} 사용자ID, {2} 권한ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10270', 'A', '사용하지 않는 권한은 지정할 수 없습니다. ({1} 사용자, 권한ID {2})', 'An authority that is not in use cannot be assigned. (user {1}, authority ID {2})', '不能指定未使用的权限。（用户{1}，权限ID {2}）', '使用していない権限は指定できません。（ユーザー{1}、権限ID {2}）', '기', '시스템 등록 데이터 / 사용: COM11010MController 저장 검증 ({1} 사용자ID, {2} 권한ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.07 사용자등록(COM11010M) 이메일 · 휴대폰번호 형식 서버 확인 (이 부분만 실행해도 됨)
--   화면 확인은 기존 NM-ALT-10230 (이메일) · NM-ALT-10280 ({1} 형식이 올바르지 않습니다. {2}) 사용
-- ------------------------------------------------------------------------------------------------

-- JM-ALT-10280 : {1} 사용자의 {2} 형식이 올바르지 않습니다.
merge into sys_message sm
using (select 'JM-ALT-10280' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 사용자의 {2} 형식이 올바르지 않습니다.'
      ,sm.message_text_en = 'The {2} format of user {1} is invalid.'
      ,sm.message_text_zh = '用户{1}的{2}格式不正确。'
      ,sm.message_text_ja = 'ユーザー{1}の{2}の形式が正しくありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11010MController 저장 검증 ({1} 사용자ID, {2} 이메일 · 휴대폰번호)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10280', 'A', '{1} 사용자의 {2} 형식이 올바르지 않습니다.', 'The {2} format of user {1} is invalid.', '用户{1}的{2}格式不正确。', 'ユーザー{1}の{2}の形式が正しくありません。', '기', '시스템 등록 데이터 / 사용: COM11010MController 저장 검증 ({1} 사용자ID, {2} 이메일 · 휴대폰번호)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.07 권한등록(COM11020M) 신규 메뉴 가져오기 · 메뉴 목록 초기화 (이 부분만 실행해도 됨)
--   NM-ALT-10400 ~ 10450 은 공지사항(팀원) 사용 중 → NM-ALT-10460 부터 사용
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10390 : 새로 추가된 메뉴가 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10390' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '새로 추가된 메뉴가 없습니다.'
      ,sm.message_text_en = 'There are no newly added menus.'
      ,sm.message_text_zh = '没有新增的菜单。'
      ,sm.message_text_ja = '新しく追加されたメニューはありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M [신규 메뉴 가져오기]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10390', 'A', '새로 추가된 메뉴가 없습니다.', 'There are no newly added menus.', '没有新增的菜单。', '新しく追加されたメニューはありません。', '기', '시스템 등록 데이터 / 사용: COM11020M [신규 메뉴 가져오기]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10460 : 신규 메뉴 {1}건을 가져왔습니다. 저장해야 반영됩니다.
merge into sys_message sm
using (select 'NM-ALT-10460' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '신규 메뉴 {1}건을 가져왔습니다. 저장해야 반영됩니다.'
      ,sm.message_text_en = '{1} new menus have been loaded. Save to apply the changes.'
      ,sm.message_text_zh = '已加载{1}个新菜单。保存后生效。'
      ,sm.message_text_ja = '新規メニューを{1}件取り込みました。保存すると反映されます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M [신규 메뉴 가져오기] ({1} 건수)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10460', 'A', '신규 메뉴 {1}건을 가져왔습니다. 저장해야 반영됩니다.', '{1} new menus have been loaded. Save to apply the changes.', '已加载{1}个新菜单。保存后生效。', '新規メニューを{1}件取り込みました。保存すると反映されます。', '기', '시스템 등록 데이터 / 사용: COM11020M [신규 메뉴 가져오기] ({1} 건수)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10470 : 가져온 메뉴가 없습니다. [신규 메뉴 가져오기]로 메뉴를 추가해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10470' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '가져온 메뉴가 없습니다. [신규 메뉴 가져오기]로 메뉴를 추가해 주세요.'
      ,sm.message_text_en = 'No menus have been loaded. Please add menus with [Load New Menus].'
      ,sm.message_text_zh = '没有已加载的菜单。请通过[获取新菜单]添加菜单。'
      ,sm.message_text_ja = '取り込んだメニューがありません。[新規メニュー取込]でメニューを追加してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M 메뉴 목록 제목 옆 안내'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10470', 'A', '가져온 메뉴가 없습니다. [신규 메뉴 가져오기]로 메뉴를 추가해 주세요.', 'No menus have been loaded. Please add menus with [Load New Menus].', '没有已加载的菜单。请通过[获取新菜单]添加菜单。', '取り込んだメニューがありません。[新規メニュー取込]でメニューを追加してください。', '기', '시스템 등록 데이터 / 사용: COM11020M 메뉴 목록 제목 옆 안내', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10100 : 메뉴 목록의 사용 · 버튼 체크를 기본값으로 초기화하시겠습니까? (메뉴등록에서 체크한 버튼, 시스템 메뉴는 해제)
merge into sys_message sm
using (select 'NM-CNF-10100' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '메뉴 목록의 사용 · 버튼 체크를 기본값으로 초기화하시겠습니까? (메뉴등록에서 체크한 버튼, 시스템 메뉴는 해제)'
      ,sm.message_text_en = 'Reset the use and button checks in the menu list to the defaults? (buttons checked in Menu Registration; system menus are cleared)'
      ,sm.message_text_zh = '要将菜单列表的使用 · 按钮勾选重置为默认值吗？（菜单登记中勾选的按钮，系统菜单取消勾选）'
      ,sm.message_text_ja = 'メニュー一覧の使用 · ボタンのチェックを初期値に戻しますか？（メニュー登録でチェックしたボタン、システムメニューは解除）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11020M 메뉴 목록 [초기화]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10100', 'C', '메뉴 목록의 사용 · 버튼 체크를 기본값으로 초기화하시겠습니까? (메뉴등록에서 체크한 버튼, 시스템 메뉴는 해제)', 'Reset the use and button checks in the menu list to the defaults? (buttons checked in Menu Registration; system menus are cleared)', '要将菜单列表的使用 · 按钮勾选重置为默认值吗？（菜单登记中勾选的按钮，系统菜单取消勾选）', 'メニュー一覧の使用 · ボタンのチェックを初期値に戻しますか？（メニュー登録でチェックしたボタン、システムメニューは解除）', '기', '시스템 등록 데이터 / 사용: COM11020M 메뉴 목록 [초기화]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.07 메뉴등록(COM11030M) 행삭제 확인 (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-CNF-10110 : 선택한 메뉴 {1}건을 일괄 삭제하시겠습니까? 저장하면 권한등록의 권한별 메뉴에서도 함께 삭제됩니다.
merge into sys_message sm
using (select 'NM-CNF-10110' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '선택한 메뉴 {1}건을 일괄 삭제하시겠습니까? 저장하면 권한등록의 권한별 메뉴에서도 함께 삭제됩니다.'
      ,sm.message_text_en = 'Delete the {1} selected menus at once? When saved, they will also be removed from the authority menus in Authority Registration.'
      ,sm.message_text_zh = '要批量删除所选的{1}个菜单吗？保存后，权限登记中的权限菜单也将一并删除。'
      ,sm.message_text_ja = '選択したメニュー{1}件を一括削除しますか？保存すると権限登録の権限別メニューからも削除されます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM11030M 메뉴등록 행삭제 ({1} 선택 건수)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10110', 'C', '선택한 메뉴 {1}건을 일괄 삭제하시겠습니까? 저장하면 권한등록의 권한별 메뉴에서도 함께 삭제됩니다.', 'Delete the {1} selected menus at once? When saved, they will also be removed from the authority menus in Authority Registration.', '要批量删除所选的{1}个菜单吗？保存后，权限登记中的权限菜单也将一并删除。', '選択したメニュー{1}件を一括削除しますか？保存すると権限登録の権限別メニューからも削除されます。', '기', '시스템 등록 데이터 / 사용: COM11030M 메뉴등록 행삭제 ({1} 선택 건수)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 공지 첨부 서버 파일 없음 안내 · 화면수정요청(COM13010M) (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10520 : 서버에서 첨부파일을 찾을 수 없습니다. ({1}) 파일을 올린 서버에만 있거나 삭제된 파일입니다.
merge into sys_message sm
using (select 'NM-ALT-10520' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '서버에서 첨부파일을 찾을 수 없습니다. ({1}) 파일을 올린 서버에만 있거나 삭제된 파일입니다.'
      ,sm.message_text_en = 'The attachment could not be found on the server. ({1}) It exists only on the server where it was uploaded, or it was deleted.'
      ,sm.message_text_zh = '服务器上找不到附件。（{1}）该文件仅存在于上传它的服务器上，或已被删除。'
      ,sm.message_text_ja = 'サーバーで添付ファイルが見つかりません。（{1}）アップロードしたサーバーにのみ存在するか、削除されたファイルです。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS14010P · SYS14010M 내려받기 전 확인 (checkNoticeFile.do, {1} 파일명 최대 3개)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10520', 'A', '서버에서 첨부파일을 찾을 수 없습니다. ({1}) 파일을 올린 서버에만 있거나 삭제된 파일입니다.', 'The attachment could not be found on the server. ({1}) It exists only on the server where it was uploaded, or it was deleted.', '服务器上找不到附件。（{1}）该文件仅存在于上传它的服务器上，或已被删除。', 'サーバーで添付ファイルが見つかりません。（{1}）アップロードしたサーバーにのみ存在するか、削除されたファイルです。', '기', '시스템 등록 데이터 / 사용: SYS14010P · SYS14010M 내려받기 전 확인 (checkNoticeFile.do, {1} 파일명 최대 3개)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10530 : 접수 상태인 본인 요청만 수정 · 삭제할 수 있습니다.
merge into sys_message sm
using (select 'NM-ALT-10530' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '접수 상태인 본인 요청만 수정 · 삭제할 수 있습니다.'
      ,sm.message_text_en = 'You can only modify or delete your own requests in Received status.'
      ,sm.message_text_zh = '只能修改 · 删除处于受理状态的本人请求。'
      ,sm.message_text_ja = '受付状態の本人の要請のみ修正 · 削除できます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M 화면수정요청 삭제'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10530', 'A', '접수 상태인 본인 요청만 수정 · 삭제할 수 있습니다.', 'You can only modify or delete your own requests in Received status.', '只能修改 · 删除处于受理状态的本人请求。', '受付状態の本人の要請のみ修正 · 削除できます。', '기', '시스템 등록 데이터 / 사용: COM13010M 화면수정요청 삭제', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10380 : 수정할 수 없는 요청입니다. ({1}) 접수 상태인 본인 요청 · 처리중인 본인 담당 요청만 수정할 수 있습니다.
merge into sys_message sm
using (select 'JM-ALT-10380' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '수정할 수 없는 요청입니다. ({1}) 접수 상태인 본인 요청 · 처리중인 본인 담당 요청만 수정할 수 있습니다.'
      ,sm.message_text_en = 'This request cannot be modified. ({1}) Only your own requests in Received status or requests you are handling can be modified.'
      ,sm.message_text_zh = '无法修改该请求。（{1}）只能修改处于受理状态的本人请求或本人负责的处理中请求。'
      ,sm.message_text_ja = 'この要請は修正できません。（{1}）受付状態の本人の要請、または本人担当の処理中の要請のみ修正できます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010MController.saveRequest 수정 · 삭제 권한 ({1} 요청 제목)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10380', 'A', '수정할 수 없는 요청입니다. ({1}) 접수 상태인 본인 요청 · 처리중인 본인 담당 요청만 수정할 수 있습니다.', 'This request cannot be modified. ({1}) Only your own requests in Received status or requests you are handling can be modified.', '无法修改该请求。（{1}）只能修改处于受理状态的本人请求或本人负责的处理中请求。', 'この要請は修正できません。（{1}）受付状態の本人の要請、または本人担当の処理中の要請のみ修正できます。', '기', '시스템 등록 데이터 / 사용: COM13010MController.saveRequest 수정 · 삭제 권한 ({1} 요청 제목)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10390 : 요청을 찾을 수 없습니다. 다시 조회해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10390' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '요청을 찾을 수 없습니다. 다시 조회해 주세요.'
      ,sm.message_text_en = 'The request could not be found. Please search again.'
      ,sm.message_text_zh = '找不到请求。请重新查询。'
      ,sm.message_text_ja = '要請が見つかりません。再度照会してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010MController.saveRequest (수정 · 삭제 대상 없음)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10390', 'A', '요청을 찾을 수 없습니다. 다시 조회해 주세요.', 'The request could not be found. Please search again.', '找不到请求。请重新查询。', '要請が見つかりません。再度照会してください。', '기', '시스템 등록 데이터 / 사용: COM13010MController.saveRequest (수정 · 삭제 대상 없음)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 화면수정요청 처리 흐름 (담당하기 · 담당취소 · 완료 · 반려 · 다시 열기, 이 부분만 실행해도 됨)
--   JM-ALT-10380 문구 변경은 위 [추가] 2026.12.08 공지 첨부 · 화면수정요청 부분에 반영 (그 부분도 다시 실행)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10500 : 저장하지 않은 변경사항이 있습니다. 먼저 저장해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10500' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '저장하지 않은 변경사항이 있습니다. 먼저 저장해 주세요.'
      ,sm.message_text_en = 'There are unsaved changes. Please save first.'
      ,sm.message_text_zh = '有未保存的更改。请先保存。'
      ,sm.message_text_ja = '保存されていない変更があります。先に保存してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M 처리 버튼 전 확인'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10500', 'A', '저장하지 않은 변경사항이 있습니다. 먼저 저장해 주세요.', 'There are unsaved changes. Please save first.', '有未保存的更改。请先保存。', '保存されていない変更があります。先に保存してください。', '기', '시스템 등록 데이터 / 사용: COM13010M 처리 버튼 전 확인', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10510 : 반려 사유를 처리내용에 입력해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10510' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '반려 사유를 처리내용에 입력해 주세요.'
      ,sm.message_text_en = 'Please enter the reason for rejection in the processing details.'
      ,sm.message_text_zh = '请在处理内容中输入驳回原因。'
      ,sm.message_text_ja = '差戻し理由を処理内容に入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [반려]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10510', 'A', '반려 사유를 처리내용에 입력해 주세요.', 'Please enter the reason for rejection in the processing details.', '请在处理内容中输入驳回原因。', '差戻し理由を処理内容に入力してください。', '기', '시스템 등록 데이터 / 사용: COM13010M [반려]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10170 : 선택한 요청을 담당하시겠습니까? (담당자 = 나, 처리중)
merge into sys_message sm
using (select 'NM-CNF-10170' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '선택한 요청을 담당하시겠습니까? (담당자 = 나, 처리중)'
      ,sm.message_text_en = 'Do you want to take charge of the selected request? (Handler = me, In progress)'
      ,sm.message_text_zh = '要负责所选请求吗？（负责人 = 本人，处理中）'
      ,sm.message_text_ja = '選択した要請を担当しますか？（担当者 = 自分、処理中）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [담당하기]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10170', 'C', '선택한 요청을 담당하시겠습니까? (담당자 = 나, 처리중)', 'Do you want to take charge of the selected request? (Handler = me, In progress)', '要负责所选请求吗？（负责人 = 本人，处理中）', '選択した要請を担当しますか？（担当者 = 自分、処理中）', '기', '시스템 등록 데이터 / 사용: COM13010M [담당하기]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10130 : 담당을 취소하시겠습니까? (접수 상태로 돌아갑니다.)
merge into sys_message sm
using (select 'NM-CNF-10130' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '담당을 취소하시겠습니까? (접수 상태로 돌아갑니다.)'
      ,sm.message_text_en = 'Do you want to cancel your assignment? (It returns to Received status.)'
      ,sm.message_text_zh = '要取消负责吗？（将恢复为受理状态。）'
      ,sm.message_text_ja = '担当を取り消しますか？（受付状態に戻ります。）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [담당취소]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10130', 'C', '담당을 취소하시겠습니까? (접수 상태로 돌아갑니다.)', 'Do you want to cancel your assignment? (It returns to Received status.)', '要取消负责吗？（将恢复为受理状态。）', '担当を取り消しますか？（受付状態に戻ります。）', '기', '시스템 등록 데이터 / 사용: COM13010M [담당취소]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10140 : 선택한 요청을 완료 처리하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10140' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '선택한 요청을 완료 처리하시겠습니까?'
      ,sm.message_text_en = 'Do you want to mark the selected request as completed?'
      ,sm.message_text_zh = '要将所选请求处理为完成吗？'
      ,sm.message_text_ja = '選択した要請を完了処理しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [완료]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10140', 'C', '선택한 요청을 완료 처리하시겠습니까?', 'Do you want to mark the selected request as completed?', '要将所选请求处理为完成吗？', '選択した要請を完了処理しますか？', '기', '시스템 등록 데이터 / 사용: COM13010M [완료]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10150 : 선택한 요청을 반려하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10150' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '선택한 요청을 반려하시겠습니까?'
      ,sm.message_text_en = 'Do you want to reject the selected request?'
      ,sm.message_text_zh = '要驳回所选请求吗？'
      ,sm.message_text_ja = '選択した要請を差戻しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [반려]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10150', 'C', '선택한 요청을 반려하시겠습니까?', 'Do you want to reject the selected request?', '要驳回所选请求吗？', '選択した要請を差戻しますか？', '기', '시스템 등록 데이터 / 사용: COM13010M [반려]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10160 : 선택한 요청을 다시 처리 상태로 되돌리시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10160' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '선택한 요청을 다시 처리 상태로 되돌리시겠습니까?'
      ,sm.message_text_en = 'Do you want to reopen the selected request?'
      ,sm.message_text_zh = '要将所选请求恢复为处理状态吗？'
      ,sm.message_text_ja = '選択した要請を処理状態に戻しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [다시 열기]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10160', 'C', '선택한 요청을 다시 처리 상태로 되돌리시겠습니까?', 'Do you want to reopen the selected request?', '要将所选请求恢复为处理状态吗？', '選択した要請を処理状態に戻しますか？', '기', '시스템 등록 데이터 / 사용: COM13010M [다시 열기]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10400 : 처리할 수 없는 요청입니다. ({1}) 다시 조회해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10400' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '처리할 수 없는 요청입니다. ({1}) 다시 조회해 주세요.'
      ,sm.message_text_en = 'This request cannot be processed. ({1}) Please search again.'
      ,sm.message_text_zh = '无法处理该请求。（{1}）请重新查询。'
      ,sm.message_text_ja = 'この要請は処理できません。（{1}）再度照会してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010MController.processRequest 권한 · 상태 불일치 ({1} 요청 제목)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10400', 'A', '처리할 수 없는 요청입니다. ({1}) 다시 조회해 주세요.', 'This request cannot be processed. ({1}) Please search again.', '无法处理该请求。（{1}）请重新查询。', 'この要請は処理できません。（{1}）再度照会してください。', '기', '시스템 등록 데이터 / 사용: COM13010MController.processRequest 권한 · 상태 불일치 ({1} 요청 제목)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10370 : 처리내용에 반려 사유를 입력해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10370' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '처리내용에 반려 사유를 입력해 주세요.'
      ,sm.message_text_en = 'Please enter the reason for rejection in the processing details.'
      ,sm.message_text_zh = '请在处理内容中输入驳回原因。'
      ,sm.message_text_ja = '差戻し理由を処理内容に入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010MController.processRequest 반려'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10370', 'A', '처리내용에 반려 사유를 입력해 주세요.', 'Please enter the reason for rejection in the processing details.', '请在处理内容中输入驳回原因。', '差戻し理由を処理内容に入力してください。', '기', '시스템 등록 데이터 / 사용: COM13010MController.processRequest 반려', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.08 배치설정(SYS13010M) · 배치 엔진 (이 부분만 실행해도 됨)
--   JM-ALT-10300 ~ 10330 은 공지사항 사용 중 → JM-ALT-10290 · 10340 부터
-- ------------------------------------------------------------------------------------------------

-- NM-CNF-10120 : {1} 배치를 지금 실행하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10120' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '{1} 배치를 지금 실행하시겠습니까?'
      ,sm.message_text_en = 'Run the {1} batch now?'
      ,sm.message_text_zh = '要立即执行{1}批处理吗？'
      ,sm.message_text_ja = '{1}バッチを今すぐ実行しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [즉시 실행] ({1} 배치명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10120', 'C', '{1} 배치를 지금 실행하시겠습니까?', 'Run the {1} batch now?', '要立即执行{1}批处理吗？', '{1}バッチを今すぐ実行しますか？', '기', '시스템 등록 데이터 / 사용: SYS13010M [즉시 실행] ({1} 배치명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10480 : 배치 실행을 요청했습니다. 결과는 최근 실행 이력에서 확인해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10480' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '배치 실행을 요청했습니다. 결과는 최근 실행 이력에서 확인해 주세요.'
      ,sm.message_text_en = 'The batch run has been requested. Please check the result in the recent run history.'
      ,sm.message_text_zh = '已请求执行批处理。请在最近执行记录中确认结果。'
      ,sm.message_text_ja = 'バッチの実行を依頼しました。結果は最近の実行履歴で確認してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [즉시 실행]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10480', 'A', '배치 실행을 요청했습니다. 결과는 최근 실행 이력에서 확인해 주세요.', 'The batch run has been requested. Please check the result in the recent run history.', '已请求执行批处理。请在最近执行记录中确认结果。', 'バッチの実行を依頼しました。結果は最近の実行履歴で確認してください。', '기', '시스템 등록 데이터 / 사용: SYS13010M [즉시 실행]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10490 : 저장한 배치만 실행할 수 있습니다. 저장한 뒤 실행해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10490' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '저장한 배치만 실행할 수 있습니다. 저장한 뒤 실행해 주세요.'
      ,sm.message_text_en = 'Only saved batches can be run. Please save it first.'
      ,sm.message_text_zh = '只能执行已保存的批处理。请先保存。'
      ,sm.message_text_ja = '保存したバッチのみ実行できます。保存してから実行してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [즉시 실행] 저장 전 · 변경 중'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10490', 'A', '저장한 배치만 실행할 수 있습니다. 저장한 뒤 실행해 주세요.', 'Only saved batches can be run. Please save it first.', '只能执行已保存的批处理。请先保存。', '保存したバッチのみ実行できます。保存してから実行してください。', '기', '시스템 등록 데이터 / 사용: SYS13010M [즉시 실행] 저장 전 · 변경 중', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10290 : 실행 대상 형식이 올바르지 않습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10290' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '실행 대상 형식이 올바르지 않습니다. ({1})'
      ,sm.message_text_en = 'The execution target format is invalid. ({1})'
      ,sm.message_text_zh = '执行对象格式不正确。（{1}）'
      ,sm.message_text_ja = '実行対象の形式が正しくありません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: erp.core.batch.BatchRunner (PL/SQL : 스키마.패키지.프로시저, 자바 : Job 이름)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10290', 'A', '실행 대상 형식이 올바르지 않습니다. ({1})', 'The execution target format is invalid. ({1})', '执行对象格式不正确。（{1}）', '実行対象の形式が正しくありません。（{1}）', '기', '시스템 등록 데이터 / 사용: erp.core.batch.BatchRunner (PL/SQL : 스키마.패키지.프로시저, 자바 : Job 이름)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10340 : 등록되지 않은 자바 배치 Job 입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10340' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '등록되지 않은 자바 배치 Job 입니다. ({1})'
      ,sm.message_text_en = 'The Java batch job is not registered. ({1})'
      ,sm.message_text_zh = '未注册的Java批处理作业。（{1}）'
      ,sm.message_text_ja = '登録されていないJavaバッチジョブです。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: erp.core.batch.BatchRunner (BatchJob 구현 스프링 빈만 실행)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10340', 'A', '등록되지 않은 자바 배치 Job 입니다. ({1})', 'The Java batch job is not registered. ({1})', '未注册的Java批处理作业。（{1}）', '登録されていないJavaバッチジョブです。（{1}）', '기', '시스템 등록 데이터 / 사용: erp.core.batch.BatchRunner (BatchJob 구현 스프링 빈만 실행)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10350 : {1} 배치가 이미 실행 중입니다.
merge into sys_message sm
using (select 'JM-ALT-10350' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 배치가 이미 실행 중입니다.'
      ,sm.message_text_en = 'The {1} batch is already running.'
      ,sm.message_text_zh = '{1}批处理已在执行中。'
      ,sm.message_text_ja = '{1}バッチはすでに実行中です。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: erp.core.batch.BatchScheduler.runNow'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10350', 'A', '{1} 배치가 이미 실행 중입니다.', 'The {1} batch is already running.', '{1}批处理已在执行中。', '{1}バッチはすでに実行中です。', '기', '시스템 등록 데이터 / 사용: erp.core.batch.BatchScheduler.runNow', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10360 : {1} 값이 올바르지 않습니다. ({2})
merge into sys_message sm
using (select 'JM-ALT-10360' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 값이 올바르지 않습니다. ({2})'
      ,sm.message_text_en = 'The value of {1} is invalid. ({2})'
      ,sm.message_text_zh = '{1}的值不正确。（{2}）'
      ,sm.message_text_ja = '{1}の値が正しくありません。（{2}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010MController 저장 검증 ({1} 항목명, {2} 배치ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10360', 'A', '{1} 값이 올바르지 않습니다. ({2})', 'The value of {1} is invalid. ({2})', '{1}的值不正确。（{2}）', '{1}の値が正しくありません。（{2}）', '기', '시스템 등록 데이터 / 사용: SYS13010MController 저장 검증 ({1} 항목명, {2} 배치ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 휴무일등록(COM10020M) (이 부분만 실행해도 됨)
--   위 JM-ALT-10370 문장 끝 ; 가 빠져 있어 추가 (2026.12.08 화면수정요청 반려)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10540 : 토요일 · 일요일은 휴무일로 등록하지 않습니다. ({1})
merge into sys_message sm
using (select 'NM-ALT-10540' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '토요일 · 일요일은 휴무일로 등록하지 않습니다. ({1})'
      ,sm.message_text_en = 'Saturdays and Sundays are not registered as holidays. ({1})'
      ,sm.message_text_zh = '星期六 · 星期日不登记为休息日。（{1}）'
      ,sm.message_text_ja = '土曜日 · 日曜日は休業日として登録しません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M 달력 클릭 · 저장 확인 ({1} 날짜)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10540', 'A', '토요일 · 일요일은 휴무일로 등록하지 않습니다. ({1})', 'Saturdays and Sundays are not registered as holidays. ({1})', '星期六 · 星期日不登记为休息日。（{1}）', '土曜日 · 日曜日は休業日として登録しません。（{1}）', '기', '시스템 등록 데이터 / 사용: COM10020M 달력 클릭 · 저장 확인 ({1} 날짜)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10550 : {1}년 날짜가 아닙니다. ({2})
merge into sys_message sm
using (select 'NM-ALT-10550' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1}년 날짜가 아닙니다. ({2})'
      ,sm.message_text_en = 'This date is not in {1}. ({2})'
      ,sm.message_text_zh = '不是{1}年的日期。（{2}）'
      ,sm.message_text_ja = '{1}年の日付ではありません。（{2}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M 저장 확인 ({1} 조회 연도, {2} 날짜)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10550', 'A', '{1}년 날짜가 아닙니다. ({2})', 'This date is not in {1}. ({2})', '不是{1}年的日期。（{2}）', '{1}年の日付ではありません。（{2}）', '기', '시스템 등록 데이터 / 사용: COM10020M 저장 확인 ({1} 조회 연도, {2} 날짜)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10560 : {1}년에 추가할 법정공휴일이 없습니다. (이미 모두 있거나 기준 데이터가 없음)
merge into sys_message sm
using (select 'NM-ALT-10560' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1}년에 추가할 법정공휴일이 없습니다. (이미 모두 있거나 기준 데이터가 없음)'
      ,sm.message_text_en = 'There are no public holidays to add for {1}. (All already exist or no base data)'
      ,sm.message_text_zh = '{1}年没有可添加的法定节假日。（已全部存在或无基准数据）'
      ,sm.message_text_ja = '{1}年に追加する法定祝日がありません。（すべて登録済みまたは基準データなし）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M [법정공휴일 불러오기] ({1} 연도)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10560', 'A', '{1}년에 추가할 법정공휴일이 없습니다. (이미 모두 있거나 기준 데이터가 없음)', 'There are no public holidays to add for {1}. (All already exist or no base data)', '{1}年没有可添加的法定节假日。（已全部存在或无基准数据）', '{1}年に追加する法定祝日がありません。（すべて登録済みまたは基準データなし）', '기', '시스템 등록 데이터 / 사용: COM10020M [법정공휴일 불러오기] ({1} 연도)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10570 : 복사할 {1}년 회사 휴무일이 없습니다. (창립기념일 · 기타 구분만 복사)
merge into sys_message sm
using (select 'NM-ALT-10570' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '복사할 {1}년 회사 휴무일이 없습니다. (창립기념일 · 기타 구분만 복사)'
      ,sm.message_text_en = 'There are no company holidays in {1} to copy. (Only Founding Day and Other types are copied)'
      ,sm.message_text_zh = '没有可复制的{1}年公司休息日。（仅复制创立纪念日 · 其他类型）'
      ,sm.message_text_ja = 'コピーする{1}年の会社休業日がありません。（創立記念日 · その他区分のみコピー）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M [작년 휴무일 복사] ({1} 작년)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10570', 'A', '복사할 {1}년 회사 휴무일이 없습니다. (창립기념일 · 기타 구분만 복사)', 'There are no company holidays in {1} to copy. (Only Founding Day and Other types are copied)', '没有可复制的{1}年公司休息日。（仅复制创立纪念日 · 其他类型）', 'コピーする{1}年の会社休業日がありません。（創立記念日 · その他区分のみコピー）', '기', '시스템 등록 데이터 / 사용: COM10020M [작년 휴무일 복사] ({1} 작년)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-INF-10030 : {1}년 법정공휴일 {2}건을 목록에 추가했습니다. 확인 후 저장해 주세요.
merge into sys_message sm
using (select 'NM-INF-10030' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'I'
      ,sm.message_text_ko = '{1}년 법정공휴일 {2}건을 목록에 추가했습니다. 확인 후 저장해 주세요.'
      ,sm.message_text_en = 'Added {2} public holidays for {1} to the list. Please review and save.'
      ,sm.message_text_zh = '已将{1}年法定节假日{2}条添加到列表。请确认后保存。'
      ,sm.message_text_ja = '{1}年の法定祝日{2}件をリストに追加しました。確認後に保存してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M [법정공휴일 불러오기] ({1} 연도, {2} 건수)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-INF-10030', 'I', '{1}년 법정공휴일 {2}건을 목록에 추가했습니다. 확인 후 저장해 주세요.', 'Added {2} public holidays for {1} to the list. Please review and save.', '已将{1}年法定节假日{2}条添加到列表。请确认后保存。', '{1}年の法定祝日{2}件をリストに追加しました。確認後に保存してください。', '기', '시스템 등록 데이터 / 사용: COM10020M [법정공휴일 불러오기] ({1} 연도, {2} 건수)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-INF-10040 : {1}년 휴무일 {3}건을 {2}년으로 복사했습니다. (토 · 일 · 이미 있는 날짜 {4}건 제외) 확인 후 저장해 주세요.
merge into sys_message sm
using (select 'NM-INF-10040' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'I'
      ,sm.message_text_ko = '{1}년 휴무일 {3}건을 {2}년으로 복사했습니다. (토 · 일 · 이미 있는 날짜 {4}건 제외) 확인 후 저장해 주세요.'
      ,sm.message_text_en = 'Copied {3} holidays from {1} to {2}. ({4} excluded: weekends or existing dates) Please review and save.'
      ,sm.message_text_zh = '已将{1}年休息日{3}条复制到{2}年。（排除周末 · 已有日期{4}条）请确认后保存。'
      ,sm.message_text_ja = '{1}年の休業日{3}件を{2}年にコピーしました。（土日 · 既存日付{4}件除外）確認後に保存してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M [작년 휴무일 복사] ({1} 작년, {2} 올해, {3} 추가, {4} 제외)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-INF-10040', 'I', '{1}년 휴무일 {3}건을 {2}년으로 복사했습니다. (토 · 일 · 이미 있는 날짜 {4}건 제외) 확인 후 저장해 주세요.', 'Copied {3} holidays from {1} to {2}. ({4} excluded: weekends or existing dates) Please review and save.', '已将{1}年休息日{3}条复制到{2}年。（排除周末 · 已有日期{4}条）请确认后保存。', '{1}年の休業日{3}件を{2}年にコピーしました。（土日 · 既存日付{4}件除外）確認後に保存してください。', '기', '시스템 등록 데이터 / 사용: COM10020M [작년 휴무일 복사] ({1} 작년, {2} 올해, {3} 추가, {4} 제외)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10180 : {1}년 법정공휴일을 불러오시겠습니까? (토 · 일과 이미 있는 날짜는 제외)
merge into sys_message sm
using (select 'NM-CNF-10180' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '{1}년 법정공휴일을 불러오시겠습니까? (토 · 일과 이미 있는 날짜는 제외)'
      ,sm.message_text_en = 'Load public holidays for {1}? (Weekends and existing dates are excluded)'
      ,sm.message_text_zh = '要加载{1}年法定节假日吗？（排除周末和已有日期）'
      ,sm.message_text_ja = '{1}年の法定祝日を読み込みますか？（土日と既存の日付は除外）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M [법정공휴일 불러오기] ({1} 연도)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10180', 'C', '{1}년 법정공휴일을 불러오시겠습니까? (토 · 일과 이미 있는 날짜는 제외)', 'Load public holidays for {1}? (Weekends and existing dates are excluded)', '要加载{1}年法定节假日吗？（排除周末和已有日期）', '{1}年の法定祝日を読み込みますか？（土日と既存の日付は除外）', '기', '시스템 등록 데이터 / 사용: COM10020M [법정공휴일 불러오기] ({1} 연도)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10190 : {1}년 회사 휴무일을 {2}년으로 복사하시겠습니까? (토 · 일과 이미 있는 날짜는 제외)
merge into sys_message sm
using (select 'NM-CNF-10190' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '{1}년 회사 휴무일을 {2}년으로 복사하시겠습니까? (토 · 일과 이미 있는 날짜는 제외)'
      ,sm.message_text_en = 'Copy company holidays from {1} to {2}? (Weekends and existing dates are excluded)'
      ,sm.message_text_zh = '要将{1}年公司休息日复制到{2}年吗？（排除周末和已有日期）'
      ,sm.message_text_ja = '{1}年の会社休業日を{2}年にコピーしますか？（土日と既存の日付は除外）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M [작년 휴무일 복사] ({1} 작년, {2} 올해)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10190', 'C', '{1}년 회사 휴무일을 {2}년으로 복사하시겠습니까? (토 · 일과 이미 있는 날짜는 제외)', 'Copy company holidays from {1} to {2}? (Weekends and existing dates are excluded)', '要将{1}年公司休息日复制到{2}年吗？（排除周末和已有日期）', '{1}年の会社休業日を{2}年にコピーしますか？（土日と既存の日付は除外）', '기', '시스템 등록 데이터 / 사용: COM10020M [작년 휴무일 복사] ({1} 작년, {2} 올해)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10410 : {1} 은(는) 토요일 · 일요일이라 휴무일로 등록할 수 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10410' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 은(는) 토요일 · 일요일이라 휴무일로 등록할 수 없습니다.'
      ,sm.message_text_en = '{1} is a Saturday or Sunday and cannot be registered as a holiday.'
      ,sm.message_text_zh = '{1} 是星期六 · 星期日，不能登记为休息日。'
      ,sm.message_text_ja = '{1} は土曜日 · 日曜日のため休業日として登録できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020MController.saveHoliday ({1} 날짜)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10410', 'A', '{1} 은(는) 토요일 · 일요일이라 휴무일로 등록할 수 없습니다.', '{1} is a Saturday or Sunday and cannot be registered as a holiday.', '{1} 是星期六 · 星期日，不能登记为休息日。', '{1} は土曜日 · 日曜日のため休業日として登録できません。', '기', '시스템 등록 데이터 / 사용: COM10020MController.saveHoliday ({1} 날짜)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10420 : {1} 휴무일이 이미 등록되어 있습니다.
merge into sys_message sm
using (select 'JM-ALT-10420' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 휴무일이 이미 등록되어 있습니다.'
      ,sm.message_text_en = 'The holiday {1} is already registered.'
      ,sm.message_text_zh = '{1} 休息日已登记。'
      ,sm.message_text_ja = '{1} の休業日はすでに登録されています。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020MController.saveHoliday 신규 중복 ({1} 날짜)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10420', 'A', '{1} 휴무일이 이미 등록되어 있습니다.', 'The holiday {1} is already registered.', '{1} 休息日已登记。', '{1} の休業日はすでに登録されています。', '기', '시스템 등록 데이터 / 사용: COM10020MController.saveHoliday 신규 중복 ({1} 날짜)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10430 : 등록되지 않은 법인입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10430' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '등록되지 않은 법인입니다. ({1})'
      ,sm.message_text_en = 'This corporation is not registered. ({1})'
      ,sm.message_text_zh = '未登记的法人。（{1}）'
      ,sm.message_text_ja = '登録されていない法人です。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020MController.saveHoliday ({1} 법인코드)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10430', 'A', '등록되지 않은 법인입니다. ({1})', 'This corporation is not registered. ({1})', '未登记的法人。（{1}）', '登録されていない法人です。（{1}）', '기', '시스템 등록 데이터 / 사용: COM10020MController.saveHoliday ({1} 법인코드)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 휴무일등록(COM10020M) 본인 법인만 (이 부분만 실행해도 됨)
--   NM-ALT-10570 문구 : 회사휴무 → 창립기념일 (위 2026.12.08 부분 다시 실행)
-- ------------------------------------------------------------------------------------------------

-- JM-ALT-10440 : 다른 법인의 휴무일은 조회 · 저장할 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10440' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '다른 법인의 휴무일은 조회 · 저장할 수 없습니다. ({1})'
      ,sm.message_text_en = 'You cannot view or save holidays of another corporation. ({1})'
      ,sm.message_text_zh = '不能查询 · 保存其他法人的休息日。（{1}）'
      ,sm.message_text_ja = '他の法人の休業日は照会 · 保存できません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020MController 본인 법인 확인 ({1} 법인코드, 프로파일 CORP_ALL_USER_LIST 사용자는 전체 가능)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10440', 'A', '다른 법인의 휴무일은 조회 · 저장할 수 없습니다. ({1})', 'You cannot view or save holidays of another corporation. ({1})', '不能查询 · 保存其他法人的休息日。（{1}）', '他の法人の休業日は照会 · 保存できません。（{1}）', '기', '시스템 등록 데이터 / 사용: COM10020MController 본인 법인 확인 ({1} 법인코드, 프로파일 CORP_ALL_USER_LIST 사용자는 전체 가능)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 배치설정(SYS13010M) 실행 중지 · 기간 정지 · 재기동 (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-CNF-10200 : {1} 배치 실행을 중지하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10200' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '{1} 배치 실행을 중지하시겠습니까?'
      ,sm.message_text_en = 'Stop running the {1} batch?'
      ,sm.message_text_zh = '要停止执行{1}批处理吗？'
      ,sm.message_text_ja = '{1}バッチの実行を停止しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [실행 중지] ({1} 배치명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10200', 'C', '{1} 배치 실행을 중지하시겠습니까?', 'Stop running the {1} batch?', '要停止执行{1}批处理吗？', '{1}バッチの実行を停止しますか？', '기', '시스템 등록 데이터 / 사용: SYS13010M [실행 중지] ({1} 배치명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10580 : 배치 실행 중지를 요청했습니다. 잠시 후 최근 실행 이력에서 확인해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10580' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '배치 실행 중지를 요청했습니다. 잠시 후 최근 실행 이력에서 확인해 주세요.'
      ,sm.message_text_en = 'Stop of the batch run has been requested. Please check the recent run history shortly.'
      ,sm.message_text_zh = '已请求停止执行批处理。请稍后在最近执行记录中确认。'
      ,sm.message_text_ja = 'バッチ実行の停止を依頼しました。しばらくして最近の実行履歴で確認してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [실행 중지]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10580', 'A', '배치 실행 중지를 요청했습니다. 잠시 후 최근 실행 이력에서 확인해 주세요.', 'Stop of the batch run has been requested. Please check the recent run history shortly.', '已请求停止执行批处理。请稍后在最近执行记录中确认。', 'バッチ実行の停止を依頼しました。しばらくして最近の実行履歴で確認してください。', '기', '시스템 등록 데이터 / 사용: SYS13010M [실행 중지]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10210 : {1} 배치를 {2} ~ {3} 동안 정지하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10210' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '{1} 배치를 {2} ~ {3} 동안 정지하시겠습니까?'
      ,sm.message_text_en = 'Pause the {1} batch from {2} to {3}?'
      ,sm.message_text_zh = '要在{2} ~ {3}期间暂停{1}批处理吗？'
      ,sm.message_text_ja = '{1}バッチを{2} ~ {3}の間停止しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [기간 정지] ({1} 배치명, {2} 시작, {3} 종료)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10210', 'C', '{1} 배치를 {2} ~ {3} 동안 정지하시겠습니까?', 'Pause the {1} batch from {2} to {3}?', '要在{2} ~ {3}期间暂停{1}批处理吗？', '{1}バッチを{2} ~ {3}の間停止しますか？', '기', '시스템 등록 데이터 / 사용: SYS13010M [기간 정지] ({1} 배치명, {2} 시작, {3} 종료)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10590 : 기간 정지를 설정했습니다. 정지 기간에는 자동 실행되지 않습니다.
merge into sys_message sm
using (select 'NM-ALT-10590' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '기간 정지를 설정했습니다. 정지 기간에는 자동 실행되지 않습니다.'
      ,sm.message_text_en = 'The pause period has been set. The batch will not run automatically during the pause.'
      ,sm.message_text_zh = '已设置暂停期间。暂停期间不会自动执行。'
      ,sm.message_text_ja = '停止期間を設定しました。停止期間中は自動実行されません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [기간 정지]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10590', 'A', '기간 정지를 설정했습니다. 정지 기간에는 자동 실행되지 않습니다.', 'The pause period has been set. The batch will not run automatically during the pause.', '已设置暂停期间。暂停期间不会自动执行。', '停止期間を設定しました。停止期間中は自動実行されません。', '기', '시스템 등록 데이터 / 사용: SYS13010M [기간 정지]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10220 : {1} 배치를 재기동하시겠습니까? 정지 동안 놓친 실행은 놓친 실행 설정대로 처리합니다.
merge into sys_message sm
using (select 'NM-CNF-10220' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '{1} 배치를 재기동하시겠습니까? 정지 동안 놓친 실행은 놓친 실행 설정대로 처리합니다.'
      ,sm.message_text_en = 'Resume the {1} batch? Runs missed during the pause are handled by the missed-run setting.'
      ,sm.message_text_zh = '要重新启动{1}批处理吗？暂停期间错过的执行将按错过执行设置处理。'
      ,sm.message_text_ja = '{1}バッチを再起動しますか？停止中に逃した実行は逃した実行の設定どおりに処理します。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [재기동] ({1} 배치명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10220', 'C', '{1} 배치를 재기동하시겠습니까? 정지 동안 놓친 실행은 놓친 실행 설정대로 처리합니다.', 'Resume the {1} batch? Runs missed during the pause are handled by the missed-run setting.', '要重新启动{1}批处理吗？暂停期间错过的执行将按错过执行设置处理。', '{1}バッチを再起動しますか？停止中に逃した実行は逃した実行の設定どおりに処理します。', '기', '시스템 등록 데이터 / 사용: SYS13010M [재기동] ({1} 배치명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10600 : 배치를 재기동했습니다. 결과는 최근 실행 이력에서 확인해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10600' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '배치를 재기동했습니다. 결과는 최근 실행 이력에서 확인해 주세요.'
      ,sm.message_text_en = 'The batch has been resumed. Please check the result in the recent run history.'
      ,sm.message_text_zh = '已重新启动批处理。请在最近执行记录中确认结果。'
      ,sm.message_text_ja = 'バッチを再起動しました。結果は最近の実行履歴で確認してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [재기동]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10600', 'A', '배치를 재기동했습니다. 결과는 최근 실행 이력에서 확인해 주세요.', 'The batch has been resumed. Please check the result in the recent run history.', '已重新启动批处理。请在最近执行记录中确认结果。', 'バッチを再起動しました。結果は最近の実行履歴で確認してください。', '기', '시스템 등록 데이터 / 사용: SYS13010M [재기동]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10610 : 정지 중인 배치가 아닙니다.
merge into sys_message sm
using (select 'NM-ALT-10610' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '정지 중인 배치가 아닙니다.'
      ,sm.message_text_en = 'This batch is not paused.'
      ,sm.message_text_zh = '不是暂停中的批处理。'
      ,sm.message_text_ja = '停止中のバッチではありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [재기동]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10610', 'A', '정지 중인 배치가 아닙니다.', 'This batch is not paused.', '不是暂停中的批处理。', '停止中のバッチではありません。', '기', '시스템 등록 데이터 / 사용: SYS13010M [재기동]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10620 : 저장한 배치만 중지 · 정지 · 재기동할 수 있습니다. 저장한 뒤 진행해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10620' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '저장한 배치만 중지 · 정지 · 재기동할 수 있습니다. 저장한 뒤 진행해 주세요.'
      ,sm.message_text_en = 'Only saved batches can be stopped, paused or resumed. Please save first.'
      ,sm.message_text_zh = '只能停止 · 暂停 · 重新启动已保存的批处理。请先保存。'
      ,sm.message_text_ja = '保存したバッチのみ中止 · 停止 · 再起動できます。保存してから進めてください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010M [실행 중지] · [기간 정지] · [재기동]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10620', 'A', '저장한 배치만 중지 · 정지 · 재기동할 수 있습니다. 저장한 뒤 진행해 주세요.', 'Only saved batches can be stopped, paused or resumed. Please save first.', '只能停止 · 暂停 · 重新启动已保存的批处理。请先保存。', '保存したバッチのみ中止 · 停止 · 再起動できます。保存してから進めてください。', '기', '시스템 등록 데이터 / 사용: SYS13010M [실행 중지] · [기간 정지] · [재기동]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10450 : {1} 배치는 실행 중이 아닙니다.
merge into sys_message sm
using (select 'JM-ALT-10450' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 배치는 실행 중이 아닙니다.'
      ,sm.message_text_en = 'The {1} batch is not running.'
      ,sm.message_text_zh = '{1}批处理未在执行中。'
      ,sm.message_text_ja = '{1}バッチは実行中ではありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010MController.stopBatch ({1} 배치ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10450', 'A', '{1} 배치는 실행 중이 아닙니다.', 'The {1} batch is not running.', '{1}批处理未在执行中。', '{1}バッチは実行中ではありません。', '기', '시스템 등록 데이터 / 사용: SYS13010MController.stopBatch ({1} 배치ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10460 : {1} 배치는 정지 상태가 아닙니다.
merge into sys_message sm
using (select 'JM-ALT-10460' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 배치는 정지 상태가 아닙니다.'
      ,sm.message_text_en = 'The {1} batch is not paused.'
      ,sm.message_text_zh = '{1}批处理不处于暂停状态。'
      ,sm.message_text_ja = '{1}バッチは停止状態ではありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS13010MController.resumeBatch ({1} 배치ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10460', 'A', '{1} 배치는 정지 상태가 아닙니다.', 'The {1} batch is not paused.', '{1}批处理不处于暂停状态。', '{1}バッチは停止状態ではありません。', '기', '시스템 등록 데이터 / 사용: SYS13010MController.resumeBatch ({1} 배치ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 화면수정요청 첨부 · 편집기 이미지 붙여넣기 (이 부분만 실행해도 됨)
--   첨부 공통 메시지(NM-ALT-10400 · 10410 · 10440 · 10450 · 10520, JM-ALT-10300 ~ 10320)는 공지사항 것을 같이 사용
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10630 : 요청은 저장했지만 첨부파일 {1}개를 올리지 못했습니다. {2}
merge into sys_message sm
using (select 'NM-ALT-10630' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '요청은 저장했지만 첨부파일 {1}개를 올리지 못했습니다. {2}'
      ,sm.message_text_en = 'The request was saved, but {1} attachment(s) could not be uploaded. {2}'
      ,sm.message_text_zh = '请求已保存，但有 {1} 个附件未能上传。{2}'
      ,sm.message_text_ja = '要請は保存しましたが、添付ファイル {1} 件をアップロードできませんでした。{2}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M 저장 후 첨부 올리기 실패 ({1} 개수, {2} 파일명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10630', 'A', '요청은 저장했지만 첨부파일 {1}개를 올리지 못했습니다. {2}', 'The request was saved, but {1} attachment(s) could not be uploaded. {2}', '请求已保存，但有 {1} 个附件未能上传。{2}', '要請は保存しましたが、添付ファイル {1} 件をアップロードできませんでした。{2}', '기', '시스템 등록 데이터 / 사용: COM13010M 저장 후 첨부 올리기 실패 ({1} 개수, {2} 파일명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10640 : 이미지는 {1}MB 이하만 넣을 수 있습니다.
merge into sys_message sm
using (select 'NM-ALT-10640' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이미지는 {1}MB 이하만 넣을 수 있습니다.'
      ,sm.message_text_en = 'Only images of {1}MB or less can be inserted.'
      ,sm.message_text_zh = '只能插入 {1}MB 以下的图片。'
      ,sm.message_text_ja = '{1}MB 以下の画像のみ挿入できます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: 편집기 이미지 붙여넣기 (libUtil gfn_editorInit, 프로파일 EDITOR_IMAGE_MAX_MB)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10640', 'A', '이미지는 {1}MB 이하만 넣을 수 있습니다.', 'Only images of {1}MB or less can be inserted.', '只能插入 {1}MB 以下的图片。', '{1}MB 以下の画像のみ挿入できます。', '기', '시스템 등록 데이터 / 사용: 편집기 이미지 붙여넣기 (libUtil gfn_editorInit, 프로파일 EDITOR_IMAGE_MAX_MB)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10650 : 이미지를 올리지 못했습니다. ({1})
merge into sys_message sm
using (select 'NM-ALT-10650' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이미지를 올리지 못했습니다. ({1})'
      ,sm.message_text_en = 'The image could not be uploaded. ({1})'
      ,sm.message_text_zh = '图片上传失败。（{1}）'
      ,sm.message_text_ja = '画像をアップロードできませんでした。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: 편집기 이미지 붙여넣기 실패 ({1} 서버 오류)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10650', 'A', '이미지를 올리지 못했습니다. ({1})', 'The image could not be uploaded. ({1})', '图片上传失败。（{1}）', '画像をアップロードできませんでした。（{1}）', '기', '시스템 등록 데이터 / 사용: 편집기 이미지 붙여넣기 실패 ({1} 서버 오류)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10660 : 이미지를 올리는 중입니다. 잠시 뒤 다시 저장해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10660' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이미지를 올리는 중입니다. 잠시 뒤 다시 저장해 주세요.'
      ,sm.message_text_en = 'Images are being uploaded. Please save again in a moment.'
      ,sm.message_text_zh = '图片正在上传中。请稍后再保存。'
      ,sm.message_text_ja = '画像をアップロード中です。しばらくしてから再度保存してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M · SYS14010M 저장 (편집기 이미지 올리는 중)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10660', 'A', '이미지를 올리는 중입니다. 잠시 뒤 다시 저장해 주세요.', 'Images are being uploaded. Please save again in a moment.', '图片正在上传中。请稍后再保存。', '画像をアップロード中です。しばらくしてから再度保存してください。', '기', '시스템 등록 데이터 / 사용: COM13010M · SYS14010M 저장 (편집기 이미지 올리는 중)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10470 : 이미지 파일만 올릴 수 있습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10470' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이미지 파일만 올릴 수 있습니다. ({1})'
      ,sm.message_text_en = 'Only image files can be uploaded. ({1})'
      ,sm.message_text_zh = '只能上传图片文件。（{1}）'
      ,sm.message_text_ja = '画像ファイルのみアップロードできます。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: EditorController.uploadImage (png · jpg · gif · webp · bmp, 실제 파일 내용 확인)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10470', 'A', '이미지 파일만 올릴 수 있습니다. ({1})', 'Only image files can be uploaded. ({1})', '只能上传图片文件。（{1}）', '画像ファイルのみアップロードできます。（{1}）', '기', '시스템 등록 데이터 / 사용: EditorController.uploadImage (png · jpg · gif · webp · bmp, 실제 파일 내용 확인)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10480 : 이미지 크기가 {1}MB를 넘습니다.
merge into sys_message sm
using (select 'JM-ALT-10480' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이미지 크기가 {1}MB를 넘습니다.'
      ,sm.message_text_en = 'The image size exceeds {1}MB.'
      ,sm.message_text_zh = '图片大小超过 {1}MB。'
      ,sm.message_text_ja = '画像のサイズが {1}MB を超えています。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: EditorController.uploadImage (프로파일 EDITOR_IMAGE_MAX_MB)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10480', 'A', '이미지 크기가 {1}MB를 넘습니다.', 'The image size exceeds {1}MB.', '图片大小超过 {1}MB。', '画像のサイズが {1}MB を超えています。', '기', '시스템 등록 데이터 / 사용: EditorController.uploadImage (프로파일 EDITOR_IMAGE_MAX_MB)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 업무담당자등록(COM13020M) (이 부분만 실행해도 됨)
--   번호 : 다른 작업과 겹치지 않게 NM-ALT-10700 · JM-ALT-10500 부터 사용
--   공통 메시지 같이 사용 : NM-ALT-10010 필수 · 10020 변경 없음 · 10060 삭제 선택 · 10120 중복, NM-CNF-10020 다시 조회 확인
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10700 : 알림 시간을 입력하세요. (시간 0 ~ 23 · 분 0 ~ 59 · 초 0 ~ 59, 모두 0 은 안 됨)
merge into sys_message sm
using (select 'NM-ALT-10700' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '알림 시간을 입력하세요. (시간 0 ~ 23 · 분 0 ~ 59 · 초 0 ~ 59, 모두 0 은 안 됨)'
      ,sm.message_text_en = 'Enter the notification time. (Hours 0-23, minutes 0-59, seconds 0-59, not all 0)'
      ,sm.message_text_zh = '请输入通知时间。（小时 0 ~ 23 · 分 0 ~ 59 · 秒 0 ~ 59，不能全为 0）'
      ,sm.message_text_ja = '通知時間を入力してください。（時間 0 ~ 23 · 分 0 ~ 59 · 秒 0 ~ 59、すべて 0 は不可）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13020M 저장 (알림 시점 시간 지정)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10700', 'A', '알림 시간을 입력하세요. (시간 0 ~ 23 · 분 0 ~ 59 · 초 0 ~ 59, 모두 0 은 안 됨)', 'Enter the notification time. (Hours 0-23, minutes 0-59, seconds 0-59, not all 0)', '请输入通知时间。（小时 0 ~ 23 · 分 0 ~ 59 · 秒 0 ~ 59，不能全为 0）', '通知時間を入力してください。（時間 0 ~ 23 · 分 0 ~ 59 · 秒 0 ~ 59、すべて 0 は不可）', '기', '시스템 등록 데이터 / 사용: COM13020M 저장 (알림 시점 시간 지정)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10500 : 담당자는 개발자(프로파일 REQ_DEV_USER_LIST)만 지정할 수 있습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10500' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '담당자는 개발자(프로파일 REQ_DEV_USER_LIST)만 지정할 수 있습니다. ({1})'
      ,sm.message_text_en = 'Only developers (profile REQ_DEV_USER_LIST) can be assigned as the person in charge. ({1})'
      ,sm.message_text_zh = '只能指定开发人员（配置 REQ_DEV_USER_LIST）为负责人。（{1}）'
      ,sm.message_text_ja = '担当者には開発者（プロファイル REQ_DEV_USER_LIST）のみ指定できます。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13020MController.saveHandler ({1} 사용자ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10500', 'A', '담당자는 개발자(프로파일 REQ_DEV_USER_LIST)만 지정할 수 있습니다. ({1})', 'Only developers (profile REQ_DEV_USER_LIST) can be assigned as the person in charge. ({1})', '只能指定开发人员（配置 REQ_DEV_USER_LIST）为负责人。（{1}）', '担当者には開発者（プロファイル REQ_DEV_USER_LIST）のみ指定できます。（{1}）', '기', '시스템 등록 데이터 / 사용: COM13020MController.saveHandler ({1} 사용자ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10510 : 알림 시점이 올바르지 않습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10510' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '알림 시점이 올바르지 않습니다. ({1})'
      ,sm.message_text_en = 'The notification time is not valid. ({1})'
      ,sm.message_text_zh = '通知时间不正确。（{1}）'
      ,sm.message_text_ja = '通知時点が正しくありません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13020MController.saveHandler (공통코드 NOTI_TIME_CD · 숫자 1 ~ 999)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10510', 'A', '알림 시점이 올바르지 않습니다. ({1})', 'The notification time is not valid. ({1})', '通知时间不正确。（{1}）', '通知時点が正しくありません。（{1}）', '기', '시스템 등록 데이터 / 사용: COM13020MController.saveHandler (공통코드 NOTI_TIME_CD · 숫자 1 ~ 999)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10520 : 메뉴에 없는 화면입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10520' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '메뉴에 없는 화면입니다. ({1})'
      ,sm.message_text_en = 'This screen is not registered in the menu. ({1})'
      ,sm.message_text_zh = '菜单中没有该画面。（{1}）'
      ,sm.message_text_ja = 'メニューに登録されていない画面です。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13020MController.saveHandler (화면별 담당자 화면ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10520', 'A', '메뉴에 없는 화면입니다. ({1})', 'This screen is not registered in the menu. ({1})', '菜单中没有该画面。（{1}）', 'メニューに登録されていない画面です。（{1}）', '기', '시스템 등록 데이터 / 사용: COM13020MController.saveHandler (화면별 담당자 화면ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10530 : 이미 화면별 담당자가 등록된 화면입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10530' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이미 화면별 담당자가 등록된 화면입니다. ({1})'
      ,sm.message_text_en = 'A person in charge is already registered for this screen. ({1})'
      ,sm.message_text_zh = '该画面已登记负责人。（{1}）'
      ,sm.message_text_ja = '既に画面別の担当者が登録されている画面です。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13020MController.saveHandler (화면별 담당자 중복)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10530', 'A', '이미 화면별 담당자가 등록된 화면입니다. ({1})', 'A person in charge is already registered for this screen. ({1})', '该画面已登记负责人。（{1}）', '既に画面別の担当者が登録されている画面です。（{1}）', '기', '시스템 등록 데이터 / 사용: COM13020MController.saveHandler (화면별 담당자 중복)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 화면 선택 · 사용자 선택 팝업 (COM90010P · COM90020P), 업무담당자등록 (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10710 : 선택할 행을 고르세요.
merge into sys_message sm
using (select 'NM-ALT-10710' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '선택할 행을 고르세요.'
      ,sm.message_text_en = 'Select a row.'
      ,sm.message_text_zh = '请选择一行。'
      ,sm.message_text_ja = '行を選択してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: 공통 팝업 [선택] (화면 선택 COM90010P · 사용자 선택 COM90020P)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10710', 'A', '선택할 행을 고르세요.', 'Select a row.', '请选择一行。', '行を選択してください。', '기', '시스템 등록 데이터 / 사용: 공통 팝업 [선택] (화면 선택 COM90010P · 사용자 선택 COM90020P)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10720 : 화면을 먼저 선택하세요.
merge into sys_message sm
using (select 'NM-ALT-10720' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '화면을 먼저 선택하세요.'
      ,sm.message_text_en = 'Select a screen first.'
      ,sm.message_text_zh = '请先选择画面。'
      ,sm.message_text_ja = '先に画面を選択してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13020M 화면별 담당자 (화면 선택 전 담당자 칸)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10720', 'A', '화면을 먼저 선택하세요.', 'Select a screen first.', '请先选择画面。', '先に画面を選択してください。', '기', '시스템 등록 데이터 / 사용: COM13020M 화면별 담당자 (화면 선택 전 담당자 칸)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.09 로그정보조회(SYS12010M) 실행 로그 (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- JM-ALT-10540 : 로그를 선택한 뒤 조회해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10540' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '로그를 선택한 뒤 조회해 주세요.'
      ,sm.message_text_en = 'Please select a log first.'
      ,sm.message_text_zh = '请先选择日志后再查询。'
      ,sm.message_text_ja = 'ログを選択してから照会してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: SYS12010MController.selectLogDetailList (실행 로그)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10540', 'A', '로그를 선택한 뒤 조회해 주세요.', 'Please select a log first.', '请先选择日志后再查询。', 'ログを選択してから照会してください。', '기', '시스템 등록 데이터 / 사용: SYS12010MController.selectLogDetailList (실행 로그)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 알림 (상단 종 아이콘 · 새 알림 팝업) (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10730 : {1} 화면 메뉴 권한이 없어 열 수 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10730' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 화면 메뉴 권한이 없어 열 수 없습니다.'
      ,sm.message_text_en = 'You cannot open the {1} screen because you have no menu permission.'
      ,sm.message_text_zh = '没有{1}画面的菜单权限，无法打开。'
      ,sm.message_text_ja = '{1}画面のメニュー権限がないため開けません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Top.fn_openNoti (알림을 눌렀는데 그 화면 메뉴 권한이 없을 때, {1} 프로그램ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10730', 'A', '{1} 화면 메뉴 권한이 없어 열 수 없습니다.', 'You cannot open the {1} screen because you have no menu permission.', '没有{1}画面的菜单权限，无法打开。', '{1}画面のメニュー権限がないため開けません。', '기', '시스템 등록 데이터 / 사용: Form_Top.fn_openNoti (알림을 눌렀는데 그 화면 메뉴 권한이 없을 때, {1} 프로그램ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 화면수정요청(COM13010M) 담당자 변경 · 확인 완료 · 재요청 (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-CNF-10230 : {1} 님으로 담당자를 변경하시겠습니까? (새 담당자에게 알림이 가고, 새 담당자가 [담당하기] 를 누르면 처리중이 됩니다.)
merge into sys_message sm
using (select 'NM-CNF-10230' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '{1} 님으로 담당자를 변경하시겠습니까? (새 담당자에게 알림이 가고, 새 담당자가 [담당하기] 를 누르면 처리중이 됩니다.)'
      ,sm.message_text_en = 'Change the person in charge to {1}? (The new person is notified, and the request becomes In progress when they click [Take].)'
      ,sm.message_text_zh = '要将负责人变更为{1}吗？（通知新负责人，新负责人点击[负责]后变为处理中。）'
      ,sm.message_text_ja = '担当者を{1}さんに変更しますか？（新しい担当者に通知され、新しい担当者が[担当する]を押すと処理中になります。）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [담당자 변경] ({1} 새 담당자)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10230', 'C', '{1} 님으로 담당자를 변경하시겠습니까? (새 담당자에게 알림이 가고, 새 담당자가 [담당하기] 를 누르면 처리중이 됩니다.)', 'Change the person in charge to {1}? (The new person is notified, and the request becomes In progress when they click [Take].)', '要将负责人变更为{1}吗？（通知新负责人，新负责人点击[负责]后变为处理中。）', '担当者を{1}さんに変更しますか？（新しい担当者に通知され、新しい担当者が[担当する]を押すと処理中になります。）', '기', '시스템 등록 데이터 / 사용: COM13010M [담당자 변경] ({1} 새 담당자)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10240 : 처리 결과를 확인하고 요청을 마치시겠습니까? (확인완료)
merge into sys_message sm
using (select 'NM-CNF-10240' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '처리 결과를 확인하고 요청을 마치시겠습니까? (확인완료)'
      ,sm.message_text_en = 'Confirm the result and close the request? (Confirmed)'
      ,sm.message_text_zh = '确认处理结果并结束请求吗？（已确认）'
      ,sm.message_text_ja = '処理結果を確認して要請を終了しますか？（確認完了）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [확인 완료]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10240', 'C', '처리 결과를 확인하고 요청을 마치시겠습니까? (확인완료)', 'Confirm the result and close the request? (Confirmed)', '确认处理结果并结束请求吗？（已确认）', '処理結果を確認して要請を終了しますか？（確認完了）', '기', '시스템 등록 데이터 / 사용: COM13010M [확인 완료]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10250 : 다시 처리해 달라고 요청하시겠습니까? (처리중으로 돌아가고 담당자에게 알림이 갑니다.)
merge into sys_message sm
using (select 'NM-CNF-10250' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '다시 처리해 달라고 요청하시겠습니까? (처리중으로 돌아가고 담당자에게 알림이 갑니다.)'
      ,sm.message_text_en = 'Request the work again? (The request returns to In progress and the person in charge is notified.)'
      ,sm.message_text_zh = '要请求重新处理吗？（返回处理中，并通知负责人。）'
      ,sm.message_text_ja = '再処理を要請しますか？（処理中に戻り、担当者に通知されます。）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [재요청]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10250', 'C', '다시 처리해 달라고 요청하시겠습니까? (처리중으로 돌아가고 담당자에게 알림이 갑니다.)', 'Request the work again? (The request returns to In progress and the person in charge is notified.)', '要请求重新处理吗？（返回处理中，并通知负责人。）', '再処理を要請しますか？（処理中に戻り、担当者に通知されます。）', '기', '시스템 등록 데이터 / 사용: COM13010M [재요청]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10740 : 재요청 사유를 확인의견에 입력해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10740' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '재요청 사유를 확인의견에 입력해 주세요.'
      ,sm.message_text_en = 'Please enter the reason for the re-request in the confirmation comment.'
      ,sm.message_text_zh = '请在确认意见中输入重新请求的原因。'
      ,sm.message_text_ja = '再要請の理由を確認意見に入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010M [재요청]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10740', 'A', '재요청 사유를 확인의견에 입력해 주세요.', 'Please enter the reason for the re-request in the confirmation comment.', '请在确认意见中输入重新请求的原因。', '再要請の理由を確認意見に入力してください。', '기', '시스템 등록 데이터 / 사용: COM13010M [재요청]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10550 : {1} 님은 이미 이 요청의 담당자입니다.
merge into sys_message sm
using (select 'JM-ALT-10550' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1} 님은 이미 이 요청의 담당자입니다.'
      ,sm.message_text_en = '{1} is already in charge of this request.'
      ,sm.message_text_zh = '{1}已经是此请求的负责人。'
      ,sm.message_text_ja = '{1}さんはすでにこの要請の担当者です。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010MController.processRequest ASSIGN ({1} 사용자ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10550', 'A', '{1} 님은 이미 이 요청의 담당자입니다.', '{1} is already in charge of this request.', '{1}已经是此请求的负责人。', '{1}さんはすでにこの要請の担当者です。', '기', '시스템 등록 데이터 / 사용: COM13010MController.processRequest ASSIGN ({1} 사용자ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10560 : 재요청 사유를 입력해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10560' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '재요청 사유를 입력해 주세요.'
      ,sm.message_text_en = 'Please enter the reason for the re-request.'
      ,sm.message_text_zh = '请输入重新请求的原因。'
      ,sm.message_text_ja = '再要請の理由を入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM13010MController.processRequest RETRY'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10560', 'A', '재요청 사유를 입력해 주세요.', 'Please enter the reason for the re-request.', '请输入重新请求的原因。', '再要請の理由を入力してください。', '기', '시스템 등록 데이터 / 사용: COM13010MController.processRequest RETRY', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 같은 브라우저 다른 계정 로그인 안내 (상단 알림 확인, 이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10750 : 다른 창(탭)에서 {1} 계정으로 로그인해 이 화면의 로그인 정보가 바뀌었습니다. 다시 로그인해 주세요. (계정을 여러 개 쓰려면 다른 브라우저 · 시크릿 창 사용)
merge into sys_message sm
using (select 'NM-ALT-10750' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '다른 창(탭)에서 {1} 계정으로 로그인해 이 화면의 로그인 정보가 바뀌었습니다. 다시 로그인해 주세요. (계정을 여러 개 쓰려면 다른 브라우저 · 시크릿 창 사용)'
      ,sm.message_text_en = 'Another window (tab) logged in as {1}, so the login of this screen has changed. Please log in again. (Use another browser or a private window for multiple accounts.)'
      ,sm.message_text_zh = '其他窗口（标签页）以{1}账号登录，此画面的登录信息已变更。请重新登录。（多个账号请使用其他浏览器或无痕窗口）'
      ,sm.message_text_ja = '別のウィンドウ（タブ）で{1}アカウントにログインしたため、この画面のログイン情報が変わりました。再度ログインしてください。（複数アカウントは別のブラウザ・シークレットウィンドウで）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: Form_Top 알림 확인 (같은 브라우저 다른 탭에서 다른 계정 로그인, {1} 세션 사용자ID)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10750', 'A', '다른 창(탭)에서 {1} 계정으로 로그인해 이 화면의 로그인 정보가 바뀌었습니다. 다시 로그인해 주세요. (계정을 여러 개 쓰려면 다른 브라우저 · 시크릿 창 사용)', 'Another window (tab) logged in as {1}, so the login of this screen has changed. Please log in again. (Use another browser or a private window for multiple accounts.)', '其他窗口（标签页）以{1}账号登录，此画面的登录信息已变更。请重新登录。（多个账号请使用其他浏览器或无痕窗口）', '別のウィンドウ（タブ）で{1}アカウントにログインしたため、この画面のログイン情報が変わりました。再度ログインしてください。（複数アカウントは別のブラウザ・シークレットウィンドウで）', '기', '시스템 등록 데이터 / 사용: Form_Top 알림 확인 (같은 브라우저 다른 탭에서 다른 계정 로그인, {1} 세션 사용자ID)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 결재양식(COM14010M) (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10900 : 내려받을 양식을 선택하세요.
merge into sys_message sm
using (select 'NM-ALT-10900' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '내려받을 양식을 선택하세요.'
      ,sm.message_text_en = 'Select a form to download.'
      ,sm.message_text_zh = '请选择要下载的表单。'
      ,sm.message_text_ja = 'ダウンロードする様式を選択してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010M 결재양식 [내려받기]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10900', 'A', '내려받을 양식을 선택하세요.', 'Select a form to download.', '请选择要下载的表单。', 'ダウンロードする様式を選択してください。', '기', '시스템 등록 데이터 / 사용: COM14010M 결재양식 [내려받기]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10700 : 양식 파일을 찾을 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10700' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '양식 파일을 찾을 수 없습니다. ({1})'
      ,sm.message_text_en = 'The form file could not be found. ({1})'
      ,sm.message_text_zh = '找不到表单文件。（{1}）'
      ,sm.message_text_ja = '様式ファイルが見つかりません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010MController.downloadForm'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10700', 'A', '양식 파일을 찾을 수 없습니다. ({1})', 'The form file could not be found. ({1})', '找不到表单文件。（{1}）', '様式ファイルが見つかりません。（{1}）', '기', '시스템 등록 데이터 / 사용: COM14010MController.downloadForm', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.10 전자결재 결재상신(COM14020M) · 결재함(COM14030M) (이 부분만 실행해도 됨)
--   번호 : NM-ALT-10910 ~ 10960, NM-CNF-10300 ~ 10330, JM-ALT-10710 ~ 10760 (다른 사람 번호와 겹치지 않게 띄움, 2026.12.10 pull 후 팀원 번호와 겹쳐 다시 바꿈)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10910 : 결재자를 모두 지정하세요. ({1})
merge into sys_message sm
using (select 'NM-ALT-10910' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '결재자를 모두 지정하세요. ({1})'
      ,sm.message_text_en = 'Please assign all approvers. ({1})'
      ,sm.message_text_zh = '请指定所有审批人。（{1}）'
      ,sm.message_text_ja = '決裁者をすべて指定してください。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신] ({1} 칸 이름)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10910', 'A', '결재자를 모두 지정하세요. ({1})', 'Please assign all approvers. ({1})', '请指定所有审批人。（{1}）', '決裁者をすべて指定してください。（{1}）', '기', '시스템 등록 데이터 / 사용: COM14020M [상신] ({1} 칸 이름)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10920 : 같은 사람을 결재선에 두 번 넣을 수 없습니다. ({1})
merge into sys_message sm
using (select 'NM-ALT-10920' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '같은 사람을 결재선에 두 번 넣을 수 없습니다. ({1})'
      ,sm.message_text_en = 'The same person cannot be added to the approval line twice. ({1})'
      ,sm.message_text_zh = '同一人员不能在审批线中出现两次。（{1}）'
      ,sm.message_text_ja = '同じ人を決裁ラインに二度入れることはできません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신] ({1} 칸 이름)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10920', 'A', '같은 사람을 결재선에 두 번 넣을 수 없습니다. ({1})', 'The same person cannot be added to the approval line twice. ({1})', '同一人员不能在审批线中出现两次。（{1}）', '同じ人を決裁ラインに二度入れることはできません。（{1}）', '기', '시스템 등록 데이터 / 사용: COM14020M [상신] ({1} 칸 이름)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10930 : 본인은 결재자로 지정할 수 없습니다. ({1})
merge into sys_message sm
using (select 'NM-ALT-10930' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '본인은 결재자로 지정할 수 없습니다. ({1})'
      ,sm.message_text_en = 'You cannot assign yourself as an approver. ({1})'
      ,sm.message_text_zh = '不能将本人指定为审批人。（{1}）'
      ,sm.message_text_ja = '本人を決裁者に指定することはできません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신] ({1} 칸 이름)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10930', 'A', '본인은 결재자로 지정할 수 없습니다. ({1})', 'You cannot assign yourself as an approver. ({1})', '不能将本人指定为审批人。（{1}）', '本人を決裁者に指定することはできません。（{1}）', '기', '시스템 등록 데이터 / 사용: COM14020M [상신] ({1} 칸 이름)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10940 : 반려 사유를 의견에 입력하세요.
merge into sys_message sm
using (select 'NM-ALT-10940' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '반려 사유를 의견에 입력하세요.'
      ,sm.message_text_en = 'Please enter the reason for rejection in the comment.'
      ,sm.message_text_zh = '请在意见中输入驳回理由。'
      ,sm.message_text_ja = '差戻し理由を意見に入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14030M [반려]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10940', 'A', '반려 사유를 의견에 입력하세요.', 'Please enter the reason for rejection in the comment.', '请在意见中输入驳回理由。', '差戻し理由を意見に入力してください。', '기', '시스템 등록 데이터 / 사용: COM14030M [반려]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10950 : 문서는 저장했지만 첨부파일 {1}개를 올리지 못했습니다. {2}
merge into sys_message sm
using (select 'NM-ALT-10950' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '문서는 저장했지만 첨부파일 {1}개를 올리지 못했습니다. {2}'
      ,sm.message_text_en = 'The document was saved, but {1} attachment(s) could not be uploaded. {2}'
      ,sm.message_text_zh = '文档已保存，但有 {1} 个附件未能上传。{2}'
      ,sm.message_text_ja = '文書は保存しましたが、添付ファイル {1} 件をアップロードできませんでした。{2}'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M 저장 후 첨부 올리기 실패 ({1} 개수, {2} 파일명)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10950', 'A', '문서는 저장했지만 첨부파일 {1}개를 올리지 못했습니다. {2}', 'The document was saved, but {1} attachment(s) could not be uploaded. {2}', '文档已保存，但有 {1} 个附件未能上传。{2}', '文書は保存しましたが、添付ファイル {1} 件をアップロードできませんでした。{2}', '기', '시스템 등록 데이터 / 사용: COM14020M 저장 후 첨부 올리기 실패 ({1} 개수, {2} 파일명)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10960 : 상신했습니다. 결재 진행은 목록의 결재 차례에서 볼 수 있습니다.
merge into sys_message sm
using (select 'NM-ALT-10960' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '상신했습니다. 결재 진행은 목록의 결재 차례에서 볼 수 있습니다.'
      ,sm.message_text_en = 'Submitted. You can follow the approval progress in the list.'
      ,sm.message_text_zh = '已提交。可在列表中查看审批进度。'
      ,sm.message_text_ja = '上申しました。決裁の進行状況は一覧で確認できます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신] 완료'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10960', 'A', '상신했습니다. 결재 진행은 목록의 결재 차례에서 볼 수 있습니다.', 'Submitted. You can follow the approval progress in the list.', '已提交。可在列表中查看审批进度。', '上申しました。決裁の進行状況は一覧で確認できます。', '기', '시스템 등록 데이터 / 사용: COM14020M [상신] 완료', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10300 : 상신하시겠습니까? 상신하면 결재가 끝나거나 회수하기 전까지 고칠 수 없습니다.
merge into sys_message sm
using (select 'NM-CNF-10300' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '상신하시겠습니까? 상신하면 결재가 끝나거나 회수하기 전까지 고칠 수 없습니다.'
      ,sm.message_text_en = 'Submit for approval? You cannot edit it until approval ends or you withdraw it.'
      ,sm.message_text_zh = '要提交审批吗？提交后在审批结束或撤回前无法修改。'
      ,sm.message_text_ja = '上申しますか？上申すると決裁が終わるか回収するまで修正できません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10300', 'C', '상신하시겠습니까? 상신하면 결재가 끝나거나 회수하기 전까지 고칠 수 없습니다.', 'Submit for approval? You cannot edit it until approval ends or you withdraw it.', '要提交审批吗？提交后在审批结束或撤回前无法修改。', '上申しますか？上申すると決裁が終わるか回収するまで修正できません。', '기', '시스템 등록 데이터 / 사용: COM14020M [상신]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10310 : 회수하시겠습니까? 회수하면 고쳐서 다시 상신할 수 있습니다.
merge into sys_message sm
using (select 'NM-CNF-10310' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '회수하시겠습니까? 회수하면 고쳐서 다시 상신할 수 있습니다.'
      ,sm.message_text_en = 'Withdraw this document? You can edit and submit it again.'
      ,sm.message_text_zh = '要撤回吗？撤回后可以修改并重新提交。'
      ,sm.message_text_ja = '回収しますか？回収すると修正して再度上申できます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [회수]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10310', 'C', '회수하시겠습니까? 회수하면 고쳐서 다시 상신할 수 있습니다.', 'Withdraw this document? You can edit and submit it again.', '要撤回吗？撤回后可以修改并重新提交。', '回収しますか？回収すると修正して再度上申できます。', '기', '시스템 등록 데이터 / 사용: COM14020M [회수]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10320 : 승인하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10320' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '승인하시겠습니까?'
      ,sm.message_text_en = 'Approve this document?'
      ,sm.message_text_zh = '要批准吗？'
      ,sm.message_text_ja = '承認しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14030M [승인]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10320', 'C', '승인하시겠습니까?', 'Approve this document?', '要批准吗？', '承認しますか？', '기', '시스템 등록 데이터 / 사용: COM14030M [승인]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10330 : 반려하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10330' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '반려하시겠습니까?'
      ,sm.message_text_en = 'Reject this document?'
      ,sm.message_text_zh = '要驳回吗？'
      ,sm.message_text_ja = '差し戻しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14030M [반려]'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10330', 'C', '반려하시겠습니까?', 'Reject this document?', '要驳回吗？', '差し戻しますか？', '기', '시스템 등록 데이터 / 사용: COM14030M [반려]', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10710 : 문서를 찾을 수 없습니다. 다시 조회해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10710' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '문서를 찾을 수 없습니다. 다시 조회해 주세요.'
      ,sm.message_text_en = 'The document could not be found. Please search again.'
      ,sm.message_text_zh = '找不到文档。请重新查询。'
      ,sm.message_text_ja = '文書が見つかりません。再度照会してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020MController · COM14030MController'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10710', 'A', '문서를 찾을 수 없습니다. 다시 조회해 주세요.', 'The document could not be found. Please search again.', '找不到文档。请重新查询。', '文書が見つかりません。再度照会してください。', '기', '시스템 등록 데이터 / 사용: COM14020MController · COM14030MController', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10720 : 고칠 수 없는 문서입니다. ({1}) 임시저장 · 반려 · 회수 상태인 본인 문서만 고칠 수 있습니다.
merge into sys_message sm
using (select 'JM-ALT-10720' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '고칠 수 없는 문서입니다. ({1}) 임시저장 · 반려 · 회수 상태인 본인 문서만 고칠 수 있습니다.'
      ,sm.message_text_en = 'This document cannot be edited. ({1}) Only your own temporary, rejected or withdrawn documents can be edited.'
      ,sm.message_text_zh = '该文档无法修改。（{1}）只能修改本人的暂存、驳回或撤回文档。'
      ,sm.message_text_ja = '修正できない文書です。（{1}）一時保存・差戻し・回収状態の本人の文書のみ修正できます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020MController 저장 · 첨부 · 삭제'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10720', 'A', '고칠 수 없는 문서입니다. ({1}) 임시저장 · 반려 · 회수 상태인 본인 문서만 고칠 수 있습니다.', 'This document cannot be edited. ({1}) Only your own temporary, rejected or withdrawn documents can be edited.', '该文档无法修改。（{1}）只能修改本人的暂存、驳回或撤回文档。', '修正できない文書です。（{1}）一時保存・差戻し・回収状態の本人の文書のみ修正できます。', '기', '시스템 등록 데이터 / 사용: COM14020MController 저장 · 첨부 · 삭제', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10730 : 결재선이 올바르지 않습니다. ({1}) 결재자를 모두 지정하고, 본인 · 같은 사람은 넣을 수 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10730' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '결재선이 올바르지 않습니다. ({1}) 결재자를 모두 지정하고, 본인 · 같은 사람은 넣을 수 없습니다.'
      ,sm.message_text_en = 'The approval line is not valid. ({1}) Assign all approvers; you and duplicate people cannot be included.'
      ,sm.message_text_zh = '审批线不正确。（{1}）请指定所有审批人，不能包含本人或重复人员。'
      ,sm.message_text_ja = '決裁ラインが正しくありません。（{1}）決裁者をすべて指定し、本人・同じ人は入れられません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020MController.saveDoc (상신)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10730', 'A', '결재선이 올바르지 않습니다. ({1}) 결재자를 모두 지정하고, 본인 · 같은 사람은 넣을 수 없습니다.', 'The approval line is not valid. ({1}) Assign all approvers; you and duplicate people cannot be included.', '审批线不正确。（{1}）请指定所有审批人，不能包含本人或重复人员。', '決裁ラインが正しくありません。（{1}）決裁者をすべて指定し、本人・同じ人は入れられません。', '기', '시스템 등록 데이터 / 사용: COM14020MController.saveDoc (상신)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10740 : 처리할 수 없는 문서입니다. ({1}) 다시 조회해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10740' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '처리할 수 없는 문서입니다. ({1}) 다시 조회해 주세요.'
      ,sm.message_text_en = 'This document cannot be processed. ({1}) Please search again.'
      ,sm.message_text_zh = '无法处理该文档。（{1}）请重新查询。'
      ,sm.message_text_ja = '処理できない文書です。（{1}）再度照会してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020MController 회수, COM14030MController 승인 · 반려'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10740', 'A', '처리할 수 없는 문서입니다. ({1}) 다시 조회해 주세요.', 'This document cannot be processed. ({1}) Please search again.', '无法处理该文档。（{1}）请重新查询。', '処理できない文書です。（{1}）再度照会してください。', '기', '시스템 등록 데이터 / 사용: COM14020MController 회수, COM14030MController 승인 · 반려', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10750 : 볼 수 없는 문서입니다.
merge into sys_message sm
using (select 'JM-ALT-10750' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '볼 수 없는 문서입니다.'
      ,sm.message_text_en = 'You do not have access to this document.'
      ,sm.message_text_zh = '无权查看该文档。'
      ,sm.message_text_ja = '閲覧できない文書です。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020MController 상세 · 첨부 (작성자 · 결재자만)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10750', 'A', '볼 수 없는 문서입니다.', 'You do not have access to this document.', '无权查看该文档。', '閲覧できない文書です。', '기', '시스템 등록 데이터 / 사용: COM14020MController 상세 · 첨부 (작성자 · 결재자만)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10760 : 반려 사유를 의견에 입력해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10760' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '반려 사유를 의견에 입력해 주세요.'
      ,sm.message_text_en = 'Please enter the reason for rejection in the comment.'
      ,sm.message_text_zh = '请在意见中输入驳回理由。'
      ,sm.message_text_ja = '差戻し理由を意見に入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14030MController.processDoc (반려)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10760', 'A', '반려 사유를 의견에 입력해 주세요.', 'Please enter the reason for rejection in the comment.', '请在意见中输入驳回理由。', '差戻し理由を意見に入力してください。', '기', '시스템 등록 데이터 / 사용: COM14030MController.processDoc (반려)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;


-- ------------------------------------------------------------------------------------------------
-- [변경] 2026.12.10 JM-ALT-10370 문구 변경 (이 부분만 실행)
--   NM-ALT-10510 과 같은 문구라 유니크 인덱스(sys_message_uk01 : 메시지유형 + 한글 문구)에 걸려 등록되지 않던 문제 (ORA-00001)
-- ------------------------------------------------------------------------------------------------
-- JM-ALT-10370 : 처리내용에 반려 사유를 입력해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10370' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_text_ko = '처리내용에 반려 사유를 입력해 주세요.'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10370', 'A', '처리내용에 반려 사유를 입력해 주세요.', 'Please enter the reason for rejection in the processing details.', '请在处理内容中输入驳回原因。', '差戻し理由を処理内容に入力してください。', '기', '시스템 등록 데이터 / 사용: COM13010MController.processRequest 반려', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (1건)
select sm.message_num, sm.message_text_ko from sys_message sm where sm.message_num = 'JM-ALT-10370';


-- ------------------------------------------------------------------------------------------------
-- [변경 · 추가] 2026.12.11 엑셀 업로드 : XENI 대신 서버(ExcelController readExcel.do)가 직접 읽음 (이 부분만 실행)
--   NM-ALT-10310 문구 변경 (파일명 특수문자 안내 삭제), JM-ALT-10570 추가 (서버에서 읽지 못함)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-10310 : 엑셀 파일(xlsx · xls)만 불러올 수 있습니다. ({1})
merge into sys_message sm
using (select 'NM-ALT-10310' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 파일(xlsx · xls)만 불러올 수 있습니다. ({1})'
      ,sm.message_text_en = 'Only Excel files (xlsx, xls) can be imported. ({1})'
      ,sm.message_text_zh = '只能导入Excel文件（xlsx、xls）。（{1}）'
      ,sm.message_text_ja = 'Excelファイル（xlsx・xls）のみ取り込めます。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport (파일 형식)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10310', 'A', '엑셀 파일(xlsx · xls)만 불러올 수 있습니다. ({1})', 'Only Excel files (xlsx, xls) can be imported. ({1})', '只能导入Excel文件（xlsx、xls）。（{1}）', 'Excelファイル（xlsx・xls）のみ取り込めます。（{1}）', '기', '시스템 등록 데이터 / 사용: libGrid.js gfn_excelImport (파일 형식)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10570 : 엑셀 파일을 읽을 수 없습니다. xlsx · xls 파일인지, 암호가 걸려 있지 않은지 확인해 주세요. ({1})
merge into sys_message sm
using (select 'JM-ALT-10570' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 파일을 읽을 수 없습니다. xlsx · xls 파일인지, 암호가 걸려 있지 않은지 확인해 주세요. ({1})'
      ,sm.message_text_en = 'Unable to read the Excel file. Check that it is an xlsx or xls file and is not password protected. ({1})'
      ,sm.message_text_zh = '无法读取Excel文件。请确认是xlsx或xls文件且未设置密码。（{1}）'
      ,sm.message_text_ja = 'Excelファイルを読み込めません。xlsx・xlsファイルか、パスワードが設定されていないか確認してください。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: ExcelController.readExcel ({1} 원인)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10570', 'A', '엑셀 파일을 읽을 수 없습니다. xlsx · xls 파일인지, 암호가 걸려 있지 않은지 확인해 주세요. ({1})', 'Unable to read the Excel file. Check that it is an xlsx or xls file and is not password protected. ({1})', '无法读取Excel文件。请确认是xlsx或xls文件且未设置密码。（{1}）', 'Excelファイルを読み込めません。xlsx・xlsファイルか、パスワードが設定されていないか確認してください。（{1}）', '기', '시스템 등록 데이터 / 사용: ExcelController.readExcel ({1} 원인)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (2건)
select sm.message_num, sm.message_text_ko from sys_message sm where sm.message_num in ('NM-ALT-10310', 'JM-ALT-10570');

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.11 휴무일등록 엑셀업로드 덮어쓰기 안내 (이 부분만 실행, 같은 날 문구 변경 : 불러온 건수 · 덮어쓴 건수 한 번에 → 다시 실행)
-- ------------------------------------------------------------------------------------------------
-- NM-INF-10050 : 엑셀 파일에서 {1}건을 불러왔습니다. 이 중 이미 등록된 휴무일 {2}건은 엑셀업로드 한 내용으로 바꿨습니다. 확인 후 저장해 주세요.
merge into sys_message sm
using (select 'NM-INF-10050' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'I'
      ,sm.message_text_ko = '엑셀 파일에서 {1}건을 불러왔습니다. 이 중 이미 등록된 휴무일 {2}건은 엑셀업로드 한 내용으로 바꿨습니다. 확인 후 저장해 주세요.'
      ,sm.message_text_en = '{1} row(s) were loaded from the Excel file, and {2} holiday(s) already registered were replaced with the uploaded data. Please check and save.'
      ,sm.message_text_zh = '已从Excel文件导入{1}条，其中已登记的{2}个休息日已替换为上传的内容。请确认后保存。'
      ,sm.message_text_ja = 'Excelファイルから{1}件を読み込みました。このうち既に登録されている休日{2}件はアップロードした内容に置き換えました。確認後、保存してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M fn_excelImportAfter (엑셀업로드 덮어쓰기)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-INF-10050', 'I', '엑셀 파일에서 {1}건을 불러왔습니다. 이 중 이미 등록된 휴무일 {2}건은 엑셀업로드 한 내용으로 바꿨습니다. 확인 후 저장해 주세요.', '{1} row(s) were loaded from the Excel file, and {2} holiday(s) already registered were replaced with the uploaded data. Please check and save.', '已从Excel文件导入{1}条，其中已登记的{2}个休息日已替换为上传的内容。请确认后保存。', 'Excelファイルから{1}件を読み込みました。このうち既に登録されている休日{2}件はアップロードした内容に置き換えました。確認後、保存してください。', '기', '시스템 등록 데이터 / 사용: COM10020M fn_excelImportAfter (엑셀업로드 덮어쓰기)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (1건)
select sm.message_num, sm.message_type_cd, sm.message_text_ko from sys_message sm where sm.message_num = 'NM-INF-10050';


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.11 전자결재 화면 양식 : 결재양식(COM14010M) 엑셀 양식 올리기 · 입력칸, 결재상신(COM14020M) 양식에 바로 입력 · 엑셀 받기 (이 부분만 실행해도 됨)
--   번호 : NM-ALT-10970 ~ 11030, NM-CNF-10340, JM-ALT-10770 ~ 10860 (pull 후 팀원 번호와 겹치면 바꿔서 화면 · 자바도 같이 고침)
--   2026.12.11 오후 : 결재선 직급 체크 · 양식코드 자동으로 바꾸며 NM-ALT-11010 · NM-CNF-10340 문구 고침, NM-ALT-11020 · 11030 추가
--                     (안 쓰게 된 번호 : NM-ALT-10980 · 11000, JM-ALT-10790 · 10800 · 10830 · 10850 - 지우지 않고 둠)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-10970 : 엑셀 양식 파일을 먼저 올려 주세요.
merge into sys_message sm
using (select 'NM-ALT-10970' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 양식 파일을 먼저 올려 주세요.'
      ,sm.message_text_en = 'Please upload the Excel form file first.'
      ,sm.message_text_zh = '请先上传Excel表单文件。'
      ,sm.message_text_ja = '先にExcel様式ファイルをアップロードしてください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010M [저장] 새 양식에 파일 없음'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10970', 'A', '엑셀 양식 파일을 먼저 올려 주세요.', 'Please upload the Excel form file first.', '请先上传Excel表单文件。', '先にExcel様式ファイルをアップロードしてください。', '기', '시스템 등록 데이터 / 사용: COM14010M [저장] 새 양식에 파일 없음', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10980 : 입력하지 않은 필수 칸이 있습니다. ({1})
merge into sys_message sm
using (select 'NM-ALT-10980' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '입력하지 않은 필수 칸이 있습니다. ({1})'
      ,sm.message_text_en = 'A required field is empty. ({1})'
      ,sm.message_text_zh = '有未填写的必填项。({1})'
      ,sm.message_text_ja = '未入力の必須項目があります。({1})'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신] 화면 양식 필수 칸'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10980', 'A', '입력하지 않은 필수 칸이 있습니다. ({1})', 'A required field is empty. ({1})', '有未填写的必填项。({1})', '未入力の必須項目があります。({1})', '기', '시스템 등록 데이터 / 사용: COM14020M [상신] 화면 양식 필수 칸', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10990 : 저장한 문서만 엑셀로 내려받을 수 있습니다. 먼저 저장해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10990' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '저장한 문서만 엑셀로 내려받을 수 있습니다. 먼저 저장해 주세요.'
      ,sm.message_text_en = 'Only saved documents can be downloaded as Excel. Please save first.'
      ,sm.message_text_zh = '只有已保存的文档才能下载为Excel。请先保存。'
      ,sm.message_text_ja = '保存した文書のみExcelでダウンロードできます。先に保存してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [엑셀 받기] 저장 전'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10990', 'A', '저장한 문서만 엑셀로 내려받을 수 있습니다. 먼저 저장해 주세요.', 'Only saved documents can be downloaded as Excel. Please save first.', '只有已保存的文档才能下载为Excel。请先保存。', '保存した文書のみExcelでダウンロードできます。先に保存してください。', '기', '시스템 등록 데이터 / 사용: COM14020M [엑셀 받기] 저장 전', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-11000 : 결재칸을 2개 이상 지정하세요. 양식에서 결재 칸을 누르고 형식을 결재칸으로 바꾸면 됩니다.
merge into sys_message sm
using (select 'NM-ALT-11000' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '결재칸을 2개 이상 지정하세요. 양식에서 결재 칸을 누르고 형식을 결재칸으로 바꾸면 됩니다.'
      ,sm.message_text_en = 'Set at least two approval boxes. Click a box on the form and change its type to approval box.'
      ,sm.message_text_zh = '请至少指定两个审批栏。在表单中点击单元格并将类型改为审批栏。'
      ,sm.message_text_ja = '決裁欄を2つ以上指定してください。様式のセルを押して形式を決裁欄に変更します。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010M [저장] 결재칸 부족'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-11000', 'A', '결재칸을 2개 이상 지정하세요. 양식에서 결재 칸을 누르고 형식을 결재칸으로 바꾸면 됩니다.', 'Set at least two approval boxes. Click a box on the form and change its type to approval box.', '请至少指定两个审批栏。在表单中点击单元格并将类型改为审批栏。', '決裁欄を2つ以上指定してください。様式のセルを押して形式を決裁欄に変更します。', '기', '시스템 등록 데이터 / 사용: COM14010M [저장] 결재칸 부족', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-11010 : 업무 · 양식명을 입력해 주세요.
merge into sys_message sm
using (select 'NM-ALT-11010' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '업무 · 양식명을 입력해 주세요.'
      ,sm.message_text_en = 'Please enter the business and form name.'
      ,sm.message_text_zh = '请输入业务和表单名称。'
      ,sm.message_text_ja = '業務・様式名を入力してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010M [저장] 필수 항목 (2026.12.11 양식코드 자동으로 문구 변경)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-11010', 'A', '업무 · 양식명을 입력해 주세요.', 'Please enter the business and form name.', '请输入业务和表单名称。', '業務・様式名を入力してください。', '기', '시스템 등록 데이터 / 사용: COM14010M [저장] 필수 항목 (2026.12.11 양식코드 자동으로 문구 변경)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- NM-ALT-11020 : 결재선을 1개 이상 체크해 주세요.
merge into sys_message sm
using (select 'NM-ALT-11020' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '결재선을 1개 이상 체크해 주세요.'
      ,sm.message_text_en = 'Please check at least one approval line.'
      ,sm.message_text_zh = '请至少勾选一个审批线。'
      ,sm.message_text_ja = '決裁線を1つ以上チェックしてください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신] 결재선 체크 없음, 서버 JM-ALT-10730 괄호 안'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-11020', 'A', '결재선을 1개 이상 체크해 주세요.', 'Please check at least one approval line.', '请至少勾选一个审批线。', '決裁線を1つ以上チェックしてください。', '기', '시스템 등록 데이터 / 사용: COM14020M [상신] 결재선 체크 없음, 서버 JM-ALT-10730 괄호 안', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- NM-ALT-11030 : 작성
merge into sys_message sm
using (select 'NM-ALT-11030' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '작성'
      ,sm.message_text_en = 'Writer'
      ,sm.message_text_zh = '起草'
      ,sm.message_text_ja = '作成'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M 결재선 1번 칸 이름 (서버 saveDoc)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-11030', 'A', '작성', 'Writer', '起草', '作成', '기', '시스템 등록 데이터 / 사용: COM14020M 결재선 1번 칸 이름 (서버 saveDoc)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10340 : 양식을 저장하시겠습니까?
merge into sys_message sm
using (select 'NM-CNF-10340' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '양식을 저장하시겠습니까?'
      ,sm.message_text_en = 'Save the form?'
      ,sm.message_text_zh = '要保存表单吗？'
      ,sm.message_text_ja = '様式を保存しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010M [저장] (2026.12.11 결재칸 문구 뺌)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10340', 'C', '양식을 저장하시겠습니까?', 'Save the form?', '要保存表单吗？', '様式を保存しますか？', '기', '시스템 등록 데이터 / 사용: COM14010M [저장] (2026.12.11 결재칸 문구 뺌)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10770 : 엑셀 파일(xls · xlsx)만 올릴 수 있습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10770' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 파일(xls · xlsx)만 올릴 수 있습니다. ({1})'
      ,sm.message_text_en = 'Only Excel files (xls, xlsx) can be uploaded. ({1})'
      ,sm.message_text_zh = '只能上传Excel文件(xls、xlsx)。({1})'
      ,sm.message_text_ja = 'Excelファイル(xls・xlsx)のみアップロードできます。({1})'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010MController.parseForm 형식'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10770', 'A', '엑셀 파일(xls · xlsx)만 올릴 수 있습니다. ({1})', 'Only Excel files (xls, xlsx) can be uploaded. ({1})', '只能上传Excel文件(xls、xlsx)。({1})', 'Excelファイル(xls・xlsx)のみアップロードできます。({1})', '기', '시스템 등록 데이터 / 사용: COM14010MController.parseForm 형식', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10780 : 엑셀 양식을 읽을 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10780' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀 양식을 읽을 수 없습니다. ({1})'
      ,sm.message_text_en = 'Cannot read the Excel form. ({1})'
      ,sm.message_text_zh = '无法读取Excel表单。({1})'
      ,sm.message_text_ja = 'Excel様式を読み込めません。({1})'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010MController.parseForm 읽기 실패'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10780', 'A', '엑셀 양식을 읽을 수 없습니다. ({1})', 'Cannot read the Excel form. ({1})', '无法读取Excel表单。({1})', 'Excel様式を読み込めません。({1})', '기', '시스템 등록 데이터 / 사용: COM14010MController.parseForm 읽기 실패', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10790 : 양식코드는 영문 대문자로 시작하는 영문 대문자 · 숫자 · _ 2 ~ 30자입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10790' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '양식코드는 영문 대문자로 시작하는 영문 대문자 · 숫자 · _ 2 ~ 30자입니다. ({1})'
      ,sm.message_text_en = 'Form code must be 2-30 uppercase letters, digits or _ starting with a letter. ({1})'
      ,sm.message_text_zh = '表单代码须以大写字母开头，由大写字母、数字、_ 组成，2~30个字符。({1})'
      ,sm.message_text_ja = '様式コードは英大文字で始まる英大文字・数字・_ の2～30文字です。({1})'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010MController.saveForm 양식코드'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10790', 'A', '양식코드는 영문 대문자로 시작하는 영문 대문자 · 숫자 · _ 2 ~ 30자입니다. ({1})', 'Form code must be 2-30 uppercase letters, digits or _ starting with a letter. ({1})', '表单代码须以大写字母开头，由大写字母、数字、_ 组成，2~30个字符。({1})', '様式コードは英大文字で始まる英大文字・数字・_ の2～30文字です。({1})', '기', '시스템 등록 데이터 / 사용: COM14010MController.saveForm 양식코드', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10800 : 이미 있는 양식코드입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10800' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이미 있는 양식코드입니다. ({1})'
      ,sm.message_text_en = 'The form code already exists. ({1})'
      ,sm.message_text_zh = '表单代码已存在。({1})'
      ,sm.message_text_ja = '既に存在する様式コードです。({1})'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010MController.saveForm 중복'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10800', 'A', '이미 있는 양식코드입니다. ({1})', 'The form code already exists. ({1})', '表单代码已存在。({1})', '既に存在する様式コードです。({1})', '기', '시스템 등록 데이터 / 사용: COM14010MController.saveForm 중복', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10810 : 올린 엑셀 파일을 찾을 수 없습니다. 파일을 다시 올려 주세요.
merge into sys_message sm
using (select 'JM-ALT-10810' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '올린 엑셀 파일을 찾을 수 없습니다. 파일을 다시 올려 주세요.'
      ,sm.message_text_en = 'Cannot find the uploaded Excel file. Please upload it again.'
      ,sm.message_text_zh = '找不到已上传的Excel文件。请重新上传。'
      ,sm.message_text_ja = 'アップロードしたExcelファイルが見つかりません。もう一度アップロードしてください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010MController.saveForm 세션 파일 없음 (로그아웃 · 서버 재시작)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10810', 'A', '올린 엑셀 파일을 찾을 수 없습니다. 파일을 다시 올려 주세요.', 'Cannot find the uploaded Excel file. Please upload it again.', '找不到已上传的Excel文件。请重新上传。', 'アップロードしたExcelファイルが見つかりません。もう一度アップロードしてください。', '기', '시스템 등록 데이터 / 사용: COM14010MController.saveForm 세션 파일 없음 (로그아웃 · 서버 재시작)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10820 : 입력칸 정보가 올바르지 않습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10820' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '입력칸 정보가 올바르지 않습니다. ({1})'
      ,sm.message_text_en = 'The form field information is invalid. ({1})'
      ,sm.message_text_zh = '输入栏信息不正确。({1})'
      ,sm.message_text_ja = '入力欄の情報が正しくありません。({1})'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010M · COM14020M 입력칸 · 입력값 JSON'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10820', 'A', '입력칸 정보가 올바르지 않습니다. ({1})', 'The form field information is invalid. ({1})', '输入栏信息不正确。({1})', '入力欄の情報が正しくありません。({1})', '기', '시스템 등록 데이터 / 사용: COM14010M · COM14020M 입력칸 · 입력값 JSON', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10830 : 결재칸(작성 · 검토 · 승인 등)을 2개 이상 지정해 주세요.
merge into sys_message sm
using (select 'JM-ALT-10830' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '결재칸(작성 · 검토 · 승인 등)을 2개 이상 지정해 주세요.'
      ,sm.message_text_en = 'Please set at least two approval boxes (draft, review, approve, etc.).'
      ,sm.message_text_zh = '请至少指定两个审批栏(起草、审核、批准等)。'
      ,sm.message_text_ja = '決裁欄(作成・検討・承認など)を2つ以上指定してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010MController.saveForm 결재칸'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10830', 'A', '결재칸(작성 · 검토 · 승인 등)을 2개 이상 지정해 주세요.', 'Please set at least two approval boxes (draft, review, approve, etc.).', '请至少指定两个审批栏(起草、审核、批准等)。', '決裁欄(作成・検討・承認など)を2つ以上指定してください。', '기', '시스템 등록 데이터 / 사용: COM14010MController.saveForm 결재칸', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10840 : 결재양식을 관리할 권한이 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10840' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '결재양식을 관리할 권한이 없습니다.'
      ,sm.message_text_en = 'You do not have permission to manage approval forms.'
      ,sm.message_text_zh = '无权管理审批表单。'
      ,sm.message_text_ja = '決裁様式を管理する権限がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010MController 양식 관리자 (프로파일 APPR_FORM_ADMIN_USER_LIST)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10840', 'A', '결재양식을 관리할 권한이 없습니다.', 'You do not have permission to manage approval forms.', '无权管理审批表单。', '決裁様式を管理する権限がありません。', '기', '시스템 등록 데이터 / 사용: COM14010MController 양식 관리자 (프로파일 APPR_FORM_ADMIN_USER_LIST)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10850 : 필수 입력칸을 채워 주세요. ({1})
merge into sys_message sm
using (select 'JM-ALT-10850' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '필수 입력칸을 채워 주세요. ({1})'
      ,sm.message_text_en = 'Please fill in the required field. ({1})'
      ,sm.message_text_zh = '请填写必填栏。({1})'
      ,sm.message_text_ja = '必須入力欄を入力してください。({1})'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020MController.saveDoc 상신 필수 칸'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10850', 'A', '필수 입력칸을 채워 주세요. ({1})', 'Please fill in the required field. ({1})', '请填写必填栏。({1})', '必須入力欄を入力してください。({1})', '기', '시스템 등록 데이터 / 사용: COM14020MController.saveDoc 상신 필수 칸', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10860 : 엑셀로 내려받을 수 있는 문서가 아닙니다. ({1}) 화면 양식으로 작성한 문서만 내려받을 수 있습니다.
merge into sys_message sm
using (select 'JM-ALT-10860' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '엑셀로 내려받을 수 있는 문서가 아닙니다. ({1}) 화면 양식으로 작성한 문서만 내려받을 수 있습니다.'
      ,sm.message_text_en = 'This document cannot be downloaded as Excel. ({1}) Only documents written on the screen form can be downloaded.'
      ,sm.message_text_zh = '该文档无法下载为Excel。({1}) 只有用画面表单填写的文档才能下载。'
      ,sm.message_text_ja = 'Excelでダウンロードできる文書ではありません。({1}) 画面様式で作成した文書のみダウンロードできます。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020MController.downloadExcel'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10860', 'A', '엑셀로 내려받을 수 있는 문서가 아닙니다. ({1}) 화면 양식으로 작성한 문서만 내려받을 수 있습니다.', 'This document cannot be downloaded as Excel. ({1}) Only documents written on the screen form can be downloaded.', '该文档无法下载为Excel。({1}) 只有用画面表单填写的文档才能下载。', 'Excelでダウンロードできる文書ではありません。({1}) 画面様式で作成した文書のみダウンロードできます。', '기', '시스템 등록 데이터 / 사용: COM14020MController.downloadExcel', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (16건)
select sm.message_num, sm.message_text_ko from sys_message sm
 where sm.message_num in ('NM-ALT-10970', 'NM-ALT-10980', 'NM-ALT-10990', 'NM-ALT-11000', 'NM-ALT-11010', 'NM-CNF-10340', 'JM-ALT-10770', 'JM-ALT-10780', 'JM-ALT-10790', 'JM-ALT-10800', 'JM-ALT-10810', 'JM-ALT-10820', 'JM-ALT-10830', 'JM-ALT-10840', 'JM-ALT-10850', 'JM-ALT-10860')
 order by sm.message_num;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.14 전자결재 결재선 : 양식별 결재선 직급 · 전결 (이 부분만 실행해도 됨)
--   번호 : NM-ALT-11040 (pull 후 팀원 번호와 겹치면 바꿔서 화면 · 자바도 같이 고침), NM-ALT-11020 은 사용처만 늘어 비고 고침
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-11020 : 결재선을 1개 이상 체크해 주세요.
merge into sys_message sm
using (select 'NM-ALT-11020' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '결재선을 1개 이상 체크해 주세요.'
      ,sm.message_text_en = 'Please check at least one approval line.'
      ,sm.message_text_zh = '请至少勾选一个审批线。'
      ,sm.message_text_ja = '決裁線を1つ以上チェックしてください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14010M [저장] 결재선 직급 체크 없음, COM14020M [상신] 결재선 없음 (양식 관리자), 서버 JM-ALT-10730 괄호 안'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-11020', 'A', '결재선을 1개 이상 체크해 주세요.', 'Please check at least one approval line.', '请至少勾选一个审批线。', '決裁線を1つ以上チェックしてください。', '기', '시스템 등록 데이터 / 사용: COM14010M [저장] 결재선 직급 체크 없음, COM14020M [상신] 결재선 없음 (양식 관리자), 서버 JM-ALT-10730 괄호 안', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- NM-ALT-11040 : 이 양식은 결재선이 정해져 있지 않습니다. 양식 관리자에게 결재양식의 결재선 지정을 요청해 주세요.
merge into sys_message sm
using (select 'NM-ALT-11040' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이 양식은 결재선이 정해져 있지 않습니다. 양식 관리자에게 결재양식의 결재선 지정을 요청해 주세요.'
      ,sm.message_text_en = 'No approval line is set for this form. Please ask the form administrator to set it in Approval Forms.'
      ,sm.message_text_zh = '此表单未设置审批线。请联系表单管理员在审批表单中设置。'
      ,sm.message_text_ja = 'この様式は決裁線が設定されていません。様式管理者に決裁様式での設定を依頼してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신] 양식에 결재선 직급 없음, 서버 JM-ALT-10730 괄호 안'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-11040', 'A', '이 양식은 결재선이 정해져 있지 않습니다. 양식 관리자에게 결재양식의 결재선 지정을 요청해 주세요.', 'No approval line is set for this form. Please ask the form administrator to set it in Approval Forms.', '此表单未设置审批线。请联系表单管理员在审批表单中设置。', 'この様式は決裁線が設定されていません。様式管理者に決裁様式での設定を依頼してください。', '기', '시스템 등록 데이터 / 사용: COM14020M [상신] 양식에 결재선 직급 없음, 서버 JM-ALT-10730 괄호 안', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (2건)
select sm.message_num, sm.message_text_ko from sys_message sm
 where sm.message_num in ('NM-ALT-11020', 'NM-ALT-11040')
 order by sm.message_num;


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.14 부서등록(HRM11030M) · 조직도등록(HRM11040M) (이 부분만 실행)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-10760 : 하위 부서나 소속 인원이 있는 부서는 삭제할 수 없습니다. ({1})
merge into sys_message sm
using (select 'NM-ALT-10760' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '하위 부서나 소속 인원이 있는 부서는 삭제할 수 없습니다. ({1})'
      ,sm.message_text_en = 'A department that has sub-departments or members cannot be deleted. ({1})'
      ,sm.message_text_zh = '有下级部门或所属人员的部门不能删除。（{1}）'
      ,sm.message_text_ja = '下位部署または所属人員がある部署は削除できません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11030M fn_delRow (부서등록 행삭제)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10760', 'A', '하위 부서나 소속 인원이 있는 부서는 삭제할 수 없습니다. ({1})', 'A department that has sub-departments or members cannot be deleted. ({1})', '有下级部门或所属人员的部门不能删除。（{1}）', '下位部署または所属人員がある部署は削除できません。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM11030M fn_delRow (부서등록 행삭제)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10580 : 하위 부서나 소속 인원이 있어 부서를 삭제할 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10580' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '하위 부서나 소속 인원이 있어 부서를 삭제할 수 없습니다. ({1})'
      ,sm.message_text_en = 'The department cannot be deleted because it has sub-departments or members. ({1})'
      ,sm.message_text_zh = '该部门有下级部门或所属人员，不能删除。（{1}）'
      ,sm.message_text_ja = '下位部署または所属人員があるため、部署を削除できません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11030MController.saveDept (부서 삭제)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10580', 'A', '하위 부서나 소속 인원이 있어 부서를 삭제할 수 없습니다. ({1})', 'The department cannot be deleted because it has sub-departments or members. ({1})', '该部门有下级部门或所属人员，不能删除。（{1}）', '下位部署または所属人員があるため、部署を削除できません。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM11030MController.saveDept (부서 삭제)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10590 : 상위 부서가 올바르지 않습니다. 없는 부서이거나 자기 하위 부서입니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10590' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '상위 부서가 올바르지 않습니다. 없는 부서이거나 자기 하위 부서입니다. ({1})'
      ,sm.message_text_en = 'The upper department is not valid. It does not exist or is one of its own sub-departments. ({1})'
      ,sm.message_text_zh = '上级部门不正确。该部门不存在或是自己的下级部门。（{1}）'
      ,sm.message_text_ja = '上位部署が正しくありません。存在しない部署か、自分の下位部署です。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11030MController.saveDept (상위부서 · 순환)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10590', 'A', '상위 부서가 올바르지 않습니다. 없는 부서이거나 자기 하위 부서입니다. ({1})', 'The upper department is not valid. It does not exist or is one of its own sub-departments. ({1})', '上级部门不正确。该部门不存在或是自己的下级部门。（{1}）', '上位部署が正しくありません。存在しない部署か、自分の下位部署です。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM11030MController.saveDept (상위부서 · 순환)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (3건)
select sm.message_num, sm.message_text_ko from sys_message sm where sm.message_num in ('NM-ALT-10760', 'JM-ALT-10580', 'JM-ALT-10590');

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.14 사용자 선택 팝업(COM90020P) 연결된 계정 선택 불가 (이 부분만 실행)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-10770 : 이미 다른 사원에 연결된 계정입니다. 연결을 먼저 해제하세요. ({1})
merge into sys_message sm
using (select 'NM-ALT-10770' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '이미 다른 사원에 연결된 계정입니다. 연결을 먼저 해제하세요. ({1})'
      ,sm.message_text_en = 'This account is already linked to another employee. Unlink it first. ({1})'
      ,sm.message_text_zh = '该账号已关联到其他员工。请先解除关联。（{1}）'
      ,sm.message_text_ja = 'このアカウントは既に他の社員に連結されています。先に連結を解除してください。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM90020P fn_ok (사용자 선택 팝업, 조직도등록 HRM11040M 연결된 계정)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10770', 'A', '이미 다른 사원에 연결된 계정입니다. 연결을 먼저 해제하세요. ({1})', 'This account is already linked to another employee. Unlink it first. ({1})', '该账号已关联到其他员工。请先解除关联。（{1}）', 'このアカウントは既に他の社員に連結されています。先に連結を解除してください。（{1}）', '기', '시스템 등록 데이터 / 사용: COM90020P fn_ok (사용자 선택 팝업, 조직도등록 HRM11040M 연결된 계정)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (1건)
select sm.message_num, sm.message_text_ko from sys_message sm where sm.message_num = 'NM-ALT-10770';

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.14 조직도등록(HRM11040M) 인원 수정 권한 (이 부분만 실행)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-10780 : 조직도 인원을 수정할 권한이 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10780' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '조직도 인원을 수정할 권한이 없습니다.'
      ,sm.message_text_en = 'You do not have permission to edit organization members.'
      ,sm.message_text_zh = '您没有修改组织人员的权限。'
      ,sm.message_text_ja = '組織図の人員を修正する権限がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040M fn_noAuth_onclick (권한 없는 버튼 풍선 도움말, 프로파일 ORG_EDIT_USER_LIST)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10780', 'A', '조직도 인원을 수정할 권한이 없습니다.', 'You do not have permission to edit organization members.', '您没有修改组织人员的权限。', '組織図の人員を修正する権限がありません。', '기', '시스템 등록 데이터 / 사용: HRM11040M fn_noAuth_onclick (권한 없는 버튼 풍선 도움말, 프로파일 ORG_EDIT_USER_LIST)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10600 : 조직도 인원 수정 권한이 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10600' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '조직도 인원 수정 권한이 없습니다.'
      ,sm.message_text_en = 'You do not have permission to edit organization members.'
      ,sm.message_text_zh = '您没有修改组织人员的权限。'
      ,sm.message_text_ja = '組織図の人員を修正する権限がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040MController.checkEditUser (프로파일 ORG_EDIT_USER_LIST)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10600', 'A', '조직도 인원 수정 권한이 없습니다.', 'You do not have permission to edit organization members.', '您没有修改组织人员的权限。', '組織図の人員を修正する権限がありません。', '기', '시스템 등록 데이터 / 사용: HRM11040MController.checkEditUser (프로파일 ORG_EDIT_USER_LIST)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (2건)
select sm.message_num, sm.message_text_ko from sys_message sm where sm.message_num in ('NM-ALT-10780', 'JM-ALT-10600');


-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.14 오후 전자결재 결재자 = 조직도 자동 (이 부분만 실행해도 됨)
--   번호 : NM-ALT-11050 · 11060 (pull 후 팀원 번호와 겹치면 바꿔서 화면 · 자바도 같이 고침)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-11050 : 조직도에서 결재자를 찾을 수 없습니다. ({1}) 인사 담당자에게 조직도의 사원 · 로그인 계정 연결을 요청해 주세요.
merge into sys_message sm
using (select 'NM-ALT-11050' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '조직도에서 결재자를 찾을 수 없습니다. ({1}) 인사 담당자에게 조직도의 사원 · 로그인 계정 연결을 요청해 주세요.'
      ,sm.message_text_en = 'Cannot find the approver in the organization chart. ({1}) Please ask HR to link the employee to a login account.'
      ,sm.message_text_zh = '无法在组织图中找到审批人。({1}) 请联系人事负责人关联员工与登录账号。'
      ,sm.message_text_ja = '組織図で決裁者が見つかりません。({1}) 人事担当者に社員とログインアカウントの連携を依頼してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신] 조직도 결재자 없음 (로그인 계정 없음), 서버 JM-ALT-10730 괄호 안'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-11050', 'A', '조직도에서 결재자를 찾을 수 없습니다. ({1}) 인사 담당자에게 조직도의 사원 · 로그인 계정 연결을 요청해 주세요.', 'Cannot find the approver in the organization chart. ({1}) Please ask HR to link the employee to a login account.', '无法在组织图中找到审批人。({1}) 请联系人事负责人关联员工与登录账号。', '組織図で決裁者が見つかりません。({1}) 人事担当者に社員とログインアカウントの連携を依頼してください。', '기', '시스템 등록 데이터 / 사용: COM14020M [상신] 조직도 결재자 없음 (로그인 계정 없음), 서버 JM-ALT-10730 괄호 안', sysdate, 'ADMIN', sysdate, 'ADMIN')
;
-- NM-ALT-11060 : 조직도에 내 사원 정보가 없어 결재자를 정할 수 없습니다. 인사 담당자에게 조직도 등록을 요청해 주세요.
merge into sys_message sm
using (select 'NM-ALT-11060' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '조직도에 내 사원 정보가 없어 결재자를 정할 수 없습니다. 인사 담당자에게 조직도 등록을 요청해 주세요.'
      ,sm.message_text_en = 'Your employee record is not in the organization chart, so approvers cannot be set. Please ask HR to register you.'
      ,sm.message_text_zh = '组织图中没有您的员工信息，无法确定审批人。请联系人事负责人登记组织图。'
      ,sm.message_text_ja = '組織図に自分の社員情報がないため決裁者を決められません。人事担当者に組織図への登録を依頼してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [상신] 작성자가 조직도(hrm_emp)에 없음, 서버 JM-ALT-10730 괄호 안'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-11060', 'A', '조직도에 내 사원 정보가 없어 결재자를 정할 수 없습니다. 인사 담당자에게 조직도 등록을 요청해 주세요.', 'Your employee record is not in the organization chart, so approvers cannot be set. Please ask HR to register you.', '组织图中没有您的员工信息，无法确定审批人。请联系人事负责人登记组织图。', '組織図に自分の社員情報がないため決裁者を決められません。人事担当者に組織図への登録を依頼してください。', '기', '시스템 등록 데이터 / 사용: COM14020M [상신] 작성자가 조직도(hrm_emp)에 없음, 서버 JM-ALT-10730 괄호 안', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (2건)
select sm.message_num, sm.message_text_ko from sys_message sm
 where sm.message_num in ('NM-ALT-11050', 'NM-ALT-11060')
 order by sm.message_num;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.15 법인등록 · 사업장등록 · 부서등록 로그인 회사 법인만 (이 부분만 실행)
-- ------------------------------------------------------------------------------------------------
-- JM-ALT-10610 : 다른 법인의 정보는 조회 · 수정할 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10610' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '다른 법인의 정보는 조회 · 수정할 수 없습니다. ({1})'
      ,sm.message_text_en = 'You cannot view or edit information of another corporation. ({1})'
      ,sm.message_text_zh = '不能查询或修改其他法人的信息。（{1}）'
      ,sm.message_text_ja = '他の法人の情報は照会・修正できません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11010M · HRM11020M · HRM11030M Controller.checkCorp (프로파일 HRM_ALL_CORP_USER_LIST 아닌 사용자)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10610', 'A', '다른 법인의 정보는 조회 · 수정할 수 없습니다. ({1})', 'You cannot view or edit information of another corporation. ({1})', '不能查询或修改其他法人的信息。（{1}）', '他の法人の情報は照会・修正できません。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM11010M · HRM11020M · HRM11030M Controller.checkCorp (프로파일 HRM_ALL_CORP_USER_LIST 아닌 사용자)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10620 : 법인 추가 · 삭제 권한이 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10620' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '법인 추가 · 삭제 권한이 없습니다.'
      ,sm.message_text_en = 'You do not have permission to add or delete corporations.'
      ,sm.message_text_zh = '您没有添加或删除法人的权限。'
      ,sm.message_text_ja = '法人の追加・削除権限がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11010MController.saveCorp (프로파일 HRM_ALL_CORP_USER_LIST 아닌 사용자)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10620', 'A', '법인 추가 · 삭제 권한이 없습니다.', 'You do not have permission to add or delete corporations.', '您没有添加或删除法人的权限。', '法人の追加・削除権限がありません。', '기', '시스템 등록 데이터 / 사용: HRM11010MController.saveCorp (프로파일 HRM_ALL_CORP_USER_LIST 아닌 사용자)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (2건)
select sm.message_num, sm.message_text_ko from sys_message sm where sm.message_num in ('JM-ALT-10610', 'JM-ALT-10620');

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.15 조직도등록(HRM11040M) 조직도 차수 (이 부분만 실행, NM-ALT-10780 · JM-ALT-10600 은 문구 변경)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-10780 : 조직도를 수정할 권한이 없습니다.
merge into sys_message sm
using (select 'NM-ALT-10780' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '조직도를 수정할 권한이 없습니다.'
      ,sm.message_text_en = 'You do not have permission to edit the organization chart.'
      ,sm.message_text_zh = '您没有修改组织图的权限。'
      ,sm.message_text_ja = '組織図を修正する権限がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040M fn_noAuth_onclick (권한 없는 버튼 풍선 도움말, 프로파일 ORG_EDIT_USER_LIST) - 2026.12.15 문구 변경'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10780', 'A', '조직도를 수정할 권한이 없습니다.', 'You do not have permission to edit the organization chart.', '您没有修改组织图的权限。', '組織図を修正する権限がありません。', '기', '시스템 등록 데이터 / 사용: HRM11040M fn_noAuth_onclick (권한 없는 버튼 풍선 도움말, 프로파일 ORG_EDIT_USER_LIST) - 2026.12.15 문구 변경', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10600 : 조직도 수정 권한이 없습니다.
merge into sys_message sm
using (select 'JM-ALT-10600' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '조직도 수정 권한이 없습니다.'
      ,sm.message_text_en = 'You do not have permission to edit the organization chart.'
      ,sm.message_text_zh = '您没有修改组织图的权限。'
      ,sm.message_text_ja = '組織図を修正する権限がありません。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040MController.checkEditUser (프로파일 ORG_EDIT_USER_LIST) - 2026.12.15 문구 변경'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10600', 'A', '조직도 수정 권한이 없습니다.', 'You do not have permission to edit the organization chart.', '您没有修改组织图的权限。', '組織図を修正する権限がありません。', '기', '시스템 등록 데이터 / 사용: HRM11040MController.checkEditUser (프로파일 ORG_EDIT_USER_LIST) - 2026.12.15 문구 변경', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10790 : 저장하지 않은 변경사항이 있습니다. 먼저 [임시저장] 하세요.
merge into sys_message sm
using (select 'NM-ALT-10790' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '저장하지 않은 변경사항이 있습니다. 먼저 [임시저장] 하세요.'
      ,sm.message_text_en = 'There are unsaved changes. Please save the draft first.'
      ,sm.message_text_zh = '有未保存的修改。请先[临时保存]。'
      ,sm.message_text_ja = '保存していない変更があります。先に[一時保存]してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040M fn_confirm (확정 전)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10790', 'A', '저장하지 않은 변경사항이 있습니다. 먼저 [임시저장] 하세요.', 'There are unsaved changes. Please save the draft first.', '有未保存的修改。请先[临时保存]。', '保存していない変更があります。先に[一時保存]してください。', '기', '시스템 등록 데이터 / 사용: HRM11040M fn_confirm (확정 전)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10260 : 확정하면 이 차수의 상위부서 · 정렬순서가 지금 조직(부서등록)에 반영되고, 이 차수는 수정할 수 없습니다. 확정할까요?
merge into sys_message sm
using (select 'NM-CNF-10260' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '확정하면 이 차수의 상위부서 · 정렬순서가 지금 조직(부서등록)에 반영되고, 이 차수는 수정할 수 없습니다. 확정할까요?'
      ,sm.message_text_en = 'Confirming applies the upper departments and sort order to the current organization (department registration), and the version can no longer be edited. Confirm?'
      ,sm.message_text_zh = '确定后，此版本的上级部门和排序将反映到当前组织（部门登记），且此版本不能再修改。要确定吗？'
      ,sm.message_text_ja = '確定すると、この版の上位部署・並び順が現在の組織（部署登録）に反映され、この版は修正できなくなります。確定しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040M fn_confirm'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10260', 'C', '확정하면 이 차수의 상위부서 · 정렬순서가 지금 조직(부서등록)에 반영되고, 이 차수는 수정할 수 없습니다. 확정할까요?', 'Confirming applies the upper departments and sort order to the current organization (department registration), and the version can no longer be edited. Confirm?', '确定后，此版本的上级部门和排序将反映到当前组织（部门登记），且此版本不能再修改。要确定吗？', '確定すると、この版の上位部署・並び順が現在の組織（部署登録）に反映され、この版は修正できなくなります。確定しますか？', '기', '시스템 등록 데이터 / 사용: HRM11040M fn_confirm', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10270 : 고른 조직도를 불러와 새 임시저장 차수를 만들까요?
merge into sys_message sm
using (select 'NM-CNF-10270' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '고른 조직도를 불러와 새 임시저장 차수를 만들까요?'
      ,sm.message_text_en = 'Create a new draft version from the selected organization chart?'
      ,sm.message_text_zh = '要导入所选组织图并创建新的临时保存版本吗？'
      ,sm.message_text_ja = '選択した組織図を読み込み、新しい一時保存の版を作成しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040M fn_new (지금 조직 또는 과거 차수 불러오기)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10270', 'C', '고른 조직도를 불러와 새 임시저장 차수를 만들까요?', 'Create a new draft version from the selected organization chart?', '要导入所选组织图并创建新的临时保存版本吗？', '選択した組織図を読み込み、新しい一時保存の版を作成しますか？', '기', '시스템 등록 데이터 / 사용: HRM11040M fn_new (지금 조직 또는 과거 차수 불러오기)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-CNF-10280 : 임시저장 차수를 삭제할까요?
merge into sys_message sm
using (select 'NM-CNF-10280' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'C'
      ,sm.message_text_ko = '임시저장 차수를 삭제할까요?'
      ,sm.message_text_en = 'Delete the draft version?'
      ,sm.message_text_zh = '要删除临时保存的版本吗？'
      ,sm.message_text_ja = '一時保存の版を削除しますか？'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040M fn_delete'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-CNF-10280', 'C', '임시저장 차수를 삭제할까요?', 'Delete the draft version?', '要删除临时保存的版本吗？', '一時保存の版を削除しますか？', '기', '시스템 등록 데이터 / 사용: HRM11040M fn_delete', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10630 : 임시저장 상태의 차수만 수정 · 확정 · 삭제할 수 있습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10630' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '임시저장 상태의 차수만 수정 · 확정 · 삭제할 수 있습니다. ({1})'
      ,sm.message_text_en = 'Only draft versions can be edited, confirmed, or deleted. ({1})'
      ,sm.message_text_zh = '只能修改、确定或删除临时保存状态的版本。（{1}）'
      ,sm.message_text_ja = '一時保存状態の版のみ修正・確定・削除できます。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040MController.checkDraft'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10630', 'A', '임시저장 상태의 차수만 수정 · 확정 · 삭제할 수 있습니다. ({1})', 'Only draft versions can be edited, confirmed, or deleted. ({1})', '只能修改、确定或删除临时保存状态的版本。（{1}）', '一時保存状態の版のみ修正・確定・削除できます。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM11040MController.checkDraft', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10640 : 부서등록에 없는 부서가 있어 확정할 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10640' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '부서등록에 없는 부서가 있어 확정할 수 없습니다. ({1})'
      ,sm.message_text_en = 'Cannot confirm because some departments are not registered. ({1})'
      ,sm.message_text_zh = '存在未在部门登记中的部门，无法确定。（{1}）'
      ,sm.message_text_ja = '部署登録にない部署があるため確定できません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM11040MController.confirmVer'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10640', 'A', '부서등록에 없는 부서가 있어 확정할 수 없습니다. ({1})', 'Cannot confirm because some departments are not registered. ({1})', '存在未在部门登记中的部门，无法确定。（{1}）', '部署登録にない部署があるため確定できません。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM11040MController.confirmVer', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (8건)
select sm.message_num, sm.message_text_ko from sys_message sm
 where sm.message_num in ('NM-ALT-10780', 'JM-ALT-10600', 'NM-ALT-10790', 'NM-CNF-10260', 'NM-CNF-10270', 'NM-CNF-10280', 'JM-ALT-10630', 'JM-ALT-10640')
 order by sm.message_num;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.15 휴무일등록(COM10020M) 고른 연도 휴무일 불러오기 (이 부분만 실행)
--   법정공휴일 불러오기 삭제로 안 쓰는 메시지 : NM-CNF-10180 · NM-ALT-10560 · NM-INF-10030 (남겨 둬도 됨)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-10800 : 불러올 연도({1})는 조회 연도와 다른 연도로 골라 주세요.
merge into sys_message sm
using (select 'NM-ALT-10800' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '불러올 연도({1})는 조회 연도와 다른 연도로 골라 주세요.'
      ,sm.message_text_en = 'Please choose a year ({1}) different from the search year.'
      ,sm.message_text_zh = '请选择与查询年度不同的年度（{1}）。'
      ,sm.message_text_ja = '照会年度と異なる年度（{1}）を選択してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM10020M fn_copy (n년 휴무일 불러오기)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10800', 'A', '불러올 연도({1})는 조회 연도와 다른 연도로 골라 주세요.', 'Please choose a year ({1}) different from the search year.', '请选择与查询年度不同的年度（{1}）。', '照会年度と異なる年度（{1}）を選択してください。', '기', '시스템 등록 데이터 / 사용: COM10020M fn_copy (n년 휴무일 불러오기)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (1건)
select sm.message_num, sm.message_text_ko from sys_message sm where sm.message_num = 'NM-ALT-10800';

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.15 직급등록(HRM12010M) · 직무등록(HRM12020M) · 직책등록(HRM12030M) (이 부분만 실행)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-10810 : 직급이 있는 직급분류는 삭제할 수 없습니다. 직급을 먼저 삭제해 주세요. ({1})
merge into sys_message sm
using (select 'NM-ALT-10810' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '직급이 있는 직급분류는 삭제할 수 없습니다. 직급을 먼저 삭제해 주세요. ({1})'
      ,sm.message_text_en = 'A grade group that has ranks cannot be deleted. Delete the ranks first. ({1})'
      ,sm.message_text_zh = '有职级的职级分类无法删除。请先删除职级。（{1}）'
      ,sm.message_text_ja = '職級がある職級分類は削除できません。先に職級を削除してください。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM12010M fn_delGrade'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10810', 'A', '직급이 있는 직급분류는 삭제할 수 없습니다. 직급을 먼저 삭제해 주세요. ({1})', 'A grade group that has ranks cannot be deleted. Delete the ranks first. ({1})', '有职级的职级分类无法删除。请先删除职级。（{1}）', '職級がある職級分類は削除できません。先に職級を削除してください。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM12010M fn_delGrade', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10820 : 직책에서 쓰고 있는 직무는 삭제할 수 없습니다. ({1})
merge into sys_message sm
using (select 'NM-ALT-10820' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '직책에서 쓰고 있는 직무는 삭제할 수 없습니다. ({1})'
      ,sm.message_text_en = 'A job used by a position cannot be deleted. ({1})'
      ,sm.message_text_zh = '职责中正在使用的职务无法删除。（{1}）'
      ,sm.message_text_ja = '職責で使用中の職務は削除できません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM12020M fn_delJob'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10820', 'A', '직책에서 쓰고 있는 직무는 삭제할 수 없습니다. ({1})', 'A job used by a position cannot be deleted. ({1})', '职责中正在使用的职务无法删除。（{1}）', '職責で使用中の職務は削除できません。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM12020M fn_delJob', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10830 : {1}을(를) 먼저 선택해 주세요.
merge into sys_message sm
using (select 'NM-ALT-10830' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '{1}을(를) 먼저 선택해 주세요.'
      ,sm.message_text_en = 'Please select {1} first.'
      ,sm.message_text_zh = '请先选择{1}。'
      ,sm.message_text_ja = '先に{1}を選択してください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM12010M fn_addPos · HRM12020M fn_addJob · HRM12030M fn_addDuty'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10830', 'A', '{1}을(를) 먼저 선택해 주세요.', 'Please select {1} first.', '请先选择{1}。', '先に{1}を選択してください。', '기', '시스템 등록 데이터 / 사용: HRM12010M fn_addPos · HRM12020M fn_addJob · HRM12030M fn_addDuty', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- NM-ALT-10840 : 직무는 직책의 부서나 그 상위 부서의 직무만 고를 수 있습니다. ({1})
merge into sys_message sm
using (select 'NM-ALT-10840' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '직무는 직책의 부서나 그 상위 부서의 직무만 고를 수 있습니다. ({1})'
      ,sm.message_text_en = 'Only jobs of the position''s department or its upper departments can be selected. ({1})'
      ,sm.message_text_zh = '只能选择职责所属部门或其上级部门的职务。（{1}）'
      ,sm.message_text_ja = '職務は職責の部署またはその上位部署の職務のみ選択できます。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM12030M fn_validate'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-10840', 'A', '직무는 직책의 부서나 그 상위 부서의 직무만 고를 수 있습니다. ({1})', 'Only jobs of the position''s department or its upper departments can be selected. ({1})', '只能选择职责所属部门或其上级部门的职务。（{1}）', '職務は職責の部署またはその上位部署の職務のみ選択できます。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM12030M fn_validate', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10650 : 직급이 있는 직급분류는 삭제할 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10650' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '직급이 있는 직급분류는 삭제할 수 없습니다. ({1})'
      ,sm.message_text_en = 'A grade group that has ranks cannot be deleted. ({1})'
      ,sm.message_text_zh = '有职级的职级分类无法删除。（{1}）'
      ,sm.message_text_ja = '職級がある職級分類は削除できません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM12010MController.saveGrade'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10650', 'A', '직급이 있는 직급분류는 삭제할 수 없습니다. ({1})', 'A grade group that has ranks cannot be deleted. ({1})', '有职级的职级分类无法删除。（{1}）', '職級がある職級分類は削除できません。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM12010MController.saveGrade', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10660 : 직책에서 사용 중인 직무라 삭제할 수 없습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10660' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '직책에서 사용 중인 직무라 삭제할 수 없습니다. ({1})'
      ,sm.message_text_en = 'A job used by a position cannot be deleted. ({1})'
      ,sm.message_text_zh = '职责中正在使用的职务无法删除。（{1}）'
      ,sm.message_text_ja = '職責で使用中の職務は削除できません。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM12020MController.saveJob'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10660', 'A', '직책에서 사용 중인 직무라 삭제할 수 없습니다. ({1})', 'A job used by a position cannot be deleted. ({1})', '职责中正在使用的职务无法删除。（{1}）', '職責で使用中の職務は削除できません。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM12020MController.saveJob', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- JM-ALT-10670 : 직책에는 그 부서나 상위 부서의 직무만 지정할 수 있습니다. ({1})
merge into sys_message sm
using (select 'JM-ALT-10670' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '직책에는 그 부서나 상위 부서의 직무만 지정할 수 있습니다. ({1})'
      ,sm.message_text_en = 'Only jobs of the position''s department or its upper departments can be selected. ({1})'
      ,sm.message_text_zh = '只能选择职责所属部门或其上级部门的职务。（{1}）'
      ,sm.message_text_ja = '職務は職責の部署またはその上位部署の職務のみ選択できます。（{1}）'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: HRM12030MController.saveDuty'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('JM-ALT-10670', 'A', '직책에는 그 부서나 상위 부서의 직무만 지정할 수 있습니다. ({1})', 'Only jobs of the position''s department or its upper departments can be selected. ({1})', '只能选择职责所属部门或其上级部门的职务。（{1}）', '職務は職責の部署またはその上位部署の職務のみ選択できます。（{1}）', '기', '시스템 등록 데이터 / 사용: HRM12030MController.saveDuty', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (7건)
select sm.message_num, sm.message_text_ko from sys_message sm
 where sm.message_num in ('NM-ALT-10810', 'NM-ALT-10820', 'NM-ALT-10830', 'NM-ALT-10840', 'JM-ALT-10650', 'JM-ALT-10660', 'JM-ALT-10670')
 order by sm.message_num;

-- ------------------------------------------------------------------------------------------------
-- [추가] 2026.12.15 전자결재 양식 날짜 휴무일 막기 (이 부분만 실행해도 됨)
--   번호 : NM-ALT-11070 (pull 후 팀원 번호와 겹치면 바꿔서 화면도 같이 고침)
-- ------------------------------------------------------------------------------------------------
-- NM-ALT-11070 : 휴무일(토 · 일 · 회사 휴무일)은 고를 수 없습니다. ({1}) 다른 날짜를 고르세요.
merge into sys_message sm
using (select 'NM-ALT-11070' message_num from dual) src
   on (sm.message_num = src.message_num)
when matched then update set
       sm.message_type_cd = 'A'
      ,sm.message_text_ko = '휴무일(토 · 일 · 회사 휴무일)은 고를 수 없습니다. ({1}) 다른 날짜를 고르세요.'
      ,sm.message_text_en = 'Holidays (Saturday, Sunday, company holidays) cannot be selected. ({1}) Please choose another date.'
      ,sm.message_text_zh = '不能选择休息日（周六、周日、公司休息日）。({1}) 请选择其他日期。'
      ,sm.message_text_ja = '休日（土・日・会社休日）は選択できません。({1}) 別の日付を選んでください。'
      ,sm.message_text_ot = '기'
      ,sm.remark          = '시스템 등록 데이터 / 사용: COM14020M [임시저장] · [상신] 화면 양식 날짜 칸이 휴무일 (작성일 · 신청일 같은 오늘 기본값 칸 제외)'
      ,sm.update_date     = sysdate
      ,sm.update_by       = 'ADMIN'
when not matched then insert
      (message_num, message_type_cd, message_text_ko, message_text_en, message_text_zh, message_text_ja, message_text_ot, remark, create_date, create_by, update_date, update_by)
values
      ('NM-ALT-11070', 'A', '휴무일(토 · 일 · 회사 휴무일)은 고를 수 없습니다. ({1}) 다른 날짜를 고르세요.', 'Holidays (Saturday, Sunday, company holidays) cannot be selected. ({1}) Please choose another date.', '不能选择休息日（周六、周日、公司休息日）。({1}) 请选择其他日期。', '休日（土・日・会社休日）は選択できません。({1}) 別の日付を選んでください。', '기', '시스템 등록 데이터 / 사용: COM14020M [임시저장] · [상신] 화면 양식 날짜 칸이 휴무일 (작성일 · 신청일 같은 오늘 기본값 칸 제외)', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- 확인 (1건)
select sm.message_num, sm.message_text_ko from sys_message sm
 where sm.message_num = 'NM-ALT-11070';
