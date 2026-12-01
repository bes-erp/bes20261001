-- 2026.12.01 마이페이지 메시지 등록 (메시지 등록.sql 의 [신규] 2026.12.01 부분과 같음, 반복 실행 가능)
-- 실행 전 확인 : 같은 번호가 다른 문구로 이미 쓰이고 있으면 번호를 바꿔야 함
select message_num, message_text_ko from sys_message
 where message_num in ('NM-ALT-10190','NM-ALT-10200','NM-ALT-10210','NM-ALT-10220','NM-ALT-10230','NM-CNF-10070','JM-ALT-10120','JM-ALT-10130','JM-ALT-10140','NM-ALT-10240','NM-ALT-10250','JM-ALT-10150','JM-ALT-10160');

-- ------------------------------------------------------------------------------------------------
-- [신규] 2026.12.01 마이페이지 : 비밀번호 변경(SYS90020P) · 사용자정보 수정(SYS90030P)
-- ------------------------------------------------------------------------------------------------

-- NM-ALT-10190 : 새 비밀번호와 비밀번호 확인이 일치하지 않습니다.
merge into sys_message sm
using (select 'NM-ALT-10190' message_num from dual) src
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
      ('NM-ALT-10190', 'A', '새 비밀번호와 비밀번호 확인이 일치하지 않습니다.', 'The new password and confirmation do not match.', '新密码与确认密码不一致。', '新しいパスワードと確認用パスワードが一致しません。', '기', '시스템 등록 데이터 / 사용: SYS90020P', sysdate, 'ADMIN', sysdate, 'ADMIN')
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

-- JM-ALT-10120 : 현재 비밀번호가 올바르지 않습니다.
merge into sys_message sm
using (select 'JM-ALT-10120' message_num from dual) src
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
      ('JM-ALT-10120', 'A', '현재 비밀번호가 올바르지 않습니다.', 'The current password is incorrect.', '当前密码不正确。', '現在のパスワードが正しくありません。', '기', '시스템 등록 데이터 / 사용: SYS10000MServiceimpl (비밀번호 변경)', sysdate, 'ADMIN', sysdate, 'ADMIN')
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
