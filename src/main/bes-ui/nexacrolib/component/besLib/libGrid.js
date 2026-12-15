var pForm 	= nexacro.Form.prototype;

/*
 ===============================================================================
 ==  libGrid 관련 공통 함수
 ==  라이브러리 내부에서 사용하는 함수는 제외
 ● this.gfn_함수명              	: 라이브러리 외부 함수에 대한 설명
 ● this._gfn_함수명             	: 라이브러리 내부 함수에 대한 설명
 ===============================================================================
 ● this.gfn_gridComboDropdown       : 그리드 콤보 · 날짜 셀 클릭 한 번에 목록(달력) 펼치기 (oncellclick 에 연결)
 ● this.gfn_getGridColumnIndex 		: 그리드 특정 컬럼의 인덱스 찾기는 함수
 ● this.gfn_getGridHeaderIndex		: 그리드 Body 셀 인덱스를 기준으로 헤더 셀 인덱스를 찾는 함수 
 ● this.gfn_getGridHeaderText 		: 그리드 컬럼 인덱스를 기준으로 헤더 텍스트 찾는 함수
 ● this.gfn_gridCheckRequired		: 그리드의 필수 항목 체크하는 함수 (메시지 닫은 뒤 해당 셀로 이동)
 ● this.gfn_gridFocusCell          : 그리드 지정 셀로 이동 후 편집 상태 (메시지 닫은 뒤 포커스 등)
 ● this.gfn_gridCheckAll			: 그리드 헤더 체크박스 클릭 시 전체 행 선택/해제 처리 함수
 ● this.gfn_gridCheckReset 			: 그리드 헤더 체크박스 초기화 함수
 ● this.gfn_gridCopyCell 			: 그리드 셀 더블클릭 값 복사 + 셀 아래 풍선 도움말 5초 표시 (oncelldblclick 에 연결)
 ● this.gfn_gridSort              : 그리드 머리글 클릭 정렬 (오름차순 ▲ → 내림차순 ▼ → 처음 순서, onheadclick 에 연결) - 2026-12-15
 ● this.gfn_gridFitCol            : 그리드 컬럼을 화면 폭에 맞춤 (No · 체크박스 등 지정 컬럼은 넓이 고정, 화면 크기 변경 시 자동)
 ● this.gfn_gridAlign             : 그리드 공통 정렬 (ID 컬럼 : 쉼표 없이 가운데, 넓이 고정 컬럼 : 가운데) - gfn_gridFitCol 에서 자동 호출
 ● this.gfn_excelExport           : 그리드 → 엑셀 다운로드 (xlsx, 체크박스 컬럼 제외, 파일명 화면제목_일시, 그리드 배열 → 한 파일 여러 시트) - 2026-12-02
 ● this.gfn_excelImport           : 엑셀 업로드 → 그리드 새 행 추가 (1행 제목 = 그리드 머리글, 콤보 표시글자 → 코드) - 2026-12-02, 2026-12-11 서버 직접 읽기
*/


/**
 * @description     그리드 콤보 · 날짜 셀 클릭 한 번에 목록(달력) 펼치기
 *                  - 2026-11-28 수정
 *                    · edittype 이 "expr:..." 인 셀(신규 행만 콤보 등)도 판단하도록 getCellPropertyValue 사용
 *                      (getCellProperty 는 "expr:dataset.getRowType(currow)==2?'combo':'none'" 문자열을 그대로 반환하여
 *                       "combo" 와 같지 않아 동작하지 않았음)
 *                    · 편집기를 먼저 표시(showEditor)한 뒤 목록을 펼쳐 첫 클릭에 바로 열림
 * @param           {objGrid    : object                        }   대상 그리드         : obj
 * @param           {e          : nexacro.GridClickEventInfo    }   셀 클릭 이벤트 정보 : e
 * @example         Grid 의 oncellclick 이벤트에 연결
 *                  this.grd_message_oncellclick = function(obj, e)
 *                  {
 *                      this.gfn_gridComboDropdown(obj, e);
 *                  };
 */
pForm.gfn_gridComboDropdown = function(objGrid, e)
{
    if (!objGrid || e.row < 0 || e.cell < 0) return;

    // 해당 행 기준으로 계산된 edittype (expr 결과 값)
    var sEditType = objGrid.getCellPropertyValue(e.row, e.cell, "edittype");

    if (sEditType != "combo" && sEditType != "date") return;

    // 편집기 표시 후 목록 펼치기
    objGrid.showEditor(true);

    if (sEditType == "combo")
    {
        objGrid.dropdownCombo();
    }
    else
    {
        objGrid.dropdownCalendar();
    }
};

/**
 * @description		그리드 특정 컬럼의 인덱스 찾는 함수
 * @param 			{objGrid		: Object}	그리드(this.grd_codeType)
 * @param 			{sColumnName	: String}	그리드에 바인드된 컬럼명 (CODE_TYPE_NM)
 * @return 			{i				: Number} 	그리드에서 조회된 컬럼의 위치(0,1,2...n)
 */  
pForm.gfn_getGridColumnIndex = function(objGrid, sColumnName)
{
	//그리드 전체 컬럼의 갯수
    var nColumnCount = objGrid.getCellCount("body");
	
    for (var i=0; i<nColumnCount; i++) {
        //그리드 프로퍼티의 바인드된 text 값 추출
		var sBindColumnName = objGrid.getCellProperty("body", i, "text");

		//바인드된 컬럼의 명칭이 동일할 경우 찾은 인덱스 리턴
        if (sBindColumnName == ("bind:" + sColumnName)) return i;
    }
    return -1;
};

/**
 * @description     Body 셀 인덱스를 기준으로 헤더 셀 인덱스를 찾는 함수
 * @param           {objGrid    : Object}  그리드 객체
 * @param           {nBodyCell  : Number}  Body 셀 인덱스
 * @return          {Number}               헤더 셀 인덱스
 */
pForm.gfn_getGridHeaderIndex = function(objGrid, nBodyCell)
{
    if (nBodyCell < 0) return -1;

    // Body 셀의 컬럼 위치 조회
    var nCol = objGrid.getCellProperty("body", nBodyCell, "col");

    // 동일한 컬럼 위치의 헤더 셀 탐색
    for (var i = 0; i < objGrid.getCellCount("head"); i++)
    {
        if (objGrid.getCellProperty("head", i, "col") == nCol)
        {
            return i;
        }
    }

    return -1;
};

/**
 * @description		그리드 컬럼 인덱스를 기준으로 헤더 텍스트 찾는 함수
 * @param 			{objGrid		: Object}	그리드(this.grd_codeType)
 * @param 			{nColumnIndex	: Number}	그리드에 컬럼의 인덱스(0,1,2...n)
 * @return 			{sHeaderText	: String} 	그리드 컬럼의 헤더 텍스트(코드유형명)
 */  
pForm.gfn_getGridHeaderText = function(objGrid, nColumnIndex)
{
    if (nColumnIndex<0) return "";
	
	//그리드 헤더 텍스트 추출
    var sHeaderText = objGrid.getCellText(-1, nColumnIndex);

    // 줄바꿈 제거
    sHeaderText = sHeaderText.replace(/\r/g, "");
    sHeaderText = sHeaderText.replace(/\n/g, " ");

    return sHeaderText;
};

/** 
 * @description		그리드의 필수 항목 체크하는 함수 
 * @param 			{objGrid		: Object}	그리드(this.grd_codeType)
 * @param 			{arrRequired	: Arrary}	필수체크항목 배열(["CODE_TYPE", "CODE_TYPE_NM"]
 * @return 			{bDsChange		: boolen} 	true(정상), false(오류)
 */
pForm.gfn_gridCheckRequired = function(objGrid, arrRequired)
{
    var app   = nexacro.getApplication();
    var objDs = objGrid.getBindDataset();

	//그리드에 바인드된 DataSet이 없으면 리턴
    if (!objDs) return true;

	//찾은 바인드셋의 데이터 건수
    var nRowCnt = objDs.rowcount;

	//DataSet 데이터 건수 기준으로 필수항목 체크
    for (var nRow=0; nRow<nRowCnt; nRow++) {
	
        //DataSet 상태가 : 초기 데이터는 Skip
        if (objDs.getRowType(nRow) == Dataset.ROWTYPE_NORMAL) continue;
		
		//매개변수의 필수항목 만큼 체크
        for (var i=0; i<arrRequired.length; i++) {
            var sColumnName  = arrRequired[i];
			var sColumnValue = objDs.getColumn(nRow, sColumnName);
			
            if (pForm.gfn_isNull(sColumnValue)) {
                var nColIndex   = this.gfn_getGridColumnIndex(objGrid, sColumnName);
                var sHeaderText = this.gfn_getGridHeaderText(objGrid, nColIndex);

                // 2026-11-29 : 메시지 팝업을 닫은 뒤 오류 셀로 이동 (팝업이 닫히면서 포커스를 가져가므로 콜백에서 이동)
                var objForm = this;
                var nErrRow = nRow;
                var nErrCol = nColIndex;

                this.gfn_msgBox("NM-ALT-10010", [sHeaderText], function()   // {1} 항목은 필수입니다.
                {
                    objForm.gfn_gridFocusCell(objGrid, nErrRow, nErrCol);
                });
                return false;
            }
        }
    }
    return true;
};

/**
 * @description     그리드 지정 셀로 이동 후 편집 상태
 *                  - 메시지 팝업 콜백에서 호출 : 팝업이 완전히 닫힌 뒤 이동하도록 setTimeout 0 사용
 *                  - 이동하는 동안 this._gfv_gridFocusing = true (마스터 · 디테일 화면에서 행 이동 확인 · 재조회 생략에 사용)
 * @param           {objGrid : nexacro.Grid} 대상 그리드
 * @param           {nRow    : Number}       행
 * @param           {nCell   : Number}       body 셀 인덱스 (gfn_getGridColumnIndex)
 * @example         this.gfn_gridFocusCell(this.grd_code, 0, 2);
 * @since           2026-11-29
 */
pForm.gfn_gridFocusCell = function(objGrid, nRow, nCell)
{
    if (!objGrid || nRow < 0 || nCell < 0) return;

    var objForm = this;

    setTimeout(function()
    {
        // 이동 중 표시 : 화면의 행 이동 이벤트(canrowposchange 등)에서 확인 · 재조회 생략용 (this._gfv_gridFocusing)
        objForm._gfv_gridFocusing = true;
        try
        {
            var objDs = objGrid.getBindDataset();
            if (objDs) objDs.set_rowposition(nRow);

            objGrid.setFocus();
            objGrid.setCellPos(nCell);
            objGrid.showEditor(true);
        }
        finally
        {
            objForm._gfv_gridFocusing = false;
        }
    }, 0);
};

/** 
 * @description		그리드 헤더 체크박스 클릭 시 전체 행 선택/해제 처리 함수
 * @param 			{objGrid  : Object					   }  그리드 객체
 * @param           {e        : nexacro.GridClickEventInfo }  그리드 헤더 클릭 이벤트 정보 
 */
pForm.gfn_gridCheckAll = function(objGrid, e)
{
    var sCheckColumn = "CHK";

    var objDs = objGrid.getBindDataset();
    if (!objDs) return;

    // CHK 컬럼의 Body 셀 인덱스 조회
    var nBodyCell = this.gfn_getGridColumnIndex(objGrid, sCheckColumn);
    if (nBodyCell < 0) return;

    // 헤더 셀 인덱스 조회
    var nHeadCell = this.gfn_getGridHeaderIndex(objGrid, nBodyCell);
    if (nHeadCell < 0) return;

    // 체크박스 헤더 클릭 시에만 처리
    if (e.cell != nHeadCell) return;

    // 현재 헤더 체크박스 상태
    var sCheck = objGrid.getCellProperty("head", nHeadCell, "text");
    var sValue = (sCheck == "Y") ? "N" : "Y";

    // 전체 행 선택 / 해제
    for (var nRow = 0; nRow < objDs.rowcount; nRow++)
    {
        objDs.setColumn(nRow, sCheckColumn, sValue);
    }

    // 헤더 체크박스 상태 변경
    objGrid.setCellProperty("head", nHeadCell, "text", sValue);
};

/**
 * @description		그리드 헤더 체크박스 초기화 함수
 * @param           {objGrid : Object} 그리드 객체
 * @example         this.gfn_gridCheckReset(this.grd_message);
 */
pForm.gfn_gridCheckReset = function(objGrid)
{
    var sCheckColumn = "CHK";

    // CHK 컬럼의 Body 셀 인덱스 조회
    var nBodyCell = this.gfn_getGridColumnIndex(objGrid, sCheckColumn);
    if (nBodyCell < 0) return;

    // 헤더 셀 인덱스 조회
    var nHeadCell = this.gfn_getGridHeaderIndex(objGrid, nBodyCell);
    if (nHeadCell < 0) return;

    // 헤더 체크박스 초기화
    objGrid.setCellProperty("head", nHeadCell, "text", "N");
};


/**
 * @description     그리드 머리글 클릭 정렬 (2026-12-15)
 *                  - 같은 머리글을 누를 때마다 오름차순(▲) → 내림차순(▼) → 처음 순서 (다른 머리글을 누르면 그 컬럼 오름차순부터)
 *                  - 체크박스 머리글 · 바인드 컬럼이 없는 셀(No 등)은 정렬하지 않음 (false 반환 → 체크 전체 선택 등은 화면에서 처리)
 *                  - 정렬은 Dataset keystring (화면 보기만 바뀜, 저장 · 행 상태 영향 없음), 머리글 글자 뒤에 ▲ · ▼ 표시
 *                  - 엑셀 다운로드(gfn_excelExport) 때는 ▲ · ▼ 를 빼고 내려받음
 * @param           {objGrid   : nexacro.Grid}               대상 그리드 : obj
 * @param           {e         : nexacro.GridClickEventInfo} 머리글 클릭 이벤트 : e
 * @param           {objColMap : Object}                     (생략 가능) 정렬 컬럼 바꾸기 { 바인드컬럼 또는 "#컬럼번호" : 정렬할 Dataset 컬럼 }
 *                                                           예) 콤보 코드 대신 이름 { UPPER_DEPT_CD : "UPPER_DEPT_NM" }, expr 셀 { "#9" : "END_YN" }
 * @return          {Boolean} 정렬했으면 true
 * @example         this.fn_grd_onheadclick = function(obj, e)
 *                  {
 *                      if (this.gfn_gridSort(obj, e)) return;
 *                      this.gfn_gridCheckAll(obj, e);
 *                  };
 */
pForm.gfn_gridSort = function(objGrid, e, objColMap)
{
    if (!objGrid || !e || e.cell < 0) return false;

    var objDs = objGrid.getBindDataset();
    if (!objDs) return false;

    // 체크박스 머리글 제외
    if (String(objGrid.getCellProperty("head", e.cell, "displaytype") || "") == "checkboxcontrol") return false;

    // 같은 컬럼의 body 셀 → 정렬 컬럼
    var nCol  = objGrid.getCellProperty("head", e.cell, "col");
    var sSort = "";
    for (var i = 0; i < objGrid.getCellCount("body"); i++)
    {
        if (objGrid.getCellProperty("body", i, "col") != nCol) continue;
        var sText = String(objGrid.getCellProperty("body", i, "text") || "");
        if (sText.indexOf("bind:") == 0) sSort = sText.substr(5);
        if (objColMap && objColMap[sSort]) sSort = objColMap[sSort];
        else if (objColMap && objColMap["#" + nCol]) sSort = objColMap["#" + nCol];
        break;
    }
    if (this.gfn_isNull(sSort) || objDs.getColIndex(sSort) < 0) return false;

    // 상태 : 같은 머리글이면 다음 단계, 다른 머리글이면 오름차순
    var objState = objGrid._bsSort || { cell : -1, dir : 0, orig : {} };
    var nDir = (objState.cell == e.cell) ? (objState.dir + 1) % 3 : 1;

    // 머리글 글자 원래대로 → 정렬 표시
    this._gfn_gridSortMarkOff(objGrid);
    objState = objGrid._bsSort || { cell : -1, dir : 0, orig : {} };
    if (objState.orig[e.cell] == null) objState.orig[e.cell] = String(objGrid.getCellProperty("head", e.cell, "text") || "");
    objState.cell = nDir == 0 ? -1 : e.cell;
    objState.dir  = nDir;
    objGrid._bsSort = objState;

    objDs.set_keystring(nDir == 0 ? "" : "S:" + (nDir == 1 ? "+" : "-") + sSort);
    this._gfn_gridSortMarkOn(objGrid);

    return true;
};

/**
 * @description     정렬 표시(▲ · ▼) 빼기 (내부) : 머리글 글자를 원래대로
 * @param           {objGrid : nexacro.Grid}
 * @return          {Boolean} 표시가 있었으면 true
 */
pForm._gfn_gridSortMarkOff = function(objGrid)
{
    var objState = objGrid ? objGrid._bsSort : null;
    if (!objState || objState.cell < 0) return false;

    var sOrig = objState.orig[objState.cell];
    if (sOrig != null) objGrid.setCellProperty("head", objState.cell, "text", sOrig);
    return true;
};

/**
 * @description     정렬 표시(▲ · ▼) 넣기 (내부)
 * @param           {objGrid : nexacro.Grid}
 */
pForm._gfn_gridSortMarkOn = function(objGrid)
{
    var objState = objGrid ? objGrid._bsSort : null;
    if (!objState || objState.cell < 0 || objState.dir == 0) return;

    var sOrig = objState.orig[objState.cell];
    if (sOrig != null) objGrid.setCellProperty("head", objState.cell, "text", sOrig + (objState.dir == 1 ? " ▲" : " ▼"));
};


/**
 * @description     그리드 셀 값 복사 + 풍선 도움말
 *                  1) 더블클릭한 셀의 값을 클립보드에 복사
 *                  2) 해당 셀 아래(공간이 없으면 위)에 풍선 도움말 "✓ 복사 완료 : 값" 표시 (화면마다 알림 컴포넌트를 둘 필요 없음)
 *                  3) 5초 뒤 자동 숨김 (다른 셀을 다시 더블클릭하면 새 위치 · 새 값으로 바뀌고 5초 다시 시작)
 *                  - 2026-11-29 : 1초 짧은 알림 → 풍선 도움말 5초, 글자 길이에 맞춰 너비 자동 (박스 넘침 수정)
 * @param           {objGrid : nexacro.Grid}              대상 그리드        : obj
 * @param           {e       : nexacro.GridClickEventInfo} 더블클릭 이벤트    : e
 * @param           {sColumn : String}                    복사할 컬럼 ID (생략 시 더블클릭한 셀의 컬럼)
 * @example         Grid 의 oncelldblclick 이벤트에 연결
 *                  this.fn_grd_oncelldblclick = function(obj, e)
 *                  {
 *                      this.gfn_gridCopyCell(obj, e, "MESSAGE_NUM");
 *                  };
 * @since           2026-11-28
 */
pForm.gfn_gridCopyCell = function(objGrid, e, sColumn)
{
    if (!objGrid || !e || e.row < 0) return;

    var objDs = objGrid.getBindDataset();
    if (!objDs) return;

    // 더블클릭한 셀의 바인드 컬럼
    var sBind   = String(objGrid.getCellProperty("body", e.cell, "text") || "");
    var sCellCol = (sBind.indexOf("bind:") == 0) ? sBind.substr(5) : "";

    // 복사할 컬럼 지정 시 해당 컬럼 셀만 처리
    if (!this.gfn_isNull(sColumn) && sCellCol != sColumn) return;

    var sValue = objDs.getColumn(e.row, sCellCol);
    if (this.gfn_isNull(sValue)) return;

    // 1) 클립보드 복사
    system.setClipboard("CF_TEXT", String(sValue));

    // 2) 셀 아래 풍선 도움말 (값이 길면 40자까지 표시)
    var sShow = String(sValue);
    if (sShow.length > 40) sShow = sShow.substr(0, 40) + "…";

    this._gfn_showCellTip(objGrid, e.row, e.cell, "✓ 복사 완료 : " + sShow);
};

// 풍선 도움말 설정 (2026-11-29)
pForm._gfv_cellTipTime   = 5000;                     // 표시 시간 (ms)
pForm._gfv_cellTipFont   = "12px Malgun Gothic";     // 너비 계산용 글꼴 (xcss .Static.sta_WF_cellTip 과 동일)
pForm._gfv_cellTipHeight = 28;                       // 풍선 높이
pForm._gfv_cellTipPad    = 28;                       // 좌우 여백 합계 (글자 폭 + 여백 = 풍선 너비)

/**
 * @description     그리드 셀 아래(공간이 없으면 위)에 풍선 도움말 표시 후 자동 숨김 (gfn_gridCopyCell 내부)
 *                  - 그리드가 있는 폼에 풍선(_sta_cellTip) · 꼬리(_sta_cellTipTail) Static 을 한 번만 만들어 재사용
 *                  - 풍선 너비 : 글자 폭(gfn_getTextWidth) + 여백, 그리드 오른쪽 밖으로 나가지 않도록 보정
 *                  - 꼬리 : 셀을 가리키는 작은 삼각형 (아래 표시 : 위쪽 꼬리, 위 표시 : 아래쪽 꼬리)
 * @param           {objGrid : nexacro.Grid} 대상 그리드
 * @param           {nRow    : Number}       행
 * @param           {nCell   : Number}       셀
 * @param           {sText   : String}       표시 문구
 */
pForm._gfn_showCellTip = function(objGrid, nRow, nCell, sText)
{
    var objForm = objGrid.parent;                       // 그리드가 놓인 폼 (Div 안이면 Div.form)
    var objTip  = objForm._sta_cellTip;
    var objTail = objForm._sta_cellTipTail;

    // 풍선 · 꼬리 Static 생성 (폼마다 한 번)
    if (!objTip)
    {
        objTip = new nexacro.Static();
        objTip.init("_sta_cellTip", 0, 0, 100, this._gfv_cellTipHeight);
        objForm.addChild("_sta_cellTip", objTip);
        objTip.set_cssclass("sta_WF_cellTip");
        objTip.set_textAlign("center");
        objTip.set_verticalAlign("middle");
        objTip.set_wordWrap("none");
        objTip.set_visible(false);
        objTip.show();
        objForm._sta_cellTip = objTip;

        objTail = new nexacro.Static();
        objTail.init("_sta_cellTipTail", 0, 0, 12, 6);
        objForm.addChild("_sta_cellTipTail", objTail);
        objTail.set_visible(false);
        objTail.show();
        objForm._sta_cellTipTail = objTail;
    }

    // 셀 위치 (그리드 기준)
    var objRect = objGrid.getCellRect(nRow, nCell);
    if (!objRect) return;

    var nGridL = objGrid.getOffsetLeft();
    var nGridT = objGrid.getOffsetTop();
    var nGridR = nGridL + objGrid.getOffsetWidth();
    var nGridB = nGridT + objGrid.getOffsetHeight();

    // 풍선 크기 : 글자 폭 + 여백 (계산 불가 시 글자 수 기준)
    var nTextW = this.gfn_getTextWidth(sText, this._gfv_cellTipFont);
    if (nTextW <= 0) nTextW = sText.length * 8;

    var nTipW = nTextW + this._gfv_cellTipPad;
    var nTipH = this._gfv_cellTipHeight;
    var nGap  = 6;                                        // 꼬리 높이 (셀과 풍선 사이)

    // 가로 : 셀 왼쪽에서 8px 안쪽부터, 그리드 오른쪽 밖으로 나가지 않도록
    var nLeft = nGridL + objRect.left + 8;
    if (nLeft + nTipW > nGridR - 2) nLeft = Math.max(nGridL + 2, nGridR - 2 - nTipW);

    // 세로 : 셀 아래, 공간이 없으면 셀 위
    var bBelow = (nGridT + objRect.bottom + nGap + nTipH) <= (nGridB - 2);
    var nTop   = bBelow ? nGridT + objRect.bottom + nGap
                        : nGridT + objRect.top - nGap - nTipH;

    // 꼬리 : 셀 왼쪽 + 16px 위치에서 셀을 가리킴
    var nTailL = Math.min(Math.max(nGridL + objRect.left + 16, nLeft + 8), nLeft + nTipW - 20);
    var nTailT = bBelow ? nTop - nGap : nTop + nTipH;

    objTip.set_text(sText);
    objTip.move(nLeft, nTop, nTipW, nTipH);
    objTip.set_visible(true);
    objTip.bringToFront();

    objTail.set_cssclass(bBelow ? "sta_WF_cellTipTailUp" : "sta_WF_cellTipTailDown");
    objTail.move(nTailL, nTailT, 12, nGap);
    objTail.set_visible(true);
    objTail.bringToFront();

    // 3) 5초 뒤 자동 숨김 (타이머 ID 99001)
    if (!objForm._gfv_cellTipTimer)
    {
        objForm.addEventHandler("ontimer", this._gfn_cellTipTimer, objForm);
        objForm._gfv_cellTipTimer = true;
    }
    objForm.killTimer(99001);
    objForm.setTimer(99001, this._gfv_cellTipTime);
};

/**
 * @description     풍선 도움말 자동 숨김 타이머 (_gfn_showCellTip 내부)
 */
pForm._gfn_cellTipTimer = function(obj, e)
{
    if (e.timerid != 99001) return;

    this.killTimer(99001);
    if (this._sta_cellTip)     this._sta_cellTip.set_visible(false);
    if (this._sta_cellTipTail) this._sta_cellTipTail.set_visible(false);
};


/**
 * @description     그리드 컬럼을 그리드 폭에 맞춤 (지정한 컬럼은 넓이 고정)
 *                  - autofittype="col" 은 No · 체크박스까지 함께 늘어나므로, 고정 컬럼을 뺀 나머지만 처음 넓이 비율대로 늘림
 *                  - 그리드 폭이 처음 넓이 합계보다 좁으면 처음 넓이 유지 (가로 스크롤)
 *                  - 그리드 onsize 에 자동 연결 (화면 · 브라우저 크기 변경 시 다시 맞춤), 화면 fn_init 에서 1회 호출
 *                  - 그리드 autofittype 은 "none" 으로 둠 (폭에 맞출 수 있으면 함수가 "col" 로 바꿈, 2026-12-08)
 * @param           {objGrid     : nexacro.Grid} 대상 그리드
 * @param           {arrFixedCol : Array       } 넓이 고정 컬럼 인덱스 (생략 시 [0, 1] : No, 체크박스)
 * @return          없음
 * @example         this.gfn_gridFitCol(this.grd_profile);            // No · 체크박스 고정
 *                  this.gfn_gridFitCol(this.grd_list, [0, 1, 2]);    // 앞 3개 컬럼 고정
 * @since           2026-11-29
 * @history         2026-12-01 : 처음 1회 공통 정렬(gfn_gridAlign) 적용 (ID 컬럼 쉼표 제거 · 가운데, 넓이 고정 컬럼 가운데)
 *                  2026-12-08 : 세로 스크롤바가 필요할 때만 스크롤바 폭을 뺌 (행이 적을 때 마지막 컬럼 오른쪽에 빈 칸 생기던 문제)
 *                               바인드 Dataset 행 수가 바뀌면(조회 · 행추가 · 행삭제) 다시 맞춤
 *                               폭에 맞출 수 있으면 autofittype="col" 로 마지막 컬럼 오른쪽 틈(여유 4px)까지 채움
 */
pForm.gfn_gridFitCol = function(objGrid, arrFixedCol)
{
    if (!objGrid) return;

    var nColCnt = objGrid.getFormatColCount();
    if (nColCnt < 1) return;

    // 처음 넓이 · 고정 컬럼 보관 (1회)
    if (!objGrid._gfv_fitBase)
    {
        var arrBase = [];
        for (var i = 0; i < nColCnt; i++)
        {
            arrBase.push(parseInt(objGrid.getFormatColSize(i), 10) || 0);
        }
        objGrid._gfv_fitBase  = arrBase;
        objGrid._gfv_fitFixed = arrFixedCol || [0, 1];

        // 공통 정렬 (2026-12-01) : ID 컬럼 쉼표 제거 · 가운데, 넓이 고정 컬럼 가운데
        this.gfn_gridAlign(objGrid, objGrid._gfv_fitFixed);

        // 그리드 크기 변경 시 다시 맞춤
        objGrid.addEventHandler("onsize", function(obj, e) { this.gfn_gridFitCol(obj); }, this);

        // 행 수 변경 시 다시 맞춤 (세로 스크롤바가 생기거나 없어짐, 2026-12-08)
        var objBindDs = objGrid.getBindDataset();
        if (objBindDs)
        {
            objBindDs.addEventHandler("onrowsetchanged", function(obj, e) { this.gfn_gridFitCol(objGrid); }, this);
        }
    }

    var arrBase  = objGrid._gfv_fitBase;
    var arrFixed = objGrid._gfv_fitFixed;
    var nFixed   = 0;
    var nFlex    = 0;
    var nLastFlex = -1;

    for (var i = 0; i < arrBase.length; i++)
    {
        if (arrFixed.indexOf(i) >= 0) { nFixed += arrBase[i]; }
        else                          { nFlex  += arrBase[i]; nLastFlex = i; }
    }
    if (nFlex <= 0) return;

    // 사용 가능한 폭 : 그리드 폭 - 고정 컬럼 - 세로 스크롤바 - 테두리 · 여유
    // 2026-11-30 : 세로 스크롤바 폭을 항상 뺌 (조회 전 맞춘 뒤 조회로 세로 스크롤바가 생기면 가로 스크롤이 생기던 문제)
    //              여유 2px 추가 (모니터 배율 125% · 150% 등에서 픽셀 반올림으로 1~2px 넘치는 문제)
    var nScroll = 0;
    try
    {
        if (objGrid.vscrollbar) nScroll = objGrid.vscrollbar.getOffsetWidth() || 0;
        if (nScroll <= 0)       nScroll = parseInt(objGrid.scrollbarsize, 10) || 0;
    }
    catch (e) { nScroll = 0; }
    if (nScroll <= 0) nScroll = 17;     // 스크롤바가 아직 만들어지지 않은 경우 기본 폭

    // 2026-12-08 : 행이 그리드 높이 안에 다 들어가면 세로 스크롤바가 없으므로 폭을 빼지 않음 (마지막 컬럼 오른쪽 빈 칸 방지)
    if (!this._gfn_gridNeedVScroll(objGrid)) nScroll = 0;

    var nAvail = objGrid.getOffsetWidth() - nFixed - nScroll - 4;

    // 좁으면 처음 넓이, 넓으면 비율대로 늘림 (마지막 컬럼에 나머지 픽셀)
    var nUsed = 0;
    for (var i = 0; i < arrBase.length; i++)
    {
        var nSize = arrBase[i];

        if (arrFixed.indexOf(i) < 0 && nAvail > nFlex)
        {
            nSize = (i == nLastFlex) ? (nAvail - nUsed) : Math.floor(arrBase[i] * nAvail / nFlex);
            nUsed += nSize;
        }
        objGrid.setFormatColProperty(i, "size", nSize);
    }

    // 2026-12-08 : 폭에 맞출 수 있으면 남은 몇 px(여유 · 배율 반올림)을 그리드가 직접 채우도록 autofittype="col"
    //              (위에서 이미 거의 맞춘 넓이라 No · 체크박스는 1px 안팎만 달라짐, 마지막 컬럼 오른쪽 틈 제거)
    //              좁으면 "none" (처음 넓이 유지 + 가로 스크롤)
    var sFit = (nAvail > nFlex) ? "col" : "none";
    if (objGrid.autofittype != sFit) objGrid.set_autofittype(sFit);
};

/**
 * @description     세로 스크롤바 필요 여부 (gfn_gridFitCol 내부)
 *                  - 머리글 높이 + Body 행 높이 × 행 수 + 테두리 가 그리드 높이보다 크면 필요
 *                  - 계산할 수 없으면 true (예전처럼 스크롤바 폭을 뺌 : 가로 스크롤이 생기지 않는 쪽)
 * @param           {objGrid : nexacro.Grid} 대상 그리드
 * @return          {Boolean} true : 세로 스크롤바 필요
 * @since           2026-12-08
 */
pForm._gfn_gridNeedVScroll = function(objGrid)
{
    try
    {
        var objDs = objGrid.getBindDataset();
        if (!objDs) return true;

        var nHead = 0;
        var nBody = 0;
        var nSum  = 0;
        for (var i = 0; i < objGrid.getFormatRowCount(); i++)
        {
            var sBand = String(objGrid.getFormatRowProperty(i, "band") || "body").toLowerCase();
            var nSize = parseInt(objGrid.getFormatRowProperty(i, "size"), 10) || 0;

            if      (sBand == "head") nHead += nSize;
            else if (sBand == "body") nBody += nSize;
            else                      nSum  += nSize;   // summary
        }
        if (nBody <= 0) return true;

        return (nHead + nSum + (nBody * objDs.rowcount) + 2) > objGrid.getOffsetHeight();
    }
    catch (e)
    {
        return true;
    }
};


/**
 * @description     그리드 공통 정렬 (2026-12-01 공통 적용)
 *                  - ID 컬럼        : 숫자 표시(쉼표) 제거 + 가운데 정렬
 *                    · 쉼표 제거 : displaytype 을 text 로 변경 (2026-12-02 : normal 은 숫자형 컬럼에 쉼표가 붙어 text 로 변경)
 *                    · 판단 기준 : 바인드 컬럼명이 _ID 로 끝나거나(USER_ID, EMP_ID ...) 헤더 글자가 ID 로 끝남(프로파일ID ...)
 *                  - 넓이 고정 컬럼 : 가운데 정렬 (gfn_gridFitCol 의 고정 컬럼 : No · 체크박스 · 일자 · 여부 등)
 *                  - Body 셀만 변경 (헤더는 그대로), 그리드 포맷에 직접 지정한 다른 속성은 유지
 *                  - gfn_gridFitCol 처음 호출 시 자동 실행 (따로 호출할 필요 없음)
 * @param           {objGrid     : nexacro.Grid} 대상 그리드
 * @param           {arrFixedCol : Array       } 넓이 고정 컬럼 인덱스 (생략 시 [0, 1] : No, 체크박스)
 * @return          없음
 * @example         this.gfn_gridAlign(this.grd_list, [0, 1, 5]);
 * @since           2026-12-01
 */
pForm.gfn_gridAlign = function(objGrid, arrFixedCol)
{
    if (!objGrid) return;

    var arrFixed = arrFixedCol || [0, 1];

    // 헤더 글자 (컬럼 인덱스별, 앞의 * 필수 표시 · 꾸밈 태그 제거)
    var objHead  = {};
    var nHeadCnt = objGrid.getCellCount("head");

    for (var i = 0; i < nHeadCnt; i++)
    {
        var nHeadCol = parseInt(objGrid.getCellProperty("head", i, "col"), 10) || 0;
        var sHead    = String(objGrid.getCellProperty("head", i, "text") || "");

        sHead = sHead.replace(/<[^>]*>/g, "").replace(/^\s*\*/, "").trim();

        if (!objHead.hasOwnProperty(nHeadCol)) objHead[nHeadCol] = sHead;
    }

    var nBodyCnt = objGrid.getCellCount("body");

    for (var i = 0; i < nBodyCnt; i++)
    {
        var nCol  = parseInt(objGrid.getCellProperty("body", i, "col"), 10) || 0;
        var sText = String(objGrid.getCellProperty("body", i, "text") || "");
        var sBind = (sText.indexOf("bind:") == 0) ? sText.substr(5).trim() : "";
        var sHead = objHead[nCol] || "";

        // 1. ID 컬럼 : 쉼표 제거 + 가운데
        var bId = /(^|_)ID$/i.test(sBind) || /ID$/i.test(sHead);

        if (bId)
        {
            var sDisplay = String(objGrid.getCellProperty("body", i, "displaytype") || "");

            // 숫자형(INT 등) 컬럼은 normal 도 쉼표가 붙으므로 text 로 표시 (2026-12-02)
            if (sDisplay == "" || sDisplay == "normal" || sDisplay == "number" || sDisplay == "currency")
            {
                objGrid.setCellProperty("body", i, "displaytype", "text");
            }

            objGrid.setCellProperty("body", i, "textAlign", "center");
            continue;
        }

        // 2. 넓이 고정 컬럼 : 가운데
        if (arrFixed.indexOf(nCol) >= 0)
        {
            objGrid.setCellProperty("body", i, "textAlign", "center");
        }
    }
};

/***************************************************************************************
 * 엑셀 다운로드 · 업로드 (2026-12-02)
 *  - 넥사크로 ExcelExportObject / ExcelImportObject + 서버 XENI(GridExportImportServlet)
 *  - 서버 주소 : svcUrl::XExportImportServlet (web.xml, 로그인 사용자만 : XeniLoginFilter)
 *  - 파일 형식 : xlsx (Excel 2007 이상), 시트 Sheet1
 *  - 2026-12-11 : 업로드는 서버 ExcelController(svcUrl::excel/readExcel.do)가 직접 읽음 (파일명 제한 없음, 시트가 없으면 첫 시트, xls 도 가능)
 ***************************************************************************************/

/** 엑셀 서버 주소 (web.xml XExportImportServlet) */
pForm._gfv_excelUrl = "svcUrl::XExportImportServlet";

/** 엑셀 업로드 읽기 주소 (ExcelController, 2026-12-11 : 업로드는 XENI 대신 서버가 직접 읽음) */
pForm._gfv_excelReadUrl = "svcUrl::excel/readExcel.do";

/**
 * @description     그리드 → 엑셀 다운로드 (xlsx)
 *                  - 그리드에 보이는 그대로(머리글 · 표시 글자 · 넓이) 저장, 체크박스 컬럼은 제외
 *                  - 그리드 1개 이상 : 배열로 넘기면 한 파일에 그리드마다 시트 1개씩 (2026-12-02)
 *                  - 파일명 : 생략 시 화면 제목_yyyyMMdd_HHmmss.xlsx (예 : 메뉴등록_20261202_153000.xlsx)
 *                  - 시트명 : 생략 시 Sheet1, Sheet2 … (그리드 순서), 문자열 1개면 첫 시트에만 적용
 *                    엑셀에서 쓸 수 없는 글자( [ ] : * ? / \ )는 빼고 31자까지, 같은 이름은 뒤에 _2, _3 …
 *                  - 모든 그리드에 조회된 데이터가 없으면 NM-ALT-10300 (다운로드할 데이터가 없습니다.)
 *                    일부만 비어 있으면 빈 그리드는 머리글만 저장
 *                  - 다운로드한 파일은 그대로 엑셀 업로드 양식으로 사용 (gfn_excelImport, 기본 Sheet1)
 * @param           {vGrid      : nexacro.Grid | Array} 대상 그리드 또는 그리드 배열
 * @param           {sFileName  : String}               (생략 가능) 파일명 (확장자 제외)
 * @param           {vSheetName : String | Array}       (생략 가능) 시트명 또는 시트명 배열 (그리드 순서)
 * @return          없음
 * @example         this.gfn_excelExport(this.grd_list);
 *                  this.gfn_excelExport(this.grd_list, "메뉴목록");
 *                  this.gfn_excelExport([this.grd_master, this.grd_detail]);
 *                  this.gfn_excelExport([this.grd_master, this.grd_detail], "", ["코드유형", "코드"]);
 * @since           2026-12-02
 */
pForm.gfn_excelExport = function(vGrid, sFileName, vSheetName)
{
    // 그리드 1개 · 배열 모두 배열로 (빈 값 제외)
    var arrGrid = [];
    var arrSrc  = (vGrid instanceof Array) ? vGrid : [vGrid];
    for (var i = 0; i < arrSrc.length; i++)
    {
        if (arrSrc[i]) arrGrid.push(arrSrc[i]);
    }
    if (arrGrid.length == 0) return;

    // 데이터가 있는 그리드가 하나도 없으면 안내
    var bData = false;
    for (var d = 0; d < arrGrid.length; d++)
    {
        var objDs = this._gfn_excelGridDs(arrGrid[d]);
        if (objDs && objDs.rowcount > 0) { bData = true; break; }
    }
    if (!bData)
    {
        this.gfn_msgBox("NM-ALT-10300");   // 다운로드할 데이터가 없습니다.
        return;
    }

    var sName     = this.gfn_isNull(sFileName) ? this._gfn_excelFileName() : String(sFileName);
    var arrSheet  = (vSheetName instanceof Array) ? vSheetName : [vSheetName];
    var arrUsed   = [];
    var arrHide   = [];

    var objExp = new nexacro.ExcelExportObject("besExcelExp_" + (new Date()).getTime(), this);
    objExp.set_exporturl(this._gfv_excelUrl);
    objExp.set_exporttype(nexacro.ExportTypes.EXCEL2007);
    objExp.set_exportfilename(sName);
    objExp.set_exportuitype("none");
    objExp.set_exportopenmode("noopen");

    for (var g = 0; g < arrGrid.length; g++)
    {
        var sSheet = this._gfn_excelSheetName(arrSheet[g], "Sheet" + (g + 1), arrUsed);

        // 체크박스 컬럼 제외 : 넓이 0 → 끝나면 원래 넓이, 정렬 표시(▲ · ▼) 빼고 → 끝나면 다시 (2026-12-15)
        arrHide.push({ grid : arrGrid[g], cols : this._gfn_excelHideCheckCol(arrGrid[g]), mark : this._gfn_gridSortMarkOff(arrGrid[g]) });

        objExp.addExportItem(nexacro.ExportItemTypes.GRID, arrGrid[g], sSheet + "!A1");
    }

    var fnRestore = function()
    {
        for (var r = 0; r < arrHide.length; r++)
        {
            this._gfn_excelRestoreCol(arrHide[r].grid, arrHide[r].cols);
            if (arrHide[r].mark) this._gfn_gridSortMarkOn(arrHide[r].grid);
        }
    };

    objExp.addEventHandler("onsuccess", function(obj, e)
    {
        fnRestore.call(this);
    }, this);

    objExp.addEventHandler("onerror", function(obj, e)
    {
        fnRestore.call(this);
        trace("[엑셀 다운로드] 오류 : " + e.statuscode + " " + e.errortype + " " + e.errormsg);
        this.gfn_msgBox("NM-ERR-10030", [e.errormsg || ""]);   // 처리 중 오류가 발생했습니다. {1}
    }, this);

    objExp.exportData();
};

/**
 * @description     그리드에 연결된 Dataset (내부) : 화면(Form) 또는 그리드가 있는 Div 의 Form 에서 찾음
 * @param           {objGrid : nexacro.Grid} 대상 그리드
 * @return          {nexacro.Dataset} 없으면 null
 */
pForm._gfn_excelGridDs = function(objGrid)
{
    if (!objGrid || this.gfn_isNull(objGrid.binddataset)) return null;

    var objDs = null;
    try { if (typeof objGrid.getBindDataset == "function") objDs = objGrid.getBindDataset(); } catch (e) {}
    if (!objDs) objDs = this[objGrid.binddataset];
    if (!objDs && objGrid.parent) objDs = objGrid.parent[objGrid.binddataset];

    return objDs || null;
};

/**
 * @description     엑셀 시트명 정리 (내부) : 쓸 수 없는 글자 빼고 31자, 비면 기본값, 같은 이름은 _2, _3 …
 * @param           {sSheet   : String} 지정한 시트명
 * @param           {sDefault : String} 기본 시트명 (SheetN)
 * @param           {arrUsed  : Array}  이미 쓴 시트명 (대문자) - 이 함수에서 추가
 * @return          {String} 시트명
 */
pForm._gfn_excelSheetName = function(sSheet, sDefault, arrUsed)
{
    var sName = this.gfn_isNull(sSheet) ? "" : String(sSheet).replace(/[\[\]:*?\/\\'!]/g, "").trim();
    if (sName == "") sName = sDefault;
    sName = sName.substr(0, 31);

    var sBase = sName;
    var nSeq  = 2;
    while (arrUsed.indexOf(sName.toUpperCase()) >= 0)
    {
        var sTail = "_" + nSeq++;
        sName = sBase.substr(0, 31 - sTail.length) + sTail;
    }
    arrUsed.push(sName.toUpperCase());

    return sName;
};

/**
 * @description     엑셀 업로드 → 그리드 (새 행으로 추가)
 *                  - 파일 선택 창 → 첫 번째 줄은 제목(머리글), 두 번째 줄부터 데이터
 *                  - 엑셀 제목과 그리드 머리글이 같은 컬럼만 넣음 (공백 · 줄바꿈 · 필수 * 무시)
 *                    → 엑셀다운로드한 파일을 양식으로 사용하면 그대로 맞음
 *                  - 콤보 컬럼 : 엑셀의 표시 글자(예 : 알림)를 코드(예 : A)로 바꿔서 넣음
 *                  - 체크박스 컬럼 : Y · 1 · TRUE · 예 → 체크, 그 외 → 체크 해제
 *                  - 추가한 행은 신규(행추가와 같음) → 확인 후 [저장]
 *                  - 2026-12-11 : XENI 대신 서버(ExcelController readExcel.do)가 직접 읽음 (FileDialog → FileUpTransfer)
 *                    · 파일명에 ( ) [ ] 공백 등이 있어도 됨 (같은 파일을 두 번 받으면 "이름 (1).xlsx")
 *                    · 시트 : sSheetName 시트가 없으면 첫 번째 시트 (엑셀다운로드 때 시트명을 바꾼 화면도 그대로 업로드)
 *                    · xlsx · xls, 날짜 셀은 yyyyMMdd, 숫자는 쉼표 없이
 *                  - 결과 : NM-INF-10020 ({1}건을 불러왔습니다. 확인 후 저장해 주세요.)
 *                           NM-ALT-10320 (제목이 맞는 컬럼 없음), NM-ALT-10290 (데이터 없음)
 *                           NM-ALT-10310 (xlsx · xls 가 아님), 서버 오류(JM-ALT-10570 등) : NM-ERR-10030 + 서버 메시지
 * @param           {objGrid    : nexacro.Grid}      대상 그리드
 * @param           {sCallback  : String | Function} (생략 가능) 완료 후 호출 : fn(nCount)
 *                                                   true 를 돌려주면 공통 안내(NM-INF-10020)를 띄우지 않음 (화면이 직접 안내, 2026-12-11)
 * @param           {sSheetName : String}            (생략 가능) 시트명, 없으면 첫 번째 시트
 * @return          없음
 * @example         this.gfn_excelImport(this.grd_list);
 *                  this.gfn_excelImport(this.grd_list, "fn_excelImportCallback");
 *                  this.gfn_excelImport(this.grd_list, "fn_excelImportCallback", "휴무일");
 * @since           2026-12-02
 */
pForm.gfn_excelImport = function(objGrid, sCallback, sSheetName)
{
    if (!objGrid) return;

    var sSheet = this.gfn_isNull(sSheetName) ? "" : String(sSheetName);
    var sKey   = String((new Date()).getTime());
    var sDlgId = "besExcelDlg_" + sKey;
    var sUpId  = "besExcelUp_"  + sKey;

    var objDlg = new nexacro.FileDialog(sDlgId, this);
    this.addChild(sDlgId, objDlg);
    try { objDlg.set_filter("Excel (*.xlsx;*.xls)|*.xlsx;*.xls|"); } catch (ex) {}

    objDlg.addEventHandler("onclose", function(obj, e)
    {
        var arrVf = e.virtualfiles;
        this.removeChild(sDlgId);
        if (!arrVf || arrVf.length == 0) return;   // 취소

        var objVf = arrVf[0];
        var sName = String(objVf.filename || "");
        if (!/\.(xlsx|xls)$/i.test(sName))
        {
            this.gfn_msgBox("NM-ALT-10310", [sName]);   // 엑셀 파일(xlsx · xls)만 불러올 수 있습니다. ({1})
            return;
        }

        var objUp = new nexacro.FileUpTransfer(sUpId, this);
        this.addChild(sUpId, objUp);
        objUp.addFile("file", objVf);
        objUp.setPostData("SHEET", sSheet);

        var fnFail = function(sMsg)
        {
            this.removeChild(sUpId);
            sMsg = String(sMsg || "").replace(/\s+/g, " ").trim();
            trace("[엑셀 업로드] 오류 : " + sMsg);
            if (sMsg == "") this.gfn_msgBox("NM-ALT-10310", [sName]);
            else            this.gfn_msgBox("NM-ERR-10030", [sMsg]);   // 처리 중 오류가 발생했습니다. {1}
        };

        objUp.addEventHandler("onsuccess", function(o, ev)
        {
            var nErr = parseInt(ev.errorcode, 10);
            if (!isNaN(nErr) && nErr < 0)
            {
                fnFail.call(this, ev.errormsg);
                return;
            }

            // 서버 결과 Dataset (outExcel) → 임시 Dataset
            var objRes = null;
            var arrDs  = ev.datasets;
            if (arrDs)
            {
                if (arrDs.length > 0) objRes = arrDs[0];
                for (var i = 0; arrDs.length && i < arrDs.length; i++) if (arrDs[i] && arrDs[i].id == "outExcel") objRes = arrDs[i];
                if (!objRes && arrDs["outExcel"]) objRes = arrDs["outExcel"];
            }
            this.removeChild(sUpId);

            var objTmp = this._gfn_getTempDs("ds_besExcelImp", []);
            objTmp.clear();
            if (objRes) objTmp.copyData(objRes);

            this._gfn_excelImportApply(objGrid, objTmp, sCallback);
        }, this);

        objUp.addEventHandler("onerror", function(o, ev)
        {
            fnFail.call(this, ev.errormsg || ev.statuscode);
        }, this);

        objUp.upload(this._gfv_excelReadUrl);
    }, this);

    objDlg.open("엑셀 파일 선택", FileDialog.LOAD);
};

/**
 * @description     엑셀 업로드 결과를 그리드 Dataset 에 새 행으로 추가 (내부)
 * @param           {objGrid   : nexacro.Grid}      대상 그리드
 * @param           {objTmp    : nexacro.Dataset}   가져온 엑셀 데이터 (1행 제목)
 * @param           {sCallback : String | Function} 완료 후 호출
 */
pForm._gfn_excelImportApply = function(objGrid, objTmp, sCallback)
{
    var objDs = this[objGrid.binddataset];
    if (!objDs) return;

    if (!objTmp || objTmp.rowcount < 2)
    {
        this.gfn_msgBox("NM-ALT-10290");   // 엑셀 파일에 불러올 데이터가 없습니다.
        return;
    }

    // 1) 엑셀 제목(1행) ↔ 그리드 머리글 연결
    var objHead = this._gfn_excelHeadMap(objGrid);
    var arrMap  = [];

    for (var c = 0; c < objTmp.getColCount(); c++)
    {
        var sSrc  = objTmp.getColID(c);
        var sHead = this._gfn_excelNorm(objTmp.getColumn(0, sSrc));
        if (sHead != "" && objHead.hasOwnProperty(sHead)) arrMap.push({ src : sSrc, info : objHead[sHead] });
    }

    if (arrMap.length == 0)
    {
        this.gfn_msgBox("NM-ALT-10320");   // 엑셀 첫 줄의 제목과 맞는 항목이 없습니다. 엑셀다운로드한 파일을 양식으로 사용해 주세요.
        return;
    }

    // 2) 2행부터 새 행으로 추가 (빈 줄 제외)
    var nCount = 0;
    var nFirst = -1;

    for (var r = 1; r < objTmp.rowcount; r++)
    {
        var bEmpty = true;
        for (var m = 0; m < arrMap.length; m++)
        {
            if (!this.gfn_isNull(objTmp.getColumn(r, arrMap[m].src))) { bEmpty = false; break; }
        }
        if (bEmpty) continue;

        var nRow = objDs.addRow();
        if (nFirst < 0) nFirst = nRow;

        for (var k = 0; k < arrMap.length; k++)
        {
            var objInfo = arrMap[k].info;
            var vValue  = objTmp.getColumn(r, arrMap[k].src);
            objDs.setColumn(nRow, objInfo.col, this._gfn_excelValue(objInfo, vValue));
        }
        nCount++;
    }

    if (nFirst >= 0) objDs.set_rowposition(nFirst);

    // 화면 후처리 먼저 (2026-12-11) : 화면이 true 를 돌려주면 화면이 안내 메시지를 직접 띄운 것 → 공통 안내 생략 (안내 한 번만)
    var bHandled = false;
    if (typeof sCallback == "function") bHandled = (sCallback.call(this, nCount) === true);
    else if (!this.gfn_isNull(sCallback) && typeof this[sCallback] == "function") bHandled = (this[sCallback](nCount) === true);

    if (!bHandled) this.gfn_msgBox("NM-INF-10020", [nCount]);   // 엑셀 파일에서 {1}건을 불러왔습니다. 확인 후 저장해 주세요.
};

/**
 * @description     그리드 머리글 → 바인드 컬럼 정보 (내부)
 * @return          {Object} { 정리한 머리글 : { col, combo, check } } (No · 체크박스 · 바인드 없는 컬럼 제외)
 */
pForm._gfn_excelHeadMap = function(objGrid)
{
    var objHead = {};
    var objCol  = {};

    for (var h = 0; h < objGrid.getCellCount("head"); h++)
    {
        var nCol = parseInt(objGrid.getCellProperty("head", h, "col"), 10) || 0;
        if (!objCol.hasOwnProperty(nCol)) objCol[nCol] = this._gfn_excelNorm(objGrid.getCellProperty("head", h, "text"));
    }

    for (var b = 0; b < objGrid.getCellCount("body"); b++)
    {
        var nBodyCol = parseInt(objGrid.getCellProperty("body", b, "col"), 10) || 0;
        var sText    = String(objGrid.getCellProperty("body", b, "text") || "");
        var sHead    = objCol[nBodyCol] || "";

        if (sText.indexOf("bind:") != 0 || sHead == "") continue;

        var sBind = sText.substr(5).trim();
        if (sBind == "CHK") continue;

        var sDisp  = String(objGrid.getCellProperty("body", b, "displaytype") || "");
        var sEdit  = String(objGrid.getCellProperty("body", b, "edittype") || "");
        var objInf = { col : sBind };

        if (sDisp.indexOf("combo") >= 0 || sEdit == "combo")
        {
            objInf.combo = { ds   : objGrid.getCellProperty("body", b, "combodataset"),
                             code : objGrid.getCellProperty("body", b, "combocodecol"),
                             data : objGrid.getCellProperty("body", b, "combodatacol") };
        }
        else if (sDisp == "checkboxcontrol")
        {
            objInf.check = { t : objGrid.getCellProperty("body", b, "checkboxtruevalue")  || "1",
                             f : objGrid.getCellProperty("body", b, "checkboxfalsevalue") || "0" };
        }

        objHead[sHead] = objInf;
    }

    return objHead;
};

/**
 * @description     엑셀 값 → Dataset 값 (내부) : 콤보 표시 글자 → 코드, 체크박스 → 참 · 거짓 값
 */
pForm._gfn_excelValue = function(objInfo, vValue)
{
    if (vValue === undefined || vValue === null) return vValue;

    var sValue = String(vValue).trim();

    if (objInfo.combo && objInfo.combo.ds)
    {
        var objCbo = this[objInfo.combo.ds];
        if (objCbo)
        {
            var nIdx = objCbo.findRow(objInfo.combo.data, sValue);
            if (nIdx >= 0) return objCbo.getColumn(nIdx, objInfo.combo.code);
        }
        return sValue;   // 표시 글자가 없으면 코드로 보고 그대로
    }

    if (objInfo.check)
    {
        var sUp = sValue.toUpperCase();
        if (sUp == String(objInfo.check.t).toUpperCase() || sUp == "Y" || sUp == "1" || sUp == "TRUE" || sValue == "예") return objInfo.check.t;
        return objInfo.check.f;
    }

    return sValue;
};

/**
 * @description     머리글 · 엑셀 제목 비교용 정리 (내부) : 태그 · 공백 · 줄바꿈 · 필수 * 제거
 */
pForm._gfn_excelNorm = function(vText)
{
    if (vText === undefined || vText === null) return "";

    return String(vText).replace(/<[^>]*>/g, "").replace(/&#13;|&#10;/g, "").replace(/[\s\*]/g, "").toUpperCase();
};

/**
 * @description     엑셀 다운로드 파일명 (내부) : 화면 제목_yyyyMMdd_HHmmss
 */
pForm._gfn_excelFileName = function()
{
    var sTitle = "";
    try { sTitle = this.div_com.form.sta_title.text; } catch (e) {}
    if (this.gfn_isNull(sTitle)) sTitle = this.name || "excel";

    var d   = new Date();
    var fn2 = function(n) { return (n < 10 ? "0" : "") + n; };

    // 한글 · 영문 · 숫자 · _ · - 만 사용 (서버가 특수문자 파일명을 거부하므로 다운로드 파일을 그대로 업로드할 수 있게)
    return String(sTitle).replace(/[^0-9A-Za-z가-힣_\-]/g, "") + "_"
         + d.getFullYear() + fn2(d.getMonth() + 1) + fn2(d.getDate()) + "_"
         + fn2(d.getHours()) + fn2(d.getMinutes()) + fn2(d.getSeconds());
};

/**
 * @description     체크박스 컬럼 넓이 0 (다운로드 제외, 내부)
 * @return          {Array} [{ col, size }] 원래 넓이
 */
pForm._gfn_excelHideCheckCol = function(objGrid)
{
    var arrHide = [];

    for (var h = 0; h < objGrid.getCellCount("head"); h++)
    {
        if (String(objGrid.getCellProperty("head", h, "displaytype") || "") != "checkboxcontrol") continue;

        var nCol = parseInt(objGrid.getCellProperty("head", h, "col"), 10) || 0;
        arrHide.push({ col : nCol, size : objGrid.getFormatColProperty(nCol, "size") });
        objGrid.setFormatColProperty(nCol, "size", 0);
    }

    return arrHide;
};

/**
 * @description     체크박스 컬럼 넓이 복원 (내부)
 */
pForm._gfn_excelRestoreCol = function(objGrid, arrHide)
{
    for (var i = 0; arrHide && i < arrHide.length; i++)
    {
        objGrid.setFormatColProperty(arrHide[i].col, "size", arrHide[i].size);
    }
};
