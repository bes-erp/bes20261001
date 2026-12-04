-- 데이터 조회
select sh.*
      ,sh.rowid
  from sys_help sh
 order by sh.program_id, sh.lang_cd
;


-- ------------------------------------------------------------------------------------------------
-- 화면 도움말 등록 (반복 실행 가능 : 있으면 수정, 없으면 등록)
--   프로그램ID = 화면 파일명 (예: COM10010M), 언어코드 KO 필수 (다른 언어가 없으면 KO 표시)
--   줄바꿈 : chr(10) 으로 연결
--   화면에서 등록 : 시스템관리 > 도움말 > 도움말등록 (SYS19010M)
-- ------------------------------------------------------------------------------------------------

-- COM10010M : 코드등록
merge into sys_help sh
using (select 'COM10010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '공통으로 사용하는 코드유형과 코드를 등록하고 관리합니다.' || chr(10) ||
                         '위는 코드유형 목록, 아래는 선택한 코드유형의 코드 목록입니다.'
      ,sh.help_step   = '1. 코드유형 · 코드 · 사용여부 조건 입력 후 조회 (Enter 가능)' || chr(10) ||
                         '2. 코드유형 목록에서 행을 선택하면 아래에 코드 목록 표시' || chr(10) ||
                         '3. 코드유형 · 코드 각각 행추가 · 수정 · 행삭제' || chr(10) ||
                         '4. 저장 : 코드유형과 코드를 한 번에 저장' || chr(10) ||
                         '5. 코드유형 · 코드 셀 더블클릭 : 값 복사'
      ,sh.help_note   = '- 코드유형 · 코드는 신규 행에서만 입력 (자동 대문자, 저장 후 변경 불가)' || chr(10) ||
                         '- 생성유형이 시스템(S)인 코드유형 · 코드는 저장 후 수정 · 삭제 불가 (해당 코드유형에 코드 행추가도 불가)' || chr(10) ||
                         '- 저장 전 새 코드유형에도 코드 추가 가능 (함께 저장)' || chr(10) ||
                         '- 하위 코드가 있는 코드유형은 삭제할 수 없음 (코드를 먼저 삭제)' || chr(10) ||
                         '- 정렬순서를 비우면 마지막 순서 + 10 으로 저장' || chr(10) ||
                         '- 코드 목록을 저장하지 않고 다른 코드유형을 선택하면 확인 메시지 표시'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('COM10010M', 'KO'
      ,'공통으로 사용하는 코드유형과 코드를 등록하고 관리합니다.' || chr(10) ||
       '위는 코드유형 목록, 아래는 선택한 코드유형의 코드 목록입니다.'
      ,'1. 코드유형 · 코드 · 사용여부 조건 입력 후 조회 (Enter 가능)' || chr(10) ||
       '2. 코드유형 목록에서 행을 선택하면 아래에 코드 목록 표시' || chr(10) ||
       '3. 코드유형 · 코드 각각 행추가 · 수정 · 행삭제' || chr(10) ||
       '4. 저장 : 코드유형과 코드를 한 번에 저장' || chr(10) ||
       '5. 코드유형 · 코드 셀 더블클릭 : 값 복사'
      ,'- 코드유형 · 코드는 신규 행에서만 입력 (자동 대문자, 저장 후 변경 불가)' || chr(10) ||
       '- 생성유형이 시스템(S)인 코드유형 · 코드는 저장 후 수정 · 삭제 불가 (해당 코드유형에 코드 행추가도 불가)' || chr(10) ||
       '- 저장 전 새 코드유형에도 코드 추가 가능 (함께 저장)' || chr(10) ||
       '- 하위 코드가 있는 코드유형은 삭제할 수 없음 (코드를 먼저 삭제)' || chr(10) ||
       '- 정렬순서를 비우면 마지막 순서 + 10 으로 저장' || chr(10) ||
       '- 코드 목록을 저장하지 않고 다른 코드유형을 선택하면 확인 메시지 표시'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- COM11030M : 메뉴등록
merge into sys_help sh
using (select 'COM11030M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '메뉴(좌측 · 상단 메뉴)를 등록하고, 화면별 공통 버튼 사용여부를 설정합니다.' || chr(10) ||
                         '변경한 메뉴는 다음 로그인부터 메뉴에 적용됩니다.'
      ,sh.help_step   = '1. 메뉴(코드 · 메뉴명 · 페이지URL 일부) · 사용여부 입력 후 조회 (Enter 가능)' || chr(10) ||
                         '2. 행추가 : 메뉴ID · 메뉴명 · 상위메뉴코드 · 하위메뉴코드 · 레벨 · 순서 입력' || chr(10) ||
                         '3. 페이지URL : {업무}::{프로그램ID}.xfdl (예: com::COM11030M.xfdl, 1 · 2레벨은 비움)' || chr(10) ||
                         '4. 버튼(조회 ~ 처리) 체크로 화면 상단 · 목록 버튼 사용여부 설정' || chr(10) ||
                         '5. 저장 후 다시 로그인하여 메뉴 확인'
      ,sh.help_note   = '- 메뉴ID · 상위메뉴코드 · 하위메뉴코드는 신규 행에서만 입력 (자동 대문자, 저장 후 변경 불가)' || chr(10) ||
                         '- 번호 규칙 : 메뉴ID 1레벨 업무 x 10000 / 2레벨 + n x 1000 / 3레벨 + m x 10' || chr(10) ||
                         '- 하위메뉴코드 : 3레벨은 {2레벨코드}_10{메뉴ID 끝 3자리} (예: COM_ATH_10030)' || chr(10) ||
                         '- 하위 메뉴가 있는 메뉴는 삭제할 수 없음 (하위 메뉴를 먼저 삭제)' || chr(10) ||
                         '- 하위메뉴코드 셀 더블클릭 : 값 복사'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('COM11030M', 'KO'
      ,'메뉴(좌측 · 상단 메뉴)를 등록하고, 화면별 공통 버튼 사용여부를 설정합니다.' || chr(10) ||
       '변경한 메뉴는 다음 로그인부터 메뉴에 적용됩니다.'
      ,'1. 메뉴(코드 · 메뉴명 · 페이지URL 일부) · 사용여부 입력 후 조회 (Enter 가능)' || chr(10) ||
       '2. 행추가 : 메뉴ID · 메뉴명 · 상위메뉴코드 · 하위메뉴코드 · 레벨 · 순서 입력' || chr(10) ||
       '3. 페이지URL : {업무}::{프로그램ID}.xfdl (예: com::COM11030M.xfdl, 1 · 2레벨은 비움)' || chr(10) ||
       '4. 버튼(조회 ~ 처리) 체크로 화면 상단 · 목록 버튼 사용여부 설정' || chr(10) ||
       '5. 저장 후 다시 로그인하여 메뉴 확인'
      ,'- 메뉴ID · 상위메뉴코드 · 하위메뉴코드는 신규 행에서만 입력 (자동 대문자, 저장 후 변경 불가)' || chr(10) ||
       '- 번호 규칙 : 메뉴ID 1레벨 업무 x 10000 / 2레벨 + n x 1000 / 3레벨 + m x 10' || chr(10) ||
       '- 하위메뉴코드 : 3레벨은 {2레벨코드}_10{메뉴ID 끝 3자리} (예: COM_ATH_10030)' || chr(10) ||
       '- 하위 메뉴가 있는 메뉴는 삭제할 수 없음 (하위 메뉴를 먼저 삭제)' || chr(10) ||
       '- 하위메뉴코드 셀 더블클릭 : 값 복사'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- COM12010M : 메시지등록
merge into sys_help sh
using (select 'COM12010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '화면 · 서버에서 사용하는 공통 메시지를 언어별(한글 · 영문 · 중국 · 일본 · 기타)로 등록하고 관리합니다.'
      ,sh.help_step   = '1. 메시지분류 · 메시지유형 · 메시지(한글) 조건 입력 후 조회' || chr(10) ||
                         '2. 행추가 후 메시지분류 · 메시지유형 · 메시지(한글) 입력' || chr(10) ||
                         '3. 수정할 메시지 내용 변경, 삭제할 행은 체크 후 행삭제' || chr(10) ||
                         '4. 저장 : 저장 후 서버 메시지 정보 자동 갱신' || chr(10) ||
                         '5. 메시지번호 셀 더블클릭 : 메시지번호 복사'
      ,sh.help_note   = '- 메시지번호는 저장 시 분류 · 유형별로 자동 부여 (예 : NM-ALT-10170)' || chr(10) ||
                         '- 메시지분류 · 메시지유형은 신규 행에서만 선택 가능' || chr(10) ||
                         '- 메시지분류 : NM 화면, JM 서버 / 메시지유형 : 알림 · 확인 · 정보 · 경고 · 오류' || chr(10) ||
                         '- 마침표(.) 뒤 공백은 메시지 팝업에서 줄바꿈으로 표시' || chr(10) ||
                         '- 사용 중인 메시지는 삭제하지 않도록 주의 (화면 · 서버 소스에서 메시지번호 확인)' || chr(10) ||
                         '- 화면에 반영 : 다시 로그인 또는 새로고침'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('COM12010M', 'KO'
      ,'화면 · 서버에서 사용하는 공통 메시지를 언어별(한글 · 영문 · 중국 · 일본 · 기타)로 등록하고 관리합니다.'
      ,'1. 메시지분류 · 메시지유형 · 메시지(한글) 조건 입력 후 조회' || chr(10) ||
       '2. 행추가 후 메시지분류 · 메시지유형 · 메시지(한글) 입력' || chr(10) ||
       '3. 수정할 메시지 내용 변경, 삭제할 행은 체크 후 행삭제' || chr(10) ||
       '4. 저장 : 저장 후 서버 메시지 정보 자동 갱신' || chr(10) ||
       '5. 메시지번호 셀 더블클릭 : 메시지번호 복사'
      ,'- 메시지번호는 저장 시 분류 · 유형별로 자동 부여 (예 : NM-ALT-10170)' || chr(10) ||
       '- 메시지분류 · 메시지유형은 신규 행에서만 선택 가능' || chr(10) ||
       '- 메시지분류 : NM 화면, JM 서버 / 메시지유형 : 알림 · 확인 · 정보 · 경고 · 오류' || chr(10) ||
       '- 마침표(.) 뒤 공백은 메시지 팝업에서 줄바꿈으로 표시' || chr(10) ||
       '- 사용 중인 메시지는 삭제하지 않도록 주의 (화면 · 서버 소스에서 메시지번호 확인)' || chr(10) ||
       '- 화면에 반영 : 다시 로그인 또는 새로고침'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- SYS11010M : 프로파일등록
merge into sys_help sh
using (select 'SYS11010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '시스템 동작 기준값(프로파일)을 등록하고 관리합니다.' || chr(10) ||
                         '예 : 로그인 유지 일수, 프로그램ID · 메시지번호 표시 사용자, 로그 보관 주기 등'
      ,sh.help_step   = '1. 프로파일ID · 프로파일명 조건 입력 후 조회' || chr(10) ||
                         '2. 행추가 후 프로파일ID · 프로파일명 · 프로파일값 입력 (화면에서 쓰는 값이면 서버초기화 체크)' || chr(10) ||
                         '3. 값 수정, 삭제할 행은 체크 후 행삭제' || chr(10) ||
                         '4. 저장' || chr(10) ||
                         '5. 프로파일ID 셀 더블클릭 : 값 복사'
      ,sh.help_note   = '- 프로파일ID 는 신규 행에서만 입력 (저장 후 변경 불가)' || chr(10) ||
                         '- 서버초기화를 체크(Y)한 프로파일만 로그인 시 화면으로 전달 (다음 로그인부터 적용)' || chr(10) ||
                         '- 사용자 목록 값은 쉼표로 구분, * 는 전체 사용자 (예 : ADMIN,TEST01)' || chr(10) ||
                         '- 소스에서 사용 중인 프로파일ID 는 삭제 · 변경하지 않도록 주의'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('SYS11010M', 'KO'
      ,'시스템 동작 기준값(프로파일)을 등록하고 관리합니다.' || chr(10) ||
       '예 : 로그인 유지 일수, 프로그램ID · 메시지번호 표시 사용자, 로그 보관 주기 등'
      ,'1. 프로파일ID · 프로파일명 조건 입력 후 조회' || chr(10) ||
       '2. 행추가 후 프로파일ID · 프로파일명 · 프로파일값 입력 (화면에서 쓰는 값이면 서버초기화 체크)' || chr(10) ||
       '3. 값 수정, 삭제할 행은 체크 후 행삭제' || chr(10) ||
       '4. 저장' || chr(10) ||
       '5. 프로파일ID 셀 더블클릭 : 값 복사'
      ,'- 프로파일ID 는 신규 행에서만 입력 (저장 후 변경 불가)' || chr(10) ||
       '- 서버초기화를 체크(Y)한 프로파일만 로그인 시 화면으로 전달 (다음 로그인부터 적용)' || chr(10) ||
       '- 사용자 목록 값은 쉼표로 구분, * 는 전체 사용자 (예 : ADMIN,TEST01)' || chr(10) ||
       '- 소스에서 사용 중인 프로파일ID 는 삭제 · 변경하지 않도록 주의'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- SYS12010M : 로그정보조회
merge into sys_help sh
using (select 'SYS12010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '화면 · 배치 처리 로그(sys_log)를 조회합니다.' || chr(10) ||
                         '누가 · 언제 · 어떤 화면에서 어떤 작업을 했는지, 처리 결과와 소요 시간, 오류 내용을 확인합니다.'
      ,sh.help_step   = '1. 조회기간(필수, 최대 31일, 기본 오늘 - 3일 ~ 오늘)과 로그구분 · 작업구분 · 결과 · 사용자ID · 프로그램 조건 입력 후 조회' || chr(10) ||
                         '2. 보관 기간이 지나 백업된 로그는 [백업 데이터 포함] 체크 후 조회' || chr(10) ||
                         '3. 목록에서 행 선택 : 아래 로그 상세에 오류 메시지 · 서비스 URL · 브라우저 정보 표시' || chr(10) ||
                         '4. 셀 더블클릭 : 값 복사'
      ,sh.help_note   = '- 조회(SELECT) 로그는 프로파일 SYS_LOG_SELECT_YN = Y 일 때만 기록됨' || chr(10) ||
                         '- SYS_LOG_BACKUP_DAYS(일) 지난 로그는 백업으로 이동, SYS_LOG_BAK_DELETE_DAYS(일) 지나면 삭제' || chr(10) ||
                         '- 결과는 아이콘으로 표시 (성공 : 초록 체크, 실패 : 빨간 X, 마우스를 올리면 성공 / 실패 표시)'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('SYS12010M', 'KO'
      ,'화면 · 배치 처리 로그(sys_log)를 조회합니다.' || chr(10) ||
       '누가 · 언제 · 어떤 화면에서 어떤 작업을 했는지, 처리 결과와 소요 시간, 오류 내용을 확인합니다.'
      ,'1. 조회기간(필수, 최대 31일, 기본 오늘 - 3일 ~ 오늘)과 로그구분 · 작업구분 · 결과 · 사용자ID · 프로그램 조건 입력 후 조회' || chr(10) ||
       '2. 보관 기간이 지나 백업된 로그는 [백업 데이터 포함] 체크 후 조회' || chr(10) ||
       '3. 목록에서 행 선택 : 아래 로그 상세에 오류 메시지 · 서비스 URL · 브라우저 정보 표시' || chr(10) ||
       '4. 셀 더블클릭 : 값 복사'
      ,'- 조회(SELECT) 로그는 프로파일 SYS_LOG_SELECT_YN = Y 일 때만 기록됨' || chr(10) ||
       '- SYS_LOG_BACKUP_DAYS(일) 지난 로그는 백업으로 이동, SYS_LOG_BAK_DELETE_DAYS(일) 지나면 삭제' || chr(10) ||
       '- 결과는 아이콘으로 표시 (성공 : 초록 체크, 실패 : 빨간 X, 마우스를 올리면 성공 / 실패 표시)'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- SYS19010M : 도움말등록
merge into sys_help sh
using (select 'SYS19010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '메뉴에 등록된 화면별 도움말(화면 설명 · 사용 순서 · 주의 사항)을 언어별로 등록합니다.'
      ,sh.help_step   = '1. 언어 선택 후 조회 (프로그램 · 등록여부 조건 사용 가능)' || chr(10) ||
                         '2. 화면 목록에서 화면 선택' || chr(10) ||
                         '3. 아래 도움말 내용 입력 후 저장 (여러 화면을 고친 뒤 한 번에 저장 가능)' || chr(10) ||
                         '4. 미리보기로 저장된 도움말 확인'
      ,sh.help_note   = '- 행삭제 후 저장하면 선택 언어의 도움말이 삭제됨' || chr(10) ||
                         '- 화면 제목 옆 도움말 아이콘은 국어 도움말 기준, 저장 후 새로 여는 화면부터 반영' || chr(10) ||
                         '- 선택 언어 도움말이 없으면 국어 도움말 표시' || chr(10) ||
                         '- 항목마다 최대 4000 바이트 (한글 약 1,300자)'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('SYS19010M', 'KO'
      ,'메뉴에 등록된 화면별 도움말(화면 설명 · 사용 순서 · 주의 사항)을 언어별로 등록합니다.'
      ,'1. 언어 선택 후 조회 (프로그램 · 등록여부 조건 사용 가능)' || chr(10) ||
       '2. 화면 목록에서 화면 선택' || chr(10) ||
       '3. 아래 도움말 내용 입력 후 저장 (여러 화면을 고친 뒤 한 번에 저장 가능)' || chr(10) ||
       '4. 미리보기로 저장된 도움말 확인'
      ,'- 행삭제 후 저장하면 선택 언어의 도움말이 삭제됨' || chr(10) ||
       '- 화면 제목 옆 도움말 아이콘은 국어 도움말 기준, 저장 후 새로 여는 화면부터 반영' || chr(10) ||
       '- 선택 언어 도움말이 없으면 국어 도움말 표시' || chr(10) ||
       '- 항목마다 최대 4000 바이트 (한글 약 1,300자)'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- TPL10000M : 템플릿-조회
merge into sys_help sh
using (select 'TPL10000M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '업무 화면 개발용 표준 템플릿입니다. (조회 · 행추가 · 행삭제 · 저장 기본 동작)' || chr(10) ||
                         '새 화면은 이 화면을 복사하여 작성합니다.'
      ,sh.help_step   = '1. 조회 조건 입력 후 조회' || chr(10) ||
                         '2. 행추가 · 수정 · 행삭제 후 저장' || chr(10) ||
                         '3. 소스 구성 : 1.폼 변수 → 2.폼 오픈 → 3.공통 버튼 → 4.추가 버튼 → 5.콜백 → 7.기타 → 8.이벤트'
      ,sh.help_note   = '- 개발 · 테스트용 화면 (운영 메뉴 제외 예정)' || chr(10) ||
                         '- 저장 방식 3가지 (fv_saveUrl) : 공통 저장 · MERGE 저장 · 업무 로직 저장' || chr(10) ||
                         '- 메시지는 메시지번호 사용 (소스에 한글 문구 직접 작성 금지)'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('TPL10000M', 'KO'
      ,'업무 화면 개발용 표준 템플릿입니다. (조회 · 행추가 · 행삭제 · 저장 기본 동작)' || chr(10) ||
       '새 화면은 이 화면을 복사하여 작성합니다.'
      ,'1. 조회 조건 입력 후 조회' || chr(10) ||
       '2. 행추가 · 수정 · 행삭제 후 저장' || chr(10) ||
       '3. 소스 구성 : 1.폼 변수 → 2.폼 오픈 → 3.공통 버튼 → 4.추가 버튼 → 5.콜백 → 7.기타 → 8.이벤트'
      ,'- 개발 · 테스트용 화면 (운영 메뉴 제외 예정)' || chr(10) ||
       '- 저장 방식 3가지 (fv_saveUrl) : 공통 저장 · MERGE 저장 · 업무 로직 저장' || chr(10) ||
       '- 메시지는 메시지번호 사용 (소스에 한글 문구 직접 작성 금지)'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- TPL90000M : 공통기능-테스트
merge into sys_help sh
using (select 'TPL90000M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '공통 라이브러리 기능(공통코드 콤보, 날짜, 배치작업 등)을 확인하는 테스트 화면입니다.'
      ,sh.help_step   = '1. 테스트할 기능의 버튼 클릭' || chr(10) ||
                         '2. 결과는 화면 · 그리드 · 콘솔(trace)에서 확인'
      ,sh.help_note   = '- 개발 · 테스트용 화면 (운영 메뉴 제외 예정)' || chr(10) ||
                         '- 배치작업 생성 · 삭제는 실제 DB 에 반영되므로 주의'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('TPL90000M', 'KO'
      ,'공통 라이브러리 기능(공통코드 콤보, 날짜, 배치작업 등)을 확인하는 테스트 화면입니다.'
      ,'1. 테스트할 기능의 버튼 클릭' || chr(10) ||
       '2. 결과는 화면 · 그리드 · 콘솔(trace)에서 확인'
      ,'- 개발 · 테스트용 화면 (운영 메뉴 제외 예정)' || chr(10) ||
       '- 배치작업 생성 · 삭제는 실제 DB 에 반영되므로 주의'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [수정] 2026.12.02 현재 소스 기준 반영 (위 내용과 동일, 이 부분만 실행해도 됨)
--   COM10010M : 시스템 생성유형(S) 코드유형 · 코드 수정 · 삭제 불가 추가
--   SYS11010M : 서버초기화(INIT_YN) 설명 추가
--   SYS12010M : 기본 조회기간, 결과 아이콘 표시로 변경
--   SYS12020M : 접속이력조회 신규 (로그정보조회와 같은 내용)
-- ------------------------------------------------------------------------------------------------

-- COM10010M : 코드등록
merge into sys_help sh
using (select 'COM10010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '공통으로 사용하는 코드유형과 코드를 등록하고 관리합니다.' || chr(10) ||
                         '위는 코드유형 목록, 아래는 선택한 코드유형의 코드 목록입니다.'
      ,sh.help_step   = '1. 코드유형 · 코드 · 사용여부 조건 입력 후 조회 (Enter 가능)' || chr(10) ||
                         '2. 코드유형 목록에서 행을 선택하면 아래에 코드 목록 표시' || chr(10) ||
                         '3. 코드유형 · 코드 각각 행추가 · 수정 · 행삭제' || chr(10) ||
                         '4. 저장 : 코드유형과 코드를 한 번에 저장' || chr(10) ||
                         '5. 코드유형 · 코드 셀 더블클릭 : 값 복사'
      ,sh.help_note   = '- 코드유형 · 코드는 신규 행에서만 입력 (자동 대문자, 저장 후 변경 불가)' || chr(10) ||
                         '- 생성유형이 시스템(S)인 코드유형 · 코드는 저장 후 수정 · 삭제 불가 (해당 코드유형에 코드 행추가도 불가)' || chr(10) ||
                         '- 저장 전 새 코드유형에도 코드 추가 가능 (함께 저장)' || chr(10) ||
                         '- 하위 코드가 있는 코드유형은 삭제할 수 없음 (코드를 먼저 삭제)' || chr(10) ||
                         '- 정렬순서를 비우면 마지막 순서 + 10 으로 저장' || chr(10) ||
                         '- 코드 목록을 저장하지 않고 다른 코드유형을 선택하면 확인 메시지 표시'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('COM10010M', 'KO'
      ,'공통으로 사용하는 코드유형과 코드를 등록하고 관리합니다.' || chr(10) ||
       '위는 코드유형 목록, 아래는 선택한 코드유형의 코드 목록입니다.'
      ,'1. 코드유형 · 코드 · 사용여부 조건 입력 후 조회 (Enter 가능)' || chr(10) ||
       '2. 코드유형 목록에서 행을 선택하면 아래에 코드 목록 표시' || chr(10) ||
       '3. 코드유형 · 코드 각각 행추가 · 수정 · 행삭제' || chr(10) ||
       '4. 저장 : 코드유형과 코드를 한 번에 저장' || chr(10) ||
       '5. 코드유형 · 코드 셀 더블클릭 : 값 복사'
      ,'- 코드유형 · 코드는 신규 행에서만 입력 (자동 대문자, 저장 후 변경 불가)' || chr(10) ||
       '- 생성유형이 시스템(S)인 코드유형 · 코드는 저장 후 수정 · 삭제 불가 (해당 코드유형에 코드 행추가도 불가)' || chr(10) ||
       '- 저장 전 새 코드유형에도 코드 추가 가능 (함께 저장)' || chr(10) ||
       '- 하위 코드가 있는 코드유형은 삭제할 수 없음 (코드를 먼저 삭제)' || chr(10) ||
       '- 정렬순서를 비우면 마지막 순서 + 10 으로 저장' || chr(10) ||
       '- 코드 목록을 저장하지 않고 다른 코드유형을 선택하면 확인 메시지 표시'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- SYS11010M : 프로파일등록
merge into sys_help sh
using (select 'SYS11010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '시스템 동작 기준값(프로파일)을 등록하고 관리합니다.' || chr(10) ||
                         '예 : 로그인 유지 일수, 프로그램ID · 메시지번호 표시 사용자, 로그 보관 주기 등'
      ,sh.help_step   = '1. 프로파일ID · 프로파일명 조건 입력 후 조회' || chr(10) ||
                         '2. 행추가 후 프로파일ID · 프로파일명 · 프로파일값 입력 (화면에서 쓰는 값이면 서버초기화 체크)' || chr(10) ||
                         '3. 값 수정, 삭제할 행은 체크 후 행삭제' || chr(10) ||
                         '4. 저장' || chr(10) ||
                         '5. 프로파일ID 셀 더블클릭 : 값 복사'
      ,sh.help_note   = '- 프로파일ID 는 신규 행에서만 입력 (저장 후 변경 불가)' || chr(10) ||
                         '- 서버초기화를 체크(Y)한 프로파일만 로그인 시 화면으로 전달 (다음 로그인부터 적용)' || chr(10) ||
                         '- 사용자 목록 값은 쉼표로 구분, * 는 전체 사용자 (예 : ADMIN,TEST01)' || chr(10) ||
                         '- 소스에서 사용 중인 프로파일ID 는 삭제 · 변경하지 않도록 주의'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('SYS11010M', 'KO'
      ,'시스템 동작 기준값(프로파일)을 등록하고 관리합니다.' || chr(10) ||
       '예 : 로그인 유지 일수, 프로그램ID · 메시지번호 표시 사용자, 로그 보관 주기 등'
      ,'1. 프로파일ID · 프로파일명 조건 입력 후 조회' || chr(10) ||
       '2. 행추가 후 프로파일ID · 프로파일명 · 프로파일값 입력 (화면에서 쓰는 값이면 서버초기화 체크)' || chr(10) ||
       '3. 값 수정, 삭제할 행은 체크 후 행삭제' || chr(10) ||
       '4. 저장' || chr(10) ||
       '5. 프로파일ID 셀 더블클릭 : 값 복사'
      ,'- 프로파일ID 는 신규 행에서만 입력 (저장 후 변경 불가)' || chr(10) ||
       '- 서버초기화를 체크(Y)한 프로파일만 로그인 시 화면으로 전달 (다음 로그인부터 적용)' || chr(10) ||
       '- 사용자 목록 값은 쉼표로 구분, * 는 전체 사용자 (예 : ADMIN,TEST01)' || chr(10) ||
       '- 소스에서 사용 중인 프로파일ID 는 삭제 · 변경하지 않도록 주의'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- SYS12010M : 로그정보조회
merge into sys_help sh
using (select 'SYS12010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '화면 · 배치 처리 로그(sys_log)를 조회합니다.' || chr(10) ||
                         '누가 · 언제 · 어떤 화면에서 어떤 작업을 했는지, 처리 결과와 소요 시간, 오류 내용을 확인합니다.'
      ,sh.help_step   = '1. 조회기간(필수, 최대 31일, 기본 오늘 - 3일 ~ 오늘)과 로그구분 · 작업구분 · 결과 · 사용자ID · 프로그램 조건 입력 후 조회' || chr(10) ||
                         '2. 보관 기간이 지나 백업된 로그는 [백업 데이터 포함] 체크 후 조회' || chr(10) ||
                         '3. 목록에서 행 선택 : 아래 로그 상세에 오류 메시지 · 서비스 URL · 브라우저 정보 표시' || chr(10) ||
                         '4. 셀 더블클릭 : 값 복사'
      ,sh.help_note   = '- 조회(SELECT) 로그는 프로파일 SYS_LOG_SELECT_YN = Y 일 때만 기록됨' || chr(10) ||
                         '- SYS_LOG_BACKUP_DAYS(일) 지난 로그는 백업으로 이동, SYS_LOG_BAK_DELETE_DAYS(일) 지나면 삭제' || chr(10) ||
                         '- 결과는 아이콘으로 표시 (성공 : 초록 체크, 실패 : 빨간 X, 마우스를 올리면 성공 / 실패 표시)'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('SYS12010M', 'KO'
      ,'화면 · 배치 처리 로그(sys_log)를 조회합니다.' || chr(10) ||
       '누가 · 언제 · 어떤 화면에서 어떤 작업을 했는지, 처리 결과와 소요 시간, 오류 내용을 확인합니다.'
      ,'1. 조회기간(필수, 최대 31일, 기본 오늘 - 3일 ~ 오늘)과 로그구분 · 작업구분 · 결과 · 사용자ID · 프로그램 조건 입력 후 조회' || chr(10) ||
       '2. 보관 기간이 지나 백업된 로그는 [백업 데이터 포함] 체크 후 조회' || chr(10) ||
       '3. 목록에서 행 선택 : 아래 로그 상세에 오류 메시지 · 서비스 URL · 브라우저 정보 표시' || chr(10) ||
       '4. 셀 더블클릭 : 값 복사'
      ,'- 조회(SELECT) 로그는 프로파일 SYS_LOG_SELECT_YN = Y 일 때만 기록됨' || chr(10) ||
       '- SYS_LOG_BACKUP_DAYS(일) 지난 로그는 백업으로 이동, SYS_LOG_BAK_DELETE_DAYS(일) 지나면 삭제' || chr(10) ||
       '- 결과는 아이콘으로 표시 (성공 : 초록 체크, 실패 : 빨간 X, 마우스를 올리면 성공 / 실패 표시)'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- SYS12020M : 접속이력조회
merge into sys_help sh
using (select 'SYS12020M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '화면 · 배치 처리 로그(sys_log)를 조회합니다.' || chr(10) ||
                         '누가 · 언제 · 어떤 화면에서 어떤 작업을 했는지, 처리 결과와 소요 시간, 오류 내용을 확인합니다.'
      ,sh.help_step   = '1. 조회기간(필수, 최대 31일, 기본 오늘 - 3일 ~ 오늘)과 로그구분 · 작업구분 · 결과 · 사용자ID · 프로그램 조건 입력 후 조회' || chr(10) ||
                         '2. 보관 기간이 지나 백업된 로그는 [백업 데이터 포함] 체크 후 조회' || chr(10) ||
                         '3. 목록에서 행 선택 : 아래 로그 상세에 오류 메시지 · 서비스 URL · 브라우저 정보 표시' || chr(10) ||
                         '4. 셀 더블클릭 : 값 복사'
      ,sh.help_note   = '- 조회(SELECT) 로그는 프로파일 SYS_LOG_SELECT_YN = Y 일 때만 기록됨' || chr(10) ||
                         '- SYS_LOG_BACKUP_DAYS(일) 지난 로그는 백업으로 이동, SYS_LOG_BAK_DELETE_DAYS(일) 지나면 삭제' || chr(10) ||
                         '- 결과는 아이콘으로 표시 (성공 : 초록 체크, 실패 : 빨간 X, 마우스를 올리면 성공 / 실패 표시)'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('SYS12020M', 'KO'
      ,'화면 · 배치 처리 로그(sys_log)를 조회합니다.' || chr(10) ||
       '누가 · 언제 · 어떤 화면에서 어떤 작업을 했는지, 처리 결과와 소요 시간, 오류 내용을 확인합니다.'
      ,'1. 조회기간(필수, 최대 31일, 기본 오늘 - 3일 ~ 오늘)과 로그구분 · 작업구분 · 결과 · 사용자ID · 프로그램 조건 입력 후 조회' || chr(10) ||
       '2. 보관 기간이 지나 백업된 로그는 [백업 데이터 포함] 체크 후 조회' || chr(10) ||
       '3. 목록에서 행 선택 : 아래 로그 상세에 오류 메시지 · 서비스 URL · 브라우저 정보 표시' || chr(10) ||
       '4. 셀 더블클릭 : 값 복사'
      ,'- 조회(SELECT) 로그는 프로파일 SYS_LOG_SELECT_YN = Y 일 때만 기록됨' || chr(10) ||
       '- SYS_LOG_BACKUP_DAYS(일) 지난 로그는 백업으로 이동, SYS_LOG_BAK_DELETE_DAYS(일) 지나면 삭제' || chr(10) ||
       '- 결과는 아이콘으로 표시 (성공 : 초록 체크, 실패 : 빨간 X, 마우스를 올리면 성공 / 실패 표시)'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.02 법인등록(HRM11010M) (이 부분만 실행해도 됨)
--   저장 검증 : 법인코드 중복(NM-ALT-10120), 번호 형식(NM-ALT-10280), 대표자 주민번호 마스킹
-- ------------------------------------------------------------------------------------------------

-- HRM11010M : 법인등록
merge into sys_help sh
using (select 'HRM11010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '법인(회사)의 기본 정보 · 등록 정보 · 연락처 · 4대보험 정보를 등록하고 관리합니다.' || chr(10) ||
                         '왼쪽은 법인 목록, 오른쪽은 선택한 법인의 상세 정보입니다.'
      ,sh.help_step   = '1. 법인(코드 · 법인명 · 약칭 일부) · 유효여부 입력 후 조회 (Enter 가능)' || chr(10) ||
                         '2. 목록에서 법인을 선택하면 오른쪽에 상세 정보 표시' || chr(10) ||
                         '3. 신규 : 목록 끝에 새 법인 추가 (유효시작일 오늘), 법인코드부터 입력' || chr(10) ||
                         '4. 상세 정보 입력 · 수정 후 저장 (여러 법인의 변경 내용을 한 번에 저장)' || chr(10) ||
                         '5. 삭제 : 저장 전 신규 법인은 바로 제거, 저장된 법인은 확인 후 삭제'
      ,sh.help_note   = '- 라벨에 * 표시된 항목은 필수 입력' || chr(10) ||
                         '- 법인코드는 신규에서만 입력 (저장 후 변경 불가), 이미 있는 법인코드는 입력 불가' || chr(10) ||
                         '- 번호 항목(법인등록 · 사업자 · 주민 · 전화 · 팩스)은 숫자만 입력 (하이픈 자동 표시) : 법인등록번호 13자리, 사업자번호 10자리, 대표자 주민번호 13자리' || chr(10) ||
                         '- 대표자 주민번호는 뒤 6자리를 * 로 가려서 표시, 가려진 값 그대로 저장하면 기존 번호 유지 (변경 시 전체 번호 입력)' || chr(10) ||
                         '- 유효시작일이 유효종료일보다 늦을 수 없음' || chr(10) ||
                         '- 유효여부 Y : 오늘이 유효시작일 ~ 유효종료일 안인 법인, N : 그 밖의 법인' || chr(10) ||
                         '- 관할세무서 · 지역 목록은 공통코드(TAX_OFFICE_CD, REGION_CD) 기준' || chr(10) ||
                         '- 저장하지 않은 변경사항이 있으면 조회 전 확인 메시지 표시'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('HRM11010M', 'KO'
      ,'법인(회사)의 기본 정보 · 등록 정보 · 연락처 · 4대보험 정보를 등록하고 관리합니다.' || chr(10) ||
       '왼쪽은 법인 목록, 오른쪽은 선택한 법인의 상세 정보입니다.'
      ,'1. 법인(코드 · 법인명 · 약칭 일부) · 유효여부 입력 후 조회 (Enter 가능)' || chr(10) ||
       '2. 목록에서 법인을 선택하면 오른쪽에 상세 정보 표시' || chr(10) ||
       '3. 신규 : 목록 끝에 새 법인 추가 (유효시작일 오늘), 법인코드부터 입력' || chr(10) ||
       '4. 상세 정보 입력 · 수정 후 저장 (여러 법인의 변경 내용을 한 번에 저장)' || chr(10) ||
       '5. 삭제 : 저장 전 신규 법인은 바로 제거, 저장된 법인은 확인 후 삭제'
      ,'- 라벨에 * 표시된 항목은 필수 입력' || chr(10) ||
       '- 법인코드는 신규에서만 입력 (저장 후 변경 불가), 이미 있는 법인코드는 입력 불가' || chr(10) ||
       '- 번호 항목(법인등록 · 사업자 · 주민 · 전화 · 팩스)은 숫자만 입력 (하이픈 자동 표시) : 법인등록번호 13자리, 사업자번호 10자리, 대표자 주민번호 13자리' || chr(10) ||
       '- 대표자 주민번호는 뒤 6자리를 * 로 가려서 표시, 가려진 값 그대로 저장하면 기존 번호 유지 (변경 시 전체 번호 입력)' || chr(10) ||
       '- 유효시작일이 유효종료일보다 늦을 수 없음' || chr(10) ||
       '- 유효여부 Y : 오늘이 유효시작일 ~ 유효종료일 안인 법인, N : 그 밖의 법인' || chr(10) ||
       '- 관할세무서 · 지역 목록은 공통코드(TAX_OFFICE_CD, REGION_CD) 기준' || chr(10) ||
       '- 저장하지 않은 변경사항이 있으면 조회 전 확인 메시지 표시'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.03 권한등록(COM11020M) (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- COM11020M : 권한등록
merge into sys_help sh
using (select 'COM11020M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '권한(역할)을 등록하고, 권한별로 사용할 메뉴와 버튼을 지정합니다.' || chr(10) ||
                         '위는 권한 목록, 아래는 선택한 권한의 전체 메뉴 목록입니다.'
      ,sh.help_step   = '1. 권한(권한ID · 권한명 · 약칭) · 사용여부 조건 입력 후 조회 (Enter 가능)' || chr(10) ||
                         '2. 권한 행추가 후 권한명 · 약칭 입력 → 저장 (권한ID 는 자동 번호)' || chr(10) ||
                         '3. 권한 목록에서 행을 선택하면 아래에 전체 메뉴 표시' || chr(10) ||
                         '4. 사용할 화면의 사용 체크 (메뉴등록에서 사용 가능한 버튼이 함께 체크됨), 필요 없는 버튼은 해제' || chr(10) ||
                         '5. 저장 : 권한과 메뉴를 한 번에 저장' || chr(10) ||
                         '6. 엑셀다운로드 : 조회한 권한 전체 (권한목록 · 메뉴목록 시트)' || chr(10) ||
                         '7. 엑셀업로드 : [엑셀업로드] → 엑셀 템플릿 다운로드 (샘플 2줄) 또는 엑셀다운로드 파일 작성' || chr(10) ||
                         '   → [엑셀업로드] → 엑셀 업로드 → 파일 선택 → 건수 확인 후 저장'
      ,sh.help_note   = '- 신규 권한은 먼저 저장해야 메뉴를 지정할 수 있음' || chr(10) ||
                         '- 메뉴등록에서 사용하지 않는 버튼은 체크할 수 없음' || chr(10) ||
                         '- 사용을 해제하면 버튼도 모두 해제, 버튼을 체크하면 사용도 체크' || chr(10) ||
                         '- 권한을 삭제하면 그 권한의 메뉴 지정도 함께 삭제' || chr(10) ||
                         '- 메뉴 목록을 저장하지 않고 다른 권한을 선택하면 확인 메시지 표시' || chr(10) ||
                         '- 엑셀업로드 : 시트 이름(권한목록 · 메뉴목록) · 1행 제목은 그대로, 칸 순서는 상관없음, 노란 [샘플] 줄은 제외' || chr(10) ||
                         '- 같은 권한명은 덮어쓰기, 없으면 새로 등록 (권한ID 는 무시), 메뉴는 프로그램ID 로 연결, 사용 N 이면 삭제' || chr(10) ||
                         '- 메뉴목록 사용 · 버튼 빈칸은 N (사용 N 이면 삭제), 권한명 · 프로그램ID 가 빈 줄은 제외' || chr(10) ||
                         '- 엑셀에서 지운 칸(제목째 삭제)은 기존 값 유지, 틀린 권한명 · 프로그램ID 가 있으면 전체 저장 안 함'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('COM11020M', 'KO'
      ,'권한(역할)을 등록하고, 권한별로 사용할 메뉴와 버튼을 지정합니다.' || chr(10) ||
       '위는 권한 목록, 아래는 선택한 권한의 전체 메뉴 목록입니다.'
      ,'1. 권한(권한ID · 권한명 · 약칭) · 사용여부 조건 입력 후 조회 (Enter 가능)' || chr(10) ||
       '2. 권한 행추가 후 권한명 · 약칭 입력 → 저장 (권한ID 는 자동 번호)' || chr(10) ||
       '3. 권한 목록에서 행을 선택하면 아래에 전체 메뉴 표시' || chr(10) ||
       '4. 사용할 화면의 사용 체크 (메뉴등록에서 사용 가능한 버튼이 함께 체크됨), 필요 없는 버튼은 해제' || chr(10) ||
       '5. 저장 : 권한과 메뉴를 한 번에 저장' || chr(10) ||
       '6. 엑셀다운로드 : 조회한 권한 전체 (권한목록 · 메뉴목록 시트)' || chr(10) ||
       '7. 엑셀업로드 : [엑셀업로드] → 엑셀 템플릿 다운로드 (샘플 2줄) 또는 엑셀다운로드 파일 작성' || chr(10) ||
       '   → [엑셀업로드] → 엑셀 업로드 → 파일 선택 → 건수 확인 후 저장'
      ,'- 신규 권한은 먼저 저장해야 메뉴를 지정할 수 있음' || chr(10) ||
       '- 메뉴등록에서 사용하지 않는 버튼은 체크할 수 없음' || chr(10) ||
       '- 사용을 해제하면 버튼도 모두 해제, 버튼을 체크하면 사용도 체크' || chr(10) ||
       '- 권한을 삭제하면 그 권한의 메뉴 지정도 함께 삭제' || chr(10) ||
       '- 메뉴 목록을 저장하지 않고 다른 권한을 선택하면 확인 메시지 표시' || chr(10) ||
       '- 엑셀업로드 : 시트 이름(권한목록 · 메뉴목록) · 1행 제목은 그대로, 칸 순서는 상관없음, 노란 [샘플] 줄은 제외' || chr(10) ||
       '- 같은 권한명은 덮어쓰기, 없으면 새로 등록 (권한ID 는 무시), 메뉴는 프로그램ID 로 연결, 사용 N 이면 삭제' || chr(10) ||
       '- 메뉴목록 사용 · 버튼 빈칸은 N (사용 N 이면 삭제), 권한명 · 프로그램ID 가 빈 줄은 제외' || chr(10) ||
       '- 엑셀에서 지운 칸(제목째 삭제)은 기존 값 유지, 틀린 권한명 · 프로그램ID 가 있으면 전체 저장 안 함'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.03 사용자등록(COM11010M) (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- COM11010M : 사용자등록
merge into sys_help sh
using (select 'COM11010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '사용자를 등록하고, 사용자별 권한을 지정합니다.' || chr(10) ||
                         '로그인하면 사용자 권한들의 메뉴 · 버튼을 합친 메뉴가 보입니다.'
      ,sh.help_step   = '1. 사용자(사용자ID · 사용자명) · 권한 · 사용여부 조건 입력 후 조회 (Enter 가능)' || chr(10) ||
                         '2. 사용자 행추가 후 사용자ID · 사용자명 입력' || chr(10) ||
                         '3. 아래 권한 목록에서 권한 행추가 후 권한 선택 (1개 이상)' || chr(10) ||
                         '4. 저장 : 사용자와 권한을 한 번에 저장 (신규 사용자 비밀번호는 초기 비밀번호)' || chr(10) ||
                         '5. 비밀번호 초기화 : 사용자 체크 후 버튼 (초기 비밀번호, 잠금 해제 · 실패 횟수 0 포함)' || chr(10) ||
                         '6. 엑셀다운로드 : 조회한 사용자 전체 (사용자목록 · 사용자권한 시트 2개), 사용자ID 셀 더블클릭 : 값 복사'
      ,sh.help_note   = '- 사용자ID 는 신규 행에서만 입력 (영문 대문자 · 숫자, 저장 후 변경 불가)' || chr(10) ||
                         '- 사용자마다 권한 1개 이상 필수, 같은 권한은 중복 지정 불가' || chr(10) ||
                         '- 권한 콤보에는 사용 중인 권한만 표시 (권한등록에서 사용여부 해제한 권한은 선택 불가, 이미 지정된 것은 (미사용) 표시)' || chr(10) ||
                         '- 신규 사용자 · 비밀번호 초기화 비밀번호는 프로파일 USER_INIT_PASSWORD 값 (로그인 후 마이페이지에서 변경)' || chr(10) ||
                         '- 잠금을 해제하면 로그인 실패 횟수도 0 으로 변경' || chr(10) ||
                         '- 로그인한 본인 계정은 삭제할 수 없음 (삭제 시 권한 지정 · 로그인 유지 정보도 함께 삭제)' || chr(10) ||
                         '- 권한 · 메뉴 변경은 다음 로그인부터 적용'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('COM11010M', 'KO'
      ,'사용자를 등록하고, 사용자별 권한을 지정합니다.' || chr(10) ||
       '로그인하면 사용자 권한들의 메뉴 · 버튼을 합친 메뉴가 보입니다.'
      ,'1. 사용자(사용자ID · 사용자명) · 권한 · 사용여부 조건 입력 후 조회 (Enter 가능)' || chr(10) ||
       '2. 사용자 행추가 후 사용자ID · 사용자명 입력' || chr(10) ||
       '3. 아래 권한 목록에서 권한 행추가 후 권한 선택 (1개 이상)' || chr(10) ||
       '4. 저장 : 사용자와 권한을 한 번에 저장 (신규 사용자 비밀번호는 초기 비밀번호)' || chr(10) ||
       '5. 비밀번호 초기화 : 사용자 체크 후 버튼 (초기 비밀번호, 잠금 해제 · 실패 횟수 0 포함)' || chr(10) ||
       '6. 엑셀다운로드 : 조회한 사용자 전체 (사용자목록 · 사용자권한 시트 2개), 사용자ID 셀 더블클릭 : 값 복사'
      ,'- 사용자ID 는 신규 행에서만 입력 (영문 대문자 · 숫자, 저장 후 변경 불가)' || chr(10) ||
       '- 사용자마다 권한 1개 이상 필수, 같은 권한은 중복 지정 불가' || chr(10) ||
       '- 권한 콤보에는 사용 중인 권한만 표시 (권한등록에서 사용여부 해제한 권한은 선택 불가, 이미 지정된 것은 (미사용) 표시)' || chr(10) ||
       '- 신규 사용자 · 비밀번호 초기화 비밀번호는 프로파일 USER_INIT_PASSWORD 값 (로그인 후 마이페이지에서 변경)' || chr(10) ||
       '- 잠금을 해제하면 로그인 실패 횟수도 0 으로 변경' || chr(10) ||
       '- 로그인한 본인 계정은 삭제할 수 없음 (삭제 시 권한 지정 · 로그인 유지 정보도 함께 삭제)' || chr(10) ||
       '- 권한 · 메뉴 변경은 다음 로그인부터 적용'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.04 공지사항등록(SYS14010M) (이 부분만 실행해도 됨)
-- ------------------------------------------------------------------------------------------------

-- SYS14010M : 공지사항등록
merge into sys_help sh
using (select 'SYS14010M' program_id, 'KO' lang_cd from dual) src
   on (sh.program_id = src.program_id and sh.lang_cd = src.lang_cd)
when matched then update set
       sh.help_desc   = '공지사항을 등록하고, 게시 기간 · 필독 · 로그인 팝업 여부와 첨부파일을 지정합니다.' || chr(10) ||
                         '게시 기간 중인 공지는 홈 화면 공지사항 카드에 보이고, 로그인 팝업으로 지정하면 로그인 직후 팝업으로 보입니다.'
      ,sh.help_step   = '1. 검색어(제목 · 내용) · 게시상태 · 사용여부 입력 후 조회 (Enter 가능)' || chr(10) ||
                         '2. 신규 : 제목 · 게시기간 · 내용 입력, 필요하면 필독 · 로그인 팝업 체크' || chr(10) ||
                         '3. 파일추가 : 첨부할 파일 선택 (여러 개 가능), 파일삭제 : 목록에서 선택한 파일 제외' || chr(10) ||
                         '4. 저장 : 공지 저장 후 추가한 첨부파일을 이어서 올림' || chr(10) ||
                         '5. 삭제 : 선택한 공지와 첨부파일을 함께 삭제' || chr(10) ||
                         '6. 미리보기 : 저장된 공지를 사용자에게 보이는 팝업 모양으로 확인'
      ,sh.help_note   = '- 게시종료일을 비우면 계속 게시, 사용여부를 해제하면 게시 기간이어도 보이지 않음' || chr(10) ||
                         '- 필독 공지는 홈 · 팝업 목록 맨 위에 필독 표시와 함께 보임' || chr(10) ||
                         '- 로그인 팝업은 사용자가 [오늘 하루 보지 않기] 를 체크하면 그날은 다시 뜨지 않음 (브라우저별)' || chr(10) ||
                         '- 첨부파일 크기 · 형식은 프로파일 NOTICE_FILE_MAX_MB · NOTICE_FILE_EXT, 저장 폴더는 NOTICE_FILE_PATH' || chr(10) ||
                         '- 첨부파일 추가 · 삭제는 저장해야 반영 (저장 전 다른 공지를 선택하면 변경 취소 확인)'
      ,sh.update_date = sysdate
      ,sh.update_by   = 'ADMIN'
when not matched then insert
      (program_id, lang_cd, help_desc, help_step, help_note, remark, create_date, create_by, update_date, update_by)
values
      ('SYS14010M', 'KO'
      ,'공지사항을 등록하고, 게시 기간 · 필독 · 로그인 팝업 여부와 첨부파일을 지정합니다.' || chr(10) ||
       '게시 기간 중인 공지는 홈 화면 공지사항 카드에 보이고, 로그인 팝업으로 지정하면 로그인 직후 팝업으로 보입니다.'
      ,'1. 검색어(제목 · 내용) · 게시상태 · 사용여부 입력 후 조회 (Enter 가능)' || chr(10) ||
       '2. 신규 : 제목 · 게시기간 · 내용 입력, 필요하면 필독 · 로그인 팝업 체크' || chr(10) ||
       '3. 파일추가 : 첨부할 파일 선택 (여러 개 가능), 파일삭제 : 목록에서 선택한 파일 제외' || chr(10) ||
       '4. 저장 : 공지 저장 후 추가한 첨부파일을 이어서 올림' || chr(10) ||
       '5. 삭제 : 선택한 공지와 첨부파일을 함께 삭제' || chr(10) ||
       '6. 미리보기 : 저장된 공지를 사용자에게 보이는 팝업 모양으로 확인'
      ,'- 게시종료일을 비우면 계속 게시, 사용여부를 해제하면 게시 기간이어도 보이지 않음' || chr(10) ||
       '- 필독 공지는 홈 · 팝업 목록 맨 위에 필독 표시와 함께 보임' || chr(10) ||
       '- 로그인 팝업은 사용자가 [오늘 하루 보지 않기] 를 체크하면 그날은 다시 뜨지 않음 (브라우저별)' || chr(10) ||
       '- 첨부파일 크기 · 형식은 프로파일 NOTICE_FILE_MAX_MB · NOTICE_FILE_EXT, 저장 폴더는 NOTICE_FILE_PATH' || chr(10) ||
       '- 첨부파일 추가 · 삭제는 저장해야 반영 (저장 전 다른 공지를 선택하면 변경 취소 확인)'
      ,'시스템 등록 데이터', sysdate, 'ADMIN', sysdate, 'ADMIN')
;

commit;
