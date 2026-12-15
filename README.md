# Built1 enterprise system
**☆ [공통] 매일 작업한 내용을 기록하고 push 바랍니다.**
**☆ [공통] 최근 작업한 내용이 위로 배치, 금일 이후로 작성합니다.**

**☆ [2026-12-15 : sdaeunn] 인사체계 화면 3개 신규 : 직급등록(HRM12010M) · 직무등록(HRM12020M) · 직책등록(HRM12030M) **
 1. 테이블 (system, 순서대로) : 300.table\hrm\170.hrm_grade.pdc (직급분류) · 180.hrm_pos.pdc (직급) · 190.hrm_job.pdc (직무) · 200.hrm_duty.pdc (직책)
  - 직급분류 : 분류코드 · 분류명 · 고용구분(HRM_EMP_TYPE_CD 정규직 REGULAR / 비정규직 NONREG) · 정렬 · 유효시작 ~ 종료 (승진심사 · 평가 기준)
  - 직급 : 직급코드 · 직급명 · 약칭 · 직급분류 · 정렬 · 유효시작 ~ 종료 (직급이 있는 분류는 삭제 불가)
  - 직무 : 직무코드 · 직무명 · 약칭 · 부서 · 직무설명 · 정렬 · 유효시작 ~ 종료
  - 직책 : 직책코드 · 직책명 · 약칭 · 부서 + 직무 (그 부서나 상위 부서의 직무) · 정렬 · 유효시작 ~ 종료
  - 외래키 : 직무 · 직책 → 부서 (직무 · 직책이 있는 부서는 부서등록에서 삭제하면 DB 오류), 직책 → 직무, 직급 → 직급분류
 2. 화면 (메뉴는 이미 있음 : 인사체계 32010 · 32020 · 32030)
  - 직급등록 : 왼쪽 직급분류 + 오른쪽 고른 분류의 직급, [저장] 한 번에
  - 직무등록 · 직책등록 : 왼쪽 조직도(부서 트리, 부서 옆 숫자 = 건수) + 오른쪽 고른 부서의 직무 · 직책
  - 법인 : 로그인 회사 법인만 (프로파일 HRM_ALL_CORP_USER_LIST 사용자는 전체)
  - 사원(조직도) · 결재선은 아직 공통코드 직급(HRM_POS_CD) · 직책(HRM_DUTY_CD)을 사용 (새 테이블과 연결은 나중에)
 3. 서버 : HRM12010MController (selectGrade · saveGrade) · HRM12020MController (selectJob · saveJob) · HRM12030MController (selectDuty · saveDuty), 매퍼 sqlmap\hrm\HRM12010M ~ 12030MMapperSQL.xml
 4. 데이터 (bsys)
  - 코드유형 및 코드.sql [추가] 2026.12.15 고용구분 코드 (HRM_EMP_TYPE_CD)
  - 메시지 등록.sql [추가] 2026.12.15 직급등록 · 직무등록 · 직책등록 (NM-ALT-10810 ~ 10840, JM-ALT-10650 ~ 10670)
  - 도움말 등록.sql [신규] 2026.12.15 직급등록 · 직무등록 · 직책등록

**☆ [2026-12-15 : sdaeunn] 휴무일등록(COM10020M) : 법정공휴일 불러오기 삭제, 연도를 골라 휴무일 불러오기 **
 1. 화면 : [법정공휴일 불러오기] 삭제, [작년 휴무일 복사] → 연도 칸 + [n년 휴무일 불러오기] (기본 조회 연도 - 1, 조회 연도와 같으면 NM-ALT-10800)
  - 불러오는 대상은 지금처럼 창립기념일 · 기타만 (설 · 추석 등 음력 공휴일은 날짜가 해마다 달라 제외), 2/29 · 토 · 일 · 이미 있는 날짜 제외
 2. 서버 : COM10020MController selectLegalList.do 삭제, selectCopyList.do 에 FROM_YEAR (불러올 연도) 추가 / 매퍼 selectLegalList 삭제
 3. DB (system) : 법정공휴일 기준 테이블 삭제 (이미 com_holiday 에 저장한 법정공휴일 행은 그대로)
    conn system/manager@bes;
    drop synonym bsys.com_legal_holiday;
    drop table bcom.com_legal_holiday cascade constraints purge;
  - 파일 삭제 : 300.table\com\150.com_legal_holiday.pdc · 150.com_legal_holiday-orcl.pdc, 300.table\com\100.데이터 등록\법정공휴일 등록.sql
  - ※ 테이블 삭제는 수진 님이 결재상신(COM14020M) · 업무담당자등록(COM13020M)의 법정공휴일 조회를 휴무달력만 보게 바꿔 올린 뒤에 실행
 4. 데이터 (bsys) : 메시지 등록.sql [추가] 2026.12.15 휴무일등록 (NM-ALT-10800), 도움말 등록.sql [변경] 2026.12.15 휴무일등록

**☆ [2026-12-15 : sdaeunn] 조직도등록(HRM11040M) 조직도 차수 : 차수별 조회 · 새 차수(시뮬레이션 · 과거 조직도 불러오기) · 임시저장 · 확정 **
 1. 테이블 (system, 순서대로) : 300.table\hrm\140.hrm_org_ver.pdc (차수) · 150.hrm_org_ver_dept.pdc (차수 부서 트리) · 160.hrm_org_ver_emp.pdc (차수 소속인원)
  - 차수 : 법인별 1, 2, 3 …, 차수명 · 유효일자 · 상태 (DRAFT 임시저장 / CONF 확정) · 불러온 차수
 2. 화면
  - 조회조건 차수 : "지금 조직 (실시간)" 또는 n차 (유효일자 · 상태 · 차수명)
  - [새 차수] : 보고 있는 조직도(지금 조직 또는 과거 차수 = 과거 조직도 불러오기)의 부서 트리 · 소속인원을 복사해 임시저장 차수
  - 임시저장 차수 : 차수명 · 유효일자 · 비고, 부서 상위부서 · 정렬순서 변경 → [임시저장] (지금 조직에는 반영 안 됨)
  - [확정] : 차수 부서의 상위부서 · 정렬순서를 hrm_dept 에 반영, 차수는 확정(수정 불가) / [차수삭제] : 임시저장만
  - 소속 인원 : 수정 권한 사용자는 "지금 조직"에서 수정 · 행삭제 · 사용자ID 돋보기(계정 연결) → [인원저장] (saveOrg.do), 행추가는 없음
    그 외 사용자와 차수(차수를 만들 때 명단)는 조회만
  - 수정 권한 : 프로파일 ORG_EDIT_USER_LIST (조직도수정권한자) / 서버 saveOrg.do (사원 저장)는 남겨 둠 (인사정보등록에서 쓸 수 있게)
 3. 서버 : HRM11040MController selectVerList · createVer · saveVer · confirmVer · deleteVer, 매퍼 selectVerList · selectVerDeptTree · selectVerEmpList · insertVerCopy · updateVerConfirm 등
 4. 데이터 (bsys)
  - 조직도 등록.sql [추가] 2026.12.15 : 법인마다 지금 조직으로 1차(확정) 만들기
  - 메시지 등록.sql [추가] 2026.12.15 조직도 차수 : NM-ALT-10790, NM-CNF-10260 · 10270 · 10280, JM-ALT-10630 · 10640 (NM-ALT-10780 · JM-ALT-10600 문구 변경)
  - 프로파일 등록.sql [변경] 2026.12.15 ORG_EDIT_USER_LIST 설명, 도움말 등록.sql [변경] 2026.12.15 HRM11040M

**☆ [2026-12-15 : sdaeunn] 법인 · 사업장 · 부서등록 로그인 회사 법인만 · 상세 탭, 부서등록 그리드 정렬 · 고정, 알림 묶음, 로그정보 팝업, 화면수정요청 요청자 위치 **
 1. 법인등록 (HRM11010M) · 사업장등록 (HRM11020M)
  - 상세 아래쪽 연락처 · 4대보험을 탭(tab_info, tab_WF_box)으로 나눔 (입력칸 간격은 그대로), 비고는 탭 아래
    · 스크립트는 fn_comp(컴포넌트ID) 로 div_edit · 탭 안 컴포넌트를 찾음 (필수 확인 시 그 탭으로 이동)
  - 로그인 회사 법인만 조회 · 수정 : 전체 법인 사용자 = 프로파일 HRM_ALL_CORP_USER_LIST (기본 ADMIN, 프로파일이 없으면 ADMIN)
    · 서버 : 조회 LIMIT_YN · MY_CORP_CD (법인 콤보 · 목록), 다른 법인 저장은 JM-ALT-10610
    · 법인등록 : 신규 · 삭제는 전체 법인 사용자만 (버튼 비활성, 서버 JM-ALT-10620) / 사업장등록 : 조회조건 법인 고정 · "전체" 없음
 2. 부서등록 (HRM11030M)
  - 로그인 회사 법인만 (위와 같음), 상위부서를 부서명 앞으로, No ~ 부서명까지 가로 스크롤 고정 (Column band left)
  - 머리글 넓이 마우스로 조절 (cellsizingtype col), 머리글 클릭 정렬 : 오름차순 ▲ → 내림차순 ▼ → 처음 순서 (상위부서는 이름, 상태는 사용 / 종료)
  - 공통 libGrid.gfn_gridSort 신규 (다른 화면도 onheadclick 에서 사용 가능, 엑셀 다운로드 때 ▲ · ▼ 빼고 내려받음)
 3. 알림 목록 (Form_Top 종 아이콘) : 같은 화면 · 같은 대상(요청 · 결재문서) 알림을 한 줄로 (최신 내용 + "(외 n건)", 누르면 묶인 안 읽은 알림 모두 읽음)
 4. 로그정보조회 (SYS12010M) : 매개변수 · 메시지 창(pdv_text)을 다른 팝업과 같은 모양으로 (팝업 머리글 · 테두리 · [닫기])
 5. 화면수정요청 (COM13010M) : 요청자를 희망완료일 아래로 (요청내용 · 첨부 탭은 그 아래)
 6. 데이터 (bsys) : 프로파일 등록.sql [추가] 2026.12.15 HRM_ALL_CORP_USER_LIST, 메시지 등록.sql [추가] 2026.12.15 JM-ALT-10610 · 10620

**☆ [2026-12-15 : dlwmsnw] 전자결재 양식 휴무일 막기 · 사원 선택 · 신청인 도장 · PDF 받기, 업무담당자등록 조회 조건 · 알림 시점대로 보내기 **
 1. 결재상신 (COM14020M) 화면 양식 (besApprForm.html)
  - 날짜 칸 : 토 · 일 · 회사 휴무일(휴무일등록 com_holiday 휴무 Y, 법정공휴일은 휴무일등록에서 불러온 것)은 고르면 지워지고 안내
    · 저장 · 상신 전에도 확인 NM-ALT-11070, 작성일 · 신청일 · 서명 날짜처럼 오늘이 기본값인 칸은 제외
    · 회사 = com_user_info_v.company_cd (업무담당자등록 휴무일과 같은 기준), selectDocList 의 outSelectHolidayList (작년 ~ 내후년)
    · 사유발생일 · 예식일 · 사망일 · 출생일 등 일이 일어난 날짜 칸은 휴무일이어도 됨
    · 양식 안에 "휴일 근무 · 휴일 출근 · 특근" 이 있으면 (휴일근무신청 등) 휴무일 막기 안 함
  - 날짜 칸은 칸 가운데 (칸 너비로 늘리지 않음)
  - 빈칸 인식 : 보통 공백 · 줄바꿈 없는 공백(엑셀 NBSP) · 전각 공백 모두
    · "(인)" 만 있는 칸 → 이름 칸 + (인), "   월   일   시   분부터" · "(   시간   분)" → 숫자 자리 칸 (숫자만, 2자리 · 시간 3자리)
    · "      부" → 상위 부서, "      팀" → 내 부서 (단위 글자는 빼고 : "ERP사업" 부 · "ERP 2" 팀), selectMyInfo 의 UPPER_DEPT_NM
  - 사유 같은 여러 줄 칸 : 처음부터 칸 높이만큼 (넘치면 스크롤)
  - 미리 채움 : 성명 · 소속 · 직위(직급) · 직책 = 조직도 내 사원 정보 (outSelectMyInfo)
  - 업무 대행자 · 대리자 · 인수자 칸 : 누르면 사원 선택 팝업 COM90040P (신규, 같은 법인 재직 사원, 본인 제외) → "이름 (부서)"
  - 작성자 도장 : 상신한 문서는 양식 "(인)" 글자 위에 작성자 도장 (화면 · 엑셀 받기 · PDF, ApprFormExcel.fill 의 sWriterStamp)
  - 회사 휴무일 조회가 실패해도 결재상신은 열림 (토 · 일만 막음, 로그 경고)
  - [PDF 받기] (결재상신 · 결재함) : 문서만 있는 새 창(옮기기 · 크기 바꾸기 가능) → 인쇄 창 → 대상 [PDF로 저장], 파일 이름 = 문서 제목
    · 용지 방향은 인쇄 창 [레이아웃] 세로 · 가로 (방향마다 A4 용지를 채우게 키우거나 줄임, 최대 1.8배), 새 창 [인쇄 · PDF 저장] 으로 다시 인쇄, 공통 함수 gfn_apprFormPrint (libUtil.js)
  - 입력칸 노란색 표시 : 양식 엑셀에서 입력할 칸만 노란색(FFFF00 · FFFF99 · FFF2CC 등)으로 칠해 올리면 그 칸만 입력칸
    · 노란색은 결재상신 화면 · PDF · 엑셀 받기에서 지움 (결재양식 관리 미리보기에서만 보임, ApprFormExcel.clearMarks)
    · 노란 칸이 하나도 없는 양식은 예전처럼 빈 칸 모두 입력, 노란 수식 칸(휴가 일수 등)은 자동 계산 그대로
    · 이미 올린 양식은 노란색으로 칠한 엑셀을 결재양식에서 다시 올려야 적용
 2. 업무담당자등록 (COM13020M)
  - 조회 조건 칸 : 업무 (전체 · SYS · COM · HRM) · 검색어 (담당자 이름 · ID, 화면ID · 화면명), [조회] · [초기화] 는 조회 조건 칸으로
 3. 화면수정요청 알림 시점 (NotiService) : 업무담당자등록 알림 설정대로
  - 담당자 쪽 알림 (새 요청 · 다시 열림 · 담당 지정 · 확인 완료 · 재요청) : 즉시 → 바로, 시간 지정 → 처리 시각(DB) + 지정 시간
    회사 휴무일 제외 Y 이고 그날이 요청자 회사 휴무일이면 다음 근무일 09:00 (sys_noti.send_date, 같이 받는 관리자도 같은 시각)
  - 요청자 쪽 알림 (담당 · 완료 · 반려) · 전자결재 알림은 지금처럼 바로
 4. DB · 데이터 (bsys, 해당 블록만) : 테이블 변경 없음
  - 메시지 등록.sql 맨 아래 [추가] 2026.12.15 : NM-ALT-11070
  - 도움말 등록.sql 맨 아래 [변경] 2026.12.15 : 업무담당자등록 · 결재상신
 5. 실행 후 : Studio Generate (COM13020M · COM14020M · COM14030M · COM90040P), Tomcat 재시작, 다시 로그인
 6. 문서 : 메시지 등록.xlsx 2.7, 기능설계서 COM13020M v1.2 · COM14020M v1.4 · COM14030M v1.3, 프로그램 명세서 (COM90040P)

**☆ [2026-12-14 : sdaeunn] 부서등록(HRM11030M) 신규 · 조직도등록 부서 편집 삭제 · 인원 수정 권한, 사용자 선택 팝업 정렬 **
 1. 부서등록 (HRM11030M, 메뉴 HRM_ORG_10030 은 이미 있음) : 부서 정보만 (목록형)
  - 조회조건 : 법인 · 부서(코드 · 부서명) · 사용여부(전체 / 사용 / 종료)
  - 목록 (조직 순서) : 부서코드(신규만) · 부서명 · 상위부서(콤보, 깊이만큼 들여씀) · 부서 경로 · 정렬순서 · 유효기간 · 상태 · 비고 · 수정일시 · 수정자
  - [행추가] : 선택한 행 바로 아래에 새 행, 선택한 부서를 상위로, 정렬순서 = 같은 상위 안 최대 + 10 / [행삭제] : 하위 부서 · 소속 인원(퇴직 포함)이 있으면 불가 (NM-ALT-10760) / [엑셀다운로드]
  - 저장 전 확인 : 필수 · 부서코드 형식 · 중복(법인 전체) · 유효기간 · 상위부서 순환, 서버 saveDept.do 에서 다시 확인 (JM-ALT-10590 · JM-ALT-10580)
  - 파일 : hrm\HRM11030M.xfdl, erp.hrm.web.HRM11030MController, sqlmap\hrm\HRM11030MMapperSQL.xml (패턴 A)
 2. 조직도등록 (HRM11040M) 변경
  - [하위부서] · [부서삭제] 버튼 삭제, 부서 정보는 조회만 (부서 추가 · 수정 · 삭제는 부서등록), [저장] 은 소속 인원만 (saveOrg.do 에서 inDept 삭제)
  - 인원 수정 권한 : 프로파일 ORG_EDIT_USER_LIST (조직도인원수정권한자, 기본 ADMIN, 쉼표 구분, * 전체, 다음 로그인부터 적용)
    · 권한 없으면 소속 인원 읽기 전용 · 사용자ID 돋보기 숨김, 저장 · 행추가 · 행삭제 비활성 (클릭 시 풍선 도움말 NM-ALT-10780)
    · 서버 저장 시 다시 확인 (HRM11040MController.checkEditUser, JM-ALT-10600)
 3. 사용자 선택 팝업 (COM90020P) : 고를 수 있는 사용자가 위, 다른 사원에 연결된 사용자(회색)는 아래
 4. 데이터 (bsys)
  - 도움말 등록.sql [신규] 2026.12.14 부서등록 · 조직도등록 (HRM11030M 추가, HRM11040M 문구 변경)
  - 조직도 등록.sql : 비고 "테스트 데이터 (가상)" 빼기 (이미 등록했으면 맨 아래 [변경] 2026.12.14 블록)
  - 메시지 등록.sql [추가] 2026.12.14 : NM-ALT-10760 · JM-ALT-10580 · JM-ALT-10590 비고(사용 화면) HRM11030M 으로 변경, [추가] 인원 수정 권한 NM-ALT-10780 · JM-ALT-10600
  - 프로파일 등록.sql [추가] 2026.12.14 ORG_EDIT_USER_LIST

**☆ [2026-12-14 : sdaeunn] 조직도등록(HRM11040M) 신규 : 부서 트리 · 소속 인원 (부서 hrm_dept · 사원 hrm_emp 테이블) **
 1. 화면 : 왼쪽 조직도(트리, 부서명 옆 인원 수) → 오른쪽 부서 정보 + 소속 인원
  - [하위부서] : 선택한 부서 아래 새 부서, [부서삭제] : 하위 부서 · 소속 인원(퇴직 포함)이 없을 때 (NM-ALT-10760)
  - 부서 이동 : 상위부서 콤보 변경 → 저장 후 조직도에 반영, 정렬순서로 같은 상위부서 안 순서
  - 소속 인원 : 사번 · 성명 · 직급 · 직책 · 재직 · 입사일 · 부서(바꾸면 이동) · 이메일 · 휴대폰 · 사용자ID, [퇴직자 포함]
  - [저장] 한 번에 부서 · 인원 저장 (서버 : 상위부서 순환 JM-ALT-10590, 삭제 조건 JM-ALT-10580, 사번 중복)
 2. 테이블 (system 으로 실행 : 테이블 · 권한 · 시노님, 순서대로)
  - 300.table\hrm\120.hrm_dept.pdc (부서 : 법인 · 부서코드 · 부서명 · 상위부서코드 · 정렬순서 · 유효기간)
  - 300.table\hrm\130.hrm_emp.pdc (사원 : 사번 · 성명 · 법인 · 부서 · 직급 · 직책 · 재직상태 · 입사 · 퇴사 · 사용자ID · 연락처)
 3. 데이터 (bsys)
  - com\100.데이터 등록\코드유형 및 코드.sql [추가] 2026.12.14 (직급 HRM_POS_CD · 직책 HRM_DUTY_CD · 재직상태 HRM_EMP_STATUS_CD)
  - hrm\100.데이터 등록\조직도 등록.sql (빌트원 부서 22개 · 사원 58명, 가상 데이터)
  - sys\100.데이터 등록\메시지 등록.sql · 도움말 등록.sql 의 2026.12.14 조직도등록 부분
 4. 파일 : hrm\HRM11040M.xfdl, erp.hrm.web.HRM11040MController, sqlmap\hrm\HRM11040MMapperSQL.xml (패턴 A), 메뉴(HRM_ORG_10040 조직도등록)는 이미 있음
 5. 사원 로그인 계정(사용자ID) 연결 : 결재상신에서 조직도로 결재선을 가져올 때 사용
  - 화면 : 사용자ID 칸 돋보기(또는 더블클릭) → 사용자 선택 팝업(COM90020P, [연결 해제]), 칸에 "ID (이름)"
  - 다른 사원에 연결된 계정은 팝업에 회색으로 보이고 (이메일은 그대로) 선택 불가, 고르면 연결된 사원명 (사번) 안내 (NM-ALT-10770, COM90020P 새 인자 pLinked)
  - 메시지 등록.sql 맨 아래 [추가] 2026.12.14 사용자 선택 팝업 (NM-ALT-10770)
  - 저장 확인 : 없는 사용자 · 다른 사원(다른 법인 포함)에 이미 연결된 사용자는 저장 불가, DB unique 인덱스 hrm_emp_uk01
  - 130.hrm_emp.pdc 맨 아래 [변경] 2026.12.14 (이미 테이블을 만들었으면 이 부분만 system 으로 실행)
  - 조직도 등록.sql 맨 아래 [추가] 2026.12.14 : 기존 계정 연결 (ERP 1팀 결재선 : TEST · TEST1 팀원 → MOON 팀장 → JEMMA 부서장 → DIMS 본부장 → ADMIN 대표이사, 있는 계정만)

**☆ [2026-12-14 : sdaeunn] 전자결재 알림 (결재 요청 · 완료 · 반려), 휴무일등록 연도 가운데 정렬 **
 1. 전자결재 알림 (NotiService.notifyAppr, 알림종류 APPR)
  - 상신 (결재상신 COM14020M) → 첫 결재자 [결재 요청]
  - 승인 (결재함 COM14030M) → 다음 결재자 [결재 요청], 마지막 결재자가 승인하면 작성자 [결재 완료]
  - 반려 → 작성자 [결재 반려] (반려 사유 포함, 알림 목록 · 새 알림 팝업에서 주황)
  - 알림을 누르면 결재자는 결재함, 작성자는 결재상신 화면이 열림 / 관리자에게는 보내지 않음, 처리한 본인에게도 보내지 않음
 2. 휴무일등록 (COM10020M) 연도 가운데 정렬 : 테마(.Spin .spinedit 오른쪽 정렬)가 화면 textAlign 보다 우선이라 실행 화면에서 오른쪽 → cssclass spin_WF_center 추가 (bes_WF_css.xcss)
 3. 파일
  - 서버 : erp.core.noti.NotiService, sqlmap\core\noti\NTI10000MMapperSQL.xml (selectApprInfo, 알림구분 이름), COM14020MController · COM14030MController
  - 화면 : besframebase\Form_Top.xfdl · sys\SYS90040P.xfdl (결재 반려 주황), com\COM10020M.xfdl, _xcss_\bes_WF_css.xcss (DB 변경 없음)

**☆ [2026-12-14 : dlwmsnw] 전자결재 결재자 = 조직도 자동, 결재선 직급 = 조직도 직책 **
 1. 결재선 직급 (공통코드 APPR_LINE_POS) = 조직도 직책 (HRM_DUTY_CD, 팀원 MEMBER 제외)
  - 팀장 TEAM → 부서장 DEPT → 본부장 DIV → 임원 EXEC → 대표이사 CEO (정렬순서 1000 ~ 1040 = 결재 순서)
  - 오전에 넣은 관리팀담당 MGMT_STAFF · 관리팀장 MGMT_LEAD 삭제 (조직도 직책에 없음), 결재양식에 체크한 것도 뺌
  - 직책을 추가할 때는 HRM_DUTY_CD · APPR_LINE_POS 에 같은 코드로 같이 넣어야 결재자를 찾음
 2. 결재상신 (COM14020M) : 결재자 자동 (돋보기로 고르지 않음)
  - 작성자(로그인 계정 → hrm_emp.user_id) 부서부터 위 부서로 올라가며 그 직책인 재직 사원 (가까운 부서 먼저, 같은 부서면 정렬순서)
    예) ERP 2팀 팀원 하수진(JEMMA) → 팀장 강정기(DIMS, ERP 2팀) → 부서장 이강호(TEST01, ERP사업부) → 본부장 김규만(TEST02, 컨설팅사업부문) → 대표이사 운영자(ADMIN), 임원은 위 부서에 없어 생략
  - 본인이 그 직책 · 위 부서에 그 직책이 없음 → 그 칸 생략 (결재선 · 결재칸에서 빠짐), 전결 직급이 생략되면 다음 결재할 직급이 전결
  - 그 직책 사원에 로그인 계정이 없으면 [상신] NM-ALT-11050, 작성자가 조직도에 없으면 NM-ALT-11060
  - 양식 관리자만 직급 체크 · 결재자 돋보기로 바꿀 수 있음 (서버도 같은 기준 : 그 외는 조직도로 다시 정함)
 3. 서버 · SQL
  - COM14020MMapperSQL selectOrgLine : 직급마다 결재자 · 상태 (OK · SELF · NONE · NOUSER · NOEMP), hrm_dept 위로 (connect by)
  - COM14020MController : selectDocList 에 outSelectOrgLine, saveDoc 결재자 = 조직도 (관리자는 고른 사람), 생략 · 전결 이동
 4. DB · 데이터 (bsys, 해당 블록만)
  - 팀원 조직도 먼저 : 300.table\hrm\120.hrm_dept.pdc · 130.hrm_emp.pdc, 코드유형 및 코드.sql [추가] 2026.12.14 인사 ..., hrm\100.데이터 등록\조직도 등록.sql (계정 연결 블록 포함)
  - 코드유형 및 코드.sql 맨 아래 [변경] 2026.12.14 오후 : 관리팀 직급 삭제 · 순서 · 결재양식 정리
  - 메시지 등록.sql 맨 아래 [추가] 2026.12.14 오후 : NM-ALT-11050 · 11060
  - 도움말 등록.sql 맨 아래 [변경] 2026.12.14 오후 : 결재상신
  - 도움말 등록.sql 맨 아래 [변경] 2026.12.14 저녁 : 결재상신
  - 결재양식 등록.sql : 160.com_appr_form.pdc [변경] 2026.12.14 먼저 → 지출결의서 블록 → 경조금신청서 블록 (양식 정리) → 맨 아래 양식코드 통일 블록 (한 번)
  - 사용자명 = 사원 성명 (이미 있는 계정, 한 번) :
    update com_user cu set user_name = (select max(he.emp_nm) keep (dense_rank first order by decode(he.status_cd, 'WORK', 0, 1), he.emp_no) from hrm_emp he where upper(he.user_id) = upper(cu.user_id)), update_date = sysdate, update_by = 'ADMIN'
     where exists (select 1 from hrm_emp he where upper(he.user_id) = upper(cu.user_id)); commit;
 5. 오후 추가 · 수정
  - 양식코드 통일 : 모두 F + 4자리 순번 (결재양식 등록.sql 블록도 양식명으로 찾고 없으면 새 번호)
    · 이미 넣은 EVENT_PAY · LEAVE_REQ 는 결재양식 등록.sql 맨 아래 [변경] 2026.12.14 양식코드 통일 블록 (결재 문서 양식코드도 같이, 한 번만)
  - 결재양식 등록.sql [추가] 2026.12.14 지출결의서 (공통관리) : 결재선 전 직급 테스트용, 금액 = 수량 × 단가 · 합계 자동, 로고 그림 (원본 지출결의서.xlsx)
  - 경조금신청서 양식 정리 : 예전 결재칸(작성 · 검토 · 검토 · 승인) 없앰, 제목은 표 밖 (휴가신청서처럼), 원본 100.데이터 등록/경조금신청서.xls
  - 결재칸 : 전결 직급 승인 전 "전결 예정 · 전결 차례", 날짜 년/월/일, 결재양식 미리보기는 "결재자 미지정" 안 씀
  - 이름 = 사원 이름 : 결재칸 · 결재선 · 결재함 (hrm_emp, 없으면 로그인 이름), 결재함 검색어에 사원 이름
  - 사용자명 = 사원 성명 : 조직도등록(HRM11040M) 사원 저장 시 연결된 로그인 계정 사용자명을 성명으로 (updateLinkUserNm) → 상단 이름 · 제목 · 양식 성명 칸
  - 글꼴 : 전자결재 화면 양식 · 엑셀 받기 · 양식 받기 모두 맑은 고딕 (ApprFormExcel.FONT · malgun, besApprForm famCss)
  - 엑셀 받기 : 상신 · 승인한 결재칸에 도장 그림 (ApprFormExcel, 서버에 한글 글꼴 필요, 못 넣으면 글자 + 로그 warn)
  - 결재상신 양식 관리자 : 모든 사람의 상신한 문서 보기 (작성자 칸, 다른 사람 문서는 보기만 · 회수 불가, 다른 사람 임시저장은 안 보임)
  - 결재선 포함 체크 칸 : 양식 관리자 + 고칠 수 있는 문서만 보임 (상신 뒤 · 일반 사용자는 숨김)
  - 화면 잘림 : 결재상신 양식 줄 (버튼 위치 고정), 내 결재 문서 목록 너비 520
 6. 실행 후 : Studio Generate (COM14010M · COM14020M), Tomcat 재시작, 다시 로그인
  - JEMMA(하수진) 로 경조금신청서 [신규] → 결재선 강정기 · 이강호(전결) · 본부장 전결 → [상신] → DIMS · TEST01 승인 → 완료 (TEST02 결재함에는 안 옴)
  - ADMIN 으로 결재상신 [조회] → 하수진 문서가 보기만으로 보이는지, [엑셀 받기] 결재칸 도장
 7. 문서 : 코드유형 & 코드.xlsx 1.9, 메시지 등록.xlsx 2.6, 기능설계서 COM14010M · COM14020M v1.3 · COM14030M v1.2, DB 오브젝트 목록 v2.3, 프로그램 명세서

**☆ [2026-12-14 : dlwmsnw] 전자결재 결재선 : 결재양식에서 양식별 결재선 직급 · 전결, 결재상신은 자동 결재선 · 양식 선택 팝업, 양식 그림 표시 **
 1. 결재양식 (COM14010M)
  - 목록에 결재선 직급(공통코드 APPR_LINE_POS)마다 체크 칸 + 전결 콤보 : 양식 관리자만 바꿈 → [저장]
    · 칸은 조회할 때 공통코드로 만듦 (fn_buildGrid) → 직급을 공통코드에 추가하면 칸도 자동으로 늘어남, 순서 = 정렬순서 = 결재 순서
    · 전결 : 그 직급이 최종 승인, 뒤 직급은 회색 (결재하지 않고 결재칸에 "전결"), 전결 직급을 고르면 자동 체크 · 체크를 빼면 전결 없음
    · [신규] 는 속성1 Y 직급(팀장)만 체크, [저장] 은 직급 1개 이상 (NM-ALT-11020)
    · 오른쪽 미리보기에 결재칸 모양 (체크 · 전결을 바꾸면 바로 바뀜), 목록의 크기 칸은 파일명 풍선 도움말로
  - 양식코드 : 저장할 때 F + 4자리 순번 (F0001, F0002 …, selectNewFormCd)
 2. 결재상신 (COM14020M)
  - 양식 : 콤보 → 선택 칸 + [양식 선택] 팝업 (COM90030P 신규 : 업무 · 검색어, 결재선 미리 보기), [신규] 하면 바로 팝업 · 입력 커서 없음
  - 결재선 = 양식의 직급 (직급 체크 없음), 결재자는 조직도 자동 (위 항목)
    · 양식 관리자(프로파일 APPR_FORM_ADMIN_USER_LIST)만 모든 직급이 보이고 체크로 바꿀 수 있음, 서버도 같은 기준으로 다시 만듦
    · 전결 : 전결 직급 "(전결)", 뒤 직급 "- 생략" · 결재자 없음 → 전결 직급이 승인하면 완료
    · 양식에 결재선이 없으면 [상신] NM-ALT-11040
  - 결재칸 (화면 · 엑셀 받기) : 전결 뒤 칸은 "전결", 결재함도 같음
 3. 화면 양식 (besApprForm.html · ApprFormExcel)
  - 엑셀에 넣은 그림 (png · jpg · gif · bmp : 로고 · 도장 등) 을 같은 자리에 보여줌 (레이아웃 pics, 1개 1MB · 합계 3MB · 20개까지)
    → 이미 저장한 양식은 [엑셀 양식 올리기] 로 다시 올려야 그림이 들어감, emf · wmf · 차트 · 도형은 안 나옴
  - 엑셀 받기 (xlsx) : 결재칸을 넣으려고 양식을 아래로 내릴 때 그림도 같이 내림
 4. 서버
  - COM14010MController : selectFormList 에 직급 목록, saveForm 에 APPR_POS_LIST · FINAL_POS_CD (공통코드 순서로 정리) · 결재선 안내 글자, selectLinePos · selectFormPos · sortPos (공통)
  - COM14020MController : selectFormPop.do (팝업), saveDoc 결재선 = 양식 직급 (관리자는 체크) + 전결 SKIP, pos_cd 저장, downloadExcel 전결 칸
  - SQL : COM14010M selectFormList · insertForm · updateForm (appr_pos_list · final_pos_cd), selectLinePosList · selectFormPos
          COM14020M selectFormList (팝업 조건 FORM_BIZ_CD · FORM_SEARCH_TXT), selectLineList pos_cd, updateLine (pos_cd · SKIP), updateRetrieveLine (SKIP 유지)
          COM14030M updateProcDoc : SKIP 칸은 다음 차례로 치지 않음
 5. DB · 데이터 (bsys, 해당 블록만)
  - 300.table\com\160.com_appr_form.pdc 맨 아래 [변경] 2026.12.14 : appr_pos_list · final_pos_cd 추가, 기존 양식은 팀장(TEAM)
  - 300.table\com\163.com_appr_line.pdc 맨 아래 [변경] 2026.12.14 : pos_cd 추가
  - 코드유형 및 코드.sql [추가] 2026.12.14 : APPR_LINE_POS 생성유형 사용자(U) · 설명, APPR_RESULT_CD SKIP 전결 (관리팀 직급은 오후에 뺌 → 위 항목)
  - 메시지 등록.sql [추가] 2026.12.14 : NM-ALT-11040 추가, NM-ALT-11020 비고 (pull 후 팀원 번호와 겹치면 바꾸고 화면 · 자바도 같이)
  - 도움말 등록.sql [변경] 2026.12.14 : 결재양식 · 결재상신
 6. 실행 후 : Studio 에서 com 폴더 새로고침 (COM90030P 신규) → Generate (COM14010M · COM14020M · COM90030P), Tomcat 재시작, 브라우저 Ctrl+F5 후 다시 로그인
  - 결재양식에서 양식마다 결재선 체크 · 전결 → [저장] → 결재상신 [신규] 로 확인
 7. 문서 : 코드유형 & 코드.xlsx 1.8, 메시지 등록.xlsx 2.5

**☆ [2026-12-11 : dlwmsnw] 전자결재 변경 : 양식 상세(입력칸 지정) 없앰 · 결재선은 결재상신에서 직급 체크 · 양식코드 자동 **
 1. 결재양식 (COM14010M) : 엑셀만 올리면 끝
  - [신규] → 업무 → 오른쪽 [엑셀 양식 올리기] → [저장] (양식코드 자동 F0001 …, 양식명이 비어 있으면 파일 이름)
  - 입력칸 · 결재칸 지정 패널, 양식코드 입력, 목록의 결재선 · 화면 칸 없앰 → 오른쪽은 미리보기만 (결재칸 자리는 점선 안내)
 2. 결재상신 (COM14020M)
  - [문서] : 엑셀의 빈 칸은 모두 입력칸 (네 면이 막힌 칸은 노란색, 나머지 빈 칸은 눌러서 입력), 글자 · 수식 칸은 그대로
    · 형식은 자동 : 날짜 서식 → 날짜, 숫자 서식 · 금액 등 항목 → 숫자, 높은 칸 → 여러 줄
    · 성명 · 작성자 · 신청인 → 작성자 이름, 소속 · 부서 → 부서, 작성일 · 신청일 · "20  년  월  일" → 오늘 (비어 있을 때만)
    · 아주 낮은 띄움 줄(19px 미만) · 좁은 여백 열 · 왼쪽 안내 글자가 넘쳐 보이는 칸은 입력칸에서 뺌
  - [결재선 · 첨부] : 직급 목록 (공통코드 APPR_LINE_POS : 팀장 · 부서장 · 본부장 · 임원 · 대표이사) 에 체크 → 체크한 것만 결재선
    · 1번 작성(본인)은 항상, 체크한 직급이 목록 순서대로 2번부터, 결재자 칸 돋보기로 사람 지정 (돋보기를 누르면 자동 체크)
    · 새 문서는 속성1 Y 인 직급(팀장)이 처음부터 체크, [상신] 은 1개 이상 체크 (NM-ALT-11020)
  - 결재칸 : 체크한 결재선으로 양식 오른쪽 위에 [결재 | 작성 | 팀장 | …] 표를 그림 (체크를 바꾸면 바로 바뀜)
    · 엑셀 안에 있던 결재칸(작성 · 검토 · 승인)은 비어 있는 칸으로만 보임 → 엑셀에서 지우고 다시 올리면 깔끔
  - [엑셀 받기] : 양식 위에 3줄을 비우고 오른쪽 위에 결재칸 (결재자 + 날짜 / 반려), 수식 · 병합 · 인쇄 영역도 같이 내려감
  - 필수 입력칸 확인 없앰 (입력칸 지정이 없으므로)
 3. 서버
  - COM14010MController.saveForm : 양식코드 자동 (selectNewFormCd), FIELD_JSON · 결재선 칸 저장 없앰, selectFormDetail 레이아웃만
  - COM14020MController : selectDocList 에 결재선 직급 (outSelectLinePosList), saveDoc 결재선 = 작성 + 체크(CHK) 직급 (공통코드 이름 · 순서로 다시 확인), 필수 칸 확인 없앰
    · form_snapshot 은 레이아웃만, downloadExcel 은 결재선으로 오른쪽 위 결재칸 (ApprFormExcel.fill signs)
  - SQL : COM14010M selectNewFormCd (insertForm · updateForm field_json · 결재선 안내 빼고, deleteFormLine · insertFormLine · selectFormLine 지움)
          COM14020M selectLinePosList, selectFormLine (작성자 1칸), selectFormList 결재선 칸 조건 없앰
  - com_appr_form.field_json · com_appr_form_line 테이블은 더 이상 쓰지 않음 (지우지 않고 둠)
 4. 데이터 (해당 블록만 실행)
  - 코드유형 및 코드.sql 맨 아래 [추가] 2026.12.11 : APPR_LINE_POS 5건 (코드유형 & 코드.xlsx 1.7)
  - 메시지 등록.sql [추가] 2026.12.11 블록 : NM-ALT-11010 · NM-CNF-10340 문구 바꿈, NM-ALT-11020 · 11030 추가 → 블록 다시 실행
  - 도움말 등록.sql [변경] 2026.12.11 블록 : 결재양식 · 결재상신 다시 실행
  - 결재양식 등록.sql 맨 아래 휴가신청서 (LEAVE_REQ) : 엑셀 안 결재칸 뺀 파일로 바꿈, 레이아웃만 (다시 실행)
 5. 실행 후 : Studio Generate (COM14010M · COM14020M · COM14030M), Tomcat 재시작, 브라우저 Ctrl+F5 후 다시 로그인
 6. 문서 : 기능설계서 v1.2 (결재양식 · 결재상신, 화면 시안 교체 · 결재상신은 [결재선 · 첨부] 시안 장 추가), 메시지 등록.xlsx 2.4, 코드유형 & 코드.xlsx 1.7

**☆ [2026-12-11 : dlwmsnw] 전자결재 화면 양식 : 결재양식에 엑셀 양식 올리기, 결재상신에서 엑셀 모양 그대로 바로 입력 · 엑셀 받기 **
 1. 결재양식 (COM14010M)
  - 양식을 고르면 아래 오른쪽에 화면 양식 (결재상신에서 보이는 모양), 그 외 사용자는 미리보기
  - 양식 관리자 (프로파일 APPR_FORM_ADMIN_USER_LIST, 등록 전이면 ADMIN) : [신규] · [저장], 오른쪽 [엑셀 양식 올리기] (xls · xlsx, APPR_FORM_MAX_MB 기본 5MB)
    · 올리면 서버가 첫 번째(활성) 시트를 레이아웃(JSON)으로 바꿔 화면에 그림 (열 너비 · 행 높이 · 병합 · 글꼴 · 정렬 · 배경 · 테두리 · 표시 형식 · 수식)
    · 입력칸 자동 지정 : 결재 이름(작성 · 검토 · 승인 등) 아래 빈 칸 → 결재칸, 항목 이름 옆 · 표 머리글 아래 빈 칸 → 텍스트 · 여러 줄 · 숫자 · 날짜, "202  .  .  ." · "(인)" · "      팀" 같은 칸 → 문장 안 입력칸
    · 칸을 눌러 오른쪽 패널에서 형식 · 항목 이름 · 필수 · 기본값(오늘 · 작성자 · 부서) · 문장 틀 · 결재 순서 · 결재칸 이름 고침
    · [저장] : 결재칸 순서 · 이름으로 결재선 칸(com_appr_form_line) · 결재선 안내 다시 만듦 (결재칸 2개 이상, 이미 상신한 문서는 그대로)
  - 기존 경조금신청서 (sql 로 등록) : 양식을 고르면 파일로 화면을 바로 만들고 입력칸 자동 지정 → 확인 후 [저장] 해야 결재상신에서 바로 입력 가능
  - 목록에 화면(작성 여부) · 사용 칸, 양식 관리자는 미사용 양식도 보임
 2. 결재상신 (COM14020M)
  - 오른쪽 [문서] · [결재선 · 첨부] 전환 : 양식을 고르면 [문서] 에 엑셀 양식이 그대로, 노란 칸에 바로 입력 (숫자 천 단위 쉼표, 날짜 달력)
    · 수식 칸(합계 · 금액 = 수량 × 단가 등)은 입력값으로 바로 계산 (SUM · ROUND · IF 등 자주 쓰는 함수, 다른 시트 참조 · 모르는 함수는 엑셀에 저장된 값)
    · 결재칸 : 결재자 이름, 상신 · 승인하면 도장 · 날짜, 반려 표시
  - [상신] : 필수 칸 확인 (빨간 칸으로 이동, NM-ALT-10980 · 서버 JM-ALT-10850)
  - [엑셀 받기] : 입력값 · 결재자를 양식 파일에 넣은 엑셀 (원래 서식 · 수식 그대로, 저장한 문서), 결재함에도 같은 버튼
  - 화면 양식이 없는 양식은 예전처럼 [양식 받기] → 작성 → 첨부 ([결재선 · 첨부] 로 바로 이동)
  - 문서에 저장할 때의 양식(레이아웃 · 입력칸)을 같이 저장 → 나중에 양식을 바꿔도 이미 쓴 문서는 그때 모양 그대로
 3. 결재함 (COM14030M) : [문서] (작성자가 입력한 양식 · 결재칸) · [결재 정보] (작성자 · 내용 · 첨부 · 결재선) 전환, [엑셀 받기]
 4. 파일
  - 화면 양식 : src\main\webapp\appr\besApprForm.html (신규, 넥사크로 WebBrowser 안, 편집기 besEditor.html 과 같은 연결 방식)
  - 공통 함수 (libUtil.js) : gfn_apprFormInit · gfn_apprFormSet · gfn_apprFormCall (window.besApprFormHub)
  - 화면 : com\COM14010M.xfdl · COM14020M.xfdl · COM14030M.xfdl
  - 서버 : erp.core.excel.ApprFormExcel (신규, POI : 엑셀 → 레이아웃 parse · 입력값 → 엑셀 fill)
           COM14010MController (selectFormDetail · parseForm · saveForm, loadForm · isFormAdmin), COM14020MController (selectFormLine · selectDocDetail 화면 양식, saveDoc form_value · form_snapshot, downloadExcel)
  - SQL : COM14010MMapperSQL.xml (selectFormScreen · selectFormFileAll · insertForm · updateForm · deleteFormLine · insertFormLine), COM14020MMapperSQL.xml (selectDocForm, updateDocState)
 5. DB · 데이터 (bsys, 해당 블록만)
  - 300.table\com\160.com_appr_form.pdc 맨 아래 [변경] 2026.12.11 (layout_json · field_json clob 추가)
  - 300.table\com\162.com_appr_doc.pdc 맨 아래 [변경] 2026.12.11 (form_value · form_snapshot clob 추가)
  - 메시지 등록.sql [추가] 2026.12.11 : NM-ALT-10970 ~ 11010, NM-CNF-10340, JM-ALT-10770 ~ 10860 (pull 후 팀원 번호와 겹치면 바꾸고 화면 · 자바도 같이)
  - 프로파일 등록.sql [추가] 2026.12.11 : APPR_FORM_ADMIN_USER_LIST · APPR_FORM_MAX_MB → 다시 로그인
  - 도움말 등록.sql [변경] 2026.12.11 : 결재양식 · 결재상신 · 결재함
 6. 실행 후 : Studio Generate (libUtil.js · 화면 3개), Tomcat 재시작 (Controller · Mapper · 새 클래스), 브라우저 Ctrl+F5 후 다시 로그인
  - 결재양식에서 경조금신청서를 골라 입력칸 확인 → [저장] (양식 관리자) → 결재상신 [신규] 에서 확인
 7. 문서
  - 기능설계서 v1.1 (이전 버전 그대로) : [BES] COM14010M.결재양식 · COM14020M.결재상신 · COM14030M.결재함_20261211_v1.1.pptx
    · 화면 시안 교체, 결재양식 · 결재상신은 입력 항목(화면 양식) · 추가 비즈니스 로직(2) 장 추가
  - DB 오브젝트 목록 v2.2 (신규 파일), 프로그램 명세서 1.8 · 라이브러리 목록 1.5 (같은 파일), 메시지 등록 2.3 · 프로파일 등록 2.0 xlsx
  - 결재양식 등록.sql 머리말 : 양식 추가 · 교체는 화면에서, sql 은 처음 데이터용
 8. 예시 양식 : 휴가신청서 (LEAVE_REQ, 인사관리)
  - 결재양식 등록.sql 맨 아래 [추가] 2026.12.11 블록 : 파일 + 레이아웃 → 실행하면 결재상신에서 바로 입력 (위 변경으로 입력칸 · 결재선 칸은 뺌)
  - 시작일 · 종료일을 넣으면 휴가 일수 자동 계산 (엑셀 수식), 소속 · 성명 · 신청일은 작성자 · 오늘로 미리 채움
  - 원본 파일 : 300.table\com\100.데이터 등록\휴가신청서.xlsx (결재양식 [신규] → [엑셀 양식 올리기] 연습용으로도 사용)
  - 엑셀 받기 : xlsx 인라인 글자 칸에 값이 안 바뀌던 문제 수정 (ApprFormExcel.fill 에서 먼저 비움)

**☆ [2026-12-11 : sdaeunn] 로그정보조회 정리 · 실행구분(자바 · PL/SQL), 휴무일등록 수정 · 엑셀업로드 덮어쓰기, 엑셀 업로드 서버 직접 읽기, 화면수정요청 상세 · 정렬, 새 알림 종 효과, 상자형 탭 **
 1. 로그정보조회 (SYS12010M)
  - 기본은 배치 실행 로그만 (로그구분 기본값 배치, 화면 로그는 로그구분 전체 · 화면으로), 배치 로그 프로그램명 = 배치명 (sys_batch)
  - 접속 이력(작업구분 OPEN · LOGIN · LOGOUT)은 목록에서 제외 → 접속이력조회(SYS12020M)에서
  - 조회조건 2줄 · 입력칸 넓이 고정 : 기간 236 (달력 110 x 2) · 로그구분 100 · 결과 100 / 프로그램 · 배치 236 · 사용자ID 120 · 실행구분 100 (작업구분 조건 제거)
  - 실행구분 조회조건 · 목록 칸 : PL/SQL (실행 로그에 PL/SQL 줄이 있음) / 자바 (없음), 실행 로그 위치 DB → PL/SQL
  - 로그 상세 기본 정보 탭 삭제 → 실행 로그 그리드만 (오류 메시지는 목록 맨 오른쪽 칸)
  - 실행 로그 칸 폭 고정 → 가로 스크롤, 메시지 · 매개변수 더블클릭 → 전체 내용 작은 창 (JSON 은 들여쓰기, Esc 로 닫기)
 2. 배치설정 (SYS13010M)
  - 실행유형 "PL/SQL 프로시저" → "PL/SQL" (공통코드 BATCH_TYPE_CD PROC), 실행 대상 안내 "스키마.패키지.이름 (PL/SQL)", 실행 로그 "PL/SQL 호출" (BatchRunner)
  - 스케줄 탭 디자인 : 상자형 탭 (아래 8번)
 3. 휴무일등록 (COM10020M)
  - 법인 콤보 약칭 → 전칭, 연도 가운데 정렬
  - 연차(ANNUAL) 구분 제거 (법인 휴무 관리 목적) : 행추가 · 달력 · 엑셀 기본 구분 기타(ETC), 기존 연차 데이터는 기타로
  - 엑셀업로드 오류 해결 : 엑셀다운로드 시트명은 "휴무일" 인데 업로드는 "Sheet1" 을 읽던 문제 → 시트명 지정 + 아래 4번
  - 엑셀업로드 덮어쓰기 : 이미 등록된 휴무일자는 새로 추가하지 않고 휴무일명 · 구분 · 휴무 · 비고를 엑셀 내용으로 바꿈 (확인 후 [저장])
    · 목록에 보이는 날짜 : 그 행 수정 (엑셀 안에서 같은 날짜가 여러 번이면 아래쪽 값)
    · 목록에 안 보이는 날짜 (휴무일구분 조건으로 숨은 날짜) : MERGE_YN = Y 로 보내 서버가 수정으로 저장
    · 안내 한 번만 : 덮어쓴 날짜가 있으면 NM-INF-10050 (불러온 건수 + 덮어쓴 건수), 없으면 공통 NM-INF-10020
 4. 엑셀 업로드 공통 (libGrid.js gfn_excelImport) : XENI 대신 서버 ExcelController(excel/readExcel.do, 신규)가 직접 읽음
  - 파일명 제한 없음 (같은 파일을 두 번 받아 "이름 (1).xlsx" 여도 됨), 지정 시트가 없으면 첫 시트, xlsx · xls
  - 날짜 셀 yyyyMMdd, 숫자 쉼표 없이, 최대 20MB · 10000행 · 200열 / 엑셀 다운로드는 그대로 XENI
  - 화면 후처리 함수가 true 를 돌려주면 공통 안내(NM-INF-10020) 생략 (화면이 직접 안내)
 5. 공통 조회조건 배치 (libUtil.js gfn_searchLayout) : inputW 를 쓸 때 기간 칸은 지정 넓이 그대로 (균등 칸 넓이로 줄이지 않음)
 6. 화면수정요청 (COM13010M)
  - 요청내용 · 첨부파일을 탭으로 (첨부 탭 이름에 건수 표시)
  - 요청자 · 처리상태 : 읽기 전용 Edit, 담당자 칸 추가 (접수 상태면 지정 담당자, 없으면 업무담당자등록 기본 담당자 : 화면별 → 업무별, 목록 담당자 칸도 같은 기준)
  - 처리 영역(처리상태 ~ 확인의견)을 그룹박스 "처리 정보" 로 감쌈
  - 목록 정렬 : 상태(접수 > 처리중 > 완료 > 확인완료 > 반려) → 접수는 우선순위(높음 > 보통 > 낮음) → 요청일 (접수 · 처리중 · 완료 빠른 순, 확인완료 · 반려 최근 순)
 7. 새 알림 (Form_Top · SYS90040P)
  - 새 알림 팝업 반짝임 제거 → 상단 종 효과 : 빨간 종 + 빨간 물결이 천천히 퍼짐 (2초 주기, 그림 20장 img_TF_notiFx0 ~ 19.png)
  - 안 읽은 알림을 모두 읽을 때까지 계속 (종 아이콘만 눌러서는 꺼지지 않음, 알림을 눌러 읽거나 [모두 읽음] · 로그아웃하면 꺼짐)
  - 그림 20장을 화면 열 때 미리 받아 두고 한 장씩 보이기 · 숨기기 (로그인 직후 깜빡임 · 배지 옆 검은 점 해결), 건수 배지 높이 16 + 흰 테두리
  - 알림 목록 읽음 구분 : 안 읽음 = 연한 파랑 바탕 + 왼쪽 빨간 줄 + 굵은 제목, 읽음 = 흰 바탕 · 보통 글자 (회색 글자 사용 안 함)
  - img_TF_bell_R.png 는 사용 안 함 (삭제 가능)
 8. 상자형 탭 : bes_WF_css.xcss 에 tab_WF_box (선택 탭 흰 바탕 + 남색 #1F3F73 굵은 테두리 · 굵은 글자, 나머지 연회색) - 배치설정 스케줄 · 화면수정요청 요청내용/첨부파일
 9. 파일
  - 화면 : sys\SYS12010M.xfdl, sys\SYS13010M.xfdl, sys\SYS90040P.xfdl, com\COM10020M.xfdl, com\COM13010M.xfdl, besframebase\Form_Top.xfdl
  - 공통 : nexacrolib\component\besLib\libGrid.js · libUtil.js, _xcss_\bes_WF_css.xcss · bes_TF_css.xcss, _theme_\blue\bes_icon\img_TF_notiFx0 ~ 19.png
  - 서버 : erp.core.excel.web.ExcelController (신규), SYS12010MMapperSQL.xml, COM10020MController · COM10020MMapperSQL.xml, COM13010MMapperSQL.xml, BatchRunner
 10. DB (bsys, 해당 블록만 실행)
  - com\100.데이터 등록\코드유형 및 코드.sql [변경] 2026.12.11 (BATCH_TYPE_CD PROC 이름, HOLIDAY_TYPE_CD ANNUAL 종료 · 기존 연차 → 기타)
  - sys\100.데이터 등록\메시지 등록.sql [변경 · 추가] 2026.12.11 (NM-ALT-10310 문구, JM-ALT-10570) · [추가] 2026.12.11 휴무일등록 엑셀업로드 덮어쓰기 안내 (NM-INF-10050)
  - sys\100.데이터 등록\도움말 등록.sql [변경] 2026.12.11 (SYS12010M · COM10020M)

**☆ [2026-12-10 : dlwmsnw] 업무담당자등록(COM13020M) 알림 설정 업무별 변경, 전자결재 (결재양식 · 결재상신 · 결재함) 추가 **
 1. 업무담당자등록 (COM13020M) 화면
  - 맨 위 알림 설정 줄 제거 → 왼쪽 아래 업무별 알림 설정 칸 (왼쪽 위 업무를 고르면 그 업무 설정이 보임, 제목은 그리드처럼 칸 위)
    · 알림 시점 : 즉시 / 시간 지정 (시간 · 분 · 초, 처음 고르면 10분, 최대 23시간 59분 59초, 아니면 NM-ALT-10700)
    · 회사 휴무일 제외 : 체크하면 보낼 날이 작성자 회사 휴무일일 때 다음 근무일 09:00 에 보냄 (기존 : 보내지 않음)
  - 화면별 담당자는 받는 사람만 바뀜, 알림 시점 · 휴무일은 그 업무(화면ID 앞 세 글자) 설정을 따름
  - 화면별 담당자 마스터 · 디테일 : 왼쪽에서 고른 업무의 화면만 표시, [행추가] · 화면 선택 팝업(COM90010P 업무 고정 pBizFix)도 그 업무만
  - 저장 : 업무별(담당자 + 알림 설정) · 화면별 담당자 한 번에 (inConfig 제거)
 2. 서버 (COM13020MController · COM13020MMapperSQL.xml)
  - 업무별 조회 · 저장(merge)에 send_time_cd · send_time_val · holiday_skip_yn (행이 없으면 즉시 · 휴무일 제외)
  - 알림 개발용 static 함수
    · findNotiTarget(programId) : 받을 사람 + BIZ_CD · SEND_DELAY_SEC · HOLIDAY_SKIP_YN
    · selectNotiConfig(bizCd) : 업무 알림 설정
    · calcSendTime(programId, writerId, 등록시각) : 보낼 시각 (등록시각 + 알림 시점, 휴무일이면 다음 근무일 09:00, 최대 60일)
    · isHoliday(writerId, yyyymmdd) · isHolidayCorp(corpCd, 날짜) : 토 · 일 · 휴무일등록 휴무여부 Y
 3. DB (bsys 계정, 해당 블록만 실행)
  - bes-db\300.table\com\143.com_req_biz_handler.pdc 맨 아래 [변경] 2026.12.10
    · 컬럼 추가 send_time_cd (기본 IMM) · send_time_val · holiday_skip_yn (기본 Y), 기존 com_req_noti_config 설정을 업무마다 복사
  - bes-db\300.table\com\142.com_req_noti_config.pdc : 사용 안 함 (삭제 문은 주석, 확인 후 정리)
  - 도움말 등록.sql : [변경] 2026.12.10 업무담당자등록(COM13020M) 블록
 4. 문서
  - 기능설계서 [BES] COM13020M.업무담당자등록_20261210_v1.1.pptx (화면 디자인 · 입력 항목 · 버튼 · DB 오브젝트 · 추가 비즈니스 로직)
  - DB 오브젝트 목록 v1.9 (com_req_biz_handler 컬럼 추가, com_req_noti_config 사용 안 함)
 5. 결재양식 (COM14010M, 공통관리 > 전자결재 > 결재양식)
  - 결재 양식 파일(경조금신청서 등) 목록 · 내려받기 (더블클릭 또는 체크 후 [내려받기], 여러 개는 결재양식.zip)
    · 조회 : 업무(BIZ_CD) · 검색어(양식명 · 설명 · 파일명), 사용 중(USE_YN Y) 양식만
    · 결재선 : 칸 이름만 안내 (예 : 작성(본인) → 검토(팀장) → 검토(관리팀담당) → 승인(관리팀장)), 사람 지정 · 상신은 조직도 개발 후
  - 양식 파일은 DB 에 저장 (bcom.com_appr_form.file_data blob) → 공유 DB 라서 어느 PC 서버로 접속해도 내려받기 가능
    · 등록 · 교체 : 화면 업로드 없음, bes-db\300.table\com\100.데이터 등록\결재양식 등록.sql (파일 내용 hex, 양식 1개 = PL/SQL 블록 1개)
  - 서버 : COM14010MController (selectFormList · downloadForm), SQL COM14010MMapperSQL.xml (selectFormFile : BlobTypeHandler)
  - 메시지 : NM-ALT-10900 (내려받을 양식 없음), JM-ALT-10700 (양식 파일 없음)
  - DB · 데이터 (bsys 계정, 해당 블록만 실행)
    · bes-db\300.table\com\160.com_appr_form.pdc (신규 테이블 · 시노님)
    · 결재양식 등록.sql [추가] 2026.12.10 경조금신청서 블록 (스크립트 실행 F5)
    · 메뉴.sql [추가] 2026.12.10 (25000 전자결재 · 25010 결재양식) → 권한 등록.sql 2번 다시 실행 + commit → 다시 로그인
    · 메시지 등록 · 도움말 등록 sql [추가] · [신규] 2026.12.10 결재양식(COM14010M) 블록
  - 문서 : 기능설계서 [BES] COM14010M.결재양식_20261210_v1.0.pptx, DB 오브젝트 목록 v2.0, 프로그램 명세서 1.6, 메뉴 · 메시지 xlsx
 6. 전자결재 : 결재상신 (COM14020M) · 결재함 (COM14030M)
  - 결재상신 : 내 결재 문서 작성 · [임시저장] · [상신] · [회수] · [삭제]
    · 양식을 고르면 결재선 칸이 정해짐 (양식별 com_appr_form_line, 경조금신청서 : 작성 (본인) → 검토 (팀장) → 검토 (관리팀담당) → 승인 (관리팀장))
    · 결재자 : 1번 본인 자동, 2번부터 돋보기 → 사용자 선택 팝업 (COM90020P, 본인 · 중복 제외), 조직도 개발 후 자동 지정 예정
    · [양식 받기] 로 양식 파일을 받아 작성 → 첨부 (DB blob 저장, 결재자가 다른 PC 에서도 내려받기)
    · 상태 (APPR_STATUS_CD) : 임시저장 → 진행중 → 완료 / 반려, 회수 (아무도 승인 전), 반려 · 회수는 고쳐서 다시 상신
  - 결재함 : 결재할 문서 (지금 내 차례) · 결재한 문서 · 전체, 문서 보기 (내용 · 첨부 · 결재선), 의견 + [승인] · [반려] (반려 사유 필수)
    · 승인 → 다음 결재자 차례 (마지막이면 완료), 반려 → 작성자에게 돌아감
  - 서버 : COM14020MController (목록 · 상세 · 양식 결재선 · 저장 · 삭제 · 회수 · 첨부 올리기 · 내려받기), COM14030MController (결재함 · 승인 · 반려)
    · 저장 · 승인 SQL 모두 "본인 · 상태 · 지금 차례" 조건 (두 번 누르거나 그 사이 상태가 바뀌면 0건 → 안내)
  - 메시지 : NM-ALT-10910 ~ 10960, NM-CNF-10300 ~ 10330, JM-ALT-10710 ~ 10760 / 코드 : APPR_STATUS_CD · APPR_RESULT_CD
    · 처음 NM-ALT-10730 ~ 10800 · JM-ALT-10540 ~ 10600 으로 넣었다가 sdaeunn 번호와 겹쳐 결재양식 포함 NM-ALT-10900 ~ 10960 · JM-ALT-10700 ~ 10760 으로 변경
    · 예전 번호 행 삭제 : delete from sys_message where message_num in (NM-ALT-10760 · 10770 · 10790 · 10800, JM-ALT-10570 ~ 10600)
    · JM-ALT-10370 (화면수정요청 반려) 문구 변경 : NM-ALT-10510 과 같은 문구라 유니크 인덱스(유형 + 한글 문구)에 걸려 등록되지 않던 문제 (ORA-00001)
  - DB · 데이터 (bsys 계정, 순서대로 · 해당 블록만)
    · bes-db\300.table\com\161.com_appr_form_line → 162.com_appr_doc → 163.com_appr_line → 164.com_appr_file .pdc (신규, 162 먼저 : 외래키)
    · 코드유형 및 코드.sql [추가] 2026.12.10 전자결재 블록
    · 결재양식 등록.sql [추가] 2026.12.10 양식별 결재선 칸 블록
    · 메뉴.sql [추가] 2026.12.10 결재상신 · 결재함 (25020 · 25030) → 권한 등록.sql 2번 + commit → 다시 로그인
    · 메시지 등록 · 도움말 등록 sql 2026.12.10 전자결재 블록 (도움말은 결재양식 안내 문구도 바뀜 → 결재양식 블록 다시 실행)
  - 문서 : 기능설계서 COM14020M.결재상신 · COM14030M.결재함 v1.0, DB 오브젝트 목록 v2.1, 프로그램 명세서 1.7, 코드 · 메뉴 · 메시지 xlsx

**☆ [2026-12-10 : sdaeunn] 사업장등록(HRM11020M) 신규, 법인등록 상세 좌우 여백 정리 **
 1. 사업장등록 : 법인(hrm_corp) 아래 사업장 (본점 · 지점 · 공장 등)
  - 조회 : 법인(기본 로그인 사용자 회사, 전체 가능) · 사업장(코드 · 명) · 유효여부
  - 왼쪽 목록(법인 · 사업장코드 · 사업장명 · 본점) → 오른쪽 상세 (기본 정보 · 사업자 정보 · 연락처 · 4대보험 · 비고)
  - 법인 · 사업장코드는 신규에서만 입력, 사업장코드는 법인 안에서 유일
  - 본점은 법인당 1개 (화면 · 서버 확인 + DB unique 인덱스), 기존 본점을 N 으로 바꾸면서 새 본점 Y 를 한 번에 저장 가능
  - [법인정보 가져오기] : 법인의 사업자번호 · 대표자 · 설립일자(개업일자) · 전화 · 팩스 · 주소 · 세무서 · 지역 · 4대보험을 빈 칸에만 채움
  - 사업장이 있는 법인은 법인등록에서 삭제 불가 (외래키)
 2. 법인등록(HRM11010M) : 법인 상세 그룹박스 · 오른쪽 열 · 넓은 입력란을 오른쪽 기준으로 늘려 좌우 여백 같게, 왼쪽 열 입력란 180 → 210
 3. 파일
  - 화면 : hrm\HRM11020M.xfdl (신규), hrm\HRM11010M.xfdl
  - 서버 : erp.hrm.web.HRM11020MController, sqlmap\hrm\HRM11020MMapperSQL.xml (패턴 A)
 4. DB
  - 300.table\hrm\110.hrm_biz_place.pdc (system 으로 실행 : 테이블 · 권한 · 시노님), 100.hrm_corp.pdc 먼저
  - hrm\100.데이터 등록\사업장 등록.sql (테스트 데이터 BT1 본사 · 부산지점, BES 본사)
  - sys\100.데이터 등록\도움말 등록.sql 의 [신규] 2026.12.10 사업장등록 부분
  - 메뉴(HRM_ORG_10020 사업장등록)는 이미 등록되어 있음 → 권한등록에서 권한만 확인

**☆ [2026-12-10 : sdaeunn] 화면수정요청 : 관리자 담당자 변경, 요청자 확인 완료 · 재요청 **
 1. [담당자 변경] (관리자, 접수 · 처리중) : 출장 · 병가 등으로 그 요청만 다른 개발자에게
  - 개발자 선택 팝업 (COM90020P, 지금 담당자 제외) → 확인 (NM-CNF-10230) → 접수 · 지정 담당자 = 고른 개발자
    · 지정 담당자가 [담당하기] 를 눌러야 처리중 (지정된 접수 요청은 지정 담당자 · 관리자만 [담당하기])
  - 알림 : 새 담당자 [담당 지정], 바뀌기 전 담당자 [담당 변경], 관리자
  - 업무담당자등록(COM13020M) 기본 담당자는 그대로 (그 요청만 바뀜)
 2. 요청자 확인 (완료된 본인 요청, 관리자도 가능)
  - [확인 완료] → 확인완료(5), 확인의견(선택) · 확인일시 기록, 담당자 · 관리자 알림
  - [재요청] → 처리중(2) 같은 담당자, 확인의견에 사유 필수 (NM-ALT-10740), 담당자 · 관리자 알림 (주황)
  - 상세 아래 "확인의견" 칸 추가 (처리 영역 28px 위로), 상태 조회조건 · 코드 REQ_STATUS_CD 5 확인완료
  - 관리자 [다시 열기] 는 확인완료에서도 가능
 3. 파일
  - 화면 : COM13010M.xfdl, Form_Work.xfdl (홈 카드 확인완료 초록), Form_Top.xfdl · SYS90040P.xfdl (재요청 주황)
  - 서버 : COM13010MController (ASSIGN · CONFIRM · RETRY), COM13010MMapperSQL (confirm_content · confirm_date), NotiService · NTI10000MMapperSQL (알림구분 4개)
 4. DB (bsys)
  - 300.table\com\140.com_request.pdc 맨 아래 [변경] 2026.12.10 (컬럼 2개 추가)
  - com\100.데이터 등록\코드유형 및 코드.sql · sys\100.데이터 등록\메시지 등록.sql 의 2026.12.10 부분

**☆ [2026-12-10 : sdaeunn] 알림 : 화면수정요청이 오면 담당자에게 새 알림 팝업, 상단 종 아이콘 알림 목록 **
 1. 누구에게 · 언제
  - 새 요청 → 담당자 (업무담당자등록 COM13020M : 화면별 담당자 → 없으면 업무 담당자)
  - 담당 · 완료 → 요청자, 반려 → 요청자 · 개발 담당자, 다시 열기 → 지금 담당자 (없으면 위 담당자), 담당취소는 알림 없음
  - 관리자(프로파일 REQ_ADMIN_USER_LIST, 비어 있으면 ADMIN)에게는 모든 알림을 항상 같이 보냄 (담당자가 없어도)
  - 내가 한 일은 나에게 보내지 않음 (본인 요청을 본인이 담당하는 경우 등)
  - 항상 바로 보냄 (업무담당자등록 알림 시점 · 회사 휴무일 제외는 쓰지 않음, 휴무일 제외는 처리 기간 계산용)
  - 로그인 중이 아니면 다음 로그인 때 팝업
 2. 화면
  - 새 알림 팝업 (SYS90040P, 화면 가운데, 뜰 때 주황으로 3번 반짝) : 로그인하면 바로 · 로그인 중에는 NOTI_POLL_SEC(15초)마다 확인
    · 알림 누름 · [바로가기] → 읽음 + 화면수정요청(COM13010M) 열고 그 요청 선택, [확인] → 다시 팝업 안 함 (종 목록에는 남음)
  - 상단 종 아이콘 (로그아웃 버튼 오른쪽) + 안 읽은 건수 (빨간 원) → 알림 목록 (최근 NOTI_LIST_DAYS 30일, 50건)
    · 안 읽음 굵게 · 읽음 회색, 누르면 읽음 + 해당 화면, [모두 읽음]
  - 화면 메뉴 권한이 없으면 NM-ALT-10730 안내
 3. 서버
  - core\noti\NotiService.java (알림 기록, 보낼 일시는 DB 시각, 실패해도 요청 저장 · 처리에는 영향 없음)
  - core\noti\web\NTI10000MController.java : nti/NTI10000M/selectNotiNew · selectNotiList · updateNotiPopup · updateNotiRead.do (받는 사람 = 세션 사용자)
  - sqlmap\core\noti\NTI10000MMapperSQL.xml, COM13010MController (저장 · 처리 뒤 알림), SysLogAspect (selectNotiNew 반복 호출은 로그 제외)
  - 담당자 : COM13020MController.findNotiTarget 그대로 사용
 4. 화면 파일 : besframebase\Form_Top.xfdl (종 아이콘 · 알림 목록 · 확인 타이머), sys\SYS90040P.xfdl (신규), com\COM13010M.xfdl (fn_openRef),
              bes_TF_css.xcss (besTopNoti · besTopNotiBadge · besNotiGrid), bes_POP_css.xcss (sta_POP_notiFlash*), _theme_\blue\bes_icon\img_TF_bell.png (신규)
 5. DB (bsys)
  - 300.table\sys\180.sys_noti.pdc (신규, drop 줄 주석 → 전체 실행해도 데이터 안 지워짐)
  - 600.package\sys\100.sys_log_pkg-oracle.pkg 다시 컴파일 (로그 백업 배치가 NOTI_KEEP_DAYS 90일 지난 알림 삭제)
  - 100.데이터 등록 : 프로파일 등록.sql (NOTI_POLL_SEC 15 · NOTI_LIST_DAYS · NOTI_KEEP_DAYS) · 메시지 등록.sql (NM-ALT-10730) 의 2026.12.10 부분
 6. 각자 PC : Nexacro Studio 프로젝트 Refresh (sys\SYS90040P.xfdl 보이는지) → Generate, 톰캣 재시작, Ctrl+F5 후 다시 로그인 (프로파일은 로그인 때 읽음)

**☆ [2026-12-09 : sdaeunn] 실행 로그 (로그 상세 sys_log_detail) : 개발자가 PL/SQL · 자바에서 남긴 로그를 로그정보조회에서 확인 **
 1. 사용법 (호출 위치는 자동 : PL/SQL 패키지.프로시저:줄, 자바 클래스.메소드:줄)
  - PL/SQL (배치 프로시저 안)
    · bsys.sys_log_pkg.info_p('대상 조회', 'p_corp_cd=' || p_corp_cd || ', p_ym=' || p_ym);
    · bsys.sys_log_pkg.debug_p('1건 처리', 'emp_no=' || r.emp_no);   -- SYS_LOG_DETAIL_LEVEL = DEBUG 일 때만 저장
    · bsys.sys_log_pkg.warn_p('단가 없음 → 0 처리', 'item_cd=' || r.item_cd);
    · exception when others then bsys.sys_log_pkg.error_p('처리 실패'); raise;   -- 오류 메시지 · 오류 줄 자동
    · 저장은 autonomous : 배치가 rollback 되어도 실행 로그는 남음
    · PL/SQL Developer 에서 직접 테스트 : exec bsys.sys_log_pkg.start_log_p('프로그램ID', '설명'); → 실행 → exec bsys.sys_log_pkg.end_log_p;
      (start_log_p 없이 직접 실행하면 dbms_output 으로만 출력, 저장 안 함)
  - 자바 (화면 서비스 · 컨트롤러 · 자바 배치 Job 안)
    · LogDetail.info("대상 조회", LogDetail.kv("CORP_CD", sCorpCd, "YM", sYm));   → CORP_CD=1000, YM=202612
    · LogDetail.debug("1건 처리", rowMap);   LogDetail.warn("...", "ITEM_CD=" + s);   LogDetail.error("저장 실패", e);
    · 화면 요청은 그 요청 로그(sys_log 1건)에, 자바 배치 Job 은 그 실행 로그에 묶여 저장 (서버 콘솔에도 출력)
  - 배치 엔진은 호출 대상 · 매개변수 · 결과(건수 · 메시지 · 오류)를 자동 기록 → 프로시저 · Job 은 업무 로그만 남기면 됨
  - 비밀번호 · 개인정보 등 민감한 값은 남기지 않음
 2. 확인 : 로그정보조회(SYS12010M) 목록 [실행 로그] 칸에 줄 수 → 행 선택 → 아래 [실행 로그 (n)] 탭
 3. 레벨 : DEBUG < INFO < WARN < ERROR, 프로파일 SYS_LOG_DETAIL_LEVEL (기본 INFO) 이상만 저장 (1분 안에 반영)
 4. 백업 : 로그 백업 배치(SYS_LOG_BACKUP, 매일 02:10)가 SYS_LOG_BACKUP_DAYS 지난 실행 로그를 sys_log_detail_bak 으로 이동, SYS_LOG_BAK_DELETE_DAYS 지나면 삭제
 5. DB 반영 (bsys, 순서대로)
  - 300.table\sys\132.sys_log_detail.pdc · 133.sys_log_detail_bak.pdc : 새 테이블이라 처음 한 번만 전체 실행 (다시 실행하면 drop 으로 데이터 지워짐)
  - 600.package\sys\100.sys_log_pkg-oracle.pkg 컴파일
  - 100.데이터 등록 : 프로파일 등록.sql · 메시지 등록.sql · 도움말 등록.sql 의 2026.12.09 실행 로그 부분
 6. 파일
  - 자바 : core\log\LogDetail.java (신규), SysLogAspect, LOG10000MService(impl), core\batch\BatchRunner, job\SampleBatchJob (예시)
  - SQL : LOG10000MMapperSQL (로그ID 미리 받기 · insertDetail), BAT10000MMapperSQL (insertBatchLog LOG_ID), SYS12010MMapperSQL (DETAIL_CNT · selectLogDetailList)
  - 화면 : SYS12010M.xfdl (로그 상세 탭 [기본 정보] · [실행 로그]), SYS12010MController (selectLogDetailList.do)

**☆ [2026-12-09 : dlwmsnw] 업무구분코드(BIZ_CD) 추가, 글 사이 이미지 붙여넣기 편집기 (화면수정요청 · 공지사항), 화면수정요청 첨부파일, 업무담당자등록(COM13020M) **
 1. 업무구분코드 BIZ_CD (코드등록에 코드만 추가, 새 화면 없음)
  - 코드 : SYS 시스템관리 · COM 공통관리 · HRM 인사관리
    · 속성 : ATTR_CHR1 최상위 메뉴코드 (SYS_TOP · COM_TOP · HRM_TOP), ATTR_CHR2 소스 폴더 (sys · com · hrm), ATTR_CHR3 DB 계정 (bsys · bcom · bhrm)
    · 업무 추가 시 이 코드에 한 줄 추가, 이후 화면 · 콤보에서 업무 구분이 필요하면 이 코드 사용
 2. 이미지 붙여넣기 편집기 (공통)
  - 편집기 : src\main\webapp\editor\besEditor.html (넥사크로 WebBrowser 안에 띄움)
    · 캡처한 이미지 Ctrl+V · 끌어다 놓기 · [이미지] 버튼 → 서버 저장 후 글 사이에 이미지 표시
    · 글자는 서식 없이 붙여넣기 (다른 프로그램 서식 · 글꼴 안 따라옴), Ctrl+B · I · U 굵게 · 기울임 · 밑줄
    · 보기 모드 : 도구 막대 숨김, 이미지 누르면 새 창으로 크게 보기
  - 공통 함수 (libUtil.js) : gfn_editorInit · gfn_editorSetHtml · gfn_editorGetHtml · gfn_editorUploading · gfn_editorFocus
    · 화면 ↔ 편집기 연결 : window.besEditorHub (편집기가 스스로 등록 후 변경 알림, 0.3초 묶어서)
    · 이미지 올리는 중 저장 막음 (NM-ALT-10660), 크기 초과 NM-ALT-10640, 올리기 실패 NM-ALT-10650
  - 서버 : erp.core.editor.web.EditorController
    · core/editor/uploadImage.do : 로그인 · 확장자 · 이미지 형식 · 실제 파일 내용 · 크기 (프로파일 EDITOR_IMAGE_MAX_MB, 기본 10MB) 확인
      → 프로파일 EDITOR_IMAGE_PATH (기본 WEB-INF/import/editor) / yyyyMM / 임의값.확장자, 오류 JM-ALT-10470 · 10480
    · core/editor/image.do?f= : 로그인 사용자만 보기, 경로 형식 확인 (다른 폴더 접근 막음)
  - 저장 내용 HTML 정리 : erp.core.util.HtmlSanitizer (허용 태그 · 속성만 남김, 스크립트 · 외부 이미지 · 이벤트 속성 제거)
    · 예전 글자만 있는 내용은 줄바꿈 그대로 표시 (기존 데이터 변환 필요 없음)
  - 적용 화면
    · 화면수정요청 (COM13010M) 요청내용 : 요청을 고칠 수 없으면 읽기 전용
    · 공지사항등록 (SYS14010M) 내용, 공지사항 팝업 (SYS14010P) 본문 : 보기 모드 (이미지 표시)
 3. 화면수정요청 (COM13010M) 첨부파일 (공지사항 첨부와 같은 방식)
  - 화면 : 요청내용 아래 첨부파일 목록 (체크 · 파일명 · 크기 · 상태), [파일추가] · [파일삭제] · [내려받기]
    · 추가 · 삭제 : 요청을 고칠 수 있을 때만 (접수 상태 본인 요청 · 관리자), 내려받기 : 누구나
    · 형식 · 크기 : 프로파일 REQ_FILE_EXT · REQ_FILE_MAX_MB (기본 10MB), 목록에 첨부 건수 FILE_CNT
  - 저장 흐름 : saveRequest.do (요청 + 첨부 삭제 행) → saveRequestFile.do 로 추가 파일 한 개씩 올림 (신규 요청은 받은 REQ_ID), 실패 NM-ALT-10630
  - 내려받기 : checkRequestFile.do (서버 파일 확인, 없으면 NM-ALT-10520) → downloadRequestFile.do (1개 원본 · 여러 개 "제목_첨부.zip")
  - 서버 폴더 : 프로파일 REQ_FILE_PATH (기본 WEB-INF/import/com), 요청 삭제 시 첨부 행 · 서버 파일 함께 삭제
  - 서버 : COM13010MController (selectRequestFileList · saveRequestFile · checkRequestFile · downloadRequestFile), SQL COM13010MMapperSQL.xml
 4. DB · 데이터 (실행 순서)
  - system 계정 : bes-db\300.table\com\140.com_request.pdc 맨 아래 [변경] 2026.12.09 (req_content varchar2(4000) → clob)
               bes-db\300.table\com\141.com_request_file.pdc (신규 테이블 bcom.com_request_file, bsys 권한 · 시노님)
               bes-db\300.table\sys\160.sys_notice.pdc 맨 아래 [변경] 2026.12.09 (notice_content → clob)
    · clob 변경 : 새 컬럼 추가 → 값 복사 → 기존 컬럼 삭제 → 이름 변경 (기존 데이터 유지)
  - bsys 계정 : 코드유형 및 코드 · 메시지 등록 · 프로파일 등록 · 도움말 등록 sql 맨 아래 [추가] · [변경] 2026.12.09 부분만 실행
    · 메시지 : NM-ALT-10630 · 10640 · 10650 · 10660, JM-ALT-10470 · 10480
      (처음 10540 ~ 10570 · JM-ALT-10410 · 10420 으로 만들었으나 sdaeunn 휴무일등록(COM10020M)과 번호가 겹쳐 pull 병합 때 변경)
    · 프로파일 : REQ_FILE_PATH · REQ_FILE_MAX_MB · REQ_FILE_EXT, EDITOR_IMAGE_PATH · EDITOR_IMAGE_MAX_MB
  - 실행 후 : 넥사크로 Studio Generate → 톰캣 재시작 → 다시 로그인 (프로파일 · 메시지 다시 읽음)
 5. 문서
  - 엑셀 : 코드유형 & 코드 (1.5) · 메시지 등록 (2.0) · 프로파일 등록 (1.9), DB 오브젝트 목록 v1.7 (신규 파일), 프로그램 명세서 (1.5)
  - 기능설계서 (이전 버전 파일은 그대로 둠) : COM13010M.화면수정요청 v1.1, SYS14010M.공지사항등록 v1.2 (화면 시안 · 항목 · 버튼 · 오브젝트 · 로직)
 6. 공지 첨부 (공지사항등록 SYS14010M · 공지사항 팝업 SYS14010P)
  - 첨부 최대 크기 10 → 50MB : 프로파일 NOTICE_FILE_MAX_MB = 50 (상한 20 → 50), web.xml action 서블릿 multipart 파일 50MB · 요청 55MB
    · 운영 서버 nginx client_max_body_size 도 55M 이상으로 맞춰야 함
  - 첨부 안내 : 총 건수 · 파일 1개 최대 크기 (예 : 2건 · 파일 1개 50MB 이하), 추가 · 삭제 · 조회 때 건수 다시 표시
  - 공지사항 팝업 첨부 목록 머리줄 (No · 전체 선택 체크 · 파일명 · 크기), 머리 체크로 전체 선택 · 해제
  - 공지 테이블 복구 : 160.sys_notice.pdc 를 전체 실행하면 공지 · 시퀀스가 새로 만들어짐 → 이미 만든 경우 [변경] 부분만 실행
    · 복구 : flashback table sys_notice to before drop rename to sys_notice_bak → 데이터 옮김 → 첨부 FK · 시퀀스 다시 만듦
  - clob 조회 : sql-mapper-config.xml typeHandler (Object + CLOB → 문자열), 없으면 내용이 빈 값으로 보임
  - pdc 실행 계정 : 140 · 141 · 160 (-orcl) 을 bsys 기준으로 정리 (conn · grant 줄 주석), drop 줄 주석 → 파일 전체를 실행해도 데이터가 지워지지 않음
 7. 업무담당자등록 (COM13020M, 공통관리 > 요청관리) 신규 : 화면수정요청 알림을 받을 사람 · 보낼 시점
  - 맨 위 알림 설정 (bcom.com_req_noti_config, 알림종류 REQ 1행)
    · 알림 시점 : 화면은 즉시 / 시간 지정 (시간 · 분 · 초 한 번에 입력, 최대 23:59:59)
      저장은 공통코드 NOTI_TIME_CD (IMM 즉시 · HOUR 시간 · MIN 분 · SEC 초, attr_num1 초 환산) + 숫자 → 시간 지정은 SEC + 총 초
    · 회사 휴무일 : 체크하면 요청 작성자 회사 휴무일(휴무달력 com_holiday 휴무여부 Y · 토 · 일)에는 보내지 않음
      작성자 회사 = com_user_info_v.company_cd (로그인 세션 COMPANY_CD · 휴무일등록 COM10020M 과 같은 기준)
  - 왼쪽 업무별 담당자 (bcom.com_req_biz_handler) : 공통코드 BIZ_CD 업무 1건 = 개발자 1명, 기본 (담당자 없음)
  - 오른쪽 화면별 담당자 (bcom.com_req_pgm_handler) : 특정 화면만 다른 개발자 1명 (행추가 · 행삭제), 같은 화면 1번만, 그리드 너비 꽉 채움
  - Dataset useclientlayout : 담당자가 모두 비어 있으면 서버 결과에 컬럼이 빠져 저장이 안 되던 문제 (메뉴등록과 같은 처리)
  - 화면 · 담당자 선택 : 콤보 → 공통 팝업 (검색 조건, 화면이 많아져도 찾기 쉽게)
    · 화면 선택 팝업 COM90010P (com/COM90010P/selectProgramList.do) : 업무 · 검색어(화면ID · 화면명 · 메뉴 위치), 이미 등록된 화면 제외
    · 사용자 선택 팝업 COM90020P (com/COM90020P/selectUserList.do) : 검색어(사용자ID · 이름), 개발자만 · 뺄 사용자 · [담당자 없음]
    · 화면별 담당자 팝업은 그 업무 담당자를 빼고 보임, 행추가하면 바로 화면 선택 팝업
    · 화면수정요청(COM13010M) 화면 선택도 같은 화면 선택 팝업 ([⋯] 버튼)
    · 공통 함수 libUtil : gfn_openPopup (모달 팝업 열기) · gfn_popupValue (돌려받은 JSON 풀기)
  - 왼쪽 "화면별" 열 → "예외 화면" (그 업무에서 화면별 담당자를 따로 지정한 화면 수), 휴무일 체크 글자 "회사 휴무일 제외"
  - 메시지 : NM-ALT-10710 (팝업 선택할 행 없음) · 10720 (화면 먼저 선택)
  - 담당자 : 개발자(프로파일 REQ_DEV_USER_LIST)만 선택 · 서버 재확인 (JM-ALT-10500)
  - 알림 대상 : 화면별 담당자 → 없으면 업무(화면ID 앞 세 글자) 담당자 → 둘 다 없으면 보내지 않음
  - 알림 개발용 서버 함수 (COM13020MController static, 알림 발송은 별도 개발)
    · findNotiTarget(programId, commonService) : 받을 사람 (HANDLER_USER_ID · 이름 · 이메일 · PGM/BIZ)
    · selectNotiConfig(commonService) : 알림 설정 (SEND_DELAY_SEC 보내기까지 초, 0 즉시)
    · isHolidaySkip(userId, yyyymmdd, commonService) : 작성자 회사 기준으로 그날 건너뛸지 (회사가 없으면 토 · 일만)
    · isHolidaySkipCorp(corpCd, yyyymmdd, commonService) : 회사코드를 이미 알 때 (세션 getCompanyCd())
  - 서비스 : com/COM13020M/selectHandler.do · saveHandler.do (알림 설정 · 업무별 · 화면별 한 트랜잭션)
  - 메시지 : NM-ALT-10700, JM-ALT-10500 · 10510 · 10520 · 10530 (다른 작업과 겹치지 않게 10700 · 10500 부터)
  - 실행 순서 (bsys)
    · bes-db\300.table\com\142.com_req_noti_config · 143.com_req_biz_handler · 144.com_req_pgm_handler.pdc (파일 전체)
    · 코드유형 및 코드 · 메뉴 · 메시지 등록 · 도움말 등록 sql 맨 아래 [추가] · [신규] 2026.12.09 업무담당자등록 부분
    · 권한 등록.sql 2번 다시 실행 (시스템관리자 권한에 새 메뉴) → Studio Generate → 톰캣 재시작 → 다시 로그인
  - 문서 : 기능설계서 COM13020M v1.0 (신규), DB 오브젝트 목록 v1.8, 코드 · 메시지 · 메뉴 엑셀, 프로그램 명세서

**☆ [2026-12-08 : dlwmsnw] 공지 첨부 서버 파일 없음 안내, 화면수정요청(COM13010M) 개발 · 홈 화면 수정사항 요청 카드 연결, 기능설계서 · 리포트 가이드 정리 **
 1. 공지 첨부 내려받기 : 서버에 파일이 없으면 안내 메시지 (SYS14010P · SYS14010M)
  - 원인 : DB 는 공용(210.112.232.44), 첨부 파일은 각자 PC 의 WEB-INF\import 에 저장 → 다른 사람이 올린 공지 첨부는 내 서버(PC)에 파일이 없음
    · 운영(서버 1대)에서는 생기지 않음, 로컬 개발 환경에서만 발생
    · 기존 : FileDownTransfer 는 서버 오류 응답을 화면에 알려주지 않음 → 아무 반응 없음
  - 내려받기 전 확인 : checkNoticeFile.do (NOTICE_ID · FILE_SEQ 쉼표 구분) → 서버에 없는 파일 목록(outMissingFileList) 돌려줌
    · 없는 파일이 있으면 NM-ALT-10520 (파일명 최대 3개 + 외 n건), 모두 있으면 기존처럼 내려받기 (1개 원본 · 여러 개 zip)
    · downloadNoticeFile.do 도 파일이 없으면 404 text/plain 응답 (확인 없이 직접 호출한 경우 대비)
 2. 화면수정요청 (COM13010M) 신규 : 공통관리 > 요청관리 > 화면수정요청
  - 메뉴 : 24000 요청관리 (COM_REQ, 메시지관리 다음), 24010 화면수정요청 (COM_REQ_10010, com::COM13010M.xfdl, 조회 · 초기화 · 저장)
    · 요청관리 아래에 이후 다른 요청 화면(데이터 · 권한 등)을 추가할 수 있게 요청유형(REQ_TYPE_CD)으로 구분, 이 화면은 SCR(화면수정)
  - 화면 : 왼쪽 요청 목록 · 오른쪽 상세 (공지사항등록 배치)
    · 조회조건 : 검색어(제목 · 내용 · 화면), 상태(전체 · 미처리 · 접수 · 처리중 · 완료 · 반려), 요청범위(내 요청 · 내 담당 · 전체 요청)
    · 상세 : *화면(메뉴에 등록된 화면, 입력하면 검색) · 우선순위 · *제목 · *희망완료일 · *요청내용 / 처리상태 · 완료예정일 · 처리내용 · 담당자 · 완료일
    · 목록 : 희망완료일 칸 추가, 미처리인데 희망완료일이 지나면 붉은색
  - 역할 · 처리 흐름 (상태 · 담당자 · 완료일은 처리 버튼으로만 바뀜, 저장으로는 안 바뀜)
    · 요청자 : 누구나 등록 (희망완료일 = 언제까지, 필수), 본인 요청은 접수 상태일 때만 수정 · 삭제 (NM-ALT-10530)
    · 개발자 = 프로파일 REQ_DEV_USER_LIST (+ 관리자) : 접수 요청 [담당하기] → 처리중 · 담당자 = 나 · 담당일시 · 완료예정일(기본 희망완료일)
      담당 중 : 완료예정일 · 처리내용 저장, 개발 끝나면 [완료] (완료일), 그만두면 [담당취소] (접수로 되돌림)
    · 관리자 = 프로파일 REQ_ADMIN_USER_LIST : 모든 요청 수정 · 삭제, [반려] (처리내용에 사유 필수), 완료 · 반려 요청 [다시 열기]
    · 처리 버튼 전 다른 변경이 있으면 먼저 저장 (NM-ALT-10500), 확인 메시지 NM-CNF-10130 ~ 10170
    · 서버 : DB 상태 기준 권한 확인, 처리는 "처리 전 상태" 조건 update → 그 사이 다른 사람이 처리했으면 JM-ALT-10400
      저장은 권한 있는 항목만 반영 (요청 항목 / 처리 항목), 둘 다 없으면 JM-ALT-10380, 반려 사유 없음 JM-ALT-10370
  - 서버 : COM13010MController (selectRequestList.do · saveRequest.do · processRequest.do), SQL sqlmap\com\COM13010MMapperSQL.xml (updateProcess)
 3. 홈 화면 수정사항 요청 카드 (Form_Work · HOM10000M)
  - 카드 이름 : 화면 수정요청 현황 → 화면 수정사항 요청, 샘플 데이터 제거 후 실제 데이터 조회 (SECTION REQ)
  - 숫자 카드 : 미처리 건수 · 오늘 요청 · 전체, 목록 : 최근 10건 (미처리 먼저), 관리자 전체 · 그 외 내 요청
  - 더보기 · 목록 더블클릭 → 화면수정요청(COM13010M) 열기, 요청 없으면 "요청이 없습니다."
  - 카드 제목 띄어쓰기 (화면 수정사항 요청), 요청 목록에 마우스를 올리면 손가락 커서 (요청 없을 때는 기본 커서)
 4. DB · 데이터
  - 테이블 : bcom.com_request · 시퀀스 bcom.com_request_s (bes-db\300.table\com\140.com_request.pdc, -orcl), bsys 권한 · 시노님
    · 컬럼 : 희망완료일 due_date · 완료예정일 plan_date · 담당일시 take_date (이미 만든 경우 pdc 맨 아래 [변경] alter 만 실행)
  - 코드 : REQ_TYPE_CD (SCR 화면수정), REQ_STATUS_CD (1 접수 · 2 처리중 · 3 완료 · 4 반려), REQ_PRIORITY_CD (H 높음 · M 보통 · L 낮음)
  - 메시지 : NM-ALT-10520 (첨부 서버 파일 없음), NM-ALT-10500 · 10510 · 10530, NM-CNF-10130 ~ 10170, JM-ALT-10370 ~ 10400
  - 프로파일 : REQ_ADMIN_USER_LIST (관리자) · REQ_DEV_USER_LIST (개발자), 둘 다 init_yn Y, 도움말 : COM13010M
  - 엑셀 · 문서 : 메뉴 · 코드유형 & 코드 · 메시지 등록 · 프로파일 등록 xlsx, DB 오브젝트 목록 v1.6, 프로그램 명세서 (1.4), 기능설계서 [BES] COM13010M.화면수정요청_20261208_v1.0.pptx
 5. 문서 정리 (기능설계서 · 가이드)
  - 기능설계서 (bes-doc\120.기능 설계서, 이전 버전 파일은 그대로 둠)
    · SYS14010M.공지사항등록 v1.1 : 첨부 체크 · 여러 개 삭제 · 내려받기(zip), 첨부 5줄, 서버 파일 확인 (NM-ALT-10520), 화면 시안 교체
    · COM11030M.메뉴등록 v1.0 (신규) : 조회조건 · 항목 · 버튼 · 번호 규칙 · 폴더 메뉴 · 삭제 시 권한별 메뉴 삭제 (12/07 변경까지)
    · COM11010M.사용자등록 v1.1 : [출력] (리포트 COM11010R01), 엑셀다운로드 2개 시트, 휴대폰 마스크, 사용 중 권한만 (JM-ALT-10270)
    · COM13010M.화면수정요청 v1.0 (신규, 담당하기 · 완료 · 반려 흐름 · 화면 시안 반영)
  - 가이드 : bes-doc\110.설치 매뉴얼\300.리포트(재스퍼) 출력 v0.1 (신규)
    · 개요 · Jaspersoft Studio 7.1.1 다운로드 · 환경 설정 (글꼴 · 미리보기) · 처리 흐름 · 서버 설정 · 리포트 추가 방법 · 양식 규칙 · 테스트
    · 툴은 Jaspersoft Studio 7.1.1 하나만 설치 (서버 엔진은 pom.xml 로 자동), 6.x · iReport 사용 금지
  - JasperReports 7.0.3 → 7.1.1 (pom.xml jasperreports.version 한 줄, jasperreports-pdf · jdt 같이 변경), Studio 도 7.1.1 로 맞춤
    · 7.0 에서 만든 COM11010R01.jrxml 은 7.1 에서 그대로 사용, 팀원 모두 Studio 7.1.1 사용
  - 사용자목록 리포트(COM11010R01) : 첫 장 우측 상단 결재(서명)란 추가 (결재 · 담당 · 검토 · 승인, title 밴드), 제목 아래로 조회조건 · 출력자 이동
  - 리포트 양식 위치 : bes-ui 가 아니라 resources\report (서버가 읽는 파일, bes-ui 는 URL 로 노출됨, 빌드 시 클래스패스로 같이 패키징)
 6. 각자 PC 에서 작업할 목록
  - DB (공용 DB 라 한 사람만 실행) : system 으로 140.com_request.pdc → bsys 로 데이터 등록 sql 의 [추가] 2026.12.08 부분 실행 (코드유형 및 코드 · 메뉴 · 메시지 등록 · 프로파일 등록 · 도움말 등록)
    · 이미 com_request 를 만든 경우 : 140.com_request.pdc 맨 아래 [변경] 2026.12.08 alter 부분만 실행 (컬럼 3개 추가)
    · 메시지 등록 · 프로파일 등록 · 도움말 등록 : 화면수정요청 처리 흐름 부분 추가 → [추가] 2026.12.08 부분 다시 실행
    · 프로파일등록 화면에서 REQ_DEV_USER_LIST 에 개발자 ID 추가 (쉼표 구분)
    · 권한 : com\100.데이터 등록\권한 등록.sql 2번 다시 실행 (시스템관리자), 다른 권한은 권한등록 [신규 메뉴 가져오기] 후 저장
  - pom.xml (JasperReports 7.1.1) : Maven Update Project (Force Update) → Maven Dependencies 에 jasperreports-7.1.1 확인
  - Nexacro Studio : com 폴더에 COM13010M.xfdl 이 안 보이면 Add Existing 으로 추가 → Generate
  - 프로젝트 Refresh(F5), Tomcat 재시작, 브라우저 Ctrl+F5 후 다시 로그인 (메뉴 · 프로파일 · 메시지는 로그인 때 읽음)
  - 확인 : 홈 화면 수정사항 요청 카드 → 더보기, 요청 등록 · 수정 · 삭제 (일반 사용자 / ADMIN), 다른 사람이 올린 공지 첨부 내려받기 → 안내 메시지

**☆ [2026-12-08 : sdaeunn] 배치설정 · 배치이력조회 신규, 자바 배치 엔진 (오라클 로그 백업 Job → 배치 SYS_LOG_BACKUP) **
 1. 자바 배치 엔진 (erp.core.batch) 신규
  - 실행 방식 : 자바 배치 (톰캣 안 스케줄러), 오라클 배치와 비교 후 결정 → bes-doc\120.기능 설계서\[BES] SYS13010M.배치 실행 방식 비교_20261208_v1.0.pptx
  - BatchScheduler : 톰캣 시작 시 사용 중인 배치를 스케줄 등록, 배치설정 저장 · 삭제 시 바로 다시 등록 (톰캣 재시작 불필요)
    · 스레드 수 : 프로파일 BATCH_THREAD_CNT (3)
  - BatchSchedule : 주기 6종 (한 번만 · N분마다 · N시간마다 · 매일 · 매주 · 매월) 다음 실행 시각 직접 계산 (cron 미사용, 매월 31일은 없는 달 건너뜀)
  - BatchRunner : 실행 이력 sys_batch_run (실행중 R → 성공 S / 실패 F, 같은 배치 실행 중이면 건너뜀 K) + 로그정보조회 sys_log (로그구분 BATCH · 작업구분 EXECUTE)
    · PL/SQL : {call 대상(?,?,?)} 표준 형식 (p_param in varchar2, o_cnt out number, o_msg out varchar2) 이면 처리 건수 · 메시지 기록, 아니면 인자 없이 호출
    · 자바 : BatchJob 을 구현한 @Service("빈이름") (예시 job\SampleBatchJob : 파라미터 SLEEP_SEC · FAIL_YN)
    · 제한 시간 : 배치별 (기본 60분, 0 은 제한 없음), 넘으면 실패 / 놓친 실행 : 톰캣이 꺼진 동안 지난 실행은 재시작 후 1회 실행 또는 건너뛰기
    · 배치 · 잡 빈은 @Component 가 아니라 @Service (dispatcher-servlet 이 @Component 를 한 번 더 만들어 스케줄이 두 번 등록됨)
  - 여러 톰캣(개발자 PC 여러 대)이 같은 DB 를 쓸 때
    · 같은 배치 · 같은 회차는 한 톰캣에서만 실행 (실행 직전 sys_batch.last_run_date 를 먼저 바꾼 톰캣이 실행)
    · 톰캣 시작 시 정리 : 제한 시간 + 10분이 지난 실행중(R) 이력만 실패 처리 (다른 PC 에서 실행 중인 배치는 그대로)
  - 자동 실행 설정 : config\env\app-local · app-dev · app-prod.properties batch.enabled=true (개발자 PC 도 자동 실행)
    · 내 PC 만 끄기 : Tomcat VM arguments 에 -Dbatch.enabled=false (설정 파일보다 우선), 꺼져 있어도 [즉시 실행] 가능
    · 배치설정 화면 오른쪽 위에 "자동 실행 사용 중 / 꺼짐" 표시
    · ※ 자바 배치를 고치는 동안에는 내 PC 의 고치던 코드로 자동 실행될 수 있으므로 -Dbatch.enabled=false 로 끄고 작업
 2. 배치설정 (SYS13010M) 신규 : 시스템관리 > 배치 > 배치설정
  - 왼쪽 배치 목록 / 오른쪽 기본 정보 · 스케줄 · 다음 실행 3회 미리 보기 · 최근 실행 이력 5건 (시안 B : bes-doc\100.디자인 시안\170.배치설정)
  - 배치 목록 : 배치명 · 주기 · 결과(성공 · 실패 아이콘) · 사용(목록에서 바로 체크 · 해제)
    · 주기 짧게 표시 : 한 번만, 10분마다, 매일 02:10, 매주 평일 · 주말 · 월~수 · 월수금 09:00, 매월 1,15,말일 03:00 (전체는 풍선 도움말)
    · 가로 스크롤 없게 목록 폭 390 · 칸 합계 조정 (배치명 칸이 남는 폭을 채움)
  - 기본 정보 : 배치ID (영문 대문자 · 숫자 · _, 저장 후 변경 불가) · 배치명 · 실행유형 (PL/SQL · 자바) · 실행 대상 · 파라미터 (KEY=VALUE;KEY2=VALUE2) · 사용
  - 스케줄 : 주기를 고르면 필요한 칸만 입력 (간격 · 실행 시각 · 요일 · 일자), 시작 · 종료일시, 놓친 실행, 제한 시간
    · 신규 기본값 : PL/SQL · 매일 · 지금 시각 · 오늘 00:00 · 재시작 후 1회 · 60분 · 사용
    · 한 번만 : 시작일시에 1회 실행, 종료일시 입력 막음
  - 버튼 : 신규 · 저장 · 삭제 · 즉시 실행 (저장한 배치만 NM-ALT-10490, 확인 NM-CNF-10120, 3초 뒤 최근 실행 이력 새로고침 NM-ALT-10480)
  - 저장 시 서버 확인 : 배치ID 형식 · 중복, 주기별 필수값, 실행 대상 형식 JM-ALT-10290, 자바 배치 등록 여부 JM-ALT-10340, 그 외 JM-ALT-10360 / 실행 중 JM-ALT-10350
 3. 배치이력조회 (SYS13020M) 신규 : 시스템관리 > 배치 > 배치이력조회
  - 위 실행 이력 (7행) / 아래 실행 상세 (결과 메시지 · 파라미터 · 오류 메시지), 로그정보조회와 같은 구성
  - 조회조건 : 조회기간 (필수, 기본 최근 7일, 최대 31일 : 화면 NM-ALT-10010 · 10170 · 10180 + 서버 JM-ALT-10110) · 배치 · 실행구분 · 결과 · 실행자ID
  - 실행구분 스케줄 · 수동 · 놓친 실행, 결과 성공 · 실패 아이콘 (실행중 · 건너뜀은 글자), 삭제된 배치는 배치명 뒤 (삭제됨), 자동 실행의 실행자 BATCH
  - 엑셀다운로드 (메시지 포함), 배치ID 셀 더블클릭 복사
 4. 오라클 로그 백업 Job → 배치
  - 기존 오라클 스케줄러 Job SYS_LOG_BACKUP_JOB (매일 02:10) 삭제 → 배치 SYS_LOG_BACKUP 으로 등록 (같은 프로시저 · 같은 시각, 두 번 돌지 않게 Job 삭제)
  - sys_log_pkg.backup_log_p(p_param, o_cnt, o_msg) 추가 : 배치 표준 형식, 실행 이력 BATCH_RUN_KEEP_DAYS (90일) 지나면 삭제, 기존 호출(인자 없음)도 그대로 동작
  - 600.package\sys\100.sys_log_pkg-oracle.pkg : 마지막 / 뒤에는 아무것도 두지 않음 (PL/SQL Developer 가 다른 문장으로 실행해 ORA-00900)
 5. DB · 메시지 · 문서
  - 테이블 bsys.sys_batch · sys_batch_run (시퀀스 sys_batch_run_s) : 300.table\sys\170.sys_batch.pdc · 171.sys_batch_run.pdc (-orcl.pdc)
  - 배치 등록.sql 신규 (300.table\sys\100.데이터 등록) : 오라클 Job 삭제 · SYS_LOG_BACKUP 등록 · 배치설정 메뉴 버튼, 여러 번 실행 가능
  - 코드 : BATCH_TYPE_CD · BATCH_SCHEDULE_CD · BATCH_STATUS_CD · BATCH_RUN_TYPE_CD · BATCH_MISFIRE_CD / 프로파일 : BATCH_THREAD_CNT (3) · BATCH_RUN_KEEP_DAYS (90)
  - 메시지 : NM-ALT-10480 · 10490, NM-CNF-10120, JM-ALT-10290 · 10340 · 10350 · 10360 / 도움말 : SYS13010M · SYS13020M
  - 문서 : 기능 설계서 [BES] SYS13010M.배치설정 · SYS13020M.배치이력조회_20261208_v1.0.pptx 신규, 배치 실행 방식 비교 pptx
 6. 새 배치 추가 방법
  - PL/SQL : 표준 형식 프로시저 작성 (p_param in varchar2, o_cnt out number, o_msg out varchar2) → 배치설정에서 실행 대상 스키마.패키지.프로시저 등록
  - 자바 : erp.core.batch.BatchJob 구현 + @Service("빈이름"), execute(Map 파라미터) 에서 BatchResult.of(처리 건수, 메시지) 반환 → 실행 대상에 빈 이름 등록
  - 등록 후 [즉시 실행] 으로 확인, 결과는 최근 실행 이력 · 배치이력조회 · 로그정보조회(로그구분 배치)

**☆ [2026-12-07 : dlwmsnw] 리포트(재스퍼) 출력 공통 적용 · 사용자등록 [출력], 공지사항 팝업 · 공지사항등록 수정 (첨부 체크 · 여러 개 내려받기 zip) **
 1. 리포트(재스퍼) 출력 공통 (PoC : 사용자등록 [출력])
  - 라이브러리 (pom.xml) : JasperReports 7.0.3 · jasperreports-pdf (OpenPDF) · jasperreports-jdt, commons-logging 제외 (spring-jcl 사용)
    · 두드림 문서의 6.11.0 + itext 2.1.7 은 사용하지 않음 (보안 점검 · Java 17)
  - 서버 공통 (erp.core.report)
    · ReportRegistry : 출력 가능한 리포트 목록 (리포트ID · 양식 · 제목 · 조회 SQL · 조회조건 이름), 등록 안 된 ID 는 출력 불가
    · ReportService : 양식(jrxml) 컴파일 · 캐시 (local 은 매번 다시 읽음) → 업무 Mapper SQL 조회 → 채우기 → PDF · XLSX
    · 양식에 SQL · DB 접속정보 없음 (MyBatis 결과를 넘김, 필드명 = SQL 컬럼명 대문자), 공통 파라미터 P_TITLE · P_PRINT_USER · P_PRINT_DATE + 조회조건
    · ReportController (core/report/print.do) : REPORT_ID · OUT_TYPE(PDF · XLSX) · DOWN_YN + 조회조건, 서버에 파일 저장 없이 응답에 바로 씀, 오류는 HTML 안내 (local 만 상세)
  - 글꼴 : 나눔고딕 (OFL) resources\report\fonts (fonts.xml · jasperreports_extension.properties), PDF 에 글꼴 포함
    · jasperreports.properties : 기본 글꼴 NanumGothic, Identity-H (jar 재압축 안 함)
  - 넥사크로 공통 (libUtil.js) : gfn_report(리포트ID, 조회조건(객체 · Dataset), { type : "PDF" | "XLSX", down : true | false })
    · 미리보기 : 새 브라우저 창 (브라우저 PDF 뷰어로 보기 · 인쇄), 내려받기 : FileDownTransfer, 클릭 이벤트에서 바로 호출 (콜백 안에서 부르면 팝업 차단)
  - 사용자등록 (COM11010M) : [출력] 버튼 → 사용자 목록 PDF (COM11010R01, resources\report\com\COM11010R01.jrxml, A4 가로)
  - .gitignore : *.jasper 제외 (양식은 jrxml 만 관리)
  - 리포트 추가 방법
    · 양식 : Jaspersoft Studio 7.x 로 resources\report\{업무}\{프로그램ID}R{순번}.jrxml 작성 (글꼴 NanumGothic, 필드명 대문자)
    · 등록 : ReportRegistry static 블록에 한 줄, 화면 : this.gfn_report("리포트ID", this.ds_search);
 2. 공지사항 팝업 (SYS14010P) : 시안 A 적용
  - 공지 목록 : 제목 왼쪽 No 칸 (위에서부터 큰 번호), 필독 제목 빨간색 (cssclass cellMust)
    · 셀 color 수식은 공통 그리드 CSS 글자색에 가려져 적용되지 않음 → cssclass 방식 사용
  - 본문 : 도움말 팝업 주의 사항 박스와 같은 모양 (연한 주황 배경 · 왼쪽 주황 선, 13px/1.65) → bes_POP_css.xcss txa_POP_notice
  - 첨부파일 : 5줄 표시 (높이 76 → 122, 본문 높이 그만큼 축소), No · 체크 · 파일명 · 크기, 체크한 파일 [내려받기] 한 번에 (체크 없으면 선택한 파일)
  - 시안 : bes-doc\100.디자인 시안\160.공지사항 팝업 ([확정] 시안 A, 시안 B)
 3. 공지사항등록 (SYS14010M)
  - 첨부 체크 칸 + 헤더 전체 체크 (gfn_gridCheckAll) : 체크한 파일 [파일삭제] · [내려받기] 한 번에 (체크 없으면 선택한 파일)
    · 저장하지 않은 파일이 섞여 있으면 내려받지 않음 (NM-ALT-10450)
  - 첨부 목록 5줄 표시 (높이 98 → 146, 내용 칸 그만큼 축소), 첨부 버튼 넓이 72 → 90
  - 첨부 그리드 오른쪽 빈 칸 제거 : 파일명이 남는 폭까지 늘어남 (gfn_gridFitCol 이 this.grd_file 을 못 찾던 문제 → div_edit.form.grd_file)
  - 공지 목록 넓이 500 → 486 : No ~ 첨부 칸 합계 484 + 테두리 2, 첨부 칸 오른쪽 끝에서 잘림 (상태 칸은 가로 스크롤)
 4. 서버 · SQL (공지사항)
  - SYS14010P.downloadNoticeFile.do : FILE_SEQ 쉼표 구분 여러 개 → zip 1개 (공지제목_첨부.zip, 같은 이름은 이름(2).확장자), 1개면 원래 파일 그대로
    · 하나라도 없는 파일이 있으면 전체 거부 (JM-ALT-10320), 서버에 zip 파일을 만들지 않고 응답에 바로 씀
  - SQL : selectNoticeTitle 추가, 첨부 목록 조회에 CHK('N') 컬럼 추가 (SYS14010P · SYS14010M)
  - 공통 CSS : bes_POP_css.xcss txa_POP_notice, bes_WF_css.xcss cellMust
 5. 각자 PC 에서 작업할 목록
  - pull 후 Maven Update Project (Force Update) → Maven Dependencies 에 jasperreports-7.0.3 · jasperreports-pdf · openpdf 확인
  - Tomcat VM arguments 끝에 -Dfile.encoding=UTF-8 (없으면 추가, 윈도우 Java 17 기본 MS949), 리눅스 서버 CATALINA_OPTS 에 -Djava.awt.headless=true -Dfile.encoding=UTF-8
  - 프로젝트 Refresh(F5), Studio Generate, Tomcat 재시작, 브라우저 Ctrl+F5 후 로그인 (DB · 메시지 변경 없음)
  - 확인 : 사용자등록 [출력] PDF, 홈 공지 팝업 (No · 필독 빨간색 · 본문 박스 · 첨부 5줄 · 체크 내려받기), 공지사항등록 (첨부 체크 · 여러 개 삭제 후 저장 · zip 내려받기)

**☆ [2026-12-07 : sdaeunn] 사용자등록 · 프로파일등록 · 권한등록 · 메뉴등록 수정 (휴대폰 마스크 · 초기 비밀번호 암호화, 신규 메뉴 가져오기, 메뉴 삭제 시 권한 반영) **
 1. 사용자등록 (COM11010M)
  - 휴대폰번호 마스크 입력 (###-####-####, maskedittype string), 입력 가운데 정렬 : bes_WF_css.xcss cellEditCenter 추가 (셀 cssclass 에 넣으면 마스크 입력 가운데)
    · 테마 기본 cellmaskedit 가 오른쪽 정렬(숫자용)이라 셀 textAlign 이 적용되지 않음
  - 형식 확인 : 이메일 · 휴대폰번호(01 로 시작 11자리), 화면 NM-ALT-10230 · NM-ALT-10280 + 서버 JM-ALT-10280
  - 휴대폰번호 DB 는 000-0000-0000 형식으로 저장, 화면에는 숫자만 조회, 엑셀다운로드는 MOBILE_NUMBER_DISP (000-0000-0000)
  - 신규 사용자 · 비밀번호 초기화 : 프로파일 USER_INIT_PASSWORD 값 사용 (암호화 값이면 그대로, 예전 평문이면 암호화)
 2. 프로파일등록 (SYS11010M) · PasswordHasher
  - USER_INIT_PASSWORD 는 저장 시 비밀번호 정책 확인(JM-ALT-10130 · 10160) 후 암호화(PBKDF2-SHA256)하여 저장, 목록에는 암호화된 값만 표시
    · 값 변경 : 프로파일값 칸에 새 비밀번호(평문) 입력 후 저장, 원래 값은 볼 수 없음
  - PasswordHasher.isEncoded() 추가 (암호화된 저장 문자열인지 확인)
  - profile_value varchar2(1000) · 암호화 값 118자 → 테이블 변경 없음
  - 프로파일 등록.sql : USER_INIT_PASSWORD 초기값을 Test1234! 암호화 값으로, 기존 평문 변환 update ([변경] 2026.12.07)
 3. 권한등록 (COM11020M)
  - 권한 목록 권한ID 컬럼 숨김 (셀 더블클릭 복사는 권한명)
  - 메뉴 목록 : 권한에 등록된 메뉴(com_auth_menu)만 표시 (+ 상위 폴더)
    · 권한 저장(insertAuth) 시 그때 있는 전체 화면 메뉴를 기본값으로 함께 등록
    · 기본값 : 메뉴등록에서 체크한 버튼 모두 체크 + 사용 Y, 시스템관리(SYS_TOP 아래) 메뉴는 모두 N
    · 사용 해제한 메뉴도 삭제하지 않고 사용 N 으로 저장 (목록 유지, 로그인 메뉴에는 안 보임), 엑셀업로드 사용 N 도 같음
  - [신규 메뉴 가져오기] : 메뉴등록에서 나중에 추가한 메뉴만 기본값으로 목록에 추가 (NEW_YN), 저장해야 반영 (NM-ALT-10390 · 10460 · 10470)
    · 가져온 행은 setRowType 으로 변경 행 표시 (updatecontrol false 일 때만 적용됨 → 감싸서 처리)
  - [초기화] : 메뉴 목록 사용 · 버튼 체크를 기본값으로 (NM-CNF-10100)
  - 권한 등록.sql 4번 : 기존 권한에 없는 화면 메뉴를 사용 N 으로 등록 (지금 화면 그대로 유지, 한 번만 실행)
 4. 메뉴등록 (COM11030M)
  - 행추가 : 선택한 행 바로 아래에 추가 (상위메뉴코드 · 레벨 · 순서+1 은 선택 행 기준)
  - 레벨 1 · 2(폴더) : 사용만 체크, 버튼 체크박스 숨김 (레벨 변경 시 버튼 자동 변경, 서버도 버튼 N 저장)
  - 행삭제 : 저장된 메뉴는 확인 (NM-CNF-10110), 저장 시 권한별 메뉴(com_auth_menu)도 함께 삭제
 5. 메시지 · 도움말
  - 추가 : JM-ALT-10280, NM-ALT-10390 · 10460 · 10470, NM-CNF-10100 · 10110 (NM-ALT-10400 ~ 10450 은 공지사항 사용 중이라 10460 부터)
  - 도움말 : 사용자등록 · 프로파일등록 · 권한등록 · 메뉴등록

**☆ [2026-12-04 : sdaeunn] 권한등록 · 사용자등록 수정 (엑셀 전체 다운로드 · 권한 엑셀업로드, 조회조건 입력칸 넓이, 비밀번호 설정 삭제) **
 1. 권한등록 (COM11020M)
  - 조회조건 입력칸 넓이 고정 : 권한 160, 사용여부 100 (사용자등록과 같음)
  - 엑셀다운로드 : 조회한 권한 전체를 시트 2개로 (권한목록 · 메뉴목록), 메뉴 목록 옆 엑셀다운로드 버튼 삭제
    · 메뉴목록 시트 : 권한명 · 메뉴 경로 · 프로그램ID · 사용 · 버튼 9개 (메뉴등록에서 쓰지 않는 버튼은 빈 칸), 서버 selectExcelList.do
  - 엑셀업로드 : 권한목록 · 메뉴목록 시트 2개를 한 번에 읽어 확인(NM-CNF-10090) 후 저장 (uploadAuth.do, 한 트랜잭션)
    · 권한명으로 연결 : 같은 권한명은 덮어쓰기, 없으면 새로 등록 / 메뉴는 프로그램ID 로 연결, 사용 N 이면 삭제
    · 확인 : 필수 NM-ALT-10070, 권한명 중복 NM-ALT-10120 · JM-ALT-10250, 없는 권한명 JM-ALT-10230, 없는 프로그램ID JM-ALT-10240
    · 엑셀다운로드한 파일을 양식으로 사용 (시트 이름 · 1행 제목 그대로)
  - 메뉴 목록 제목 옆 선택 권한 표시([권한ID] 권한명) 삭제 (신규 권한 안내 NM-ALT-10330 만 표시)
  - [엑셀업로드] 버튼 아래 메뉴 : 엑셀 템플릿 다운로드 · 엑셀 업로드 (PopupMenu)
    · 템플릿 : src\main\webapp\template\권한등록_템플릿.xlsx (권한목록 · 메뉴목록 샘플 노란 바탕 + 작성방법 시트), 권한명 [샘플] 줄은 업로드 제외
    · 다운로드 : FileDownTransfer 를 스크립트에서 생성 (TypeDefinition 미등록이라 xfdl Objects 에 두면 화면이 열리지 않음)
    · 메뉴목록 사용 · 버튼 빈칸은 N (사용 N 이면 그 권한에서 메뉴 삭제), 권한명 · 프로그램ID 가 빈 줄은 제외
  - 엑셀업로드 시트 읽기 : XENI 는 파일 올리기만, 시트 내용은 서버 POI 로 시트 이름으로 읽음 (readExcelSheet.do)
    · XENI getsheetdata 가 두 번째 시트를 첫 시트 줄 수만큼만 읽는 문제 (권한 1줄이면 메뉴도 1줄)
  - 엑셀에서 지운 칸(사용여부 · 비고 · 사용 · 버튼)은 기존 값 유지, 칸 순서 무관, 모르는 칸은 무시
 2. 사용자등록 (COM11010M)
  - [비밀번호 설정] 버튼 · 팝업(COM11010P) · 서버 setPassword.do 삭제 (비밀번호는 [비밀번호 초기화] → 초기 비밀번호, 이후 마이페이지에서 변경)
  - 엑셀다운로드 : 조회한 사용자 전체를 시트 2개로 (사용자목록 · 사용자권한), 서버 selectExcelList.do
  - 조회조건 입력칸 넓이 고정 : 사용자 · 권한 160, 사용여부 100, 권한 목록 옆 선택 사용자 표시 삭제
  - 권한 콤보에 사용 중인 권한만 표시 (권한등록 사용여부 N 제외, 이미 지정된 미사용 권한은 "(미사용)" 표시만), 서버 확인 JM-ALT-10270
 3. 공통 (libUtil.gfn_searchLayout)
  - objOpt.inputW 추가 : 입력칸 넓이 고정 (숫자 또는 항목별 배열), 칸이 왼쪽부터 붙어서 배치, 생략 시 기존과 같음
    · 예 : this.gfn_searchLayout(this.div_search, [["sta_user_txt", "edt_user_txt"], ["sta_use_yn", "cbo_use_yn"]], { inputW : [160, 100] });
 4. 메시지 · 도움말
  - 추가 : NM-CNF-10090, JM-ALT-10230 ~ 10270, NM-ALT-10370 (엑셀 시트 없음, 비밀번호 설정 메시지를 지운 번호 다시 사용) / 삭제 : NM-ALT-10380
  - 도움말 : 권한등록 · 사용자등록 엑셀 문구

**※ [2026-12-04] 서버(회사 PC)에서 작업할 목록 (sdaeunn 권한등록 · 사용자등록 수정)**
 1. 데이터베이스 (bsys) : 메시지 등록.sql 맨 아래 [삭제] 2026.12.04 · [추가] 2026.12.04 부분, 도움말 등록.sql 권한등록(COM11020M) · 사용자등록(COM11010M) 부분 실행 후 commit
 2. 이클립스 : bes-ui\com\COM11010P.xfdl · webapp\template\COM11020M_template.xlsx 삭제, 프로젝트 Refresh (webapp\template 폴더 추가)
 3. Studio Generate, Tomcat 재시작 (Controller · Mapper 변경), 브라우저 F5 후 로그인

**☆ [2026-12-04 : dlwmsnw] 공지사항 신규 (공지사항등록 · 공지사항 팝업 · 첨부파일), 홈 공지사항 카드 실제 데이터, 로그인 팝업 공지 **
 1. 공지사항등록 (SYS14010M) 신규 : 시스템관리 > 공지사항 > 공지사항등록
  - 왼쪽 공지 목록 (제목 · 게시시작 · 게시종료 · 필독 · 팝업 · 첨부 · 상태), 오른쪽 상세 (제목 · 게시기간 · 필독 · 로그인 팝업 · 사용 · 내용 · 첨부파일) : 법인등록 배치
  - 조회조건 : 검색어(제목 · 내용) · 게시상태(게시중 · 게시예정 · 게시종료 · 미사용, 오늘 기준) · 사용여부, 표준 배치 (gfn_searchLayout)
  - 버튼 : 미리보기 · 신규 · 저장 · 삭제, 첨부 : 파일추가 · 파일삭제 · 내려받기 (더블클릭 가능)
  - 공지ID : 시퀀스 sys_notice_s (신규 공지는 CLIENT_KEY 로 저장 후 ID 돌려받음 → outSaveNotice)
  - 첨부파일 : [파일추가] 는 목록에만 추가 → [저장] 때 공지 저장 후 한 개씩 올림 (FileUpTransfer → saveNoticeFile.do), 실패하면 NM-ALT-10420
    · [파일삭제] 는 목록에서 빼고 [저장] 때 DB 행 · 서버 파일 삭제, 공지 삭제 시 첨부 행은 외래키 cascade · 서버 파일은 저장 후 삭제
    · 크기 · 형식 : 프로파일 NOTICE_FILE_MAX_MB (기본 10) · NOTICE_FILE_EXT (화면 · 서버 둘 다 확인), 저장 폴더 NOTICE_FILE_PATH (기본 웹 루트\WEB-INF\import\sys, 상대 경로는 웹 루트 기준)
    · 서버 파일 : 저장 폴더\yyyyMM\임의값 (확장자 없음, 올린 이름은 DB), 저장 폴더 밖 경로 거부 (erp.core.util.UploadFileStore)
  - 첨부 변경 후 다른 공지 선택 · 신규 · 조회 시 확인 (NM-CNF-10060 · NM-CNF-10020)
 2. 공지사항 팝업 (SYS14010P) 신규
  - 게시 중 공지 (사용 Y · 오늘이 게시 기간 안, 필독 먼저) : 왼쪽 목록 · 오른쪽 제목 · 게시기간 · 내용 · 첨부 내려받기, 1건이면 내용만 넓게
  - 호출 : 홈 공지사항 카드 제목 클릭 · 더보기, 로그인 팝업 공지, 공지사항등록 미리보기 (게시 기간 · 사용여부와 관계없이 1건)
  - 내려받기 : downloadNoticeFile.do (로그인 사용자, 올린 파일 이름 UTF-8)
 3. 홈 (Form_Work) · 로그인 (SYS10000M)
  - 공지사항 카드 : 예시 데이터 → 게시 중 공지 10건 (HOM10000M.selectNoticeList, SECTION NOTICE · 새로고침), 필독 태그 · 첨부 건수, 없으면 "게시 중인 공지사항이 없습니다."
  - 로그인 팝업 공지 : 로그인 직후 SYS10000M.fn_goMain → Form_Work.fn_openLoginNotice (HOM10000M.selectPopupNoticeList, SECTION POPUP)
    · [오늘 하루 보지 않기] 체크 후 닫으면 그날은 다시 띄우지 않음 (브라우저 저장값 BES_NOTICE_HIDE_{사용자ID} = yyyyMMdd:공지ID, 브라우저별)
 4. 서버 설정 (파일 올리기 multipart)
  - web.xml : action 서블릿 multipart-config (파일 20MB · 요청 25MB, nginx client_max_body_size 20M 과 맞춤)
  - dispatcher-servlet.xml : multipartResolver (StandardServletMultipartResolver), multipart 가 아닌 넥사크로 요청에는 영향 없음
 5. DB · 메시지 · 문서
  - 테이블 bsys.sys_notice (시퀀스 sys_notice_s) · sys_notice_file (300.table\sys\160.sys_notice.pdc · 161.sys_notice_file.pdc, -orcl.pdc)
  - 메뉴 : 14000 공지사항 · 14010 공지사항등록 (메뉴.sql · 메뉴.xlsx), 도움말 · 템플릿 메뉴 순서 +20
  - 메시지 : NM-ALT-10400 ~ 10450, JM-ALT-10300 ~ 10330, JM-ERR-10180 / 도움말 : SYS14010M / 프로파일 : NOTICE_FILE_PATH · NOTICE_FILE_MAX_MB · NOTICE_FILE_EXT
  - 문서 : 기능 설계서 [BES] SYS14010M.공지사항등록_20261204_v1.0.pptx 신규, 프로그램 명세서 1.3, DB 오브젝트 목록 v1.5
 6. 수정 (테스트 후)
  - 첨부가 올라가지 않던 문제 : 조회하면 ds_file · ds_notice 컬럼이 서버 결과로 바뀌어 화면 전용 컬럼(VKEY · CLIENT_KEY)이 사라짐 → 파일추가 · 신규 때 없으면 다시 추가
  - 첨부 올리기 결과 확인 : HTTP 200 이어도 ErrorCode < 0 이면 실패로 안내 (NM-ALT-10420), 공지ID 를 못 받은 경우도 실패 안내 (조용히 사라지지 않게)
  - 첨부 저장 폴더 : Tomcat 폴더(이클립스 tmp0)\bes-upload\notice → 웹 루트\WEB-INF\import\sys\yyyyMM (브라우저로 직접 열 수 없음, .gitignore 로 Git 제외)
    · 폴더 규칙 : WEB-INF\import\{업무 약어 sys · com · hrm}\{년월 yyyyMM}\{임의값}, 다른 업무 첨부도 같은 규칙
    · UploadFileStore.baseDir : 상대 경로 기준을 웹 루트로 (SYS14010M · SYS14010P 컨트롤러 ServletContext), 웹 루트를 모르면 Tomcat 폴더
    · ※ 운영 서버는 WAR 재배포 시 WEB-INF 아래가 지워질 수 있으므로 프로파일 NOTICE_FILE_PATH 를 절대 경로(백업 대상 폴더)로 지정
  - pdc : bsys 계정으로 실행 가능하게 conn 줄 주석 처리

**※ [2026-12-04] 서버(회사 PC)에서 작업할 목록 (dlwmsnw 공지사항)**
 1. 데이터베이스 (순서 지킴)
  - bsys (system 계정 없어도 됨) : 300.table\sys\160.sys_notice.pdc → 161.sys_notice_file.pdc (시퀀스 · 테이블 생성, 처음 실행 시 drop 오류는 무시)
  - bsys : 메시지 등록.sql · 도움말 등록.sql · 프로파일 등록.sql 맨 아래 2026.12.04 부분 실행 후 commit
  - bsys : 300.table\com\100.데이터 등록\메뉴.sql 의 14000 · 14010 merge + 맨 아래 2026.12.04 순서 보정 update 실행 후 commit
  - bsys : 300.table\com\100.데이터 등록\권한 등록.sql 다시 실행 (시스템관리자 권한에 공지사항등록 메뉴 추가)
  - 이미 프로파일을 넣은 PC : 프로파일 등록.sql 의 NOTICE_FILE_PATH update (bes-upload/notice → WEB-INF/import/sys) 실행 후 commit
    · 그 전에 올린 첨부는 Tomcat 폴더\bes-upload\notice\yyyyMM 폴더를 webapp\WEB-INF\import\sys 아래로 옮기면 그대로 내려받기 가능
 2. 이클립스 · 넥사크로
  - 프로젝트 Refresh(F5) 후 빌드, Tomcat 재시작 (web.xml · dispatcher-servlet.xml 변경)
  - 넥사크로 Studio 에 sys\SYS14010M · SYS14010P 가 보이는지 확인 (안 보이면 Add Existing), Generate, 브라우저 F5 후 다시 로그인
  - 확인 : 공지 등록 · 첨부 올리기 · 내려받기 · 삭제, 홈 공지사항 카드, 로그인 팝업 · 오늘 하루 보지 않기
  - 운영 서버 : 프로파일 NOTICE_FILE_PATH 를 백업되는 폴더(절대 경로)로 지정 (Tomcat 실행 계정에 쓰기 권한, WAR 재배포 시 WEB-INF 아래는 지워질 수 있음)

**☆ [2026-12-03 : sdaeunn] 권한등록 · 사용자등록 신규, 로그인 메뉴 사용자 권한 적용, 비밀번호 설정 팝업 **
 1. 권한등록 (COM11020M) 신규
  - 위 : 권한 목록 (권한ID 자동 번호 com_auth_s, 권한명 · 약칭 · 사용여부 · 비고), 아래 : 선택한 권한의 전체 메뉴 트리 + 사용 · 버튼 9개 체크
  - 사용 체크 시 메뉴등록에서 사용하는 버튼 함께 체크, 해제 시 모두 해제, 버튼 체크 시 사용도 체크
  - 메뉴등록에서 사용하지 않는 버튼 · 폴더 메뉴는 체크 없음 (로그인 시 상위 폴더 자동 표시)
  - 신규 권한은 저장 후 메뉴 지정 (NM-ALT-10330), 권한 삭제 시 권한별 메뉴(com_auth_menu)도 삭제
  - 메뉴 저장 : MERGE (사용 Y → 등록 · 수정, 사용 N → 삭제), 권한 · 메뉴 한 트랜잭션 (saveAll "Auth", "AuthMenu")
 2. 사용자등록 (COM11010M) 신규 · 비밀번호 설정 팝업 (COM11010P) 신규
  - 위 : 사용자 목록 (사용자ID · 사용자명 · 이메일 · 휴대폰번호 · 사용여부 · 잠금 · 최근로그인 · 권한), 아래 : 사용자별 권한 (권한 콤보)
  - 사용자마다 권한 1개 이상 · 중복 불가 (화면 NM-ALT-10340 · 10120 / 서버 JM-ALT-10190 · 10200), 로그인한 본인 삭제 불가 (JM-ALT-10220)
  - 신규 사용자 비밀번호 : 프로파일 USER_INIT_PASSWORD (Test1234!, 서버에서 PBKDF2 암호화)
  - [비밀번호 설정] 팝업에서 직접 지정 (마이페이지와 같은 규칙), [비밀번호 초기화] 초기 비밀번호로 변경
    · 설정 · 초기화 시 잠금 해제, 로그인 실패 횟수 0, 로그인 유지 토큰 삭제
  - 화면 사용자ID 컬럼명 LOGIN_ID (공통 저장 saveAll 이 행마다 USER_ID 를 로그인 사용자로 채우므로 다른 이름 사용)
 3. 로그인 메뉴 사용자 권한 적용 (SYS10000M.selectMenuList)
  - 사용자 권한(사용 중)들의 메뉴 합집합 + 상위 폴더, 버튼 = 권한 중 하나라도 Y 이고 메뉴등록 버튼도 Y
  - 권한이 없는 사용자는 메뉴 없음 (NM-WRN-10030) → 권한 등록.sql 로 모든 사용자에게 '시스템관리자'(전체 메뉴) 권한 부여
  - 권한 · 메뉴 변경은 다음 로그인부터 적용
 4. DB · 메시지 · 문서
  - 테이블 bcom.com_user_auth 신규 (300.table\com\122.com_user_auth.pdc / -orcl.pdc, PK user_id + auth_id)
  - 권한 등록.sql 신규 (300.table\com\100.데이터 등록) : 시스템관리자 권한 + 전체 화면 메뉴 + 모든 사용자 부여, 여러 번 실행 가능
  - 메시지 : NM-ALT-10330 ~ 10380, NM-CNF-10080, JM-ALT-10190 ~ 10220 / 도움말 : COM11020M · COM11010M / 프로파일 : USER_INIT_PASSWORD
  - 문서 : 기능 설계서 [BES] COM11020M.권한등록 · COM11010M.사용자등록_20261203_v1.0.pptx 신규, 프로그램 명세서 1.2
 5. 참고
  - Tomcat 재시작 후에는 브라우저 F5 후 로그인 (서버가 뜨기 전에 열린 로그인 화면은 공통 메시지를 못 받아 "메시지정보(gds_message)가 생성되지 않았습니다." 표시)
  - 확인 필요 : 120.com_auth.pdc 시퀀스 시노님 이름 bsys.zehr_log_s → bsys.com_auth_s (현재 영향 없음)

**※ [2026-12-03] 서버(회사 PC)에서 작업할 목록 (sdaeunn 권한등록 · 사용자등록)**
 1. 데이터베이스 (순서 지킴)
  - system : 300.table\com\122.com_user_auth.pdc (테이블 생성)
  - bsys : 메시지 등록.sql · 도움말 등록.sql · 프로파일 등록.sql 맨 아래 2026.12.03 부분 실행 후 commit
  - bsys : 300.table\com\100.데이터 등록\권한 등록.sql 실행 (안 하면 ADMIN 도 메뉴가 보이지 않음)
 2. 이클립스 · 넥사크로
  - Studio Generate, Tomcat 재시작, 브라우저 F5 후 다시 로그인
  - 확인 : 로그인 메뉴, 권한등록 메뉴 · 버튼 저장, 사용자등록 권한 · 비밀번호 설정 · 초기화

**☆ [2026-12-02 : sdaeunn] 공통 버튼 높이 보정 (활성 · 비활성 라인 색), 엑셀 다운로드 그리드 여러 개 → 한 파일 여러 시트 **
 1. 공통 버튼 높이 보정 (bes_WF_css)
  - 원인 : 높이 24 · 라인 1px 은 모든 상태가 같으나, 라인이 바탕(흰색 · 조회영역 #EEF2F9)에 묻혀 채움 버튼(조회)보다 흰 버튼(초기화) · 비활성 버튼이 작아 보임
  - 비활성 10종 (조회 · 저장 · 처리 · 신규 · 행추가 · 초기화 · 삭제 · 행삭제 · 엑셀업로드 · 엑셀다운로드)
    · 바탕 #F4F6F9 → #F1F3F6, 라인 #DDE2E8 → #BFC7D2 (글자 · 아이콘 #B8C0CC 와 같은 회청색 계열)
  - 초기화 (btn_WF_searchClear) 라인 : #C2C9D4 → #8E9AAD (기본 · 마우스 올림 · 누름)
  - 채움 버튼 라인을 바탕보다 한 단계 진하게 (기본 / 마우스 올림 / 누름)
    · 조회 #435D88 / #4E6A99 / #3A5178, 저장 #0B7666 / #0E8C78 / #095F52, 처리 #264B85 / #2F5A9E / #1F3E6E
  - 라인 두께 1px · 외곽 24px 그대로, 화면(xfdl) 수정 없음
 2. 엑셀 다운로드 그리드 여러 개 (libGrid.gfn_excelExport)
  - 그리드 배열을 넘기면 한 파일에 그리드마다 시트 1개씩, 그리드 1개 호출은 기존과 같음 (템플릿-조회 TPL10000M 그대로)
    · 예 : this.gfn_excelExport([this.grd_master, this.grd_detail], "", ["코드유형", "코드"]);
  - 시트명 : 생략 시 Sheet1, Sheet2 … (그리드 순서), 엑셀에서 못 쓰는 글자 [ ] : * ? / \ ' ! 제거 · 31자, 같은 이름은 _2, _3 …
  - 모든 그리드가 비어 있을 때만 NM-ALT-10300, 일부만 비면 그 그리드는 머리글만 저장, 체크박스 컬럼은 그리드마다 제외 후 복원
  - 내부 함수 추가 : _gfn_excelGridDs (Div 안 그리드의 Dataset 도 찾음), _gfn_excelSheetName (시트명 정리)
  - 엑셀 업로드 (gfn_excelImport) 는 기존대로 Sheet1 만 읽음 (여러 시트 파일은 첫 번째 그리드 내용만 업로드)

**※ [2026-12-02] 서버(회사 PC)에서 작업할 목록 (sdaeunn 버튼 높이 · 엑셀 다운로드)**
 1. 넥사크로 : Studio Generate (webapp\bes-ui libGrid.js · bes_WF_css 반영), 브라우저 Ctrl+F5
  - 확인 : 조회영역 조회 · 초기화 버튼 높이, 비활성 버튼 외곽선, 템플릿-조회 엑셀다운로드
 2. DB · Tomcat 재시작 필요 없음

**☆ [2026-12-02 : sdaeunn] 화면 크기 기준 1280 × 960 (업무 화면 1080 × 705 일괄 변경), 도움말등록 한 화면 배치 · 항목 아이콘 변경, 디자인 시안 프레임 구조 **
 1. 화면 크기 기준 (해상도 1280 × 960)
  - work 영역 1080 × 705 : 가로 1280 - 좌측 메뉴 200, 세로 960 - 작업표시줄 48 - 브라우저 85 - Top 50 - 메뉴바 42 - 업무 탭 30
  - 업무 화면 Form 1007 × 720 → 1080 × 705 : COM10010M · COM11030M · COM12010M · HRM11010M · SYS11010M · SYS12010M · SYS12020M · SYS19010M · TPL10000M
    · 여백 표시 Static 도 맞춤 (오른쪽 left 1070, 아래 top 695), 새 화면은 템플릿 TPL10000M (1080 × 705) 기준
    · 가로 73 넓어지고 아래쪽에 붙은 그리드 · 영역은 세로 15 줄어듦 (코드등록 코드 목록 13행 → 12행)
  - 로그인(SYS10000M) · 팝업(SYS900x0P) · 프레임(besframebase) 화면은 변경 없음
 2. 도움말등록 (SYS19010M)
  - 화면 목록 그리드 8행 → 6행 (높이 254 → 198), 도움말 내용은 화면 높이에 따라 입력칸이 같이 늘어남 (fn_editResize, div_edit onsize)
    · 기준 높이 : 화면 설명 53 · 사용 순서 98 · 주의 사항 71 (합 222), 늘어난 높이는 24% · 44% · 나머지로 나눔, 화면이 낮으면 세로 스크롤
  - 도움말 내용 항목 아이콘 : 라인 아이콘 → 남색 마름모 (#1F3F73 = 화면 제목 아이콘 남색, 18 x 18), 아이콘 칸 넓이 22 → 18
    · 이미지 : 테마 bes_image\pageTitle\ico_WF_helpTitle.png (원본 bes-image\page & grid\page title), 기존 bes_image\help 아이콘 3개 삭제
    · CSS : bes_WF_css sta_WF_helpDesc · sta_WF_helpStep · sta_WF_helpNote (pull 중 빠진 스타일 다시 추가)
 3. 문서
  - 디자인 시안 v0.4 : 3쪽 BES 화면 기준 (1280 × 960) 추가, 프레임 구조 · Work 영역 레이아웃 표준 4장을 BES 화면 캡처로 교체 (예전 IFC 슬라이드 정리)
  
**※ [2026-12-02] 서버(회사 PC)에서 작업할 목록 (sdaeunn 화면 크기 · 도움말 아이콘)**
 1. 넥사크로 : Resource Explorer 새로고침 (테마 bes_image\pageTitle, help 폴더 삭제), Studio Generate, 브라우저 Ctrl+F5
  - 확인 : 업무 화면 9개 배치 (오른쪽 · 아래 여백), 도움말등록 항목 아이콘 · 창 높이 바꿀 때 입력칸 크기
 2. DB · Tomcat 재시작 필요 없음

**☆ [2026-12-02 : dlwmsnw] 엑셀 업로드 · 다운로드 공통 기능, 조회조건 표준 배치, 세션 만료 처리 · 세션 시간 프로파일, 메뉴등록 · 프로파일등록 그리드 정리, 메시지번호 중복 정리 **
 1. 엑셀 업로드 · 다운로드 공통 기능 (넥사크로 XENI)
  - 공통함수 (libGrid) : gfn_excelExport(그리드, 파일명, 시트명), gfn_excelImport(그리드, 콜백, 시트명)
  - 다운로드 : 파일명 = 화면명_yyyyMMdd_HHmmss (특수문자 제거), 체크박스 컬럼 제외, 데이터 없으면 NM-ALT-10300
  - 업로드 : 엑셀 첫 줄 제목 = 그리드 머리글로 컬럼 연결, 콤보는 표시값 → 코드, 체크박스 Y · 1 · TRUE · 예 → 체크
    그리드에 행 추가만 함 (저장 버튼으로 저장, 기존 데이터 변경 없음), 결과 NM-INF-10020 / 오류 NM-ALT-10290 · 10310 · 10320
  - 다운로드 엑셀 후처리 (BesExcelDataStorage) : 머리글 1행 틀 고정, 컬럼 너비 자동 (최대 60자), 최대 넘는 글자는 줄바꿈 + 행 높이 맞춤
    · 등록 : src/main/resources/META-INF/services/com.nexacro.java.xeni.extend.XeniExcelDataStorageFactory (XENI 가 ServiceLoader 로 읽음)
    · 최대 너비 변경 : BesExcelDataStorage.MAX_WIDTH, 후처리 오류 시 원래 파일로 다운로드
  - 서버 설정 (web.xml) : XExportImportServlet, context-param (export-path · import-path · export-url /bes/XExportImportServlet), multipart-config (20MB)
    · XENI 는 servlet init-param 이 아니라 context-param 을 읽음, export-url 은 nginx 경로 /bes 기준
  - 로그인 확인 필터 XeniLoginFilter : 세션 없으면 401 (/XExportImportServlet, /export/*, /import/*)
  - pom.xml : commons-fileupload2-jakarta · core 2.0.0-M1 추가 (XENI 필요)
  - .gitignore : src/main/webapp/export/, import/ (다운로드 · 업로드 임시 파일, 10분 후 자동 삭제)
  - 템플릿-조회 (TPL10000M) 적용 : 엑셀다운로드 · 엑셀업로드 버튼
  - 메시지 추가 : NM-INF-10020, NM-ALT-10290 · 10300 · 10310 · 10320 (NM-ALT-10280 은 법인등록과 겹쳐 10320 으로 변경)
  - 문서 : [BES] 전자정부 & NexacroN24-290.엑셀 업로드 · 다운로드_20261202_v0.1.pptx 신규, 라이브러리 목록 (gfn_excelExport · gfn_excelImport)
 2. 조회조건 표준 배치 (libUtil.gfn_searchLayout)
  - 한 줄 3칸, 라벨 90, 입력 최소 80, 행 높이 24 · 줄 간격 4, 1줄 높이 46 · 2줄 68, 조회 버튼 오른쪽, 화면 크기 변경 시 다시 배치
  - 적용 : COM10010M, COM11030M, COM12010M, SYS11010M, SYS12010M, SYS19010M, TPL10000M
  - 문서 : 150.개발 표준 가이드_20261202_v0.3 (25 · 26쪽), 900.디자인시안 & UI개선_20261202_v0.4, 140.조회조건 표준 시안
 3. 세션 만료 · 세션 시간
  - 세션 만료 시 로그인 화면 이동 : LoginCheckInterceptor 오류코드 -900 → libDataSet 에서 로그인 화면으로 이동
  - 세션 시간 프로파일 SESSION_TIMEOUT_MIN (분, 1 ~ 1440, 없으면 기본값) : 로그인 시 적용 (프로파일 등록.sql · xlsx 1.7)
  - 프로파일등록 (SYS11010M) 그리드 정렬 · 너비 정리
 4. 메뉴등록 (COM11030M) 수정
  - 비고 여러 줄 입력 (textarea), 저장 안 되던 문제 수정 (ds_menu useclientlayout : 값이 모두 비어 서버가 컬럼을 빼고 보내도 유지)
  - 메뉴ID · 순서 가운데 정렬, 쉼표 제거 (gfn_gridAlign : ID 컬럼은 숫자여도 글자로 표시)
  - 저장 전 편집 중인 셀 값 반영 (gfn_checkSaveData)
  - 템플릿 메뉴 URL 수정 : tpl::TPL10000M.xfdl, tpl::TPL90000M.xfdl (메뉴.sql · xlsx)
 5. 메시지 · 도움말
  - 메시지번호 중복 정리 : NM-ALT-10190 → NM-ALT-10260, JM-ALT-10120 → JM-ALT-10170 (마이페이지 비밀번호 변경), 기존 번호는 코드등록 문구로 원복
  - 도움말 내용 현재 소스 기준 수정 (COM10010M, SYS11010M, SYS12010M 등)

**※ [2026-12-02] 서버(회사 PC)에서 작업할 목록**
 1. 데이터베이스 (각 파일 맨 아래 2026.12.02 부분만 실행해도 됨)
  - 메시지 등록.sql : [수정] 메시지번호 중복 정리 → [추가] 엑셀 (순서 지킴)
  - 도움말 등록.sql, 메뉴.sql (템플릿 URL), 프로파일 등록.sql (SESSION_TIMEOUT_MIN)
 2. 이클립스 · 넥사크로
  - Maven Update Project (commons-fileupload2 추가), 프로젝트 Refresh(F5) 후 빌드 (META-INF/services 파일 반영 확인)
  - Studio Generate, Tomcat 재시작, 브라우저 Ctrl+F5
  - 확인 : 템플릿-조회 엑셀다운로드 (틀 고정 · 너비) · 엑셀업로드, 메뉴등록 비고 저장, 세션 만료 시 로그인 화면 이동

**☆ [2026-12-02 : dims1111] 인사관리(HRM) 업무 추가, 법인등록 신규, 관할세무서 · 지역 공통코드, 메뉴 · 코드 머지문 정리 **
 1. 인사관리(HRM) 업무 구성
  - 넥사크로 TypeDefinition 서비스 hrm 추가 (prefixid hrm, url ./hrm/), 화면 경로 hrm::{프로그램ID}.xfdl
  - 자바 패키지 erp.hrm.web, 매퍼 resources\sqlmap\hrm, 서버 URL svcUrl::hrm/{프로그램ID}/
  - 메뉴 14건 : 인사관리(30000) > 조직관리 · 인사체계 · 인력운영 (메뉴.xlsx → 메뉴.sql 머지문, 미등록만 등록)
  - 메뉴 번호 규칙 : 메뉴ID · 하위메뉴순서 HRM 30000 부터, 화면번호 = 메뉴ID - 20000 (31010 → HRM11010M)
  - 기존 DB 의 화면 경로 com::HRM → hrm::HRM 보정 update (메뉴.sql 끝)
 2. 법인등록 화면 (HRM11010M) 신규
  - 왼쪽 법인 목록 + 오른쪽 상세, 상세는 그룹박스 4개 (기본 정보 · 등록 정보 · 연락처 · 4대보험), 필수 항목 라벨 * 붉은색
  - 번호 항목 MaskEdit : 법인등록번호 · 사업자번호 · 대표자 주민번호 · 전화 · 팩스 (숫자만 저장, 전화 · 팩스는 지역번호 · 자릿수에 맞춰 형식 변경)
  - 넓은 입력란 오른쪽 끝을 유효종료일에 맞춤, 상세 세로 스크롤 없음 (비고 TextArea 안에서 스크롤), 엑셀다운로드 버튼 없음
  - 저장 검증 : 필수(NM-ALT-10010), 법인코드 중복(NM-ALT-10120), 번호 형식(NM-ALT-10280 신규), 유효기간(NM-ALT-10170)
  - 대표자 주민번호 : 조회 시 앞 7자리 + ****** 마스킹, 마스킹 값 그대로 저장하면 기존 번호 유지 (암호화 모듈 생기면 교체)
  - 서버 : HRM11010MController (selectCorpList.do, saveCorp.do), HRM11010MMapperSQL.xml (공통 서비스 패턴 A, 번호 하이픈 제거 저장 · 조회)
  - 테이블 bhrm.hrm_corp 신규 (300.table\hrm\100.hrm_corp.pdc / -orcl.pdc, 명명 규칙 : 코드 varchar2(30), 숫자형 문자 *_num)
  - 테스트 데이터 : 법인 10 빌트원 · 20 BES (300.table\hrm\100.데이터 등록\법인 등록.xlsx · .sql, 가상 데이터)
  - 디자인 시안 : bes-doc\100.디자인 시안\140.법인등록, 영역 제목 아이콘 btn_WF_pageSubTitle 추가 (bes_WF_css, 현재 화면은 그룹박스 제목 사용)
 3. 공통코드 (코드유형 & 코드.xlsx v1.2 · v1.3)
  - TAX_OFFICE_CD 관할세무서 133건 : 국세청 세무관서 기준 (코드명 OO세무서, 약칭 OO)
  - REGION_CD 지역 16건 : 01 서울특별시 ~ 16 제주특별자치도 (광역 시 · 도)
  - 코드유형 및 코드.sql : 엑셀 기준 머지문 작성 (코드유형 8건 · 코드 169건, 미등록만 등록)
 4. 메시지 · 도움말
  - NM-ALT-10280 ({1} 형식이 올바르지 않습니다. {2}) 추가 : 메시지 등록.xlsx v1.7 · 소스 매핑, 메시지 등록.sql [신규] 묶음
  - NM-ALT-10270 : 기존 DB 에서 UK01(유형 + 국어 문구) 오류로 미등록 → [수정] 묶음 끝에 다시 등록 (JM-ALT-10180 문구 변경 뒤에 실행)
  - 도움말 등록.sql : 법인등록(HRM11010M) 추가
 5. 기타
  - bes_TF_css : besLangGrid 선택 셀 중복 선택자 경고 정리 (langFlagSel · langNameSel · langCheckSel, 모양 변경 없음)
  
**☆ [2026-12-02 : sdaeunn] 프로파일 수정 권한, 접속이력조회 신규, 도움말 팝업 폭 확대 · 항목 아이콘, 메시지 여러 줄 입력, 그리드 중앙정렬 **
 1. 메시지번호 중복 정리 (마이페이지 · 코드등록 · 프로파일등록)
  - 코드등록 : NM-ALT-10190 · JM-ALT-10120 유지 (JM-ALT-10120 문구는 UK01 중복으로 "시스템 생성유형인 {1} 코드유형은 …" 으로 변경)
  - 마이페이지 : NM-ALT-10190 → NM-ALT-10260, JM-ALT-10120 → JM-ALT-10170
  - 프로파일등록 : NM-ALT-10270 · JM-ALT-10180 (마이페이지 NM-ALT-10260 과 중복되어 10260 → 10270)
 2. 프로파일등록 (SYS11010M)
  - 수정 권한 : 프로파일 PROFILE_EDIT_USER_LIST(프로파일수정권한자, 기본 ADMIN, 쉼표 구분, * 전체) 사용자만 저장 · 행추가 · 행삭제 · 엑셀업로드
  - 권한 없으면 목록 읽기 전용 · 버튼 비활성, 버튼 클릭 시 풍선 도움말 "프로파일 수정 권한이 없습니다." (NM-ALT-10270)
  - 서버 저장 시 권한 재확인 (SYS11010MController.checkEditUser, JM-ALT-10180), SYS11010MMapperSQL.selectProfileValue 추가
  - 비고 여러 줄 입력(textarea), 프로파일ID 신규 대문자 · 왼쪽 정렬
 3. 로그정보조회 (SYS12010M) · 접속이력조회 (SYS12020M) 신규
  - 접속이력조회 : 로그정보조회 전체 기능 복사 (SYS12020M.xfdl · SYS12020MController · SYS12020MMapperSQL.xml, 도움말 등록)
  - 로그정보조회는 배치 처리 로그 조회 용도로 변경 예정
  - 중앙정렬 : 사용자ID · 프로그램ID · 접속IP · 로그ID (두 화면)
 4. 도움말등록 (SYS19010M) · 도움말 팝업 (SYS90010P)
  - 화면 목록 화면 설명 : 셀에서 한 줄 입력, 화면에는 첫 줄만 표시 (셀 expr, 행 높이 28 유지), 전체 내용은 마우스 오버 툴팁
  - 미리보기 버튼 넓이 68 → 84
  - 도움말 내용 항목 앞 아이콘 (디자인 시안 1 라인 아이콘) : 화면 설명 · 사용 순서 · 주의 사항
    · 이미지 : 테마 bes_image\help\ico_help_desc · ico_help_step · ico_help_note.png (22 x 22)
    · CSS : bes_WF_css sta_WF_helpDesc · sta_WF_helpStep · sta_WF_helpNote
  - 중앙정렬 : 프로그램ID · 등록여부 · 수정일 · 수정자 (메뉴명 · 화면 설명 왼쪽)
  - 도움말 팝업 폭 680 → 850 (libUtil.gfn_openHelp · 미리보기 포함)
 5. 메시지등록 (COM12010M)
  - 메시지(한글 · 영문 · 중국 · 일본 · 기타) 여러 줄 입력(textarea) : Enter 줄바꿈, 스크롤바 숨김, 마우스 오버 시 전체 내용
 6. 문서
  - 기능 설계서 : [BES] SYS12020M.접속이력조회_20261202_v1.0.pptx (신규), [BES] SYS12010M.로그정보조회_20261202_v1.1.pptx
  - 프로그램 명세서 1.0 (SYS12020M) · 1.1 (SYS11010M 수정 권한)
  - 디자인 시안 : 100.디자인 시안\140.도움말등록 아이콘 ([확정] 시안 1), 150.조회 · 초기화 버튼 (검토 후 미적용, 기존 유지)
 7. 공통 CSS (bes_WF_css.xcss)
  - 기본 화면 제목 아이콘(btn_WF_pageTitle) → btn_WF_pageTitleFav.png (12-01 변경분이 반영되지 않아 재적용, btn_WF_pageTitle.png 삭제됨)
  
**※ [2026-12-02] 서버(회사 PC)에서 작업할 목록**
 1. 데이터베이스 (bsys 계정, 실행 후 commit)
  - 프로파일 등록.sql : PROFILE_EDIT_USER_LIST
  - 메시지 등록.sql : 맨 아래 [수정] 2026.12.02 메시지번호 중복 정리 + NM-ALT-10270 · JM-ALT-10180 (실행 순서 유지 : UK01)
  - 도움말 등록.sql : SYS12020M
 2. 넥사크로 · 이클립스 : Studio Generate (libUtil.js 포함), Tomcat 재시작 (SYS11010M · SYS12020M · COM10010M 컨트롤러 · 매퍼), 다시 로그인
  - 확인 : 프로파일등록 ADMIN / 그 외 사용자 권한, 접속이력조회 조회, 도움말 팝업 폭 · 항목 아이콘, 메시지 여러 줄 입력
  - Resource Explorer 새로고침 : 테마 bes_image\help 폴더 (아이콘 3개)

**☆ [2026-12-01 : sdaeunn] 코드등록 시스템 코드 잠금, 홈 화면 카드 순서 · 그래프 색, 로그정보조회 결과 배지, 화면 제목 위치 · 아이콘 정리 **
 1. 코드등록 (COM10010M)
  - 생성유형 시스템(S) 코드유형 : 수정 · 삭제 불가 (저장된 값 기준, 신규 행은 시스템으로 골라도 입력 가능)
  - 시스템 코드유형의 코드 목록 : 읽기 전용, 행추가 · 행삭제 불가 (NM-ALT-10190)
  - 서버 확인 : COM10010MController.checkSysCodeType (JM-ALT-10120), 매퍼 수정 · 삭제 SQL 에 create_type_cd <> 'S' 조건, selectSysCodeTypeList 추가
  - 생성유형 셀 : 평소 글자로 표시, 클릭(편집) 할 때만 콤보 (displaytype combotext)
  - 신규 코드유형 · 코드 대문자, 고정 넓이 항목 중앙정렬은 기존 적용 확인 (변경 없음)
 2. 홈 화면 (Form_Work)
  - 카드 순서 : 요약 → 공지사항 · 내가 자주 쓰는 화면 → 일자별 사용 추이 · 화면별 사용량 TOP 7 → 수정요청 · 최근 오류
  - 요약 카드 숫자 · 단위(건 · 명) 겹침 수정 (fn_placeUnit), 화면별 사용량에서 홈(SYS00000M) 제외 (HOM10000MMapperSQL.xml)
  - 그래프 색 통일 : 화면열기 #5BB8AE · 저장 #E8A33D, 막대 · 범례 · 일자별 추이 같은 색 (fn_seriesColor, bes_WF_css besHomeBarOpen / Save)
  - 내가 자주 쓰는 화면 : 카드가 낮을 때 프로그램ID · 횟수 겹침 수정 (한 줄로 표시)
 3. 로그정보조회 (SYS12010M)
  - 목록 높이 자동 (fn_fitGridHeight : 가로 스크롤바 있을 때만 +16, 8번째 행 반쯤 보이던 문제)
  - 결과 : 글자 → 배지 이미지 (성공 초록 · 실패 빨강, 마우스 오버 시 성공/실패)
 4. 화면 제목 · 아이콘 정리
  - 화면 제목 글자 위치를 목록 제목과 맞춤 (sta_title left 35 → 29) : COM10010M, COM11030M, COM12010M, SYS11010M, SYS12010M, SYS19010M, TPL10000M
  - 이미지 위치 변경 (_resource_\_images_ → 테마 blue\bes_image)
    · gridData\grd_fail.png · grd_success.png (이전 ico_result_F · S)
    · pageTitle\btn_WF_pageTitleFav.png · btn_WF_pageTitleFavOn.png
  - 기본 화면 제목 아이콘(btn_WF_pageTitle)도 btn_WF_pageTitleFav.png 사용, btn_WF_pageTitle.png 삭제
 5. 메시지 : NM-ALT-10190, JM-ALT-10120 추가 (메시지 등록.sql)

**※ [2026-12-01] 서버(회사 PC)에서 작업할 목록**
 1. 데이터베이스 : 메시지 등록.sql 실행 (NM-ALT-10190, JM-ALT-10120 포함)
 2. 넥사크로 · 이클립스 : Studio Generate (테마 이미지 위치 변경 포함), Tomcat 재시작 (COM10010MController · 매퍼 변경), 브라우저 Ctrl+F5
  - 확인 : 코드등록 시스템 코드유형 수정 · 삭제 불가, 홈 카드 순서, 로그정보조회 결과 배지, 화면 제목 즐겨찾기 아이콘

**☆ [2026-11-30 : dims1111] 프로파일 서버초기화대상여부(init_yn), 프로그램ID 미표시 · 그리드 가로 스크롤 수정, SQL 별칭 정리, 접속IP 기록 개선 **
 1. 프로파일 서버초기화대상여부 (sys_profile.init_yn) 추가
  - 원인 : 로그인 시 프로파일 조회(SYS10000M.selectProfileList)가 MDI_TAB_MAX_CNT 만 조회 → 프로그램ID · 메시지번호 표시, 홈 설정 미적용
  - init_yn (Y/N, 기본 N) : Y 인 프로파일만 로그인 시 화면(gds_profile)으로 전달, 서버 전용(LOGIN_TOKEN_* · SYS_LOG_*)은 N
  - Y : MDI_TAB_MAX_CNT, PGM_ID_SHOW_USER_LIST, MSG_NUM_SHOW_USER_LIST, HOME_DAYS, HOME_ADMIN_USER_LIST
  - 110.sys_profile.pdc · -orcl.pdc (컬럼 · 설명, 기존 테이블용 alter 주석), 프로파일 등록.sql · .xlsx (1.7)
  - 프로파일등록 (SYS11010M) : "서버초기화" 체크박스 컬럼 추가 (넓이 고정), SYS11010MMapperSQL.xml 조회 · 등록 · 수정 반영 (빈 값은 N)
  - 화면에서 새 프로파일을 쓰면 프로파일등록에서 서버초기화 체크 (쿼리 수정 불필요, 다음 로그인부터 적용)
 2. 그리드 가로 스크롤 수정 (공통 gfn_gridFitCol, libGrid.js)
  - 원인 : 조회 전 컬럼 넓이를 맞춘 뒤 조회로 세로 스크롤바가 생기면 그 폭만큼 넘침, 모니터 배율(125% 등) 반올림 차이
  - 세로 스크롤바 폭을 항상 빼고 여유 4px (코드등록 코드유형 목록, 프로파일등록, 도움말등록 적용)
 3. SQL 매퍼 별칭 정리 : as "컬럼" (따옴표 별칭) 제외
  - 컬럼명과 같으면 별칭 삭제 (sm.message_num), 계산식 · 다른 이름은 소문자 별칭 (as upd_date, as chk)
  - COM10010M, COM12010M, HOM10000M, SYS11010M, SYS19010M, SYS90010P, TPL10000M (Oracle 은 대문자 컬럼명으로 반환 → 화면 영향 없음)
  - ※ SYS12010M (로그정보조회) 은 작성자 확인 후 정리
 4. 접속IP 기록 개선 (로그정보조회 접속IP 가 127.0.0.1 · 0:0:0:0:0:0:0:1 로 섞여 나오던 문제)
  - 원인 : request.getRemoteAddr() 는 nginx 주소, nginx proxy_pass localhost 가 IPv4 · IPv6 로 번갈아 접속
  - 공통 erp.core.util.ClientIp 신규 : nginx 가 보내는 X-Real-IP · X-Forwarded-For 사용 (같은 PC nginx 요청만 신뢰), IPv6 루프백 → 127.0.0.1
  - 적용 : SysLogAspect (sys_log), SYS10000MController (sys_token), LoginCheckInterceptor (세션 없음 로그)
  - bes_locations.conf : proxy_pass localhost:8080 → 127.0.0.1:8080
 5. 문서
  - DB 오브젝트 목록 v1.3 (sys_profile.init_yn), 프로파일 등록.xlsx 1.7
  - 문서 수정 시 기존 파일은 그대로 두고 _날짜_v다음버전 새 파일로 저장

**※ [2026-11-30 : dims1111] 서버(회사 PC)에서 작업할 목록**
 1. 데이터베이스 (순서 지킴 : init_yn 컬럼이 없으면 로그인 실패)
  - 컬럼 추가 : 110.sys_profile.pdc 의 [기존 테이블 변경] alter · comment 문장 실행
    alter table bsys.sys_profile add (init_yn varchar2(1) default 'N' not null);
  - 프로파일 등록.sql 실행 (init_yn Y/N 지정, 운영 중 바꾼 프로파일값은 유지)
 2. nginx
  - bes-config\nginx\bes_locations.conf → nginx conf 폴더 복사 후 alias · root 경로를 각 PC 드라이브(D: / E:)에 맞게 확인
  - nginx start.bat 관리자 권한으로 실행 (nginx -t 검사 → 기존 nginx 강제 종료 → 시작)
 3. 이클립스 · 넥사크로
  - 실행 옵션 -Dbes.env=local (앞의 - 빠지면 Tomcat 기동 실패), config\database\database-local.properties 작성
  - 이클립스 Refresh(F5), Tomcat 재시작, Studio 열린 탭 닫고 Refresh → Generate (SYS11010M), 브라우저 Ctrl+F5 후 재로그인
  - 확인 : 화면 제목 [ 프로그램ID ] 표시 (ADMIN), 프로파일등록 서버초기화 컬럼, 코드등록 코드유형 목록 가로 스크롤 없음, 로그정보조회 접속IP 127.0.0.1 하나로 표시

**☆ [2026-11-30 : sdaeunn] 로그정보조회 · 즐겨찾기 신규, 도움말 팝업 디자인 변경, 홈 TOP 7, 사용자정보 뷰 · nginx 프록시 경로 정리 **
 1. 로그정보조회 화면 (SYS12010M) 신규
  - 조회조건 : 조회기간(필수, 기본 오늘 - 3일 ~ 오늘, 최대 31일), 로그구분 · 작업구분 · 결과 · 사용자ID · 프로그램, 백업 데이터 포함
  - 목록 7행 고정 (머리글 + 7행 + 가로 스크롤바 16), 실패 행 붉은색, 셀 더블클릭 복사, 아래 로그 상세 (오류 메시지 · 서비스 URL · 브라우저 정보)
  - 백업 데이터 포함 체크 시 sys_log_bak 함께 조회 (union all), 조회조건 간격 축소 (여백 8 · 줄 간격 4 · 높이 68)
  - 서버 : SYS12010MController (조회기간 서버 검증), SYS12010MMapperSQL.xml (공통 서비스 패턴 A)
  - 메시지 NM-ALT-10170 · 10180, JM-ALT-10110 추가 (메시지 등록.sql), 도움말 등록 (도움말 등록.sql)
  - 130.sys_log.pdc : 수정 이력 · 테이블 설명 · 화면 조회 SQL 추가 (컬럼 · 인덱스 변경 없음, 기존 DB 는 맨 아래 [기존 DB 반영] 만 실행)
  - 기능 설계서 [BES] SYS12010M.로그정보조회_20261130_v1.0.pptx 신규
 2. 즐겨찾기 (SYS00000M) 신규
  - 화면 제목 아이콘 오른쪽 아래 별 : 민트(즐겨찾기 전) → 노랑(즐겨찾기 후), 클릭 시 추가 · 해제 (메뉴에 등록된 화면만)
  - 왼쪽 즐겨찾기 탭 : 로그인 후 조회, 왼쪽 아이콘 클릭 해제 · 메뉴명 클릭 화면 열기, 추가한 순서
  - 공통함수 : gfn_isFavorite, gfn_toggleFavorite, gfn_refreshFavorite (libUtil), 전역 Dataset gds_fav (appvariables.xml)
  - 서버 : SYS00000MController (selectFavoriteList.do, saveFavorite.do), SYS00000MMapperSQL.xml
  - 테이블 bsys.sys_favorite 신규 (150.sys_favorite.pdc, PK user_id + menu_cd)
  - 아이콘 : _resource_\_images_\btn_WF_pageTitleFav.png / btn_WF_pageTitleFavOn.png, CSS btn_WF_pageTitleFav / FavOn (bes_WF_css)
 3. 도움말 팝업 (SYS90010P) 디자인 변경 : 시안 E 간결형
  - 카드 없이 항목 제목 + 구분선, 주의 사항 주황 강조 박스, 사용 순서 번호 배지
  - 순서 : 화면 설명 → 주의 사항 → 사용 순서, 폭 680, 높이 내용에 맞춤 (300 ~ 640), 넘치면 본문 스크롤 1개
  - 내용 잘림 해소 : 높이를 브라우저에 실제로 그려 측정 (fittocontents 는 자동 줄바꿈 미반영)
  - 도움말등록 (SYS19010M) : 도움말 내용 영역 겹침 수정 (위에서부터 배치, 세로 스크롤)
 4. 홈 화면 (Form_Work) : 화면별 사용량 TOP 10 → TOP 7 (fv_topCnt, HOM10000M.selectProgramTopList 7건)
 5. 사용자정보 뷰 (com_user_info_v) : 고정값(TEST01 · ADMIN) → com_user 기준
  - com_user 에 등록된 사용자 모두 로그인 가능 (기존 : ADMIN 외 "사용자정보가 등록되지 않았습니다")
  - 인사 정보(사원 · 부서 · 직급)는 인사 테이블 생성 후 연결 (현재 빈 값), create or replace view 로 변경
 6. nginx · 설정 정리
  - bes_locations.conf : /bes/ → Tomcat /built1/ 로 전달 (Context Root built1), favicon · 크롬 /.well-known/ 요청 로그 제외, 미사용 /css · /images · /html 삭제
  - nginx.conf · bes_https.conf · pom.xml 주석 경로 E: → D:
  - database.properties Git 추적 제외 (git rm --cached)
 7. 문서
  - 프로그램 명세서 0.7 (SYS12010M), 0.9 (즐겨찾기 SYS00000M), DB 오브젝트 목록 v1.4 (sys_favorite)
  - 디자인 시안 v0.3 : 확정 요약 + 도움말 팝업 · 즐겨찾기 아이콘 · 로그정보조회 조회조건 (110 · 120 · 130 폴더)

**※ [2026-11-30] 서버(회사 PC)에서 작업할 목록**
 1. 데이터베이스 (순서 지킴 : sys_favorite 테이블이 없으면 즐겨찾기 조회 오류)
  - 뷰 재생성 : bes-db\400.view\com\110.com_user_info_v.pdc (오라클 환경은 -orcl)
  - 테이블 생성 : bes-db\300.table\sys\150.sys_favorite.pdc
  - 메시지 등록.sql 실행 (NM-ALT-10170, NM-ALT-10180, JM-ALT-10110 포함), 도움말 등록.sql 실행 (SYS12010M)
  - sys_log 테이블 설명 변경 : 130.sys_log.pdc 맨 아래 [기존 DB 반영] 문장만 실행 (테이블 다시 만들지 않음)
 2. nginx
  - bes-config\nginx\ 의 nginx.conf, bes_locations.conf, bes_https.conf → nginx conf 폴더 복사
  - nginx start.bat 은 관리자 권한으로 실행 (SYSTEM 으로 실행 중이면 reload 가 적용되지 않음), bat 안의 nginx 경로 확인
 3. 넥사크로 · 이클립스
  - Servers → Tomcat → Modules 의 Path 가 /built1 인지 확인 (아니면 Edit 으로 변경 후 재시작)
  - Maven Update Project (pom.xml 라이브러리 버전 변경 반영), Studio Generate, Tomcat 재시작, 브라우저 Ctrl+F5
  - 확인 : 로그정보조회 조회 · 백업 데이터 포함, 화면 제목 아이콘 즐겨찾기 추가 · 해제 · 왼쪽 즐겨찾기 탭, 도움말 팝업, 홈 TOP 7, MOON 등 추가 사용자 로그인
 4. 보안
  - DB 계정(bsys) 비밀번호 변경 권장 (예전 접속정보가 Git 이력에 남아 있음) → 각자 database-local.properties 갱신

**☆ [2026-11-30 : dlwmsnw] 메뉴등록(COM11030M) 개발, 메뉴 · 도움말 데이터 등록, 보안 점검 07 라이브러리 패치 업그레이드, 설치 매뉴얼 버전 갱신 **
 1. 메뉴등록 화면 (COM11030M) 신규
  - 화면 : bes-ui\com\COM11030M.xfdl (조회 · 저장 · 행추가 · 행삭제, 화면별 공통 버튼 사용여부 체크)
  - 서버 : COM11030MController (CommonService.saveList), sqlmap\com\COM11030MMapperSQL.xml
  - 서비스 URL : com/COM11030M/selectMenuList.do · saveMenu.do (기존 COM11020M · com/menu/* 대체)
  - 메뉴ID · 상위메뉴코드 · 하위메뉴코드는 신규 행에서만 입력 (자동 대문자), 하위 메뉴가 있는 메뉴 삭제 불가 (JM-ERR-10070)
 2. 메뉴 데이터 (bes-db\300.table\com\100.데이터 등록)
  - 메뉴.sql : 메뉴 23건 merge 등록문 추가 (미등록 메뉴만 등록, 반복 실행 가능), 번호 규칙 주석
  - 메뉴.xlsx : 표지 · Document Control 추가 (1.1)
  - 번호 규칙 : 메뉴ID 1레벨 업무 x 10000 / 2레벨 + n x 1000 / 3레벨 + m x 10, 하위메뉴코드 3레벨 {2레벨코드}_10{메뉴ID 끝 3자리}, 페이지URL {업무}::{프로그램ID}.xfdl
 3. 도움말 : 도움말 등록.sql 에 COM11030M(메뉴등록) 추가
 4. 보안 점검 07 라이브러리 패치 업그레이드 (pom.xml, Java 8 · Spring 5 호환 범위)
  - Spring 5.3.37 → 5.3.39 (5.3.x 마지막 공개 패치, spring-framework-bom 으로 전자정부 spring-* 통일)
  - MyBatis 3.5.13 → 3.5.19, mybatis-spring 2.1.1 → 2.1.2
  - log4j2 2.23.1 → 2.24.3 (log4j-bom 으로 전자정부 log4j-slf4j-impl 까지 통일)
  - ojdbc8 19.18.0.0 → 19.25.0.0, commons-dbcp2 2.9.0 → 2.13.0, lombok 1.18.34 → 1.18.36
  - pom 경고 정리 : spring-test 버전(BOM 관리), project.build.sourceEncoding UTF-8, finalName ${project.artifactId}-${project.version}
  - 미사용 필드 경고 정리 : SqlParsing.PlsqlCall, SYS10000MServiceimpl
 5. 문서
  - 140.프로그램 명세서 0.8 : COM11030M 프로그램 · 서비스 목록 갱신
  - 900.보안, 취약점, 속도점검 : 07 라이브러리 버전 조치 결과, V1 부분조치, 01 개요 수치 (낮음 2 · 부분조치 2 · 미조치 4)
  - 설치 매뉴얼 라이브러리 버전 갱신 : 100.소프트웨어 구성, 130.넥사크로 UI Adapter 설정, 140.프로젝트 환경 전환

**※ [2026-11-30] 서버(회사 PC)에서 작업할 목록**
 1. 이클립스 : pull 후 Maven Update Project (Force Update), Tomcat 재시작
  - 확인 : Tomcat 기동 로그에 spring-*-5.3.39 · mybatis-3.5.19 · log4j-core-2.24.3, 로그인 · 조회 · 저장 · p6spy SQL 로그
 2. 데이터베이스 (bsys 계정)
  - 메뉴.sql 실행 (COM_ATH_10030 메뉴등록 확인)
  - 도움말 등록.sql 실행 (COM11030M 도움말)
 3. 넥사크로 : Studio 프로젝트에 com\COM11030M 이 보이는지 확인 (안 보이면 Add Existing), Generate 후 로그인해서 메뉴등록 화면 확인

**☆ [2026-11-29 : dims1111] 좌측 메뉴 · 상단 언어 선택 디자인, 로그인 화면 개선, 보안 점검 조치, 실행 환경 구분(local/dev/prod), 오류 페이지, 코드등록, 화면 도움말 **
 1. 좌측 메뉴 디자인 (Form_Left · Form_Mdi · bes_LF_css)
  - 그룹(2레벨) 화살표 › / ⌄ 굵게, 글자 굵게 #2E4B78, 행 높이 30, 점(o) 컬럼 삭제
  - 열린 그룹 + 하위 메뉴 흰 바탕, 그룹 행 왼쪽 남색 4px 바
  - 현재 화면(3레벨, 활성 업무 탭) : 보통 글자 #3F5A80 + 오른쪽 위 작은 붉은 삼각형, 접힌 그룹에 활성 화면 있으면 그룹에 삼각형
  - 메뉴 · 즐겨찾기 탭 : 선택 무관 하단 흰색 3px 라인, 마우스 올리면 한 톤 밝게 (상단 대메뉴는 기존 유지)
 2. 상단 프레임 (Form_Top · bes_TF_css)
  - 언어 선택 : 사용자명 앞 지구본 + 언어명 버튼, 둥근 국기 목록 팝업 (gfn_setLanguage)
  - B 로고 항상 회전 (fv_logoAlwaysSpin = true), 개발 · 로컬 서버 표시 (LOCAL / DEV, 운영은 표시 없음)
 3. 로그인 화면 (SYS10000M · bes_LGN_css)
  - 화면 확대 · 축소 대응 : 그라데이션 배경 + 물결 이미지, 좁으면 브랜드 영역 숨김
  - 서버 처리 중 bes_spin.gif 브라우저 가운데 표시 (최소 1초, 메시지 조회 포함), environment.xml 기본 로딩 이미지 none.png
 4. 그리드 더블클릭 복사 알림 (libGrid.gfn_gridCopyCell)
  - 짧은 알림 → 풍선 도움말 5초, 글자 폭 자동 너비 · 꼬리 표시 (COM12010M, TPL10000M, SYS11010M)
 5. 보안 · 취약점 · 속도 점검 조치 (900.보안, 취약점, 속도점검 v0.1)
  - .gitignore : database-*.properties, 인증서 · 키 파일 제외 / 소스 주석의 IP · 계정 정보 삭제
  - 로그인 확인 인터셉터 추가 (LoginCheckInterceptor, 세션 없으면 JM-ERR-10000), 오류 상세(스택) 운영 미표시
  - 세션 시간 1800초, TPL selectDbInfo 관리자만 조회
  - nginx : HTTPS 설정 준비(bes_https.conf), /export/ 차단, 보안 헤더, 서버 버전 숨김, gzip
 6. 실행 환경 구분 (910.실행 환경 구분 설정 v0.1)
  - Tomcat 실행 옵션 -Dbes.env=local | dev | prod (없으면 prod) 로 DB · 로그 · 오류 상세 자동 분기 (ServerEnv.java)
  - DB 접속정보 : config\database\database-{env}.properties (Git 제외, database-env.properties.sample 참고)
  - 환경 설정 : config\env\app-{env}.properties, log4j2 환경별 로그 수준, 넥사크로 svcUrl 상대 주소(../bes/)
  - 메모리 DB(hsqldb) 삭제 (pom.xml, context-datasource.xml)
 7. 오류 페이지
  - 공통 오류 페이지 webapp\error\ (404.html, 50x.html, error.html) : nginx(error_page) · web.xml(error-page) 같이 사용
  - index.jsp → /bes-ui/ 이동, 넥사크로 통신 · DB · 시간초과 오류 문구 → 공통 메시지 변환 (libDataSet._gfn_mapTranError)
  - 라이브러리 목록 v0.2 Document Control 0.3 ~ 0.9 갱신
 8. 코드등록 화면 (COM10010M) 신규
  - 위 : 코드유형 목록 (4행 고정, 비고 오른쪽까지 채움), 아래 : 선택 코드유형의 코드 목록 (하단까지 채움)
  - 검색 영역 안 조회 · 초기화, 목록마다 엑셀업로드 · 엑셀다운로드 · 행추가 · 행삭제 (엑셀은 추후 구현)
  - 코드유형 · 코드 한 번에 저장 (CommonService.saveAll), 신규 코드유형에도 코드 추가 가능
  - 코드유형 · 코드 신규 행만 입력 · 자동 대문자, 하위 코드 있는 코드유형 삭제 불가 (NM-ALT-10150)
  - 코드 변경 중 코드유형 이동 · 행추가 시 확인 (NM-CNF-10060 : 변경사항이 존재합니다. 계속하시겠습니까?)
  - 서버 : COM10010MController, COM10010MMapperSQL.xml (jdbcType 표기 없이 작성)
 9. 화면 도움말 신규
  - 화면 제목 옆 도움말 아이콘(윗첨자) + [ 프로그램ID ] 작은 글씨 (gfn_showProgramId, 미등록 화면은 흐리게)
  - 아이콘 클릭 · F1 → 도움말 팝업 SYS90010P (화면 설명 · 사용 순서 · 주의 사항, 언어별 · 없으면 국어)
  - 도움말등록 화면 SYS19010M 신규 (메뉴 화면 목록 + 내용 입력, 미리보기, 저장 시 메뉴정보 HELP_YN 갱신)
  - 테이블 bsys.sys_help 신규 (140.sys_help.pdc), 로그인 메뉴 조회에 HELP_YN 추가 (SYS10000MMapperSQL)
  - 메시지 NM-ALT-10160 (등록된 도움말이 없습니다.), 완성 화면 6개 도움말 등록 (도움말 등록.sql)
 10. 공통 · 기타 수정
  - 로그인 성공 후 비밀번호 입력값 삭제 : 저장할 때마다 브라우저 비밀번호 저장 팝업이 뜨던 문제 (SYS10000M)
  - 그리드 필수 항목 메시지 닫은 뒤 해당 셀로 이동 : gfn_gridFocusCell 추가, gfn_gridCheckRequired 수정 (libGrid)
  - 오류 문구 변환 범위 축소 : DB 연결 실패만 NM-ERR-10010, 중복키 등은 원문 표시 (libDataSet._gfn_mapTranError)
  - MyBatis null 처리 : sql-mapper-config.xml jdbcTypeForNull = NULL (Mapper 에 jdbcType 지정 불필요)
  - 900.보안 · 취약점 · 속도점검 PPT 조치 결과 갱신 (19개 중 13개 조치), 910 PPT 에 오류 페이지 설정 추가
  - 라이브러리 목록 v0.2 Document Control 1.0 ~ 1.2, 메시지 등록 v1.3 ~ 1.4 갱신

**※ [2026-11-29] 서버(회사 PC)에서 작업할 목록**
 1. 실행 옵션 · DB 접속정보 (pull 후 바로 기동 안 될 수 있음)
  - 이클립스 Tomcat VM arguments 끝에 -Dbes.env=local 추가
  - config\database\database-local.properties 작성 (sample 복사, Git 에 올리지 않음)
  - 기존 database.properties, database.properties.sample 삭제
 2. 데이터베이스 (순서 지킴 : sys_help 테이블이 없으면 로그인 실패)
  - 테이블 생성 : bes-db\300.table\sys\140.sys_help.pdc (오라클 환경은 -orcl)
  - 도움말 등록 : bes-db\300.table\sys\100.데이터 등록\도움말 등록.sql 실행
  - 메시지 등록 : 메시지 등록.sql 실행 (NM-ALT-10150, 10160, NM-CNF-10060 포함)
  - 메시지 확인 : NM-ERR-10000(통신), NM-ERR-10010(DB), NM-ERR-10020(시간 초과), JM-ERR-10000(세션 없음)
 3. nginx
  - bes-config\nginx\ 의 nginx.conf, bes_locations.conf, bes_security_headers.conf, bes_https.conf → nginx conf 폴더 복사 후 reload
 4. 넥사크로 · 이클립스
  - Studio 열린 탭 모두 닫은 후 Generate, Maven Update Project, Tomcat 재시작
  - 신규 화면 Studio 프로젝트에 보이는지 확인 : com\COM10010M, sys\SYS19010M, sys\SYS90010P
  - 확인 : 코드등록 저장, 도움말 아이콘 · F1 (브라우저 도움말이 같이 열리지 않는지), 도움말등록 저장 · 미리보기
 5. 파일 정리 (미사용)
  - webapp\common\error.jsp, bes-ui\_resource_\_icon_\ (png 6개)
  - COM12000MService.java · com\service\impl, sqlmap\cbo\CBO10000MMapperSQL.xml
  - context-idgen.xml, context-properties.xml, context-validator.xml · validator 폴더

**☆ [2026-11-28 : dims1111] 메인 화면 디자인 확정 적용, 메시지 팝업 · 버튼 표준화, 템플릿 공통함수 병합, 로그인 토큰 테이블 설계 **
 1. 메인 화면 디자인 확정 및 적용 (Form_Top · Form_Left · Form_Menu · Form_Mdi)
  - 헤더 연한 블루 그라데이션, 메뉴바 톤업(#B9CBE4), 좌측 메뉴 아코디언 · 선택 바, 메뉴 접기 손잡이
  - 업무 탭 미선택 #EEF2F7 · 선택 흰색, 탭 글자 중앙 정렬, 그리드 헤더 · 지브라 · 신규행 민트
  - 글꼴 일괄 관리 : 모든 CSS 를 "BESFont" 로 통일 (_font_\bes_font.css 에서 맑은 고딕 1회 지정)
  - 테마 이미지 폴더 images_ifc → bes_comp 정리
 2. 메시지 팝업(SYS90000P) 디자인 변경 및 메시지 표준화
  - 유형색 상단 라인 · 그라데이션 머리글, 외곽 테두리, 예 버튼 #4E6A99
  - 브라우저 alert/confirm → BES 메시지 팝업(gfn_msgBox · gfn_msgBoxText), 마침표 · 물음표 뒤 줄바꿈
  - 소스 하드코딩 메시지 취합 및 메시지번호 부여 (NM-ALT/CNF/INF/WRN/ERR), 메시지 등록.xlsx · .sql 작성
  - 메시지분류 코드 DM/SM → NM(화면)/JM(서버) 변경
 3. 업무 화면 공통 버튼 표준화 (bes_WF_css)
  - 아이콘 + 글자 24px, 조회 · 저장 · 처리 채움, 그 외 흰 바탕 + 기능색 라인
  - 신규 · 삭제 · 처리 · 엑셀업로드 버튼 및 아이콘 추가 (theme bes_icon\btn)
  - 조회 영역 테두리, 목록 제목 · 건수 세로 가운데 정렬 (COM12000M, COM11020M, TPL10000M)
 4. 템플릿 화면(TPL10000M) 표준화 및 공통함수 병합
  - 메시지 등록(COM12000M) 기준으로 조회 · 저장 · 콜백 · 그리드 이벤트 동작 적용, 함수 설명 주석 정리
  - gfn_checkSaveData (체크박스 정리 + 변경 확인), gfn_gridAddRow / gfn_gridDelRow (행추가 · 삭제 + 건수)
  - gfn_gridSearchAfter (조회 후 처리), gfn_gridCopyCell (셀 복사 + 셀 꼭지 짧은 알림)
  - 미사용 함수 gfn_center 삭제, 라이브러리 목록 v0.2 전체 갱신
 5. 화면 이탈 시 변경사항 확인
  - F5 · Ctrl+R : 변경된 업무 탭이 있으면 확인 팝업 (NM-CNF-10040), 없으면 로그인 화면
  - 업무 탭 닫기 : 변경사항 있으면 확인 팝업 (NM-CNF-10050), 없으면 바로 닫기
  - 브라우저 닫기 · 새로고침 버튼 : 브라우저 기본 확인 창 (gfn_isFormChanged, gfn_isWorkChanged, gfn_msgConfirm)
 6. 로그인 비밀번호 저장 → 토큰 방식 전환 준비
  - bsys.sys_token 테이블 설계 (120.sys_token.pdc / -orcl.pdc, 토큰 해시 저장, 권한 · 시노님 주석)
  - 프로파일 추가 : LOGIN_TOKEN_DAYS(7), LOGIN_TOKEN_AUTO_DEL_YN(Y)
  - 데이터베이스 오브젝트 목록 v1.1 갱신
 7. 기타
  - 브라우저 탭 · 작업표시줄 아이콘 (libUtil 자동 설정, manifest.json, 앱 설치 시 BES 아이콘)
  - 디자인 시안 항목별 폴더 정리 (bes-doc\100.디자인 시안), 900.디자인시안 & UI개선 v0.2 작성

**※ [2026-11-28] 서버(회사 PC)에서 작업할 목록**
 1. 데이터베이스
  - bsys.sys_token 테이블 생성 : bes-db\300.table\sys\120.sys_token.pdc (서버용)
  - 메시지 등록 : bes-db\300.table\sys\100.데이터 등록\메시지 등록.sql 실행 (NM-CNF-10040, 10050 포함)
  - 프로파일 등록 : bes-db\300.table\sys\100.데이터 등록\프로파일 등록.sql 실행 (LOGIN_TOKEN_DAYS, LOGIN_TOKEN_AUTO_DEL_YN)
  - 메시지분류 코드 변경 : bcom.com_code MESSAGE_CLASS_CD DM → NM, SM → JM (코드유형 & 코드.xlsx 반영 완료)
 2. 넥사크로
  - Studio 열린 탭 모두 닫은 후 Generate (열린 탭이 저장되면 수정 파일이 이전 내용으로 덮어써짐)
  - 확인 화면 : 메시지 팝업, 공통 버튼, 템플릿(TPL10000M), 업무 탭 닫기 · F5 변경 확인
 3. 파일 정리
  - bes-doc\100.디자인 시안\로그인 폴더 삭제 (010.로그인 으로 이동 완료)
  - 테마 images_ifc 폴더 삭제, bes_comp1 → bes_comp 이름 변경 여부 확인
 4. 보안
  - 100 문서(소프트웨어 구성) 5번 슬라이드의 GitHub 비밀번호 · 토큰 삭제 및 토큰 폐기(revoke)
 5. 형상관리
  - 변경 파일 확인 후 commit · push (README 포함)
  
**☆ [2026-11-19 : sdaeunn] Java 메시지 데이터 갱신 및 공통 리소스·스크립트 개선 **
 1. 메시지등록 화면(COM12000M) 기능 개선
  - 메시지 저장 완료 후 reloadMessage() 호출 기능 추가
  - Console 로그를 통한 정상 호출 확인
 2. 공통 스타일 리소스 정리
  - Pretendard.xcss → bes_main.xcss 변경
  - 웹폰트 관리 방식 검토 및 기존 CSS 호출 구조 유지
 3. 공통 스크립트 템플릿 개선
  - 화면 초기화 및 행추가·행삭제 시 목록 건수 갱신
  - 저장 시 체크박스 변경 상태 초기화 및 데이터 변경 여부 확인
  - 그리드 필수항목 검증 기능 추가
  - 그리드 헤더 체크박스 전체 선택·해제 기능 추가
  - 조회 및 저장 콜백 처리 개선 
  
**☆ [2026-11-18 : dims1111] 자바에서 메시지 데이터를 세션에서 호출하도록 기능 구현 **
**1. 수정 파일**
 - MSG10000MController
 - 1.1 List<Map<String, Object>> resultList = messageStore.getMessageList(); // 메시지 데이터 조회
 - 1.2 함수 추가 : 메시지 데이터 DB에서 조회하여 재 적재
 -     public NexacroResult reloadMessage() throws Exception
 - 1.3 위 2.2 함수를 메시지 컨트롤러 저장 후 함수[ reloadMessage() ] 호출 해주세요.
 
**2. 신규 파일**
 - MessageStore.java : 넥사크로의 gds_message 역할
 - MessageFinder.java : 넥사크로 라이브러리 gfn_getMessage 역할 
 - 상세한 내용은 자바 주석을 확인하세요
 
**3. 사용 방법**
 - 임포트 : import static erp.core.util.MessageFinder.*;
 - log.debug("## getMessage(\"JM-ALT-10041\")  : {}", getMessage("JM-ALT-10041"));  // 사용자정보가 등록되지 않았습니다. 관리자에게 문의해 주세요.
 
 - 임포트 : import erp.core.util.SessionUserInfo;
 - log.debug("## SessionUserInfo.getLangCd();) : {}", SessionUserInfo.getLangCd());  // 언어코드

**☆ [2026-11-18 : sdaeunn] 공통 라이브러리 개선 및 웹폰트 적용 구조 개선 **
 1. 그리드 공통라이브러리(libGrid.js) 개선
  - 헤더 셀 인덱스 조회 공통함수(gfn_getGridHeaderIndex) 추가
  - 헤더 체크박스 초기화 공통함수(gfn_gridCheckReset) 추가
 2. 데이터셋 공통라이브러리(libDataset.js) 기능 추가
  - 체크박스 변경 상태 초기화 공통함수(gfn_resetSelectionOnlyRows) 추가
  - CHK 컬럼만 변경된 기존 행을 저장 대상에서 제외하도록 처리
 3. 메시지등록 화면(COM12000M) 개선
  - 조회조건 영역 상·하단 간격 가이드 Static 추가 및 수직 중앙 정렬
  - 컴포넌트별 개별 font 속성 제거 및 공통 폰트 스타일 적용
 4. Pretendard 웹폰트 적용 구조 개선
  - XFONT 내 폰트 정의를 별도 CSS 파일로 분리
  - @import 방식의 WOFF2 웹폰트 로딩 구조 적용
  - 개발자 PC별 폰트 설치 관련 Generate 오류 해결
  
**☆ [2026-11-18 : dlwmsnw] 업무 탭 최대 개수 기본값 제거, 업무 탭 이동·PrivateProfile·로그인 토큰 분석**
 1. 업무 탭 최대 개수 화면 기본값 제거 (Form_Mdi)
  - fv_tabMaxDefault(7) 삭제, sys_profile MDI_TAB_MAX_CNT 값만 사용
  - 프로파일 미등록·값 오류 시 개수 제한 없음 처리 (fn_getTabMaxCnt 0 반환)
 2. 업무 탭 이동 버튼(‹ ›) 동작 분석 (fn_createTabs)
  - 버튼 클릭 시 표시 시작 위치만 변경 후 탭 버튼 전체 재생성
  - 선택 탭 위치 조정(bShowActive), 시작 위치 범위 보정, 이동 버튼 활성 조건 정리
 3. PrivateProfile 저장 위치 분석
  - 사용자 PC 저장 (웹 : 브라우저 localStorage), 재부팅 후에도 유지
  - 세션(서버 메모리)·전역 Dataset(앱 메모리)과 구분, 개발자 도구에서 평문 확인 가능하여 비밀번호 저장 부적합
 4. 로그인 비밀번호 저장 토큰 테이블 분석
  - sys_profile 은 전체 사용자 공용 설정이며 로그인 시 화면으로 전송되어 사용자별 토큰 저장 부적합
  - 별도 토큰 테이블(com_user_login_token) 설계안 작성 (토큰 해시, 만료일, 사용여부)
  - 토큰 유효기간 등 설정값은 sys_profile 로 관리 가능
  
**☆ [2026-11-17 : sdaeunn] 공통 UI 스타일 및 메시지등록 화면 기능 개선 **
 1. 공통 폰트 적용 및 스타일 개선
  - Grid 일반 데이터, 편집 영역 및 ComboBox 폰트 통일
  - Work 영역 엑셀 다운로드 버튼 아이콘 변경
 2. 메시지등록 화면(COM12000M) 개선
  - 메시지번호 더블클릭 시 클립보드 복사 기능 추가
  - 복사 완료 토스트 메시지 출력 및 자동 숨김 처리
  - 메시지 분류 및 유형 신규 행은 콤보박스, 기존 행은 텍스트 형태로 표시
  
**☆ [2026-11-17 : dlwmsnw] 업무 탭 디자인 변경, 로그인 비밀번호 저장 관리, gv_lang·gv_userid 잔여 참조 정리**
 1. 업무 탭(Form_Mdi) 선택 표시 디자인 변경
  - 선택 탭 : 직각, 네이비 100(#D6E0F0) → 네이비 50(#EEF2F9) → 흰색 그라데이션, 상단 강조선 보조 청록 500(#0E8C78) 2px, 좌·우 테두리 제거
  - 하단 기준선 : 2px → 1px
  - 닫기 버튼(×) : 텍스트 → 이미지, 선택 탭 × 강조 (besMdiTabCloseSelected)
  - bes_icon : btn_tab_close.png(#8A94A6), btn_tab_close_sel.png(#1F3F73) 추가
  - 글자 위치 : 선택 탭은 강조선과, 기본 탭은 기준선과 간격을 두도록 조정
  - 둥근 모서리 제거로 NRE 보정용 선택 탭 덮개(btn_tab_cover, besMdiTabCover) 삭제
 2. 로그인 화면(SYS10000M) 비밀번호 저장 관리
  - 비밀번호 저장 체크박스 기본 숨김, 아이디 ADMIN 입력 시에만 표시 (edt_userId oninput)
  - ADMIN 전용 비밀번호 저장/복원 추가
 3. SYS10000M gv_lang, gv_userid 잔여 참조 정리
  - fn_loginSuccess : gv_lang → this.gfn_getCurrentLanguage()
  - fn_resetLogin : gv_userid 초기화 삭제 (gds_user_info 초기화로 대체)

**☆ [2026-11-16 : dims1111] 로그인 비밀번호 검증 WAS 이관 및 대문자 규칙 적용 **
 1. 로그인 화면 정규화 진행
  - 넥사크로
  - 자바
  - 매퍼
 2. 비밀번호 검증 오라클 패키지에서 자바 클래스로 변경
  - 원인 : 오라클 패캐지 7초 
  - 자바 클래스 : PasswordHasher.java 
 3. 이클립스, 자바, 매퍼 대소문자 규칙
  - 넥사크로 : 데이터셋 대문자
  -          : 데이터셋 명명 규칙 : ds_login_result ("_"로 구분)
  -          : 예시
  -          <ColumnInfo>
  -			  	<Column id="USER_ID" type="STRING" size="256"/>
  -			  	<Column id="PASSWORD" type="STRING" size="256"/>
  -				<Column id="LANG_CD" type="STRING" size="256"/>
  -			 </ColumnInfo>
			 
  - 자바 : 데이터베이스 컬럼 직접 사용 대문자 (get, set)
  -	     : 예시
  -	     String sResultCd    = toStr(loginResultMap.get("RESULT_CD"));
  -      String sResultDescr = toStr(loginResultMap.get("RESULT_DESCR"));
         
  - 매퍼 : 쿼리는 소문자, 조건의 매개변수는 대문자
  -       : 쿼리 작성시 첫줄에 /* 매퍼이름.쿼리ID */ 반드시 표기
  -       : 스키마.명칭의 스키마 사용하지 않음
  -       : 예시
  -       <select id="selectLoginPassword" parameterType="string" resultType="map">
  -      	select /* SYS10000MMapper.selectLoginPassword */
  -                cu.password
  -               ,cu.user_yn
  -               ,cu.lock_yn
  -           from com_user cu
  -          where 1=1
  -            and cu.user_id = #{USER_ID}
  -       </select>
  
**☆ [2026-11-16 : sdaeunn] 웹폰트 적용 및 공통 버튼 디자인 개선 **
 1. Pretendard 웹폰트 적용
  - Pretendard 웹폰트 파일(Regular, Medium, SemiBold, Bold) 등록
  - UserFont(Pretendard.xfont) 생성 및 Environment 설정
  - Work 영역 전용 폰트 스타일(Pretendard.xcss) 추가
 2. 공통 버튼 스타일(Button.xcss) 추가
  - 조회, 초기화, 저장, 행 추가, 행 삭제, 엑셀 다운로드 버튼 아이콘 등록
  - 버튼별 cssclass 정의 및 아이콘 공통 관리
 3. 메시지등록 화면(COM12000M) 개선
  - Work 영역 전용 폰트 cssclass 적용
  - 공통 버튼 아이콘 cssclass 적용 

**☆ [2026-11-16 : dlwmsnw] 업무 탭 디자인 변경, 다국어 확대(JA·OT), gv_lang·gv_userid 삭제**
 1. 업무 탭(Form_Mdi) 선택 표시 디자인 변경
  - 선택 탭 : 흰 카드 + 보조 청록 500(#0E8C78) 테두리 2px, 위쪽 모서리 둥글게
  - 하단 기준선 : 같은 색 2px, 선택 탭 아래만 열림 (sta_tabLineL, sta_tabLineR)
  - 선택 전후 탭 글자 위치 동일, NRE 표시 보정 (선택 탭 아래 덮개, 닫기 버튼 여백 0)
 2. 다국어 지원 확대 (일본어 JA, 기타 OT 추가)
  - libLang : 지원 언어 확인 함수(_gfn_isLanguage) 추가, 일본어/JP · 기타/OT 표시 정보 추가
  - libMessage : gfn_msgBox OT 추가, 미지원 언어·빈 메시지는 한국어로 대체
  - SYS10000M : 로그인 언어 콤보 JA, OT 추가, 일본어 로그인 문구 추가 (OT 는 영어 문구)
  - bes_icon : img_TF_jp.png(일본 국기), img_TF_ot.png(지구본) 추가
 3. 넥사크로 전역 변수 gv_lang, gv_userid 삭제
  - appvariables.xml : gv_lang, gv_userid 삭제
  - 현재 언어 : this.gfn_getCurrentLanguage() (PrivateProfile 저장값 기준)
  - 사용자 ID : 넥사크로 this.gUserId / 자바 getUserId() (SessionUserInfo)
  - libLang, libMessage, libUserInfo, SYS10000M 수정 (로그인 후 상단 언어 표시 추가)
 4. 메시지등록(COM12000M) 사용자 ID 서버 세션 조회로 변경
  - 화면에서 userId 전달 제거, Controller·Service·Serviceimpl 에서 getUserId() 사용
  - 세션이 없으면 저장 차단 (isLogin)
 5. libEvent : gfn_delRow 체크 컬럼 매개변수 추가 (미지정 시 기존 CHK)
 6. web.xml : 세션 쿠키 경로를 / 로 지정
  - nginx(/bes) 와 Tomcat(/built1) 경로 차이로 세션이 유지되지 않던 문제 해결 (nginx 수정 불필요)
  
**☆ [2026-11-15 : dims1111] 매뉴얼, 언어코드 세션 통합, 라이브러리 파일 업데이트**
 1. 매뉴얼 현행화
  - 폴더 명칭 변경 : 110.설치 메뉴얼 => 110.설치 매뉴얼
  - 현행화 내용 : 엔진엑스 강제 종료, 이클립스 최적화 등
 2. 매뉴얼 추가
  - [BES] 전자정부 & NexacroN24-230.오라클 19.3.0.0c 설치 및 삭제_20261027_v0.1.pptx
  - [BES] 전자정부 & NexacroN24-240.로그인 및 민감정보 로그 제외 또는 마스킹 처리_20261027_v0.1.pptx
 3. 언어코드 세션 통합
  - gds_user_info : LANG_CD 추가
  - 넥사크로 접근자 프로퍼티 : this.gLangCd (언어코드)
  - 이클립스 getter 함수 : getLangCd() (언어코드)
  - 이클립스에서는 반드시 임포트 : import static erp.core.util.SessionUserInfo.*;
  - 예) log.debug("## [ COM12000MServiceimpl ] : {}", "COM12000MServiceimpl");
  -     log.debug("## [ getLangCd()          ] : {}", getLangCd());
  -     log.debug("## [ getUserId()          ] : {}", getUserId());
 4. 넥사크로 라이브러리 파일 업데이트
  - 파일 : [BES] 전자정부 & NexacroN24-110.리이브러리 목록_20261111_v0.1.xlsx
  - 파일 : [BES] 전자정부 & NexacroN24-120.넥사크로 세션정보 생성_20261113_v0.1.xlsx
  
**☆ [2026-11-12 : sdaeunn] 메시지등록 화면 개선 및 공통함수 추가**
 1. 메시지등록 화면(COM12000M) 기능 개선
  - Dataset 컬럼 ID 대문자 통일 및 관련 스크립트 수정
  - MapperSQL 조회 컬럼 별칭 및 파라미터 대문자 통일
  - 조회조건 초기화 공통함수(gfn_searchClear) 적용
  - 행 추가/삭제 공통함수(gfn_addRow/gfn_delRow) 적용
  - 조회 건수 표시 공통함수(gfn_setRowCount) 적용
  - 화면 초기화 이벤트(onload) 직접 연결
 2. 그리드 공통라이브러리(libGrid.js) 기능 개선
  - gfn_gridCheckAll 함수 개선
  - 체크박스 컬럼명 'CHK'로 통일
  - 체크박스 Body 및 Head 셀 위치 자동 탐색
  - 헤더 클릭 대상 검증 로직 공통함수 내 통합 
 3. 화면 공통라이브러리(libEven.js) 수정
  - '_gfn_searchClearComp' 내부 재귀 호출 함수명 수정
  - gfn_delRow 선택 행 삭제 공통함수 추가
 4. Dataset 공통라이브러리(libDataset.js) 기능 추가
  - gfn_setRowCount 조회 건수 표시 공통함수 추가


**☆ [2026-11-13 : dlwmsnw] 사용자정보 팝업, 로그아웃 세션 연동, 업무 탭 최대 개수 제한**
 1. 공통 상단(Form_Top) 사용자정보 팝업 추가
  - 상단 표기 : {사용자명}님 환영합니다 | 로그아웃 (패스워드 변경 → 팝업으로 이동)
  - 사용자명 클릭 시 팝업 : 사진, 아이디, 이름, 소속, 로그인 시간
 2. 로그아웃 서버 세션 무효화 연동 (logout.do)
 3. 로그인시간 세션정보 추가
  - SYS10000MVO, SYS10000MController, SessionUserInfo(getLoginTime()), gds_user_info(LOGIN_TIME)
 4. 업무 탭(Form_Mdi) 최대 개수 제한 및 이동 버튼 추가
  - 최대 개수 : sys_profile.MDI_TAB_MAX_CNT (로그인 시 gds_profile 적재)
  - 이동 버튼(‹ ›) : 항상 표시, 넘길 탭이 있을 때만 활성화
 5. 넥사크로 라이브러리 추가
  - libUserInfo : this.gLoginTime, this.gfn_clearUserInfo
  - libUtil     : this.gfn_getTextWidth, this.gfn_getProfile
 6. xcss 추가 : besTopUser, BES USER POPUP, besMdiTabNav (BES 컬러 팔레트 기준)
 7. 기타
  - 이미지 색상 변경 : img_TF_user.png, img_pop_user.png
  - COM10000MMapperSQL -> CBO10000MMapperSQL 수정 (이사님 요청)
 8. 문서 수정
  - [BES] 전자정부 & NexacroN24-110.리이브러리 목록_20261111_v0.1.xlsx

**☆ [2026-11-12 : dims1111] 자바 로그인 사용자정보 세션함수 추가**
 1. 클래스 : SessionUserInfo.java
 2. 사용할 클래스에서 import
 -  import static erp.core.util.SessionUserInfo.*;
 3. 사용법
 - log.debug("## [ getUserId()             ] : {}", getUserId());
 - mapperParamMap.put("user_id", getUserId());
 4. 자바 사용자정보 세션 함수 (엑세파일 시트 추가)
 - getUserId()          
 - getUserNm()          
 - getEmpId()           
 - getEmpNum()          
 - getEmpNm()           
 - getCompanyCd()       
 - getCompanyNm()       
 - getDeptCd()          
 - getDeptNm()          
 - getGradeCd()         
 - getGradeNm()         
 - getJobCd()           
 - getJobNm()           
 - getPositionCd()      
 - getPositionNm()      
 - getHireDate()        
 - getRetireDate()      
 - getSupervisorEmpId() 
 - getSupervisorEmpNum()
 - getSupervisorEmpNm() 
  
**☆ [2026-11-12 : sdaeunn] 메시지등록 화면 개선 및 그리드 공통함수 추가**
1. 메시지등록 화면(COM12000M) 기능 개선
 - 신규 행 메시지분류 및 메시지유형 수정 가능, 기존 행 수정 제한
 - 그리드 체크박스 전체 선택 / 해제 기능 공통함수 적용
 - 필수항목 검증 공통함수 적용
2. 그리드 공통라이브러리(libGrid.js) 기능 추가
 - 함수명 : gfn_gridCheckAll
 - 기능 : 그리드 헤더 체크박스 전체 선택 / 해제
 - 전자정부 & NexacroN24-110.라이브러리 목록 문서 업데이트
3. 공통 메시지 처리 기능 개선 
 - 메시지 출력 시 서식 태그 제거 처리

**☆ [2026-11-12 : dlwmsnw] 파비콘·로고 교체 및 상단 언어 표시 수정**
 1. 파비콘 이미지 교체
 2. 상단 로고 이미지 교체
 3. 로딩 이미지 교체
 4. libLang 함수 추가
  - this.gfn_getCurrentLanguage : 현재 적용 중인 언어 코드 조회
  - this.gfn_getLanguageInfo    : 언어 코드의 표시명과 국기 이미지 조회
 5. Form_Top 수정
  - 로그인에서 선택한 언어만 표시 (상단에서 언어 변경 불가)
  - pdv_language, ds_language 삭제
  - btn_language_onclick, pdv_language_grd_language_oncellclick 삭제
 6. xcss 추가
  - .Button.besTopLanguage : 상단 언어 표시 전용 (드롭다운 화살표·hover 제거, 왼쪽 여백 0)
 7. SYS10000M 수정
  - fn_init 의 cbo_lang.set_index(0) 삭제 (콤보 표시와 실제 적용 언어 불일치 수정)
 8. 문서 수정
  - [BES] 전자정부 & NexacroN24-110.리이브러리 목록_20261111_v0.1.xlsx : libLang 함수 추가
 9. ※ pull 후 넥사크로 Generate 및 브라우저 캐시 삭제(Ctrl+F5) 필요

**☆ [2026-11-12 : dims1111] 넥사크로 데이터셋, 변수, 자바변수 SQL, 프로파일 정보 추가**
1. 넥사크로 데이터셋, 변수, 자바 변수 선언 sql
 - 쿼리 파일 :  /bes/src/main/bes-db/900.tip/넥사크로, 자바 변수선언.sql

2. 프로파일 정보 생성
 - 테이블 : sys_profile
 - 데이터 등록 파일 : /bes/src/main/bes-db/300.table/sys/100.데이터 등록/프로파일 등록.xlsx
 
**☆ [2026-11-12 : dims1111] 넥사크로 세션정보 추가**
 1. libUserInfo
 2. [BES] 전자정부 & NexacroN24-110.리이브러리 목록_20261111_v0.1.xlsx
 3. gds_user_info
 4. 넥사크로 세션 변수
  - this.gUserId           			: 사용자ID          (USER_ID)
  - this.gUserNm           			: 사용자명          (USER_NM)
  - this.gEmpId            			: 임직원ID          (EMP_ID)
  - this.gEmpNum           			: 사번              (EMP_NUM)
  - this.gEmpNm            			: 성명              (EMP_NM)
  - this.gCompanyCd        			: 회사코드          (COMPANY_CD)
  - this.gCompanyNm        			: 회사명            (COMPANY_NM)
  - this.gDeptCd           			: 부서코드          (DEPT_CD)
  - this.gDeptNm           			: 부서명            (DEPT_NM)
  - this.gGradeCd          			: 직급코드          (GRADE_CD)
  - this.gGradeNm          			: 직급명            (GRADE_NM)
  - this.gJobCd            			: 직무코드          (JOB_CD)
  - this.gJobNm            			: 직무명            (JOB_NM)
  - this.gPositionCd       			: 직책코드          (POSITION_CD)
  - this.gPositionNm       			: 직책명            (POSITION_NM)
  - this.gHireDate         			: 입사일자          (HIRE_DATE)
  - this.gRetireDate       			: 퇴사일자          (RETIRE_DATE)
  - this.gSupervisorEmpId  			: 상위자ID          (SUPERVISOR_EMP_ID)
  - this.gSupervisorEmpNum 			: 상위자사번        (SUPERVISOR_EMP_NUM)
  - this.gSupervisorEmpNm  			: 상위자성명        (SUPERVISOR_EMP_NM) 

**☆ [2026-11-11 : dims1111] 라이브러리 재배치 및 수정**
 1. 아래 내용 일괄 변경 모두 pull 하시고 작업하세요.
 2. 라이브러리 함수 내부/외부 구분 및 함수 명칭 변경
 3. 라이브러리 함수 수정
  - gfn_code    => gfn_getCode
  - gfn_message => gfn_getMessage

 4. 문서 작성 및 수정
  - (BES) 전자정부 & NexacroN24-110.리이브러리 목록_20261111_v0.1.xlsx

**☆ [2026-11-11 : dims1111] pom.xml 수정**
 1. favicon.ico 컴파일 폴더로 복사
 2. 넥사크로 / Environment / 더블클릭 / Desktop_screen
   - icon : /bes-ui/favicon.ico