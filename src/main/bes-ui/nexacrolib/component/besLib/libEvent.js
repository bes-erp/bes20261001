var pForm 	= nexacro.Form.prototype;

/*
 ===============================================================================
 ==  libEven 화면 공통 이벤트 관련 함수
 ==  라이브러리 내부에서 사용하는 함수는 제외
 ● this.gfn_함수명              	: 라이브러리 외부 함수에 대한 설명
 ● this._gfn_함수명             	: 라이브러리 내부 함수에 대한 설명
 ===============================================================================
 ● this.gfn_searchClear         	: 검색조건 초기화 함수
 ● this.gfn_addRow                  : 그리드 첫행 추가 및 지정 셀 포커스 이동하는 함수
 ● this.gfn_delRow                  : 그리드에서 체크된 행을 삭제하는 함수
 ● this.gfn_gridAddRow              : 행추가 병합 함수 (gfn_addRow + 첫 편집 셀 자동 포커스 + gfn_setRowCount)
 ● this.gfn_gridDelRow              : 행삭제 병합 함수 (gfn_delRow + gfn_setRowCount)
 ● this.gfn_gridSearchAfter         : 조회 후 처리 병합 함수 (gfn_gridCheckReset + gfn_setRowCount + 조회 결과 없음 메시지)
*/


/**
 * @description     검색조건 초기화 함수
 *                  - 콤보       : 첫번째 인덱스
 *                  - 텍스트     : clear
 *                  - 체크박스   : null
 *                  - 라디오     : 첫번째 인덱스
 *                  - 달력       : 서버 현재일자
 * @param           {objDiv     : object    }   검색조건 Div    : this.div_search
 * @example         this.gfn_searchClear(this.div_search);
 */
pForm.gfn_searchClear = function(objDiv)
{
    if (this.gfn_isNull(objDiv)) 
    {
        trace("검색조건 Div가 존재하지 않습니다.");
        return;
    }

    // 서버 현재일자 (yyyyMMdd)
    var sToday = this.gfn_getDate("yyyymmdd");
	
	trace("[서버현재일자] " + sToday);

    // 검색조건 컴포넌트 초기화
    this._gfn_searchClearComp(objDiv.form, sToday);
};

/**
 * @description     검색조건 컴포넌트 값 초기화 함수 (Div 내부 재귀 처리)
 * @param           {objForm    : object    }   대상 Form       : this.div_search.form
 * @param           {sToday     : String    }   현재일자        : yyyyMMdd
 */
pForm._gfn_searchClearComp = function(objForm, sToday)
{
    var arrComp = objForm.components;

    for (var i = 0; i < arrComp.length; i++) 
    {
        var objComp = arrComp[i];

        if (objComp instanceof nexacro.Combo)               // 콤보 : 첫번째 인덱스
        {
            objComp.set_index(0);
        }
        else if (objComp instanceof nexacro.Calendar)       // 달력 : 현재일자
        {
            objComp.set_value(this.gfn_isNull(sToday) ? null : sToday);
        }
        else if (objComp instanceof nexacro.Edit 
              || objComp instanceof nexacro.MaskEdit 
              || objComp instanceof nexacro.TextArea)       // 텍스트 : clear
        {
            objComp.set_value("");
        }
        else if (objComp instanceof nexacro.CheckBox)       // 체크박스 : null
        {
            objComp.set_value(null);
        }
        else if (objComp instanceof nexacro.Radio)          // 라디오 : 첫번째 인덱스
        {
            objComp.set_index(0);
        }
        else if (objComp instanceof nexacro.Div)            // Div : 내부 재귀 처리
        {
            this._gfn_searchClearComp(objComp.form, sToday);
        }
    }
};

/**
 * @description     그리드 첫행 추가 및 지정 셀 포커스 이동하는 함수
 * @param           {objGrid        	: object            }   대상 그리드     : this.grd_message
 * @param           {sFocusCellBindText : String            }   포커스 셀       : 컬럼ID("MESSAGE_CLASS_CD")
 * @example         this.gfn_addRow(this.grd_message, "MESSAGE_CLASS_CD");
 */
pForm.gfn_addRow = function(objGrid, sFocusCellBindText)
{
	// 대상 그리드
    var objDs = objGrid.getBindDataset();

    // 첫행 추가
    var nRow = objDs.insertRow(0);
    objDs.set_rowposition(0);

    // 지정 셀 포커스
    objGrid.setFocus();

    // 행 포커스
    if (!this.gfn_isNull(sFocusCellBindText)) 
    {
		var sFocusCell = sFocusCellBindText.toUpperCase();
        var nCell = (typeof sFocusCell == "number") ? sFocusCell : objGrid.getBindCellIndex("body", sFocusCell);
		
		// 지정 셀 없을 경우 리턴
		if (nCell < 0) 
        {
            return;
        }
        
		// 지정 셀 이동 및 편집 상태
        objGrid.setCellPos(nCell);
        objGrid.showEditor(true);
    }
};

/**
 * @description     그리드에서 체크된 행을 삭제하는 함수
 *                  - 체크 컬럼 값이 "Y" 인 행을 역순으로 삭제
 *                  - 체크 컬럼명이 다른 화면은 두 번째 매개변수로 지정 (미지정 시 CHK)
 * @param           {objGrid      : object    } 대상 그리드   : this.grd_message
 * @param           {sCheckColumn : String    } 체크 컬럼명   : "CHK"
 */
 
pForm.gfn_delRow = function(objGrid)
{
    var sCheckColumn = "CHK";

    // 대상 그리드에 바인딩된 Dataset
    var objDs = objGrid.getBindDataset();
    if (!objDs) return;

    // 선택 컬럼이 없으면 리턴
    if (objDs.getColIndex(sCheckColumn) < 0) return;

    var nDeleteCnt = 0;

    // 선택된 행을 역순으로 삭제
    for (var nRow = objDs.rowcount - 1; nRow >= 0; nRow--)
    {
        if (objDs.getColumn(nRow, sCheckColumn) == "Y")
        {
            objDs.deleteRow(nRow);
            nDeleteCnt++;
        }
    }

    // 선택된 행이 없으면 메시지 출력
    if (nDeleteCnt == 0)
    {
        this.gfn_msgBox("NM-ALT-10060");   // 삭제할 데이터를 선택하세요.
        return;
    }
};


/**
 * @description     행추가 병합 함수
 *                  1) 그리드 첫 행 추가 (gfn_addRow)
 *                  2) 추가된 행에서 편집 가능한 첫 번째 셀로 이동 후 편집 상태 (체크박스 셀 제외, 그리드에서 자동 확인)
 *                  3) 목록 건수 갱신 (gfn_setRowCount)
 * @param           {objGrid      : nexacro.Grid  } 대상 그리드       : this.grd_message
 * @param           {objCntStatic : nexacro.Static} 건수 표시 Static  : this.div_title.form.sta_titleCnt (생략 가능)
 * @example         this.gfn_gridAddRow(this.grd_message, this.div_title.form.sta_titleCnt);
 * @since           2026-11-28
 */
pForm.gfn_gridAddRow = function(objGrid, objCntStatic)
{
    if (!objGrid) return;

    var objDs = objGrid.getBindDataset();
    if (!objDs) return;

    // 1) 첫 행 추가
    this.gfn_addRow(objGrid);

    // 2) 편집 가능한 첫 번째 셀로 이동
    var nCell = this._gfn_gridFirstEditCell(objGrid, objDs.rowposition);
    if (nCell >= 0)
    {
        objGrid.setCellPos(nCell);
        objGrid.showEditor(true);
    }

    // 3) 목록 건수 갱신
    if (objCntStatic) this.gfn_setRowCount(objDs, objCntStatic);
};

/**
 * @description     행삭제 병합 함수
 *                  1) 그리드에서 체크된 행 삭제 (gfn_delRow)
 *                  2) 목록 건수 갱신 (gfn_setRowCount)
 * @param           {objGrid      : nexacro.Grid  } 대상 그리드       : this.grd_message
 * @param           {objCntStatic : nexacro.Static} 건수 표시 Static  : this.div_title.form.sta_titleCnt (생략 가능)
 * @example         this.gfn_gridDelRow(this.grd_message, this.div_title.form.sta_titleCnt);
 * @since           2026-11-28
 */
pForm.gfn_gridDelRow = function(objGrid, objCntStatic)
{
    if (!objGrid) return;

    // 1) 체크된 행 삭제
    this.gfn_delRow(objGrid);

    // 2) 목록 건수 갱신
    if (objCntStatic) this.gfn_setRowCount(objGrid.getBindDataset(), objCntStatic);
};

/**
 * @description     그리드 행에서 편집 가능한 첫 번째 body 셀 인덱스 (체크박스 · 편집불가 셀 제외)
 *                  - edittype 이 expr 인 셀도 해당 행 기준으로 계산한 값 사용
 * @param           {objGrid : nexacro.Grid} 대상 그리드
 * @param           {nRow    : Number}       대상 행
 * @return          {Number}                 셀 인덱스 (없으면 -1)
 */
pForm._gfn_gridFirstEditCell = function(objGrid, nRow)
{
    var nCellCnt = objGrid.getCellCount("body");

    for (var i = 0; i < nCellCnt; i++)
    {
        var sEditType = String(objGrid.getCellPropertyValue(nRow, i, "edittype") || "none").toLowerCase();

        if (sEditType != "none" && sEditType != "checkbox" && sEditType != "tree" && sEditType != "button")
        {
            return i;
        }
    }

    return -1;
};


/**
 * @description     조회 후 처리 병합 함수 (조회 콜백에서 호출)
 *                  1) 헤더 체크박스 초기화 (gfn_gridCheckReset)
 *                  2) 목록 건수 갱신 (gfn_setRowCount)
 *                  3) 조회 결과가 없으면 안내 메시지 (NM-ALT-10030 : 조회 조건에 일치하는 데이터가 존재하지 않습니다.)
 * @param           {objGrid      : nexacro.Grid  } 대상 그리드       : this.grd_message
 * @param           {objCntStatic : nexacro.Static} 건수 표시 Static  : this.div_title.form.sta_titleCnt (생략 가능)
 * @param           {bShowMsg     : Boolean       } 결과 없음 메시지 표시 여부 (기본값 true)
 * @return          {Boolean}                       true : 조회 결과 있음, false : 없음
 * @example         this.gfn_gridSearchAfter(this.grd_message, this.div_title.form.sta_titleCnt);
 * @since           2026-11-28
 */
pForm.gfn_gridSearchAfter = function(objGrid, objCntStatic, bShowMsg)
{
    if (!objGrid) return false;

    var objDs = objGrid.getBindDataset();
    if (!objDs) return false;

    // 1) 헤더 체크박스 초기화
    this.gfn_gridCheckReset(objGrid);

    // 2) 목록 건수 갱신
    if (objCntStatic) this.gfn_setRowCount(objDs, objCntStatic);

    // 3) 조회 결과 없음 안내
    if (objDs.rowcount == 0)
    {
        if (bShowMsg !== false) this.gfn_msgBox("NM-ALT-10030");   // 조회 조건에 일치하는 데이터가 존재하지 않습니다.
        return false;
    }

    return true;
};
