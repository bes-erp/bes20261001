var pForm 	= nexacro.Form.prototype;

/*
 ===============================================================================
 ==  libUtil 관련 공통 함수
 ==  라이브러리 내부에서 사용하는 함수는 제외
 ● this.gfn_함수명              	: 라이브러리 외부 함수에 대한 설명
 ● this._gfn_함수명             	: 라이브러리 내부 함수에 대한 설명
 ===============================================================================
 ● this.gfn_isNull                  : null 체크 함수
 ● this.gfn_essential           	: 필수항목 * 붉은색 표시 함수(Div, Tab, Grid 등)
 ● this.gfn_getTextWidth            : 문자열이 화면에 표시될 때의 가로 폭(px) 계산 함수
 ● this.gfn_getProfile              : 프로파일 코드로 시스템 프로파일 값을 조회하는 함수
 ● this.gfn_isProfileUser          : 로그인 사용자가 프로파일 사용자 목록(쉼표 구분, * 전체)에 포함되는지 확인
 ● this.gfn_showProgramId          : 화면 제목 옆 도움말 아이콘(윗첨자) + [ 프로그램ID ] 표시 (프로그램ID 는 프로파일 PGM_ID_SHOW_USER_LIST 사용자만)
 ● this.gfn_openHelp               : 화면 도움말 팝업(SYS90010P) 열기 (도움말 아이콘 클릭 · F1)
 ● this.gfn_isFavorite             : 메뉴코드가 즐겨찾기(gds_fav)에 있는지 확인
 ● this.gfn_toggleFavorite         : 즐겨찾기 추가 · 해제 (서버 저장 → gds_fav · 화면 제목 아이콘 · 왼쪽 즐겨찾기 탭 갱신)
 ● this.gfn_refreshFavorite        : gds_fav 기준으로 열린 화면 제목 아이콘 · 왼쪽 즐겨찾기 탭 다시 표시
 ● this.gfn_isFormChanged           : 화면(폼)에 저장하지 않은 변경사항이 있는지 확인 (체크박스만 변경 · 조회조건 제외)
 ● this.gfn_isWorkChanged           : 열려 있는 업무 탭 전체 중 변경사항이 있는 화면이 있는지 확인
 ● this.gfn_msgConfirm              : 확인(예 · 아니오) 메시지 표시 후 [예] 선택 시 함수 실행 (메시지 미등록 시 기본 문구)
 ● this.gfn_searchLayout            : 조회조건 표준 배치 (한 줄 3칸 균등, 라벨 90, 기간 From ~ To, 2줄 이상 · 추가 체크박스, 화면 크기 변경 시 자동) - 2026-12-02
 ● this.gfn_report                  : 리포트(재스퍼) 출력 : PDF 미리보기(새 창) · 내려받기 (서버 core/report/print.do) - 2026-12-07
 ● this.gfn_editorInit              : 글 + 이미지 편집기(webapp/editor/besEditor.html)를 WebBrowser 에 띄우고 연결 (Ctrl+V 이미지 붙여넣기) - 2026-12-09
 ● this.gfn_editorSetHtml           : 편집기 내용 넣기 · 읽기 전용 지정
 ● this.gfn_editorGetHtml           : 편집기 내용 꺼내기 (바뀌지 않았으면 null)
 ● this.gfn_editorUploading         : 편집기 이미지 올리는 중 여부
 ● this.gfn_editorFocus             : 편집기로 입력 위치 이동
 ● this.gfn_apprFormInit            : 전자결재 화면 양식(webapp/appr/besApprForm.html)을 WebBrowser 에 띄우고 연결 (엑셀 양식 그리기 · 입력) - 2026-12-11, 사원 고르는 칸 onpick - 2026-12-15
 ● this.gfn_apprFormPrint           : 화면 양식 PDF 받기 (문서만 있는 새 창 → 인쇄 창, 용지 세로 · 가로) - 2026-12-15
 ● this.gfn_apprFormSet             : 화면 양식 내용 넣기 (레이아웃 · 입력칸 · 입력값 · 결재선 · 읽기 전용)
 ● this.gfn_apprFormCall            : 화면 양식 함수 부르기 (getValue · getField · check · signNames · isDirty 등)
 ● this.gfn_openPopup               : 공통 팝업 열기 (모달, 가운데, 제목줄 없음) · 돌려받은 JSON 값 풀기 gfn_popupValue - 2026-12-09
 ● _gfn_setBrowserIcon (자동 실행)  : 브라우저 탭 · 작업표시줄 아이콘(favicon, manifest) 및 제목 설정
 ● _gfn_setLeaveGuard  (자동 실행)  : 새로고침(F5 · Ctrl+R) · 창 닫기 시 변경사항 확인
 ● _gfn_setHelpKey     (자동 실행)  : F1 키 → 현재 업무 화면 도움말 (브라우저 도움말 열림 차단)
*/

/**
 * @description		null 체크 함수
 * @param 			{objValue		: String} 	입력값
 * @return 			{bReturnValue	: boolen} 	true, false
 */
pForm.gfn_isNull = function(objValue)
{
	var bReturnValue = false;
	
    // undefined 또는 null
    if (objValue === undefined || objValue === null) bReturnValue = true;
	
    // 공백 문자열
    if (String(objValue).trim() == "" || String(objValue).length == 0) bReturnValue = true;	

    return bReturnValue;
};

/**
 * @description     필수항목 * 붉은색 표시 함수 (Div, Tab 재귀 처리)
 *                  - Static : cssclass에 txt_WF_Essential 지정 + text가 * 로 시작하면 변환
 *                  - Grid   : 헤더 text가 * 로 시작하면 변환
 *                  - Div, Tab 내부는 재귀 처리
 * @param           {objForm    : object    }   대상 Form   : this
 * @example         this.gfn_essential(this);
 */
pForm.gfn_essential = function(objForm)
{
    var arrComp = objForm.components;

    for (var i = 0; i < arrComp.length; i++) 
    {
        var obj = arrComp[i];

        if (obj instanceof nexacro.Div)             // Div 내부 (검색 영역, 등록 폼 등)
        {
            this.gfn_essential(obj.form);
        }
        else if (obj instanceof nexacro.Tab)        // Tab 내부
        {
            for (var j = 0; j < obj.tabpages.length; j++) 
            {
                this.gfn_essential(obj.tabpages[j].form);
            }
        }
        else if (obj instanceof nexacro.Static)     // 필수 라벨
        {
            this._gfn_essentialStatic(obj);
        }
        else if (obj instanceof nexacro.Grid)       // 그리드 필수 헤더
        {
            this._gfn_essentialGrid(obj);
        }
    }
};

/**
 * @description     Static 필수항목 * 붉은색 표시 함수
 *                  - cssclass에 txt_WF_Essential 지정 + text가 * 로 시작하면 변환
 * @param           {objStatic  : object    }   대상 Static     : this.sta_msgCls
 */
pForm._gfn_essentialStatic = function(objStatic)
{
    var MARK  = "<fc v='#D64545'>*</fc>";
    var sText = String(objStatic.text || "").trim();

    // * 붉은색 변환
    if (sText.charAt(0) == "*") 
    {
        objStatic.set_usedecorate(true);
        objStatic.set_text(MARK + sText.substr(1).trim());
    }
};

/**
 * @description     Grid 헤더 필수항목 * 붉은색 표시 함수
 *                  - 헤더 text가 * 로 시작하면 변환
 *                  - 그리드 포맷 변경 후 해당 그리드만 다시 적용할 때 단독 호출 가능
 * @param           {objGrid    : object    }   대상 Grid       : this.grd_message
 */
pForm._gfn_essentialGrid = function(objGrid)
{
    var MARK = "<fc v='#D64545'>*</fc>";
    var nCnt = objGrid.getCellCount("head");

    for (var i = 0; i < nCnt; i++) 
    {
        var sHead = String(objGrid.getCellProperty("head", i, "text") || "").trim();

        // * 붉은색 변환
        if (sHead.charAt(0) == "*") 
        {
            objGrid.setCellProperty("head", i, "displaytype", "decoratetext");
            objGrid.setCellProperty("head", i, "text", MARK + sHead.substr(1).trim());
        }
    }
};


/**
 * @description     문자열이 화면에 표시될 때의 가로 폭(px) 계산 함수
 *                  - 웹 브라우저(HTML5) 환경에서 Canvas로 계산
 *                  - 계산할 수 없는 환경(Runtime 등)이면 0 반환
 * @param           {sText  : String} 측정할 문자열       : "홍길동님 환영합니다"
 * @param           {sFont  : String} 글꼴 (CSS font 형식) : "12px Malgun Gothic"
 * @return          {nWidth : Number} 문자열 폭(px), 계산 불가 시 0
 * @example         var nWidth = this.gfn_getTextWidth("홍길동님 환영합니다", "12px Malgun Gothic");
 */
pForm.gfn_getTextWidth = function(sText, sFont)
{
    if (this.gfn_isNull(sText)) return 0;

    try
    {
        // 측정용 Canvas는 한 번만 생성하여 재사용
        if (!pForm._gfn_textCanvas)
        {
            pForm._gfn_textCanvas = document.createElement("canvas").getContext("2d");
        }

        var objContext = pForm._gfn_textCanvas;

        objContext.font = sFont;

        return Math.ceil(objContext.measureText(String(sText)).width);
    }
    catch (e)
    {
        // 웹 브라우저가 아닌 환경 (Canvas 미지원)
        return 0;
    }
};


/**
 * @description     프로파일 코드로 시스템 프로파일 값을 조회하는 함수
 *                  - 로그인 시 서버에서 받은 gds_profile(sys_profile)에서 조회
 *                  - 프로파일이 없거나 값이 비어 있으면 기본값 반환
 *                  - 반환값은 문자열이므로 숫자로 사용할 때는 parseInt 등으로 변환
 * @param           {sProfileCd     : String    }   프로파일 코드   : MDI_TAB_MAX_CNT
 * @param           {sDefaultValue  : String    }   기본값          : "7"
 * @return          {sReturnValue   : String    }   프로파일 값 (없으면 기본값)
 * @example         var sMaxCnt = this.gfn_getProfile("MDI_TAB_MAX_CNT", "7");
 */
pForm.gfn_getProfile = function(sProfileCd, sDefaultValue)
{
    // 기본값 (미입력 시 빈 문자열)
    var sReturnValue = this.gfn_isNull(sDefaultValue) ? "" : String(sDefaultValue);

    // 프로파일 전역 Dataset
    var gdsProfile = nexacro.getApplication().gds_profile;

    // 프로파일 Dataset 미존재 또는 미조회
    if (!gdsProfile || gdsProfile.getRowCount() == 0) return sReturnValue;

    // 프로파일 코드 검색
    var nRow = gdsProfile.findRow("PROFILE_CD", sProfileCd);

    if (nRow < 0) return sReturnValue;

    // 프로파일 값이 비어 있으면 기본값
    var sValue = gdsProfile.getColumn(nRow, "PROFILE_VALUE");

    if (this.gfn_isNull(sValue)) return sReturnValue;

    return String(sValue);
};


/**
 * @description     로그인 사용자가 프로파일 사용자 목록에 포함되는지 확인
 *                  - 프로파일 값 : 사용자ID 쉼표(,) 구분, * : 전체 사용자, 빈 값 : 없음
 *                  - 로그인 전(사용자정보 · 프로파일 없음)은 false
 * @param           {sProfileCd : String}   프로파일 코드 : MSG_NUM_SHOW_USER_LIST, PGM_ID_SHOW_USER_LIST
 * @return          {Boolean} 포함 여부
 * @example         if (this.gfn_isProfileUser("MSG_NUM_SHOW_USER_LIST")) { ... }
 * @since           2026-11-29
 */
pForm.gfn_isProfileUser = function(sProfileCd)
{
    var sUserId = String(this.gfn_getUserInfo("USER_ID")).trim().toUpperCase();
    var sList   = this.gfn_getProfile(sProfileCd, "");

    if (this.gfn_isNull(sUserId) || this.gfn_isNull(sList)) return false;

    var arrUser = String(sList).toUpperCase().split(",");

    for (var i = 0; i < arrUser.length; i++)
    {
        var sAllow = arrUser[i].trim();
        if (sAllow == "*" || sAllow == sUserId) return true;
    }
    return false;
};


/**
 * @description     화면 제목(div_com.sta_title) 옆에 도움말 아이콘 + [ 프로그램ID ] 표시
 *                  - 도움말 아이콘 : 제목 바로 오른쪽, 윗첨자처럼 작게 (14px, 모든 사용자)
 *                                    도움말 미등록 화면은 흐리게 · 클릭 안 됨 (gds_menu.HELP_YN)
 *                  - [ 프로그램ID ] : 도움말 아이콘 오른쪽 작은 글씨, 프로파일 PGM_ID_SHOW_USER_LIST 사용자만 (기본 ADMIN)
 *                  - 프로그램ID : 화면 파일명 (formurl "com::COM12010M.xfdl" → COM12010M), 없으면 Form id
 *                  - F1 키 대상 화면으로 등록 (화면 열림 · 탭 활성화 시)
 *                  - 화면 fn_init 에서 1회 호출
 * @param           {objForm : nexacro.Form}   업무 화면 : this
 * @return          없음
 * @example         this.gfn_showProgramId(this);
 * @since           2026-11-29
 *                  2026-11-29 도움말 아이콘 추가, 프로그램ID 표기 [ ID ] · 글씨 작게
 */
pForm.gfn_showProgramId = function(objForm)
{
    if (!objForm || !objForm.div_com || !objForm.div_com.form) return;

    var objDivForm = objForm.div_com.form;
    if (!objDivForm.sta_title || objDivForm.btn_help) return;

    var sPgmId = this._gfn_getProgramId(objForm);
    var objTitle = objDivForm.sta_title;
    var nTop     = nexacro.toNumber(objTitle.top, 2);

    // 1) 도움말 아이콘 (제목 오른쪽 위, 윗첨자처럼 작게)
    var objBtn = new Button();
    objBtn.init("btn_help", "sta_title:3", nTop + 1, 14, 14);
    objDivForm.addChild("btn_help", objBtn);
    objBtn.set_text("?");
    objBtn.set_cssclass("btn_WF_help");
    objBtn.set_tooltiptext("Help (F1)");
    objBtn.set_enable(this._gfn_hasHelp(objForm));
    objBtn.addEventHandler("onclick", function() { objForm.gfn_openHelp(objForm); }, objForm);
    objBtn.show();

    // 1-1) 화면 제목 아이콘(btn_pageTitle) : 즐겨찾기 추가 · 해제 (2026-11-30, 메뉴에 등록된 화면만)
    this._gfn_initFavButton(objForm, sPgmId);

    // 2) [ 프로그램ID ] (프로파일 사용자만)
    if (this.gfn_isProfileUser("PGM_ID_SHOW_USER_LIST"))
    {
        var objSta = new Static();
        objSta.init("sta_pgmId", "btn_help:6", nTop, 120, objTitle.height);
        objDivForm.addChild("sta_pgmId", objSta);

        objSta.set_text("[ " + sPgmId + " ]");
        objSta.set_cssclass("font_WF_pgmId");
        objSta.set_verticalAlign("middle");
        objSta.set_fittocontents("width");
        objSta.show();
    }

    // 3) F1 키 대상 화면 : 화면 열림 · 탭 활성화 시 등록
    if (typeof window != "undefined") window._besHelpForm = objForm;

    var objFrame = objForm.getOwnerFrame();
    if (objFrame)
    {
        objFrame.addEventHandler("onactivate", function() { if (typeof window != "undefined") window._besHelpForm = objForm; }, objForm);
    }
};

/**
 * @description     화면 도움말 팝업(SYS90010P) 열기
 *                  - 도움말 아이콘 클릭 · F1 키
 *                  - 도움말 미등록 화면 : NM-ALT-10160 (등록된 도움말이 없습니다.)
 * @param           {objForm : nexacro.Form} 업무 화면 (생략 시 this)
 * @example         this.gfn_openHelp(this);
 * @since           2026-11-29
 */
pForm.gfn_openHelp = function(objForm)
{
    objForm = objForm || this;

    if (!this._gfn_hasHelp(objForm))
    {
        this.gfn_msgBox("NM-ALT-10160");   // 등록된 도움말이 없습니다.
        return;
    }

    var sPgmId = this._gfn_getProgramId(objForm);

    // 화면 제목 (메뉴명)
    var sTitle = "";
    try { sTitle = objForm.div_com.form.sta_title.text; } catch (e) {}

    var objParent = objForm.getOwnerFrame() || nexacro.getApplication().mainframe;

    var objCF = new ChildFrame();
    objCF.init("popHelp_" + (new Date()).getTime(), 0, 0, 850, 460, null, null, "sys::SYS90010P.xfdl");   // 폭 : SYS90010P.fv_width (2026-12-02 680 → 850)
    objCF.set_openalign("center middle");
    objCF.set_showtitlebar(false);
    objCF.set_showstatusbar(false);
    objCF.set_resizable(false);
    objCF.set_dragmovetype("all");
    objCF.showModal(objParent, { pProgramId : sPgmId, pTitle : sTitle }, objForm);
};

/**
 * @description     화면 제목 아이콘(div_com.btn_pageTitle) 을 즐겨찾기 버튼으로 설정 (gfn_showProgramId 에서 호출)
 *                  - 메뉴(gds_menu)에 등록된 화면만 : 아이콘 오른쪽 아래가 별 (민트 : 미등록, 노랑 : 즐겨찾기)
 *                  - 클릭 : 즐겨찾기 추가 · 해제 (gfn_toggleFavorite)
 *                  - 메뉴에 없는 화면(팝업 · 템플릿 직접 실행 등)은 기존 아이콘 그대로
 * @param           {objForm : nexacro.Form} 업무 화면
 * @param           {sPgmId  : String}       프로그램ID
 */
pForm._gfn_initFavButton = function(objForm, sPgmId)
{
    var objBtn = objForm.div_com.form.btn_pageTitle;
    if (!objBtn) return;

    var sMenuCd = this._gfn_getMenuCd(sPgmId);
    if (this.gfn_isNull(sMenuCd)) return;

    objBtn._besMenuCd = sMenuCd;
    objBtn.set_cursor("pointer");

    // 화면 xfdl 에 연결된 기존 onclick(미사용 함수) 제거 후 즐겨찾기 연결
    try { objBtn.onclick.clear(); } catch (e) {}
    objBtn.addEventHandler("onclick", function(obj, e)
    {
        objForm.gfn_toggleFavorite(obj._besMenuCd, !objForm.gfn_isFavorite(obj._besMenuCd));
    }, objForm);

    this._gfn_setFavButton(objBtn);
};


/**
 * @description     즐겨찾기 버튼 표시 : 즐겨찾기 여부에 따라 아이콘 · 안내 문구 변경
 * @param           {objBtn : nexacro.Button} 화면 제목 아이콘 (_besMenuCd 설정된 버튼)
 */
pForm._gfn_setFavButton = function(objBtn)
{
    if (!objBtn || this.gfn_isNull(objBtn._besMenuCd)) return;

    var bFav = this.gfn_isFavorite(objBtn._besMenuCd);

    objBtn.set_cssclass(bFav ? "btn_WF_pageTitleFavOn" : "btn_WF_pageTitleFav");
    objBtn.set_tooltiptext(bFav ? "즐겨찾기 해제" : "즐겨찾기 추가");
};


/**
 * @description     프로그램ID → 메뉴코드 (gds_menu 화면 경로 기준, 없으면 "")
 * @param           {sPgmId : String} 프로그램ID (예 : SYS12010M)
 * @return          {String} 메뉴코드 (예 : SYS_LOG_10010)
 */
pForm._gfn_getMenuCd = function(sPgmId)
{
    var objMenu = nexacro.getApplication().gds_menu;
    if (!objMenu || this.gfn_isNull(sPgmId)) return "";

    for (var i = 0; i < objMenu.rowcount; i++)
    {
        var sUrl = String(objMenu.getColumn(i, "CHILD_PAGE_ULR") || "").replace(/^.*::/, "").replace(/\.xfdl$/i, "");
        if (sUrl == sPgmId) return String(objMenu.getColumn(i, "CHILD_MENU_CD") || "");
    }
    return "";
};


/**
 * @description     메뉴코드가 즐겨찾기(gds_fav)에 있는지 확인
 * @param           {sMenuCd : String} 메뉴코드
 * @return          {Boolean}
 * @example         this.gfn_isFavorite("SYS_LOG_10010");
 */
pForm.gfn_isFavorite = function(sMenuCd)
{
    var objFav = nexacro.getApplication().gds_fav;
    if (!objFav || this.gfn_isNull(sMenuCd)) return false;

    return objFav.findRow("MENU_CD", sMenuCd) >= 0;
};


/**
 * @description     즐겨찾기 추가 · 해제
 *                  - 서버 저장 (sys/SYS00000M/saveFavorite.do) 후 최신 목록을 gds_fav 에 반영
 *                  - 열린 업무 화면 제목 아이콘 · 왼쪽 즐겨찾기 탭 다시 표시 (gfn_refreshFavorite)
 *                  - 저장 중 중복 클릭 무시
 * @param           {sMenuCd : String}  메뉴코드
 * @param           {bAdd    : Boolean} true : 추가, false : 해제
 * @example         this.gfn_toggleFavorite("SYS_LOG_10010", true);
 */
pForm.gfn_toggleFavorite = function(sMenuCd, bAdd)
{
    if (this.gfn_isNull(sMenuCd) || this._gfv_favSaving) return;

    // 입력 · 결과용 임시 Dataset (호출한 화면에 1회 생성)
    var objIn  = this._gfn_getTempDs("ds_besFavIn",  ["MENU_CD", "FAV_YN"]);
    var objOut = this._gfn_getTempDs("ds_besFavOut", ["MENU_CD", "MENU_NM", "PAGE_URL", "PROGRAM_ID", "SORT_SEQ"]);

    objIn.clearData();
    var nRow = objIn.addRow();
    objIn.setColumn(nRow, "MENU_CD", sMenuCd);
    objIn.setColumn(nRow, "FAV_YN" , bAdd ? "Y" : "N");

    this._gfv_favSaving = true;

    this.gfn_transaction("saveFavorite", "svcUrl::sys/SYS00000M/saveFavorite.do", "inFav=ds_besFavIn", "ds_besFavOut=outSelectFavoriteList", "",
        function(sSvcID, nErrCd, sErrMsg)
        {
            this._gfv_favSaving = false;

            if (nErrCd < 0)
            {
                this.gfn_msgBox("NM-ERR-10030", [sErrMsg]);   // 처리 중 오류가 발생했습니다. {1}
                return;
            }

            var objFav = nexacro.getApplication().gds_fav;
            if (objFav) objFav.copyData(objOut);

            this.gfn_refreshFavorite();
        });
};


/**
 * @description     즐겨찾기 다시 표시 (gds_fav 기준)
 *                  - 열린 업무 화면(FrameSetWork) 의 제목 아이콘
 *                  - 왼쪽 즐겨찾기 탭 (Form_Left.fn_refreshFavorite)
 */
pForm.gfn_refreshFavorite = function()
{
    var objHFrame = null;
    try { objHFrame = nexacro.getApplication().mainframe.VFrameSetMain.VFrameSetWork.HFrameSetWork; } catch (e) {}
    if (!objHFrame) return;

    // 1) 열린 업무 화면 제목 아이콘
    try
    {
        var objFrames = objHFrame.VFrameSetContent.FrameSetWork.frames;

        for (var i = 0; i < objFrames.length; i++)
        {
            var objWork = objFrames[i] && objFrames[i].form;
            if (objWork && objWork.div_com && objWork.div_com.form) this._gfn_setFavButton(objWork.div_com.form.btn_pageTitle);
        }
    }
    catch (e) {}

    // 2) 왼쪽 즐겨찾기 탭
    var objLeft = objHFrame.LeftFrame;
    if (objLeft && objLeft.form && objLeft.form.fn_refreshFavorite) objLeft.form.fn_refreshFavorite();
};


/**
 * @description     현재 화면에 임시 Dataset 생성 (이미 있으면 그대로 사용, 컬럼은 문자형)
 * @param           {sDsId    : String} Dataset ID
 * @param           {arrCol   : Array}  컬럼 ID 목록
 * @return          {nexacro.NormalDataset}
 */
pForm._gfn_getTempDs = function(sDsId, arrCol)
{
    var objDs = this.objects[sDsId];

    if (!objDs)
    {
        objDs = new Dataset(sDsId, this);
        this.addChild(sDsId, objDs);

        for (var i = 0; i < arrCol.length; i++) objDs.addColumn(arrCol[i], "STRING", 256);
    }
    return objDs;
};


/**
 * @description     화면의 프로그램ID (내부) : formurl 파일명, 없으면 Form id
 * @param           {objForm : nexacro.Form} 업무 화면
 * @return          {String} 프로그램ID
 */
pForm._gfn_getProgramId = function(objForm)
{
    var sPgmId   = objForm.name;
    var objFrame = objForm.getOwnerFrame();

    if (objFrame && !this.gfn_isNull(objFrame.formurl))
    {
        sPgmId = String(objFrame.formurl).replace(/^.*::/, "").replace(/^.*\//, "").replace(/\.xfdl$/i, "");
    }
    return sPgmId;
};

/**
 * @description     도움말 등록 여부 (내부) : 로그인 메뉴정보 gds_menu.HELP_YN
 *                  - 메뉴에 없는 화면(팝업 등)은 등록 안 됨으로 처리
 * @param           {objForm : nexacro.Form} 업무 화면
 * @return          {Boolean}
 */
pForm._gfn_hasHelp = function(objForm)
{
    var objMenu = nexacro.getApplication().gds_menu;
    if (!objMenu || objMenu.getColIndex("HELP_YN") < 0) return false;

    var sPgmId = this._gfn_getProgramId(objForm);

    for (var i = 0; i < objMenu.rowcount; i++)
    {
        var sUrl = String(objMenu.getColumn(i, "CHILD_PAGE_ULR") || "").replace(/^.*::/, "").replace(/\.xfdl$/i, "");
        if (sUrl == sPgmId) return objMenu.getColumn(i, "HELP_YN") == "Y";
    }
    return false;
};


/**
 * @description     브라우저 탭 · 작업표시줄 아이콘 및 제목 설정 (라이브러리 로드 시 1회 자동 실행)
 *                  - Generate 시 index.html 이 새로 만들어져 favicon 링크가 빠지므로 스크립트로 추가
 *                  - favicon.ico, manifest.json, bes_icon_*.png 는 index.html 과 같은 폴더(webapp\bes-ui)에 위치
 *                  - 작업표시줄에 BES 아이콘 표시 : Chrome · Edge 에서 "앱으로 설치" 또는 "바로가기 만들기(창으로 열기)" 후 실행
 *                    (일반 브라우저 창은 Windows 가 브라우저 아이콘을 표시)
 * @since           2026-11-28
 */
(function _gfn_setBrowserIcon()
{
    if (typeof document == "undefined" || !document.head) return;

    var objHead = document.head;

    // link 태그 추가 (같은 rel 이 있으면 교체)
    function fn_setLink(sRel, sHref, sType, sSizes)
    {
        var arrOld = objHead.querySelectorAll("link[rel='" + sRel + "']");
        for (var i = 0; i < arrOld.length; i++)
        {
            objHead.removeChild(arrOld[i]);
        }

        var objLink = document.createElement("link");
        objLink.rel  = sRel;
        objLink.href = sHref;
        if (sType)  objLink.type  = sType;
        if (sSizes) objLink.setAttribute("sizes", sSizes);
        objHead.appendChild(objLink);
    }

    // 상대 경로 : index.html 기준 (컨텍스트 경로 /bes 등과 무관)
    fn_setLink("icon",             "./favicon.ico",        "image/x-icon");
    fn_setLink("apple-touch-icon", "./bes_icon_180.png",   "image/png", "180x180");
    fn_setLink("manifest",         "./manifest.json");

    // 테마 색상 (설치 앱 창 제목 표시줄)
    if (!objHead.querySelector("meta[name='theme-color']"))
    {
        var objMeta = document.createElement("meta");
        objMeta.name    = "theme-color";
        objMeta.content = "#1F3F73";
        objHead.appendChild(objMeta);
    }

    // 브라우저 탭 · 작업표시줄 제목
    if (!document.title)
    {
        document.title = "Built1 Enterprise System";
    }
})();


/**
 * @description     화면(폼)에 저장하지 않은 변경사항이 있는지 확인
 *                  - 그리드 · 바인드 항목에 연결된 Dataset 만 확인 (조회조건 ds_search*, 콤보 코드 Dataset 제외)
 *                  - 신규 · 삭제 행이 있거나, 체크박스(CHK) 외 컬럼 값이 바뀐 수정 행이 있으면 변경
 * @param           {objForm : nexacro.Form} 대상 화면 (업무 탭 ChildFrame 의 form)
 * @return          {Boolean}                true : 변경사항 있음
 * @example         if (this.gfn_isFormChanged(objChildFrame.form)) { ... }
 * @since           2026-11-28
 */
pForm.gfn_isFormChanged = function(objForm)
{
    if (!objForm) return false;

    var objDsMap = {};
    _gfn_collectBindDs(objForm, objDsMap);

    for (var sId in objDsMap)
    {
        if (_gfn_isDsChanged(objDsMap[sId])) return true;
    }
    return false;
};

/**
 * @description     열려 있는 업무 탭 전체 중 변경사항이 있는 화면이 있는지 확인
 *                  - 현재 보고 있는 탭이 아니어도 확인 (예 : 3번째 탭을 보는 중 2번째 탭 변경)
 * @return          {Boolean} true : 변경된 화면 있음
 * @example         if (this.gfn_isWorkChanged()) { ... }
 * @since           2026-11-28
 */
pForm.gfn_isWorkChanged = function()
{
    var objFrameSet = _gfn_getWorkFrameSet();
    if (!objFrameSet || !objFrameSet.frames) return false;

    for (var i = 0; i < objFrameSet.frames.length; i++)
    {
        var objFrame = objFrameSet.frames[i];
        if (objFrame && objFrame.form && pForm.gfn_isFormChanged(objFrame.form)) return true;
    }
    return false;
};

/**
 * @description     확인(예 · 아니오) 메시지 표시 후 [예] 선택 시 함수 실행
 *                  - 메시지번호가 공통 메시지(gds_message)에 없으면 기본 문구로 표시
 * @param           {sMessageNum  : String}   메시지번호        : "NM-CNF-10050"
 * @param           {sDefaultText : String}   미등록 시 기본 문구
 * @param           {fnYes        : Function} [예] 선택 시 실행할 함수 (this : 호출한 화면)
 * @example         this.gfn_msgConfirm("NM-CNF-10050", "변경사항이 존재합니다. 화면을 닫으시겠습니까?", function() { ... });
 * @since           2026-11-28
 */
pForm.gfn_msgConfirm = function(sMessageNum, sDefaultText, fnYes)
{
    var fnCallback = function(sMsgNum, sReturn)
    {
        if (sReturn == "Y" && typeof fnYes == "function") fnYes.call(this);
    };

    var objMsgDs = nexacro.getApplication().gds_message;

    if (objMsgDs && objMsgDs.findRow("MESSAGE_NUM", sMessageNum) >= 0)
    {
        this.gfn_msgBox(sMessageNum, null, fnCallback, "YN");
    }
    else
    {
        this.gfn_msgBoxText("C", sDefaultText, fnCallback, "YN");
    }
};

/* ---------- 변경 확인 내부 함수 ---------- */

// 업무 FrameSet (로그인 후 업무 탭 ChildFrame 들의 부모)
function _gfn_getWorkFrameSet()
{
    try
    {
        return nexacro.getApplication().mainframe.VFrameSetMain.VFrameSetWork.HFrameSetWork.VFrameSetContent.FrameSetWork;
    }
    catch (e)
    {
        return null;
    }
}

// 그리드 · 바인드 항목에 연결된 Dataset 수집 (Div · Tab 안쪽 포함)
function _gfn_collectBindDs(objForm, objDsMap)
{
    var arrComp = objForm.components;

    for (var i = 0; arrComp && i < arrComp.length; i++)
    {
        var objComp = arrComp[i];

        if (objComp instanceof nexacro.Grid)
        {
            var objDs = objComp.getBindDataset();
            if (objDs) _gfn_addDs(objDs, objDsMap);
        }
        else if (objComp instanceof nexacro.Div && objComp.form)
        {
            _gfn_collectBindDs(objComp.form, objDsMap);
        }
        else if (objComp instanceof nexacro.Tab)
        {
            for (var j = 0; j < objComp.tabpages.length; j++)
            {
                _gfn_collectBindDs(objComp.tabpages[j].form, objDsMap);
            }
        }
    }

    // 바인드 항목 (입력 폼)
    var arrBind = objForm.binds;
    for (var k = 0; arrBind && k < arrBind.length; k++)
    {
        var sDsId = arrBind[k].datasetid;
        var objBindDs = sDsId ? objForm.objects[sDsId] : null;
        if (objBindDs) _gfn_addDs(objBindDs, objDsMap);
    }
}

// 조회조건 Dataset 제외 후 추가
function _gfn_addDs(objDs, objDsMap)
{
    var sId = objDs.name || objDs.id || "";
    if (sId.indexOf("ds_search") == 0) return;
    objDsMap[sId] = objDs;
}

// Dataset 변경 여부 (체크박스 CHK 만 바뀐 행 제외, 원본 Dataset 상태는 바꾸지 않음)
function _gfn_isDsChanged(objDs)
{
    if (objDs.getDeletedRowCount && objDs.getDeletedRowCount() > 0) return true;

    for (var i = 0; i < objDs.rowcount; i++)
    {
        var nType = objDs.getRowType(i);

        if (nType == Dataset.ROWTYPE_INSERT) return true;
        if (nType != Dataset.ROWTYPE_UPDATE) continue;

        for (var j = 0; j < objDs.getColCount(); j++)
        {
            var sCol = objDs.getColID(j);
            if (sCol == "CHK") continue;
            if (objDs.getColumn(i, sCol) !== objDs.getOrgColumn(i, sCol)) return true;
        }
    }
    return false;
}

/**
 * @description     새로고침 · 창 닫기 시 변경사항 확인 (라이브러리 로드 시 1회 자동 실행)
 *                  1) F5 · Ctrl+R · Ctrl+F5 : 변경된 업무 화면이 있으면 BES 메시지 팝업으로 확인
 *                     "화면을 종료하시겠습니까? 변경사항을 확인하시기 바랍니다." (NM-CNF-10040)
 *                     [예] → 새로고침 (로그인 화면으로 이동), [아니오] → 계속 작업
 *                  2) 브라우저 새로고침 버튼 · 창(탭) 닫기 · 주소 이동 : 브라우저 기본 확인 창
 *                     (문구는 브라우저가 정하며 바꿀 수 없음)
 *                  - 변경사항이 없으면 확인 없이 그대로 진행
 * @since           2026-11-28
 */
(function _gfn_setLeaveGuard()
{
    if (typeof window == "undefined" || window._besLeaveGuard) return;
    window._besLeaveGuard = true;
    window._besLeaveSkip  = false;

    // 1) 새로고침 키
    window.addEventListener("keydown", function(e)
    {
        var bReload = (e.key == "F5" || e.keyCode == 116)
                   || ((e.ctrlKey || e.metaKey) && (e.key == "r" || e.key == "R"));
        if (!bReload) return;
        if (!pForm.gfn_isWorkChanged()) return;            // 변경 없음 : 그대로 새로고침

        e.preventDefault();
        e.stopPropagation();

        var objTop = null;
        try { objTop = nexacro.getApplication().mainframe.VFrameSetMain.VFrameSetWork.TopFrame.form; } catch (ex) {}
        if (!objTop) return;

        objTop.gfn_msgConfirm("NM-CNF-10040", "화면을 종료하시겠습니까? 변경사항을 확인하시기 바랍니다.", function()
        {
            window._besLeaveSkip = true;
            window.location.reload();
        });
    }, true);

    // 2) 브라우저 버튼 · 창 닫기
    window.addEventListener("beforeunload", function(e)
    {
        if (window._besLeaveSkip) return;
        if (!pForm.gfn_isWorkChanged()) return;

        e.preventDefault();
        e.returnValue = "";
        return "";
    });
})();


/**
 * @description     F1 키 → 현재 업무 화면 도움말 (라이브러리 로드 시 1회 자동 실행)
 *                  - 브라우저 기본 F1(도움말 페이지 열기) 차단
 *                  - 대상 화면 : gfn_showProgramId 에서 등록한 마지막 활성 화면 (window._besHelpForm)
 * @since           2026-11-29
 */
(function _gfn_setHelpKey()
{
    if (typeof window == "undefined" || window._besHelpKey) return;
    window._besHelpKey = true;

    window.addEventListener("keydown", function(e)
    {
        if (!(e.key == "F1" || e.keyCode == 112)) return;

        e.preventDefault();
        e.stopPropagation();

        var objForm = window._besHelpForm;
        if (!objForm || !objForm.getOwnerFrame || !objForm.getOwnerFrame()) return;   // 닫힌 화면

        objForm.gfn_openHelp(objForm);
    }, true);
})();


/**
 * @description     조회조건 표준 배치 (2026-12-02 공통 적용)
 *                  - 한 줄에 조회 항목 3칸 : 조회 · 초기화 버튼을 뺀 나머지 폭을 3칸으로 균등 배분 (항목이 3개보다 적어도 3칸 기준)
 *                  - 항목 : 라벨(넓이 90, 오른쪽 정렬) + 5 + 입력 (칸 폭에 맞춰 늘어남, 최소 80), 다음 항목과 간격 10
 *                  - 기간(From ~ To) : 한 칸 안에서 시작 · 종료 달력을 같은 넓이로 나눔 (가운데 ~ 16)
 *                  - 줄 수 : 항목 3개까지 1줄 (조회조건 높이 46, 위 · 아래 여백 11)
 *                            4개 이상 2줄 이상 (높이 = 위 8 + 줄 24 × n + 줄 간격 4 × (n - 1) + 아래 8, 2줄 = 68)
 *                  - 체크박스 등 추가 항목(objOpt.extra) : 2번째 줄 조회 버튼 아래 (1줄 화면이면 2줄로 늘림)
 *                  - 조회 · 초기화 버튼 : 첫 줄 오른쪽 (초기화 오른쪽 여백 4, 버튼 68, 사이 2), 마지막 칸과 버튼 사이 20
 *                  - 화면 크기 변경 시 자동 다시 배치 (조회조건 Div onsize)
 *                  - 화면 fn_init 에서 1회 호출 (gfn_essential 다음)
 * @param           {objDiv   : nexacro.Div} 조회조건 Div (div_search)
 * @param           {arrItems : Array      } 항목 목록 (배치 순서) : [라벨ID, 입력ID] 또는 기간 [라벨ID, 시작ID, 물결ID, 종료ID]
 * @param           {objOpt   : Object     } (생략 가능) { extra : [컴포넌트ID, ...], inputW : 숫자 또는 [항목별 넓이, ...] }
 *                                          inputW : 입력칸 넓이 고정 (2026-12-04) → 칸이 왼쪽부터 붙어서 배치, 같은 열은 가장 넓은 칸 기준 정렬
 *                                                   기간 칸은 지정한 넓이 그대로 (2026-12-11, 균등 칸보다 넓어도 됨)
 *                                                   생략 시 기존과 같음 (한 줄 3칸 균등, 입력칸이 화면 넓이에 맞춰 늘어남)
 * @return          없음
 * @example         this.gfn_searchLayout(this.div_search, [["sta_code_type_txt", "edt_code_type_txt"], ["sta_use_yn", "cbo_use_yn"]]);
 * @example         this.gfn_searchLayout(this.div_search, [["sta_user_txt", "edt_user_txt"], ["sta_use_yn", "cbo_use_yn"]], { inputW : [160, 100] });
 *                  this.gfn_searchLayout(this.div_search, [["sta_period", "cal_from", "sta_tilde", "cal_to"], ["sta_log_type_cd", "cbo_log_type_cd"]], { extra : ["chk_backup_yn"] });
 * @since           2026-12-02
 */
pForm.gfn_searchLayout = function(objDiv, arrItems, objOpt)
{
    if (!objDiv || !objDiv.form || !arrItems) return;

    var objF   = objDiv.form;
    var arrExt = (objOpt && objOpt.extra) ? objOpt.extra : [];

    // 표준 규격 (150.개발 표준 가이드 : 조회조건 표준)
    var nCols     = 3;     // 한 줄 항목 수
    var nLeft     = 10;    // 왼쪽 여백
    var nLabelW   = 90;    // 라벨 넓이
    var nLabelGap = 5;     // 라벨 ~ 입력
    var nItemGap  = 10;    // 항목 ~ 다음 항목
    var nMinInput = 80;    // 입력 최소 넓이
    var nRowH     = 24;    // 줄 높이 (라벨 · 입력 · 버튼)
    var nRowGap   = 4;     // 줄 간격 (2줄 이상)
    var nBtnW     = 68;    // 조회 · 초기화 버튼 넓이
    var nBtnGap   = 2;     // 조회 ~ 초기화
    var nBtnRight = 4;     // 초기화 오른쪽 여백
    var nAreaGap  = 20;    // 마지막 칸 ~ 조회 버튼
    var nTildeW   = 16;    // 기간 물결(~) 넓이

    // 줄 수 · 위 여백 · 높이
    var nRows = Math.max(1, Math.ceil(arrItems.length / nCols));
    if (arrExt.length > 0 && nRows < 2) nRows = 2;

    var nTop    = (nRows == 1) ? 11 : 8;
    var nHeight = (nRows == 1) ? 46 : nTop * 2 + nRowH * nRows + nRowGap * (nRows - 1);

    if (objDiv.getOffsetHeight() != nHeight) objDiv.set_height(nHeight);

    // 안쪽 폭 (테두리 제외)
    var nInnerW = objF.getOffsetWidth ? objF.getOffsetWidth() : 0;
    if (!nInnerW) nInnerW = objDiv.getOffsetWidth() - 2;

    // 조회 · 초기화 버튼 (첫 줄 오른쪽)
    var nBtnLeft = nInnerW - nBtnRight - nBtnW - nBtnGap - nBtnW;

    if (objF.btn_searchClear) objF.btn_searchClear.move(nInnerW - nBtnRight - nBtnW, nTop, nBtnW, nRowH);
    if (objF.btn_search)      objF.btn_search.move(nBtnLeft, nTop, nBtnW, nRowH);

    // 칸 폭 (다음 항목 간격 포함)
    var nSlotW  = Math.floor((nBtnLeft - nAreaGap - nLeft + nItemGap) / nCols);
    var nInputW = Math.max(nMinInput, nSlotW - nItemGap - nLabelW - nLabelGap);

    // 2026-12-04 : 입력칸 넓이 고정 (objOpt.inputW) → 열마다 넓이 · 시작 위치 계산 (균등 칸 넓이보다 넓으면 균등 넓이)
    var vInputW = (objOpt && objOpt.inputW != null) ? objOpt.inputW : null;
    var arrColW = [];   // 열별 입력칸 넓이
    var arrColX = [];   // 열별 시작 위치

    if (vInputW != null)
    {
        for (var c = 0; c < nCols; c++) arrColW[c] = 0;

        for (var k = 0; k < arrItems.length; k++)
        {
            var nW = Array.isArray(vInputW) ? vInputW[k] : vInputW;
            // 2026-12-11 : 기간(From ~ To) 칸은 균등 칸 넓이로 줄이지 않음 (달력 두 개 + ~ 가 잘리지 않게, 예 236 = 110 + 16 + 110)
            if (arrItems[k] && arrItems[k].length >= 4) nW = Math.max(nMinInput, parseInt(nW, 10) || nInputW);
            else nW = Math.min(nInputW, Math.max(nMinInput, parseInt(nW, 10) || nInputW));
            arrColW[k % nCols] = Math.max(arrColW[k % nCols], nW);
        }

        var nColX = nLeft;
        for (var c = 0; c < nCols; c++)
        {
            arrColX[c] = nColX;
            nColX += nLabelW + nLabelGap + (arrColW[c] || nInputW) + nItemGap;
        }
    }

    for (var i = 0; i < arrItems.length; i++)
    {
        var arrId = arrItems[i];
        var nX    = (vInputW != null) ? arrColX[i % nCols] : nLeft + (i % nCols) * nSlotW;
        var nItemW = (vInputW != null) ? arrColW[i % nCols] : nInputW;
        var nY    = nTop + Math.floor(i / nCols) * (nRowH + nRowGap);
        var nInX  = nX + nLabelW + nLabelGap;

        var objLabel = objF[arrId[0]];
        if (objLabel)
        {
            objLabel.move(nX, nY, nLabelW, nRowH);
            objLabel.set_textAlign("right");
            objLabel.set_verticalAlign("middle");
        }

        // 기간 (From ~ To)
        if (arrId.length >= 4)
        {
            var nCalW = Math.max(nMinInput, Math.floor((nItemW - nTildeW) / 2));

            if (objF[arrId[1]]) objF[arrId[1]].move(nInX, nY, nCalW, nRowH);
            if (objF[arrId[2]]) objF[arrId[2]].move(nInX + nCalW, nY, nTildeW, nRowH);
            if (objF[arrId[3]]) objF[arrId[3]].move(nInX + nCalW + nTildeW, nY, nCalW, nRowH);
            continue;
        }

        if (objF[arrId[1]]) objF[arrId[1]].move(nInX, nY, nItemW, nRowH);
    }

    // 추가 항목 (체크박스 등) : 2번째 줄 조회 버튼 아래
    var nExtX = nBtnLeft;
    for (var j = 0; j < arrExt.length; j++)
    {
        var objExt = objF[arrExt[j]];
        if (!objExt) continue;

        var nExtW = (j == arrExt.length - 1) ? (nInnerW - nBtnRight - nExtX) : objExt.getOffsetWidth();
        objExt.move(nExtX, nTop + nRowH + nRowGap, nExtW, nRowH);
        nExtX += nExtW + nItemGap;
    }

    // 화면 크기 변경 시 다시 배치 (1회 등록)
    if (!objDiv._gfv_searchLayout)
    {
        objDiv.addEventHandler("onsize", function(obj, e)
        {
            var objInfo = obj._gfv_searchLayout;
            if (objInfo) this.gfn_searchLayout(obj, objInfo.items, objInfo.opt);
        }, this);
    }

    objDiv._gfv_searchLayout = { items : arrItems, opt : objOpt };
};


/**
 * @description  리포트(재스퍼) 출력 - 2026-12-07
 *               - 서버 : core/report/print.do (ReportController, 리포트ID 는 서버 ReportRegistry 에 등록된 것만)
 *               - 미리보기(기본) : 새 브라우저 창에서 PDF 열기 → 브라우저 PDF 뷰어로 보기 · 인쇄 · 저장
 *                 (클릭 이벤트 안에서 바로 호출해야 팝업 차단에 걸리지 않음, transaction 콜백 안에서 호출 금지)
 *               - 내려받기(down : true) : FileDownTransfer (POST), 오류 시 공통 메시지 대신 서버 안내 문구 표시
 *               - 조회조건 : { 이름 : 값 } 또는 Dataset (첫 행 컬럼 전체), 서버는 리포트에 등록한 이름만 사용
 * @param        {sReportId : String}  리포트ID (예 : "COM11010R01")
 * @param        {objParam  : Object}  조회조건 ({ USER_TXT : "kim" } 또는 this.ds_search)
 * @param        {objOpt    : Object}  선택 { type : "PDF"(기본) | "XLSX", down : true(내려받기) | false(미리보기) }
 * @example      this.gfn_report("COM11010R01", this.ds_search);                          // PDF 미리보기
 *               this.gfn_report("COM11010R01", this.ds_search, { type : "XLSX", down : true });   // 엑셀 내려받기
 */
pForm.gfn_report = function(sReportId, objParam, objOpt)
{
    if (this.gfn_isNull(sReportId)) return;

    var sType = (objOpt && objOpt.type) ? String(objOpt.type).toUpperCase() : "PDF";
    var bDown = (objOpt && objOpt.down) ? true : false;

    // 1. 보낼 값 : 리포트ID · 출력형식 · 내려받기 + 조회조건
    var arrKey = ["REPORT_ID", "OUT_TYPE", "DOWN_YN"];
    var arrVal = [sReportId, sType, (bDown ? "Y" : "N")];

    if (objParam instanceof nexacro.NormalDataset)
    {
        for (var i = 0; i < objParam.getColCount(); i++)
        {
            var sColId = objParam.getColID(i);
            arrKey.push(sColId);
            arrVal.push(objParam.rowcount > 0 ? objParam.getColumn(0, sColId) : null);
        }
    }
    else if (objParam)
    {
        for (var sKey in objParam)
        {
            if (!objParam.hasOwnProperty(sKey)) continue;
            arrKey.push(sKey);
            arrVal.push(objParam[sKey]);
        }
    }

    // 2. 내려받기 : FileDownTransfer (화면마다 1개 생성해서 다시 사용)
    if (bDown)
    {
        var objFdt = this._gfv_reportFdt;
        if (!objFdt)
        {
            objFdt = new nexacro.FileDownTransfer("_gfv_reportFdt", this);
            this.addChild("_gfv_reportFdt", objFdt);
            objFdt.addEventHandler("onerror", function(obj, e)
            {
                this.alert("리포트 내려받기 중 오류가 발생했습니다. (" + e.statuscode + ")");
            }, this);
            this._gfv_reportFdt = objFdt;
        }

        objFdt.clearPostDataList();
        for (var k = 0; k < arrKey.length; k++)
        {
            objFdt.setPostData(arrKey[k], this.gfn_isNull(arrVal[k]) ? "" : String(arrVal[k]));
        }
        objFdt.download("svcUrl::core/report/print.do");
        return;
    }

    // 3. 미리보기 : 새 창 (svcUrl 기준 주소, 같은 도메인이라 로그인 세션 그대로)
    var arrQuery = [];
    for (var q = 0; q < arrKey.length; q++)
    {
        arrQuery.push(encodeURIComponent(arrKey[q]) + "=" + encodeURIComponent(this.gfn_isNull(arrVal[q]) ? "" : String(arrVal[q])));
    }

    var objSvc  = nexacro.getEnvironment().services ? nexacro.getEnvironment().services["svcUrl"] : null;
    var sSvcUrl = (objSvc && objSvc.url) ? objSvc.url : "../bes/";
    var sUrl    = sSvcUrl + "core/report/print.do?" + arrQuery.join("&");

    if (typeof window != "undefined" && window.open)
    {
        sUrl = new URL(sUrl, window.location.href).href;

        var nW = Math.min(1100, screen.availWidth  - 40);
        var nH = Math.min(900 , screen.availHeight - 60);
        var sFeature = "width=" + nW + ",height=" + nH + ",left=" + Math.max(0, (screen.availWidth - nW) / 2)
                     + ",top=" + Math.max(0, (screen.availHeight - nH) / 2) + ",resizable=yes,scrollbars=yes";

        var objWin = window.open(sUrl, "bes_report_" + sReportId, sFeature);
        if (!objWin) this.alert("팝업이 차단되었습니다. 브라우저 주소창 오른쪽에서 팝업을 허용해 주세요.");
    }
    else
    {
        system.execBrowser(sUrl);
    }
};


/**
 * @description     글 + 이미지 편집기 (webapp/editor/besEditor.html) 를 WebBrowser 에 띄우고 화면과 연결
 *                  - 이미지 : Ctrl+V 붙여넣기 · 끌어다 놓기 · [이미지] 버튼 → 서버 core/editor/uploadImage.do 에 올려 글 사이에 표시
 *                  - 연결 : 브라우저 창 window.besEditorHub (편집기가 열리면 register, 내용이 바뀌면 notify)
 *                    WebBrowser 내부 함수(callMethod 등)를 쓰지 않아 넥사크로 버전과 관계없이 동작 (HTML5 · 같은 주소)
 *                  - 편집기가 열리기 전에 넘긴 내용 · 읽기 전용 · 옵션은 기다렸다가 열리면 넣음
 *                  - 내용이 바뀌면 화면 함수 objOpt.onchange(sId, sHtml) 호출 (0.3초 모아서) → 화면이 Dataset 에 넣음
 *                  - 오류(형식 · 크기 · 올리기 실패)는 메시지로 안내 (NM-ALT-10410 · 10640 · 10650)
 * @param           {objWeb : nexacro.WebBrowser}  편집기를 띄울 WebBrowser
 * @param           {objOpt : Object}             { mode : "edit" · "view", onchange : "fn_xxx", placeholder : "...", maxMb : 10 }
 * @return          {String} 편집기 ID (gfn_editorSetHtml · gfn_editorGetHtml 등에 사용)
 * @example         this.fv_edId = this.gfn_editorInit(this.div_edit.form.web_content, { onchange : "fn_editor_onchange", placeholder : "내용 입력" });
 * @since           2026-12-09
 */
pForm.gfn_editorInit = function(objWeb, objOpt)
{
    var opt  = objOpt || {};
    var hub  = this._gfn_editorHub();
    var sId  = "ed" + (new Date()).getTime() + Math.floor(Math.random() * 10000);
    var nMax = parseInt(opt.maxMb || this.gfn_getProfile("EDITOR_IMAGE_MAX_MB", "10"), 10);

    hub.items[sId] = {
         form     : this
        ,web      : objWeb
        ,win      : null
        ,html     : null
        ,readonly : false
        ,uploading: 0
        ,onchange : opt.onchange || ""
        ,options  : { maxMb : (nMax >= 1 && nMax <= 20) ? nMax : 10, placeholder : opt.placeholder || "" }
    };

    // 편집기 주소 : svcUrl 기준 (리포트 gfn_report 와 같은 방식, 같은 주소라 로그인 세션 그대로)
    var objSvc  = nexacro.getEnvironment().services ? nexacro.getEnvironment().services["svcUrl"] : null;
    var sSvcUrl = (objSvc && objSvc.url) ? objSvc.url : "../bes/";
    var sUrl    = sSvcUrl + "editor/besEditor.html?id=" + sId + "&mode=" + (opt.mode == "view" ? "view" : "edit");

    if (typeof window != "undefined") sUrl = new URL(sUrl, window.location.href).href;

    objWeb.set_url(sUrl);
    return sId;
};


/**
 * @description     편집기 내용 넣기 (행 이동 · 조회 후), 읽기 전용 여부 함께 지정
 *                  - 태그 없는 예전 내용은 줄바꿈을 살려 표시, 넣은 직후는 변경 없음 상태
 * @param           {sId : String} gfn_editorInit 결과  {sHtml : String} 내용  {bReadonly : Boolean} 읽기 전용
 */
pForm.gfn_editorSetHtml = function(sId, sHtml, bReadonly)
{
    var item = this._gfn_editorHub().items[sId];
    if (!item) return;

    item.html     = this.gfn_isNull(sHtml) ? "" : String(sHtml);
    item.readonly = !!bReadonly;

    if (item.win && item.win.besEditor)
    {
        try
        {
            item.win.besEditor.setReadonly(item.readonly);
            item.win.besEditor.setHtml(item.html);
        }
        catch (ex) {}
    }
};


/**
 * @description     편집기 내용 꺼내기 (저장 직전 : 0.3초 모으는 사이 입력한 글자까지)
 * @param           {sId : String} gfn_editorInit 결과
 * @return          {String} 바뀐 내용, 바뀌지 않았으면 null
 */
pForm.gfn_editorGetHtml = function(sId)
{
    var item = this._gfn_editorHub().items[sId];
    if (!item || !item.win || !item.win.besEditor) return null;

    try
    {
        return item.win.besEditor.isDirty() ? item.win.besEditor.getHtml() : null;
    }
    catch (ex)
    {
        return null;
    }
};


/**
 * @description     편집기 이미지 올리는 중 여부 (저장 전 확인 : 올리는 중이면 NM-ALT-10660)
 * @param           {sId : String} gfn_editorInit 결과
 * @return          {Boolean}
 */
pForm.gfn_editorUploading = function(sId)
{
    var item = this._gfn_editorHub().items[sId];
    return !!(item && item.uploading > 0);
};


/**
 * @description     편집기로 입력 위치 이동
 * @param           {sId : String} gfn_editorInit 결과
 */
pForm.gfn_editorFocus = function(sId)
{
    var item = this._gfn_editorHub().items[sId];
    if (item && item.win && item.win.besEditor)
    {
        try { item.win.besEditor.focus(); } catch (ex) {}
    }
};


/**
 * @description     (내부) 편집기 연결 객체 : 브라우저 창 하나에 1개 (window.besEditorHub)
 *                  - register : 편집기가 열림 → 기다리던 내용 · 읽기 전용 · 옵션 넣기
 *                  - notify   : change (화면 onchange 호출) · uploading (올리는 중 개수) · error (메시지)
 */
pForm._gfn_editorHub = function()
{
    var root = (typeof window != "undefined") ? window : nexacro;
    if (root.besEditorHub) return root.besEditorHub;

    var hub = { items : {} };

    hub.register = function(sId, win)
    {
        var item = hub.items[sId];
        if (!item) return;

        item.win = win;
        try
        {
            win.besEditor.setOptions(item.options);
            win.besEditor.setReadonly(item.readonly);
            win.besEditor.setHtml(item.html == null ? "" : item.html);
        }
        catch (ex) {}
    };

    hub.notify = function(sId, msg)
    {
        var item = hub.items[sId];
        if (!item || !msg) return;

        var objForm = item.form;
        switch (msg.type)
        {
            case "change":
                if (item.onchange && typeof objForm[item.onchange] == "function") objForm[item.onchange].call(objForm, sId, msg.html || "");
                break;

            case "uploading":
                item.uploading = msg.count || 0;
                break;

            case "error":
                if (msg.code == "TYPE")      objForm.gfn_msgBox("NM-ALT-10410", [msg.name || "", "png, jpg, jpeg, gif, webp, bmp"]);   // 올릴 수 없는 파일 형식입니다. ({1}) 가능한 형식 : {2}
                else if (msg.code == "SIZE") objForm.gfn_msgBox("NM-ALT-10640", [msg.maxMb]);                                       // 이미지는 {1}MB 이하만 넣을 수 있습니다.
                else                         objForm.gfn_msgBox("NM-ALT-10650", [msg.message || ""]);                               // 이미지를 올리지 못했습니다. ({1})
                break;
        }
    };

    root.besEditorHub = hub;
    return hub;
};


/**
 * @description     전자결재 화면 양식 (webapp/appr/besApprForm.html) 을 WebBrowser 에 띄우고 화면과 연결
 *                  - 엑셀 양식 레이아웃(서버가 만든 JSON)으로 엑셀과 같은 모양의 표를 그리고, 입력칸에 바로 입력
 *                  - mode : "design" 결재양식(COM14010M) 입력칸 지정 · 엑셀 양식 올리기, "doc" 결재상신 · 결재함 (입력 · 보기)
 *                  - 연결 : 브라우저 창 window.besApprFormHub (편집기 gfn_editorInit 과 같은 방식)
 *                    양식 화면이 열리기 전에 넘긴 내용은 기다렸다가 열리면 넣음
 *                  - 바뀌면 objOpt.onchange(sId) (0.3초 모아서), 엑셀을 올리면 objOpt.onupload(sId, { token, fileNm, fileSize })
 *                  - 사원 고르는 칸(업무 대행자 등)을 누르면 objOpt.onpick(sId, { key, kind : "emp", label, value }) → 고른 값은 gfn_apprFormCall(sId, "setValue", { key, value }) (2026-12-15)
 * @param           {objWeb : nexacro.WebBrowser}  양식을 띄울 WebBrowser
 * @param           {objOpt : Object}             { mode : "design" · "doc", onchange : "fn_xxx", onupload : "fn_xxx", onpick : "fn_xxx" }
 * @return          {String} 양식 화면 ID (gfn_apprFormSet · gfn_apprFormCall 에 사용)
 * @example         this.fv_afId = this.gfn_apprFormInit(this.div_edit.form.web_doc, { mode : "doc", onchange : "fn_apprForm_onchange" });
 * @since           2026-12-11
 */
pForm.gfn_apprFormInit = function(objWeb, objOpt)
{
    var opt = objOpt || {};
    var hub = this._gfn_apprFormHub();
    var sId = "af" + (new Date()).getTime() + Math.floor(Math.random() * 10000);

    hub.items[sId] = {
         form     : this
        ,web      : objWeb
        ,win      : null
        ,data     : null
        ,onchange : opt.onchange || ""
        ,onupload : opt.onupload || ""
        ,onpick   : opt.onpick   || ""
    };

    var objSvc  = nexacro.getEnvironment().services ? nexacro.getEnvironment().services["svcUrl"] : null;
    var sSvcUrl = (objSvc && objSvc.url) ? objSvc.url : "../bes/";
    var sUrl    = sSvcUrl + "appr/besApprForm.html?id=" + sId + "&mode=" + (opt.mode == "design" ? "design" : "doc");

    if (typeof window != "undefined") sUrl = new URL(sUrl, window.location.href).href;

    objWeb.set_url(sUrl);
    return sId;
};


/**
 * @description     화면 양식 내용 넣기 (양식 · 문서를 고를 때)
 * @param           {sId : String} gfn_apprFormInit 결과
 * @param           {objData : Object} { layout : 레이아웃 JSON, field : 입력칸 JSON, value : 입력값 JSON,
 *                                       lines : [{ seq, name, user, result, date }], user : { name, dept },
 *                                       readonly : 읽기 전용, empty : 레이아웃이 없을 때 보일 안내 }
 */
pForm.gfn_apprFormSet = function(sId, objData)
{
    var item = this._gfn_apprFormHub().items[sId];
    if (!item) return;

    item.data = objData || {};
    if (item.win && item.win.besApprForm)
    {
        try { item.win.besApprForm.setData(item.data); } catch (ex) { trace("gfn_apprFormSet : " + ex); }
    }
};


/**
 * @description     화면 양식 함수 부르기 (양식 화면이 아직 열리지 않았으면 null)
 *                  - getValue  : 입력값 JSON (저장)          - getField : 입력칸 JSON (결재양식 저장)
 *                  - check     : 필수 칸 확인 { ok, label }   - signNames : 결재칸 이름 목록
 *                  - isDirty · hasLayout · hasFields · setLines(결재선) · focus
 * @param           {sId : String} gfn_apprFormInit 결과  {sMethod : String} 함수 이름  {vArg : any} 넘길 값
 * @return          함수 결과
 */
pForm.gfn_apprFormCall = function(sId, sMethod, vArg)
{
    var item = this._gfn_apprFormHub().items[sId];
    if (!item || !item.win || !item.win.besApprForm || typeof item.win.besApprForm[sMethod] != "function") return null;

    try
    {
        return item.win.besApprForm[sMethod](vArg);
    }
    catch (ex)
    {
        trace("gfn_apprFormCall " + sMethod + " : " + ex);
        return null;
    }
};


/**
 * @description     화면 양식 PDF 받기 : 문서만 들어 있는 새 브라우저 창을 열고 인쇄 창 (대상 [PDF로 저장])
 *                  - 새 창은 옮기기 · 크기 바꾸기 · 닫기 가능, 위 줄에서 용지 세로 · 가로를 고르고 다시 인쇄
 *                  - 버튼 클릭 이벤트 안에서 바로 호출 (팝업 차단 방지), 차단되면 안내
 * @param           {sId : String}     gfn_apprFormInit 이 돌려준 ID
 * @param           {sTitle : String}  창 제목 · PDF 파일 이름 (문서 제목)
 * @return          {Boolean}          새 창을 열었으면 true
 * @example         this.gfn_apprFormPrint(this.fv_afId, "휴가신청서 (하수진)");
 * @since           2026-12-15
 */
pForm.gfn_apprFormPrint = function(sId, sTitle)
{
    var sHtml = this.gfn_apprFormCall(sId, "printHtml", { title : sTitle || "결재문서" });
    if (!sHtml) return false;

    if (typeof window == "undefined" || !window.open)
    {
        // 브라우저가 아니면 (넥사크로 런타임) 양식 화면에서 바로 인쇄
        this.gfn_apprFormCall(sId, "print", { title : sTitle });
        return true;
    }

    var nW = Math.min(1100, screen.availWidth  - 40);
    var nH = Math.min(900 , screen.availHeight - 60);
    var sFeature = "width=" + nW + ",height=" + nH + ",left=" + Math.max(0, (screen.availWidth - nW) / 2)
                 + ",top=" + Math.max(0, (screen.availHeight - nH) / 2) + ",resizable=yes,scrollbars=yes";
    var objWin = window.open("", "bes_appr_pdf", sFeature);
    if (!objWin)
    {
        this.alert("팝업이 차단되었습니다. 브라우저 주소창 오른쪽에서 팝업을 허용해 주세요.");
        return false;
    }
    objWin.document.open();
    objWin.document.write(sHtml);
    objWin.document.close();
    objWin.focus();
    return true;
};


/**
 * @description     (내부) 화면 양식 연결 객체 : 브라우저 창 하나에 1개 (window.besApprFormHub)
 *                  - register : 양식 화면이 열림 → 기다리던 내용 넣기
 *                  - notify   : change (화면 onchange) · upload (화면 onupload) · error (안내는 양식 화면에서)
 */
pForm._gfn_apprFormHub = function()
{
    var root = (typeof window != "undefined") ? window : nexacro;
    if (root.besApprFormHub) return root.besApprFormHub;

    var hub = { items : {} };

    hub.register = function(sId, win)
    {
        var item = hub.items[sId];
        if (!item) return;

        item.win = win;
        if (item.data)
        {
            try { win.besApprForm.setData(item.data); } catch (ex) {}
        }
    };

    hub.notify = function(sId, msg)
    {
        var item = hub.items[sId];
        if (!item || !msg) return;

        var objForm = item.form;
        if (msg.type == "change" && item.onchange && typeof objForm[item.onchange] == "function") objForm[item.onchange].call(objForm, sId);
        if (msg.type == "upload" && item.onupload && typeof objForm[item.onupload] == "function") objForm[item.onupload].call(objForm, sId, msg);
        if (msg.type == "pick"   && item.onpick   && typeof objForm[item.onpick]   == "function") objForm[item.onpick].call(objForm, sId, msg);   // 사원 고르는 칸 (업무 대행자 등) : msg { key, kind, label, value }
    };

    root.besApprFormHub = hub;
    return hub;
};


/**
 * @description     공통 팝업 열기 (모달, 화면 가운데, 제목줄 없음, 끌어서 이동)
 *                  - 팝업에서 this.getOwnerFrame().p값 으로 넘긴 값을 읽고, this.close(돌려줄 값) 으로 닫음
 *                  - 콜백 : this[sCallback](sPopupId, sReturn)
 * @param           {sPopupId  : String} 팝업 ID (콜백에서 구분, 예 : "popProgram")
 * @param           {sUrl      : String} 팝업 화면 (예 : "com::COM90010P.xfdl")
 * @param           {nWidth    : Number} 너비
 * @param           {nHeight   : Number} 높이
 * @param           {objArgs   : Object} 넘길 값 (예 : { pBizCd : "SYS", pExclude : "SYS10000M" })
 * @param           {sCallback : String} 콜백 함수 이름
 * @example         this.gfn_openPopup("popProgram", "com::COM90010P.xfdl", 640, 520, { pBizCd : "SYS" }, "fn_popupCallback");
 * @since           2026-12-09
 */
pForm.gfn_openPopup = function(sPopupId, sUrl, nWidth, nHeight, objArgs, sCallback)
{
    var objParent = this.getOwnerFrame() || nexacro.getApplication().mainframe;

    var objCF = new ChildFrame();
    objCF.init(sPopupId + "_" + (new Date()).getTime(), 0, 0, nWidth, nHeight, null, null, sUrl);
    objCF.set_openalign("center middle");
    objCF.set_showtitlebar(false);
    objCF.set_showstatusbar(false);
    objCF.set_resizable(false);
    objCF.set_dragmovetype("all");
    objCF.showModal(objParent, objArgs || {}, this, sCallback);
};

/**
 * @description     팝업이 돌려준 JSON 문자열 풀기 (닫기 · 빈 값 · 잘못된 값이면 null)
 * @param           {sReturn : String} 팝업 반환값
 * @return          {Object} 값 객체 또는 null
 * @example         var obj = this.gfn_popupValue(sReturn); if (!obj) return;
 * @since           2026-12-09
 */
pForm.gfn_popupValue = function(sReturn)
{
    if (sReturn == null || String(sReturn) == "") return null;
    try
    {
        var obj = JSON.parse(String(sReturn));
        return (obj && typeof obj == "object") ? obj : null;
    }
    catch (e)
    {
        return null;
    }
};
