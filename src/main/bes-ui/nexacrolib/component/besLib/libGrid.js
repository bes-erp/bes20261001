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
 ● this.gfn_gridFitCol            : 그리드 컬럼을 화면 폭에 맞춤 (No · 체크박스 등 지정 컬럼은 넓이 고정, 화면 크기 변경 시 자동)
 ● this.gfn_gridAlign             : 그리드 공통 정렬 (ID 컬럼 : 쉼표 없이 가운데, 넓이 고정 컬럼 : 가운데) - gfn_gridFitCol 에서 자동 호출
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
 *                  - 그리드 autofittype 은 "none" 으로 둠
 * @param           {objGrid     : nexacro.Grid} 대상 그리드
 * @param           {arrFixedCol : Array       } 넓이 고정 컬럼 인덱스 (생략 시 [0, 1] : No, 체크박스)
 * @return          없음
 * @example         this.gfn_gridFitCol(this.grd_profile);            // No · 체크박스 고정
 *                  this.gfn_gridFitCol(this.grd_list, [0, 1, 2]);    // 앞 3개 컬럼 고정
 * @since           2026-11-29
 * @history         2026-12-01 : 처음 1회 공통 정렬(gfn_gridAlign) 적용 (ID 컬럼 쉼표 제거 · 가운데, 넓이 고정 컬럼 가운데)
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
