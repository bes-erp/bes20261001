var pForm = nexacro.Form.prototype;

/*
 ===============================================================================
 ==  libDataset 관련 공통 함수
 ==  라이브러리 내부에서 사용하는 함수는 제외
 ● this.gfn_함수명              	: 라이브러리 외부 함수에 대한 설명
 ● this._gfn_함수명             	: 라이브러리 내부 함수에 대한 설명
 ===============================================================================
 ● this.gfn_dataSetChange			: DataSet 데이터 변경여부 체크 함수
 ● this.gfn_resetSelectionOnlyRows 	: DataSet 체크박스만 변경된 행의 변경 상태 초기화 함수
 ● this.gfn_checkSaveData 			: 저장 전 변경 데이터 확인 (체크박스만 변경된 행 정리 + 변경여부 체크 + 안내 메시지)
 ● this.gfn_transaction				: DataSet 데이터를 처리(신규/수정/삭제/조회 등)하기 위한 서비스를 호출하는 트랜잭션 함수
 ●                                    (서버 처리 중 상단 B 로고 → 처리중 이미지 top_logo_wait.png, 끝나면 원래 로고)
 ● this.gfn_setRowCount 			: Dataset 전체 건수를 Static에 표시하는 함수
 ● this._gfn_mapTranError			: (내부) 트랜잭션 오류 메시지를 사용자용 공통 메시지로 변환 (DB · 시간초과 · 통신)
 ● this._gfn_gridApplyEdit		: (내부) 그리드에서 입력 중인 값을 Dataset 에 반영 (gfn_checkSaveData, 2026-12-02, 그리드 1개 : _gfn_gridApplyEditOne)
 ● this._gfn_sessionExpired		: (내부) 로그인 세션 없음(오류코드 -900) → 안내 메시지 1회 표시 후 로그인 화면으로 이동 (2026-12-02)
 */


/**
 * @description		DataSet 데이터 변경여부 체크
 * @param 			{objDs			: nexacro.NormalDataset} 	DataSet
 * @return 			{bDsChange		: boolen} 					true, false
 */  
pForm.gfn_dataSetChange = function(objDs)
{
	var bDsChange = false;
	
	var nCnt = objDs.rowcount;	
	for(var i=0; i<nCnt; i++) {
		var nRowType = objDs.getRowType(i);
		/*
		Dataset.ROWTYPE_EMPTY		0		존재하지 않는 행의 상태	
		Dataset.ROWTYPE_NORMAL		1		초기 행의 상태
		Dataset.ROWTYPE_INSERT		2		추가된 행의 상태
		Dataset.ROWTYPE_UPDATE		4		수정된 행의 상태
		Dataset.ROWTYPE_DELETE		8		삭제된 행의 상태
		Dataset.ROWTYPE_GROUP		16		그룹 정보 행의 상태
		*/
		if (nRowType == Dataset.ROWTYPE_INSERT || nRowType == Dataset.ROWTYPE_UPDATE || nRowType == Dataset.ROWTYPE_DELETE) {
			bDsChange = true;
			break;
		}
	}
	
	var nDelCnt = objDs.getDeletedRowCount();
	for (var i=0; i<nDelCnt; i++) {
		bDsChange = true;
		break;
	}
	
	return bDsChange;
};

/**
 * @description     체크박스만 변경된 기존 행의 변경 상태 초기화
 *                  CHK 컬럼만 변경된 행은 저장 대상에서 제외
 * @param           {objDs : nexacro.NormalDataset} 대상 Dataset
 * @example         this.gfn_resetSelectionOnlyRows(this.ds_message);
 */
pForm.gfn_resetSelectionOnlyRows = function(objDs)
{
    if (!objDs) return;

    var sCheckColumn = "CHK";

    // 수정된 기존 행의 데이터 변경 여부 확인
    for (var i = 0; i < objDs.rowcount; i++)
    {
        if (objDs.getRowType(i) != Dataset.ROWTYPE_UPDATE) continue;

        var bDataChanged = false;

        for (var j = 0; j < objDs.getColCount(); j++)
        {
            var sColId = objDs.getColID(j);

            // 체크박스 컬럼은 변경 여부 확인 대상에서 제외
            if (sColId == sCheckColumn) continue;

            // 현재 데이터와 원본 데이터 비교
            if (objDs.getColumn(i, sColId) !== objDs.getOrgColumn(i, sColId))
            {
                bDataChanged = true;
                break;
            }
        }

        // 실제 데이터 변경이 없는 경우 RowType 초기화
        if (!bDataChanged)
        {
            var bUpdateControl = objDs.updatecontrol;
            objDs.set_updatecontrol(false);

            try
            {
                objDs.setRowType(i, Dataset.ROWTYPE_NORMAL);
            }
            finally
            {
                objDs.set_updatecontrol(bUpdateControl);
            }
        }
    }
};

/**
 * @description     저장 전 변경 데이터 확인
 *                  0) 그리드에서 입력 중인 값을 Dataset 에 반영 (2026-12-02 : 여러 줄 입력(textarea) 셀은 입력 중 저장 버튼을 누르면
 *                     값이 반영되지 않아 "변경된 데이터가 존재하지 않습니다" 가 표시되던 문제)
 *                  1) 체크박스만 변경된 기존 행의 변경 상태 초기화 (gfn_resetSelectionOnlyRows)
 *                  2) 신규 · 수정 · 삭제 행 존재 여부 확인 (gfn_dataSetChange)
 *                  3) 변경 데이터가 없으면 안내 메시지 표시 (NM-ALT-10020 : 변경된 데이터가 존재하지 않습니다.)
 * @param           {objDs    : nexacro.NormalDataset} 대상 Dataset
 * @param           {bShowMsg : Boolean}               안내 메시지 표시 여부 (기본값 true)
 * @return          {Boolean}                          true : 저장할 데이터 있음, false : 없음
 * @example         if (!this.gfn_checkSaveData(this.ds_message)) return;
 * @since           2026-11-28
 */
pForm.gfn_checkSaveData = function(objDs, bShowMsg)
{
    if (!objDs) return false;

    // 입력 중인 그리드 셀 값 반영 (이 Dataset 을 쓰는 그리드)
    this._gfn_gridApplyEdit(this, objDs.name);

    // 체크박스만 변경된 행 정리
    this.gfn_resetSelectionOnlyRows(objDs);

    // 변경 데이터 확인
    if (this.gfn_dataSetChange(objDs)) return true;

    // 변경 데이터 없음 안내
    if (bShowMsg !== false)
    {
        this.gfn_msgBox("NM-ALT-10020");   // 변경된 데이터가 존재하지 않습니다.
    }

    return false;
};

/**
 * @description     그리드에서 입력 중인 값을 Dataset 에 반영 (내부, gfn_checkSaveData 에서 호출)
 *                  - 화면(Div · Tab 안 포함)에서 지정 Dataset 을 binddataset 으로 쓰는 그리드를 찾아 updateToDataset 실행
 * @param           {objForm : nexacro.Form} 화면 (Div · Tab 은 재귀)
 * @param           {sDsId   : String}       Dataset ID
 * @since           2026-12-02
 */
pForm._gfn_gridApplyEdit = function(objForm, sDsId)
{
    if (!objForm || !objForm.components) return;

    var arrComp = objForm.components;

    for (var i = 0; i < arrComp.length; i++)
    {
        var objComp = arrComp[i];

        if (objComp instanceof nexacro.Grid)
        {
            if (objComp.binddataset == sDsId)
            {
                this._gfn_gridApplyEditOne(objComp);
            }
        }
        else if (objComp instanceof nexacro.Div && objComp.form)
        {
            this._gfn_gridApplyEdit(objComp.form, sDsId);
        }
        else if (objComp instanceof nexacro.Tab && objComp.tabpages)
        {
            for (var j = 0; j < objComp.tabpages.length; j++)
            {
                this._gfn_gridApplyEdit(objComp.tabpages[j].form, sDsId);
            }
        }
    }
};

/**
 * @description     그리드 1개 : 입력 중인 값 반영 (내부)
 *                  1) updateToDataset (편집 중인 값 → Dataset)
 *                  2) 반영이 안 된 경우 대비 : 현재 셀이 text · textarea 편집 셀이면 편집 글자(getEditText)를 바인드 컬럼에 직접 반영
 * @param           {objGrid : nexacro.Grid} 대상 그리드
 * @since           2026-12-02
 */
pForm._gfn_gridApplyEditOne = function(objGrid)
{
    try { objGrid.updateToDataset(); } catch (e) { trace("[그리드 입력 반영] updateToDataset 오류 : " + e.message); }

    try
    {
        var objDs = objGrid.getBindDataset ? objGrid.getBindDataset() : this[objGrid.binddataset];
        if (!objDs || typeof objGrid.getEditText != "function") return;

        var nRow  = objDs.rowposition;
        var nCell = objGrid.currentcell;
        if (nRow < 0 || nCell == null || nCell < 0) return;

        var sEditType = String(objGrid.getCellProperty("body", nCell, "edittype") || "");
        if (sEditType != "text" && sEditType != "textarea") return;

        var sBind = String(objGrid.getCellProperty("body", nCell, "text") || "");
        if (sBind.indexOf("bind:") != 0) return;
        sBind = sBind.substr(5).trim();

        var sEdit = objGrid.getEditText();
        if (sEdit === undefined || sEdit === null) return;

        var sNow = objDs.getColumn(nRow, sBind);
        if (String(sNow == null ? "" : sNow) != String(sEdit))
        {
            objDs.setColumn(nRow, sBind, sEdit);
            trace("[그리드 입력 반영] " + objGrid.name + " " + sBind + " (행 " + nRow + ") 편집 글자 반영");
        }
    }
    catch (e)
    {
        trace("[그리드 입력 반영] 오류 : " + e.message);
    }
};

/**
 * @description		DataSet 데이터를 처리(신규/수정/삭제/조회 등)하기 위한 서비스를 호출하는 트랜잭션 함수
 * @param 			{sSvcID			: String}	서비스ID 명칭
 * @param  			{sSvcURL		: String} 	controller 호출하기 위한 서비스 URL
 * @param  			{sInDataSets	: String} 	input DataSet (input=ds_codeType)
 * @param  			{sOutDataSets	: String} 	output DataSet (ds_codeType=output)
 * @param  			{sCallbackFunc	: String} 	call back function 명칭
 * @param  			{bAsync			: Boolean} 	true(비동기), false(동기)
 * @param  			{nDataType		: Number} 	서버로 데이터 전송 형식 (XML-0, binary-1, SSV-2, JSON-2)
 * @param  			{bCompress		: Boolean} 	true(압축), false(압축X)
 * @param  			{String} 
 */  
pForm.gfn_transaction = function(sSvcID, sSvcURL, sInDataSets, sOutDataSets, sArgument, sCallbackFunc, bAsync, nDataType, bCompress)
{	
	if(pForm.gfn_isNull(bAsync)) bAsync = true;
	if(pForm.gfn_isNull(nDataType)) nDataType = 0;
	if(pForm.gfn_isNull(bCompress)) bCompress = false;
	if(pForm.gfn_isNull(sCallbackFunc)) sCallbackFunc = "_gfn_callback";

	// 2026-11-29 : 화면 콜백은 보관하고, 공통 콜백(_gfn_tranCallback)에서 처리중 표시 해제 후 호출
	if (!this._gfv_tranCallback) this._gfv_tranCallback = {};
	this._gfv_tranCallback[sSvcID] = sCallbackFunc;

	// 서버 처리 중 표시 (상단 B 로고 → 처리중 이미지)
	this._gfn_waitLogo(1);

	try
	{
		this.transaction(sSvcID, sSvcURL, sInDataSets, sOutDataSets, sArgument, "_gfn_tranCallback", bAsync, nDataType, bCompress);
	}
	catch (e)
	{
		this._gfn_waitLogo(-1);
		throw e;
	}
};

/**
 * @description     트랜잭션 공통 콜백 (내부) : 처리중 표시 해제 후 화면 콜백 호출
 * @since           2026-11-29
 */
pForm._gfn_tranCallback = function(sSvcID, nErrCd, sErrMsg)
{
	this._gfn_waitLogo(-1);

	var objMap    = this._gfv_tranCallback || {};
	var callback  = objMap[sSvcID];
	delete objMap[sSvcID];

	// 2026-12-02 : 로그인 세션 없음 (서버 LoginCheckInterceptor 오류코드 -900)
	//              화면 콜백은 호출하지 않고 안내 메시지 후 로그인 화면으로 이동
	if (nErrCd == this._gfv_SESSION_ERR_CD)
	{
		this._gfn_sessionExpired(sErrMsg);
		return;
	}

	// 2026-11-29 : 기술 오류 문구(ORA-, HTTP 등)는 사용자용 공통 메시지로 변환 (원문은 trace)
	if (nErrCd < 0) sErrMsg = this._gfn_mapTranError(sSvcID, nErrCd, sErrMsg);

	if (typeof callback == "function")
	{
		callback.call(this, sSvcID, nErrCd, sErrMsg);
		return;
	}

	var fnCallback = this[callback || "_gfn_callback"];
	if (typeof fnCallback == "function")
	{
		fnCallback.call(this, sSvcID, nErrCd, sErrMsg);
	}
};

/**
 * 로그인 세션 없음 오류코드 (서버 erp.core.web.LoginCheckInterceptor.SESSION_ERR_CD 와 같은 값)
 */
pForm._gfv_SESSION_ERR_CD = -900;

/**
 * @description     로그인 세션 없음 처리 (내부)
 *                  - 서버 재시작 · 세션 만료 후 요청 시 LoginCheckInterceptor 가 오류코드 -900 으로 응답
 *                  - 안내 메시지(서버 JM-ERR-10000 : 로그인 세션이 존재하지 않습니다. 다시 로그인해 주세요.) 1회만 표시
 *                    (홈 화면처럼 여러 요청이 한꺼번에 실패해도 메시지는 한 번)
 *                  - [예] 클릭 : 열린 팝업(요청한 화면 기준 팝업 → 팝업을 연 팝업 순) 닫기 → 로그인 화면 (Form_Top.fn_logout)
 * @param           {sErrMsg : String} 서버 안내 메시지
 * @since           2026-12-02
 */
pForm._gfn_sessionExpired = function(sErrMsg)
{
	var objApp = nexacro.getApplication();

	// 이미 안내 중이면 무시 (중복 메시지 방지)
	if (objApp._gfv_sessionExpired) return;
	objApp._gfv_sessionExpired = true;

	var sMsg = this.gfn_isNull(sErrMsg) ? "로그인 세션이 존재하지 않습니다. 다시 로그인해 주세요." : sErrMsg;   // 서버 메시지가 없을 때 기본 문구

	this.gfn_msgBoxText("E", sMsg, function()
	{
		this._gfn_goLogin();
	}, "Y");
};

/**
 * @description     로그인 화면으로 이동 (내부, _gfn_sessionExpired 메시지 [예] 클릭 후)
 *                  - 요청한 화면이 팝업이면 팝업부터 차례로 닫음 (opener 를 따라 업무 화면까지)
 *                  - 업무 탭 · 사용자정보 초기화 후 로그인 화면 표시 (Form_Top.fn_logout)
 * @since           2026-12-02
 */
pForm._gfn_goLogin = function()
{
	var objApp = nexacro.getApplication();
	var objTop = null;

	try { objTop = objApp.mainframe.VFrameSetMain.VFrameSetWork.TopFrame.form; } catch (e) {}

	// 1) 팝업 닫기 : 팝업 폼은 opener(연 화면)가 있음, 업무 탭 · 프레임 화면은 opener 없음
	var objForm = this;
	for (var i = 0; i < 10 && objForm; i++)
	{
		var objOpener = objForm.opener;
		if (!objOpener) break;

		try { objForm.close(); } catch (e) {}
		objForm = objOpener;
	}

	// 2) 로그인 화면 (팝업이 닫힌 뒤 처리)
	setTimeout(function()
	{
		try
		{
			if (objTop && objTop.fn_logout) objTop.fn_logout();
		}
		catch (e)
		{
			trace("[세션 만료] 로그인 화면 이동 오류 : " + e.message);
		}

		objApp._gfv_sessionExpired = false;
	}, 0);
};

/**
 * @description     트랜잭션 오류 메시지 변환 (내부)
 *                  - DB 연결   (TNS · ORA-12xxx/17002 · JDBC 연결 실패) → NM-ERR-10010
 *                    (중복키 ORA-00001 등 일반 DB 오류는 원문 유지 : 2026-11-29 COM10010M 작업 중 수정)
 *                  - 시간 초과 (timeout · timed out)              → NM-ERR-10020
 *                  - 통신 오류 (빈 메시지 · HTTP · 404/50x · 연결) → NM-ERR-10000
 *                  - 그 외(업무 메시지 등)는 원문 그대로
 *                  - 메시지번호가 gds_message 에 없으면 원문 그대로 (메시지 등록 전에도 동작)
 * @param           {sSvcID  : String} 서비스ID
 * @param           {nErrCd  : Number} 오류코드
 * @param           {sErrMsg : String} 오류메시지 원문
 * @return          {String} 화면에 표시할 오류메시지
 * @since           2026-11-29
 */
pForm._gfn_mapTranError = function(sSvcID, nErrCd, sErrMsg)
{
	var sOrg = (sErrMsg == null) ? "" : String(sErrMsg);
	var sNum = "";

	if      (/TNS[:\-]|ORA-(12\d{3}|17002|01017|28000)|Could not get JDBC Connection|CannotGetJdbcConnection|Connection\s*pool/i.test(sOrg)) sNum = "NM-ERR-10010";   // 데이터베이스에 연결할 수 없습니다
	else if (/time\s*out|timed\s*out/i.test(sOrg))                                                                  sNum = "NM-ERR-10020";   // 응답 시간 초과
	else if (sOrg == "" || /HTTP|\b(404|500|502|503|504)\b|FAIL|CONNECT|network|communication/i.test(sOrg))       sNum = "NM-ERR-10000";   // 서버 통신 오류

	if (sNum == "") return sOrg;

	// 공통 메시지에 등록된 번호만 변환
	var gdsMessage = nexacro.getApplication().gds_message;
	if (!gdsMessage || gdsMessage.findRow("MESSAGE_NUM", sNum) < 0) return sOrg;

	trace("[트랜잭션 오류] " + sSvcID + " (" + nErrCd + ") " + sOrg);

	return this._gfn_selMessage(sNum);
};

/**
 * @description     서버 처리 중 상단 B 로고 표시 (내부)
 *                  - 진행 중인 요청 수를 Application 에 세어, 첫 요청 시작 시 처리중 이미지, 마지막 요청 종료 시 원래 로고
 *                  - 로그인 화면 등 상단 프레임이 없으면 건너뜀
 * @param           {nDelta : Number} 1 : 요청 시작, -1 : 요청 종료
 * @since           2026-11-29
 */
pForm._gfn_waitLogo = function(nDelta)
{
	var objApp = nexacro.getApplication();
	var nCnt   = Math.max(0, (objApp._gfv_waitCnt || 0) + nDelta);

	objApp._gfv_waitCnt = nCnt;

	// 첫 요청 시작 · 마지막 요청 종료 때만 이미지 변경 (진행 중 이미지 다시 그리지 않음)
	if (nDelta > 0 && nCnt != 1) return;
	if (nDelta < 0 && nCnt != 0) return;

	// 처리중 이미지 최소 표시 시간 (ms) : 응답이 빨라도 한 바퀴는 보이도록 (2026-11-29)
	// top_logo_wait.png : 36프레임 × 60ms = 2160ms (한 바퀴, 원래 로고 방향에서 끝남)
	var nMinTime = 2160;

	try
	{
		var objTop = objApp.mainframe.VFrameSetMain.VFrameSetWork.TopFrame.form;
		if (!objTop || !objTop.img_Brand) return;

		// 상단 로고 항상 회전 (Form_Top.fv_logoAlwaysSpin) 이면 이미지 전환 안 함
		if (objTop.fv_logoAlwaysSpin) return;

		if (nCnt > 0)
		{
			// 이전 요청의 복원 예약이 남아 있으면 취소 (처리중 이미지 유지)
			if (objApp._gfv_waitTimer) { clearTimeout(objApp._gfv_waitTimer); objApp._gfv_waitTimer = null; }

			objApp._gfv_waitStart = new Date().getTime();
			objTop.img_Brand.set_image("url('theme://bes_image/main/top_logo_wait.png')");
			return;
		}

		// 마지막 요청 종료 : 최소 표시 시간이 지난 뒤 원래 로고로 복원
		var nRemain = nMinTime - (new Date().getTime() - (objApp._gfv_waitStart || 0));

		var fnRestore = function()
		{
			objApp._gfv_waitTimer = null;
			if ((objApp._gfv_waitCnt || 0) > 0) return;   // 그 사이 새 요청 시작
			objTop.img_Brand.set_image("url('theme://bes_image/main/top_logo.png')");
		};

		if (nRemain > 0) objApp._gfv_waitTimer = setTimeout(fnRestore, nRemain);
		else             fnRestore();
	}
	catch (e) {}
};

pForm._gfn_callback = function(sServiceID, nErrorCode, sErrorMessage)
{
	if(nErrorCode < 0) {
		this.gfn_msgBox("NM-ERR-10030", [sErrorMessage]);   // 처리 중 오류가 발생했습니다. {1}
		return;
	}
};

/**
 * @description     Dataset의 전체 건수를 Static에 표시하는 함수
 * @param           {objDs     : nexacro.NormalDataset} 대상 Dataset
 * @param           {objStatic : nexacro.Static}        건수 표시 Static
 * @example         this.gfn_setRowCount(this.ds_message, this.div_title.form.sta_titleCnt);
 */
pForm.gfn_setRowCount = function(objDs, objStatic)
{
    if (!objDs || !objStatic) return;

    objStatic.set_text("| " + objDs.rowcount + "건");
};