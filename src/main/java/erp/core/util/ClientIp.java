package erp.core.util;

import jakarta.servlet.http.HttpServletRequest;

/**
* =====================================================================================
* @packageName    		: erp.core.util
* @fileName       		: ClientIp.java
* @author         		: Built1
* @date           		: 2026.11.30
* @description    		: 접속 IP 조회 (로그 · 로그인 토큰의 CLIENT_IP)
*                         - nginx 를 거친 요청은 request.getRemoteAddr() 가 nginx 주소(127.0.0.1 · ::1)이므로
*                           nginx 가 보내는 X-Real-IP · X-Forwarded-For(bes_locations.conf) 에서 실제 접속 IP 를 읽음
*                         - 헤더는 같은 PC 의 nginx(루프백 주소)에서 온 요청일 때만 사용
*                           (외부에서 헤더를 꾸며 보내 IP 를 속이는 것 방지)
*                         - IPv6 루프백(0:0:0:0:0:0:0:1, ::1) 은 127.0.0.1 로 통일
* =====================================================================================
* 수정일자         		수정자             수정내용
* -------------------------------------------------------------------------------------
* 2026.11.30        	Built1             최초 생성 (로그정보조회 접속IP 가 127.0.0.1 · 0:0:0:0:0:0:0:1 로 섞여 나오던 문제)
*/
public final class ClientIp {

    private ClientIp() {}

    private static final String LOOPBACK_V4 = "127.0.0.1";

    /**
     * 접속 IP : 루프백(nginx) 요청이면 X-Real-IP → X-Forwarded-For 첫 번째 → 접속 주소 순서
     */
    public static String get(HttpServletRequest request) {
        if (request == null) return null;

        String sRemote = normalize(request.getRemoteAddr());

        // 같은 PC 의 nginx 를 거친 요청만 프록시 헤더 사용
        if (LOOPBACK_V4.equals(sRemote)) {
            String sRealIp = first(request.getHeader("X-Real-IP"));
            if (sRealIp != null) return normalize(sRealIp);

            String sForwarded = first(request.getHeader("X-Forwarded-For"));
            if (sForwarded != null) return normalize(sForwarded);
        }

        return sRemote;
    }

    // IPv6 루프백 → 127.0.0.1, 앞뒤 공백 제거
    private static String normalize(String ip) {
        if (ip == null) return null;

        String s = ip.trim();
        if ("0:0:0:0:0:0:0:1".equals(s) || "::1".equals(s) || "[::1]".equals(s)) return LOOPBACK_V4;
        return s;
    }

    // 헤더 값의 첫 번째 IP (X-Forwarded-For : "client, proxy1, proxy2"), 없거나 unknown 이면 null
    private static String first(String value) {
        if (value == null) return null;

        String s = value.split(",")[0].trim();
        return (s.isEmpty() || "unknown".equalsIgnoreCase(s)) ? null : s;
    }
}
