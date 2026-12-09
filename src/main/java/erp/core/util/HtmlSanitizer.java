package erp.core.util;

import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 편집기(webapp/editor/besEditor.html) 내용 HTML 정리 : 허용한 태그 · 속성만 남김 (스크립트 · 외부 이미지 차단)
 * <pre>
 * - 허용 태그 : div · p · br · span · b · strong · i · em · u · s · ul · ol · li · img
 *               그 외 태그는 태그만 빼고 글자는 남김
 *               script · style · iframe · object · embed · svg · math · template · noscript · textarea · select · head 는 안 글자까지 삭제
 * - 허용 속성 : img 의 src · alt 만 (style · on* · class 등 모두 삭제)
 *               src 는 편집기 이미지 주소(../core/editor/image.do?f=yyyyMM/임의값.확장자)만, 아니면 img 삭제
 * - 태그 밖 글자에 남은 &lt; &gt; 는 &amp;lt; &amp;gt; 로 (태그가 깨져 다시 만들어지지 않게)
 * - 주석 · DOCTYPE · CDATA 삭제
 * - 태그로 시작하지 않는 내용(예전 글자만 있는 내용)은 바꾸지 않음 (편집기가 표시할 때 줄바꿈 처리)
 *
 * 수정일자      수정자    수정내용
 * ----------  --------  ---------------------------------------------
 * 2026.12.09  Built1    최초 생성 (화면수정요청 COM13010M 요청내용, 공지사항 SYS14010M 내용)
 * </pre>
 */
public final class HtmlSanitizer {

    // 편집기 이미지 주소 (EditorController.uploadImage 가 돌려주는 주소와 같음)
    public static final Pattern IMAGE_SRC = Pattern.compile("^\\.\\./core/editor/image\\.do\\?f=\\d{6}/[0-9a-f]{32}\\.(png|jpg|jpeg|gif|webp|bmp)$");

    private static final Set<String> ALLOW_TAGS = Set.of("div", "p", "br", "span", "b", "strong", "i", "em", "u", "s", "ul", "ol", "li", "img");
    private static final Set<String> DROP_TAGS  = Set.of("script", "style", "iframe", "object", "embed", "svg", "math", "template", "noscript", "textarea", "select", "head", "title", "frame", "frameset", "applet", "base", "link", "meta");
    private static final Set<String> VOID_TAGS  = Set.of("br", "img");

    // 주석 · <! ... > · <? ... > 와 태그
    private static final Pattern TOKEN = Pattern.compile("<!--.*?-->|<![^>]*>|<\\?[^>]*>|<(/?)([a-zA-Z][a-zA-Z0-9]*)((?:[^>\"']|\"[^\"]*\"|'[^']*')*)>", Pattern.DOTALL);
    private static final Pattern ATTR  = Pattern.compile("([a-zA-Z_:][-a-zA-Z0-9_:.]*)\\s*(?:=\\s*(\"[^\"]*\"|'[^']*'|[^\\s\"'>]+))?");

    private static final Map<String, String> ENTITY = Map.of("&amp;", "&", "&quot;", "\"", "&#39;", "'", "&lt;", "<", "&gt;", ">");

    private HtmlSanitizer() {
    }

    /**
     * 편집기 HTML 정리
     * @param sHtml 편집기 내용
     * @return 정리한 내용 (null · 빈 값은 그대로, 태그로 시작하지 않으면 그대로)
     */
    public static String clean(String sHtml) {

        if (sHtml == null) return null;
        if (sHtml.trim().isEmpty() || !sHtml.trim().startsWith("<")) return sHtml;

        StringBuilder sb   = new StringBuilder(sHtml.length());
        Matcher       m    = TOKEN.matcher(sHtml);
        int           nPos = 0;
        String        sDrop = null;   // 안 글자까지 지우는 태그 이름 (닫는 태그를 만날 때까지)

        while (m.find()) {
            String sText = sHtml.substring(nPos, m.start());
            nPos = m.end();

            if (sDrop == null) sb.append(escapeText(sText));

            String sTag = m.group(2);
            if (sTag == null) continue;   // 주석 · DOCTYPE

            String  sName  = sTag.toLowerCase(Locale.ROOT);
            boolean bClose = "/".equals(m.group(1));

            if (sDrop != null) {
                if (bClose && sName.equals(sDrop)) sDrop = null;
                continue;
            }
            if (DROP_TAGS.contains(sName)) {
                if (!bClose && !m.group(3).trim().endsWith("/")) sDrop = sName;
                continue;
            }
            if (!ALLOW_TAGS.contains(sName)) continue;

            if (bClose) {
                if (!VOID_TAGS.contains(sName)) sb.append("</").append(sName).append('>');
                continue;
            }

            if ("img".equals(sName)) {
                String sImg = cleanImg(m.group(3));
                if (sImg != null) sb.append(sImg);
                continue;
            }
            sb.append('<').append(sName).append('>');
        }

        if (sDrop == null) sb.append(escapeText(sHtml.substring(nPos)));

        return sb.toString().trim();
    }

    // img : src(편집기 이미지 주소만) · alt
    private static String cleanImg(String sAttrs) {

        String  sSrc = null;
        String  sAlt = "";
        Matcher a    = ATTR.matcher(sAttrs == null ? "" : sAttrs);

        while (a.find()) {
            String sName  = a.group(1).toLowerCase(Locale.ROOT);
            String sValue = unquote(a.group(2));

            if ("src".equals(sName)) sSrc = sValue.trim();
            else if ("alt".equals(sName)) sAlt = sValue;
        }

        if (sSrc == null || !IMAGE_SRC.matcher(sSrc).matches()) return null;

        return "<img src=\"" + escapeAttr(sSrc) + "\" alt=\"" + escapeAttr(sAlt) + "\">";
    }

    private static String unquote(String s) {
        if (s == null) return "";
        String sValue = s;
        if (sValue.length() >= 2 && (sValue.charAt(0) == '"' || sValue.charAt(0) == '\'')) sValue = sValue.substring(1, sValue.length() - 1);
        for (Map.Entry<String, String> e : ENTITY.entrySet()) sValue = sValue.replace(e.getKey(), e.getValue());
        return sValue;
    }

    // 태그 밖 글자 : 남은 < > 만 바꿈 (&amp; 등 이미 바뀐 글자는 그대로)
    private static String escapeText(String s) {
        return s.replace("<", "&lt;").replace(">", "&gt;");
    }

    private static String escapeAttr(String s) {
        return s.replace("&", "&amp;").replace("\"", "&quot;").replace("<", "&lt;").replace(">", "&gt;");
    }
}
