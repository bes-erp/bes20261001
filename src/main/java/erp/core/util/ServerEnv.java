package erp.core.util;

/**
* =====================================================================================
* @packageName    		: erp.core.util
* @fileName       		: ServerEnv.java
* @author         		: Built1
* @date           		: 2026.11.29
* @description    		: 실행 환경(local · dev · prod) 조회
*                         - 기준 : Tomcat 실행 옵션 -Dbes.env=local | dev | prod
*                           · 로컬(이클립스) : Servers → Tomcat → Open launch configuration → VM arguments
*                           · 개발 · 운영 서버 : Tomcat bin\setenv.bat (CATALINA_OPTS)
*                         - 값이 없거나 알 수 없는 값이면 prod (운영처럼 안전하게 동작)
*                         - 환경별 설정 파일 : config/env/app-{env}.properties, config/database/database-{env}.properties
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.11.29        	Built1             최초 생성
*/
public final class ServerEnv {

    private ServerEnv() {}

    // 실행 옵션 이름
    public static final String PROPERTY = "bes.env";

    public static final String LOCAL = "local";
    public static final String DEV   = "dev";
    public static final String PROD  = "prod";

    /**
     * 현재 실행 환경 : local, dev, prod (값이 없거나 알 수 없으면 prod)
     */
    public static String get() {
        String sEnv = System.getProperty(PROPERTY);
        sEnv = (sEnv == null) ? "" : sEnv.trim().toLowerCase();

        return (LOCAL.equals(sEnv) || DEV.equals(sEnv)) ? sEnv : PROD;
    }

    public static boolean isLocal() { return LOCAL.equals(get()); }
    public static boolean isDev()   { return DEV.equals(get()); }
    public static boolean isProd()  { return PROD.equals(get()); }
}
