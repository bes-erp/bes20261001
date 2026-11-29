var pForm 	= nexacro.Form.prototype;

/*
 ===============================================================================
 ==  libMessage 관련 공통 함수
 ==  라이브러리 내부에서 사용하는 함수는 제외
 ● this.gfn_함수명              	: 라이브러리 외부 함수에 대한 설명
 ● this._gfn_함수명             	: 라이브러리 내부 함수에 대한 설명
 ===============================================================================
 ● this.gfn_loadMessage         	: 공통 메시지를 로드하는 함수(로그인시 1회 사용)
 ● this.gfn_msgBox					: 메시지번호로 메시지 팝업(SYS90000P) 표시
 ● this.gfn_msgBoxText				: 메시지 문자열로 메시지 팝업(SYS90000P) 표시 (서버 오류 등)
 ● this.gfn_getMessage          	: (호환용) gfn_msgBox 와 동일하게 팝업 표시
 ===============================================================================
 ※ 2026-11-28 : alert/confirm → 메시지 팝업(SYS90000P) 으로 변경
   - 팝업은 비동기 : 결과는 반환값이 아닌 콜백으로 받음
   - 콜백 형식      : this.fn_msgCallback = function(sMessageNum, sReturn) { }  // sReturn : "Y" 예, "N" 아니오
   - 메시지 유형    : A 알림, C 확인, I 정보, W 경고, E 오류 (코드유형 MESSAGE_TYPE_CD)
   - 버튼           : C 확인 → [아니오][예], 그 외 → [예]  (sButtonType "Y" / "YN" 으로 변경 가능)
*/

// 메시지 팝업 화면 및 크기
pForm._gfv_msgPopupUrl    = "sys::SYS90000P.xfdl";
pForm._gfv_msgPopupWidth  = 420;
pForm._gfv_msgPopupHeight = 220;

/**
 * @description     공통 메시지를 로드하는 함수(로그인시 1회 사용)
 */
pForm.gfn_loadMessage = function()
{
    // 메시지 조회 : 임시 Dataset
    var gdsMessage = nexacro.getApplication().gds_message;
 
    if (!gdsMessage)
    {
        trace("[메시지] gds_message가 정의되지 않았습니다.");
        return;
    }
 
    gdsMessage.clearData();
 
    // 트랜잭션 실행
    var sSvcID          = "selectMessageList";                                  // 서비스ID
    var sSvcURL         = "svcUrl::msg/MSG10000M/selectMessageList.do";         // 서비스URL
    var sInDatasets     = "";                                                   // 인풋데이터셋
    var sOutDatasets    = "gds_message=outSelectMessageList";                   // 아웃풋데이터셋
    var sArgument       = "";                                                   // 매개변수
    var sCallbackFunc   = "_gfn_messageCallback";                               // 콜백함수
 
    this.gfn_transaction(sSvcID, sSvcURL, sInDatasets, sOutDatasets, sArgument, sCallbackFunc);
};
 
/**
 * @description     공통 메시지 조회 콜백 함수
 * @param           {sSvcID     : String    } 서비스 ID
 * @param           {nErrCd     : Number    } 오류 코드
 * @param           {sErrMsg    : String    } 오류 메시지
 */
pForm._gfn_messageCallback = function(sSvcID, nErrCd, sErrMsg)
{ 
    // 메시지 조회 서비스가 아니면 무시
    if (sSvcID != "selectMessageList")
    {
        return;
    }
	
	// 오류 확인
    if (nErrCd < 0)
    {
        trace("###########################################################");
        trace("[메시지] 조회 오류");
        trace("[오류코드] "   + nErrCd);
        trace("[오류메시지] " + sErrMsg);
        trace("###########################################################");

        // 2026-11-28 : 화면에 오류 처리 함수가 있으면 호출 (로그인 화면 : 서버 · DB 상태 팝업)
        if (typeof this.fn_onMessageLoadError == "function")
        {
            this.fn_onMessageLoadError(nErrCd, sErrMsg);
        }
        return;
    }
 
    var gdsMessage = nexacro.getApplication().gds_message; 
    trace("[메시지] " + gdsMessage.getRowCount() + "건 로드 완료");
};  
 
/**
 * @description     메시지번호로 메시지 팝업(SYS90000P) 표시
 * @param           {sMessageNum  : String          }   메시지번호  : NM-CNF-10000
 * @param           {arrArguments : Array | String  }   치환값      : ["사용자명"] → {1}, {2} ... 순서대로 치환
 * @param           {sCallback    : String | Function}  콜백함수    : "fn_msgCallback" (생략 가능)
 * @param           {sButtonType  : String          }   버튼옵션    : "Y" 예, "YN" 예·아니오 (생략 시 유형 기준)
 * @example         this.gfn_msgBox("NM-ALT-10010", ["사용자ID"]);
 *                  this.gfn_msgBox("NM-CNF-10000", null, "fn_msgCallback");
 *                  this.fn_msgCallback = function(sMessageNum, sReturn)
 *                  {
 *                      if (sMessageNum == "NM-CNF-10000" && sReturn == "Y") this.fn_delete();
 *                  };
 */
pForm.gfn_msgBox = function(sMessageNum, arrArguments, sCallback, sButtonType)
{
    var gdsMsg     = nexacro.getApplication().gds_message;
    var sMsgTypeCd = "A";

    // 메시지 문자열 (언어별 조회, 미등록·미생성 안내 포함, {n} 치환)
    var sMsgText = this._gfn_selMessage(sMessageNum, arrArguments);

    // 메시지 유형
    if (gdsMsg)
    {
        var nRow = gdsMsg.findRow("MESSAGE_NUM", sMessageNum);

        if (nRow >= 0 && !this.gfn_isNull(gdsMsg.getColumn(nRow, "MESSAGE_TYPE_CD")))
        {
            sMsgTypeCd = String(gdsMsg.getColumn(nRow, "MESSAGE_TYPE_CD")).toUpperCase();
        }
        else if (nRow < 0)
        {
            sMsgTypeCd = "E";      // 미등록 메시지번호는 오류로 표시
        }
    }

    this._gfn_openMsgPopup(sMessageNum, sMsgText, sMsgTypeCd, sCallback, sButtonType);
};

/**
 * @description     메시지 문자열로 메시지 팝업(SYS90000P) 표시 (서버 오류 메시지 등 메시지번호가 없는 경우)
 * @param           {sMsgTypeCd   : String          }   메시지유형  : A, C, I, W, E
 * @param           {sMsgText     : String          }   메시지 문자열
 * @param           {sCallback    : String | Function}  콜백함수 (생략 가능)
 * @param           {sButtonType  : String          }   버튼옵션    : "Y" / "YN" (생략 가능)
 * @example         this.gfn_msgBoxText("E", sErrMsg);
 */
pForm.gfn_msgBoxText = function(sMsgTypeCd, sMsgText, sCallback, sButtonType)
{
    this._gfn_openMsgPopup("", sMsgText, sMsgTypeCd, sCallback, sButtonType);
};

/**
 * @description     (호환용) 메시지번호로 메시지 팝업 표시 - 신규 개발은 gfn_msgBox 사용
 * @param           {sMessageNum: String            }   메시지번호
 * @param           {arrParam   : Array | String    }   치환값
 * @param           {sCallback  : String | Function }   콜백함수 (생략 가능)
 * @return          {Boolean} 항상 true (확인 결과는 콜백으로 받음)
 */
pForm.gfn_getMessage = function(sMessageNum, arrParam, sCallback)
{
    this.gfn_msgBox(sMessageNum, arrParam, sCallback);
    return true;
};

/**
 * @description     메시지 문장 줄바꿈 처리 (2026-11-28)
 *                  - 마침표(.) 뒤에 문장이 이어지면 마침표 다음에서 줄바꿈
 *                    예) "서버에 연결할 수 없습니다. 웹 서버 상태를 확인 바랍니다."
 *                        → "서버에 연결할 수 없습니다.\n웹 서버 상태를 확인 바랍니다."
 *                  - 마침표 바로 뒤에 공백이 있는 경우만 처리 (1.5, ORA-00923 등 숫자 · 코드는 그대로)
 *                  - 이미 줄바꿈된 문장 · 마지막 마침표는 그대로
 * @param           {sMsgText : String} 메시지
 * @return          {String}            줄바꿈 처리된 메시지
 */
pForm._gfn_msgLineBreak = function(sMsgText)
{
    if (this.gfn_isNull(sMsgText)) return "";

    // 마침표(.) · 물음표(?) · 느낌표(!) 뒤 공백 → 줄바꿈 (2026-11-28 ? ! 추가)
    return String(sMsgText).replace(/([.?!])[ \t]+(?=\S)/g, "$1\n");
};

/**
 * @description     메시지 팝업(SYS90000P) 열기
 * @param           {sMessageNum : String}              메시지번호 (없으면 "")
 * @param           {sMsgText    : String}              메시지 문자열
 * @param           {sMsgTypeCd  : String}              메시지유형 : A, C, I, W, E
 * @param           {sCallback   : String | Function}   콜백함수
 * @param           {sButtonType : String}              버튼옵션 : "Y" / "YN"
 */
pForm._gfn_openMsgPopup = function(sMessageNum, sMsgText, sMsgTypeCd, sCallback, sButtonType)
{
    var sPopupId = "popMsg_" + (new Date()).getTime() + "_" + Math.floor(Math.random() * 1000);

    // 콜백 정보 보관 (폼 단위)
    if (!this._gfv_msgCallbackMap)
    {
        this._gfv_msgCallbackMap = {};
    }
    this._gfv_msgCallbackMap[sPopupId] = { msgNum : sMessageNum, callback : sCallback };

    // 팝업이 열릴 부모 프레임
    var objParent = this.getOwnerFrame();
    if (!objParent)
    {
        objParent = nexacro.getApplication().mainframe;
    }

    // 팝업 매개변수
    var objArgs =
    {
        pMsgNum     : this.gfn_isNull(sMessageNum) ? "" : sMessageNum,
        pMsgText    : this._gfn_msgLineBreak(sMsgText),
        pMsgTypeCd  : this.gfn_isNull(sMsgTypeCd)  ? "A" : String(sMsgTypeCd).toUpperCase(),
        pButtonType : this.gfn_isNull(sButtonType) ? "" : sButtonType
    };

    var objCF = new ChildFrame();
    objCF.init(sPopupId, 0, 0, this._gfv_msgPopupWidth, this._gfv_msgPopupHeight, null, null, this._gfv_msgPopupUrl);
    objCF.set_openalign("center middle");
    objCF.set_showtitlebar(false);
    objCF.set_showstatusbar(false);
    objCF.set_resizable(false);
    objCF.set_dragmovetype("all");
    objCF.showModal(objParent, objArgs, this, "_gfn_msgBoxCallback");
};

/**
 * @description     메시지 팝업 콜백 → 화면에서 지정한 콜백함수 호출
 * @param           {sPopupId : String} 팝업 ID
 * @param           {sReturn  : String} "Y" 예, "N" 아니오
 */
pForm._gfn_msgBoxCallback = function(sPopupId, sReturn)
{
    var objMap  = this._gfv_msgCallbackMap || {};
    var objInfo = objMap[sPopupId];

    delete objMap[sPopupId];

    if (!objInfo || this.gfn_isNull(objInfo.callback))
    {
        return;
    }

    var sResult = this.gfn_isNull(sReturn) ? "N" : String(sReturn);

    // 함수 직접 전달
    if (typeof objInfo.callback == "function")
    {
        objInfo.callback.call(this, objInfo.msgNum, sResult);
        return;
    }

    // 함수명 전달
    var fnCallback = this[objInfo.callback];
    if (typeof fnCallback == "function")
    {
        fnCallback.call(this, objInfo.msgNum, sResult);
    }
    else
    {
        trace("[메시지] 콜백함수가 존재하지 않습니다 : " + objInfo.callback);
    }
};

/**
 * @description     메시지번호로 메시지 문자열 반환
 * @param           {sMessageNum: String            }   메시지번호  : NM-ALT-10000
 * @param           {arrParam   : Array | String    }   치환값      : ["사용자명"] → {1}, {2} ... 순서대로 치환
 * @return          {String} 메시지 문자열
 */
pForm._gfn_selMessage = function(sMessageNum, arrParam)
{
    var sMessage   = "";
    var gdsMessage = nexacro.getApplication().gds_message;

    // 공통 메시지 미생성
    if (!gdsMessage || gdsMessage.getRowCount() == 0)
    {
        sMessage = "메시지정보(gds_message)가 생성되지 않았습니다.";
        trace(sMessage);
        return sMessage;
    }

    // 메시지 조회
    var nRow = gdsMessage.findRow("MESSAGE_NUM", sMessageNum);

    if (nRow < 0)
    {
        sMessage = "[" + sMessageNum + "] 메시지가 존재하지 않습니다.";
        trace(sMessage);
        return sMessage;
    }

    // 언어별 컬럼 선택 (현재 언어 메시지가 없으면 한국어)
    sMessage = gdsMessage.getColumn(nRow, this._gfn_getMessageColumn());

    // 해당 언어 메시지가 비어 있으면 국어로 대체
    if (this.gfn_isNull(sMessage))
    {
        sMessage = gdsMessage.getColumn(nRow, "MESSAGE_TEXT_KO");
    }

    // 국어 메시지도 없으면 메시지번호 반환
    if (this.gfn_isNull(sMessage))
    {
        return "[" + sMessageNum + "]";
    }

    sMessage = String(sMessage);

    // {1}, {2} ... 치환
    if (arrParam != null && arrParam !== "")
    {
        if (!Array.isArray(arrParam))
        {
            arrParam = [arrParam];
        }

        for (var i = 0; i < arrParam.length; i++)
        {
            var sParam = (arrParam[i] == null) ? "" : String(arrParam[i]);
            sMessage = sMessage.split("{" + (i + 1) + "}").join(sParam);
        }
    }

    return sMessage;
};

/**
 * @description     현재 언어에 해당하는 메시지 컬럼명 반환
 * @return          {String} 컬럼명
 */
pForm._gfn_getMessageColumn = function()
{
    // 현재 언어 코드 (공통 LIB : libLang)
    var sGvLang = this.gfn_getCurrentLanguage();

    switch (sGvLang)
    {
        case "KO" : return "MESSAGE_TEXT_KO";
        case "EN" : return "MESSAGE_TEXT_EN";
        case "ZH" : return "MESSAGE_TEXT_ZH";
        case "JA" : return "MESSAGE_TEXT_JA";
        case "OT" : return "MESSAGE_TEXT_OT";
        default   : return "MESSAGE_TEXT_KO";
    }
};
