package erp.core.excel;

import com.nexacro.java.xeni.extend.XeniExcelDataStorageBase;
import com.nexacro.java.xeni.extend.XeniExcelDataStorageFactory;

/**
* =====================================================================================
* @packageName    		: erp.core.excel
* @fileName       		: BesExcelDataStorageFactory.java
* @author         		: Built1
* @date           		: 2026.12.02
* @description    		: 넥사크로 XENI 엑셀 파일 저장 확장 (엑셀 다운로드 후처리 : 머리글 틀 고정 · 컬럼 너비 자동)
*                         - 등록 : src/main/resources/META-INF/services/com.nexacro.java.xeni.extend.XeniExcelDataStorageFactory
*                           (XENI 가 java.util.ServiceLoader 로 읽음, 미등록 시 XENI 기본 저장 XeniExcelDataStorageDef)
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.12.02        	Built1             최초 생성
*/
public class BesExcelDataStorageFactory implements XeniExcelDataStorageFactory {

    @Override
    public XeniExcelDataStorageBase getExtendClass(String name) {
        return new BesExcelDataStorage();
    }
}
