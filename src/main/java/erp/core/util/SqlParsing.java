package erp.core.util;


import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import com.p6spy.engine.spy.appender.MessageFormattingStrategy;

/**
 * =====================================================================================
 * @packageName         : erp.core.util
 * @fileName            : SqlParsing.java
 * @author              : Built1
 * @date                : 2026.11.11
 * @description         : p6spy SQL 및 PL/SQL 로그 포맷팅
 * =====================================================================================
 * 수정일자             수정자             수정내용
 * -------------------------------------------------------------------------------------
 * 2026.10.15           Built1             최초 생성
 * 2026.10.19           Built1             PL/SQL 프로시저 호출문 포맷팅 추가
 * 2026.10.21           Built1             문자열/주석 보호, SQL 포맷팅 안정화
 * 2026.11.11           Built1             서브쿼리(인라인뷰/스칼라/IN/EXISTS) 재귀 포맷팅,
 *                                         UNION/MINUS 등 집합연산자, WITH절 처리,
 *                                         select 직후 주석(쿼리ID) 줄 분리
 * 2026.11.16           Built1             PL/SQL 호출 포맷팅 개선
 *                                         ({ call } / begin ~ end; / 앞쪽 주석 / ? = call 지원,
 *                                          출력은 바로 실행 가능한 begin ~ end; 블록으로 통일,
 *                                          해석할 수 없는 블록은 원문 유지)
 * 2026.11.29           Built1             insert ~ values : 컬럼 · 값 한 줄씩 + 값 옆 컬럼명 주석,
 *                                         문장 앞 주석(쿼리ID) 첫 줄 분리 (insert / update / delete)
 * =====================================================================================
 */
public class SqlParsing implements MessageFormattingStrategy {

    private static final String INDENT_SELECT = "       ";
    private static final String INDENT_COMMA = "     , ";

    /** PL/SQL 호출문 들여쓰기 */
    private static final String PLSQL_BLOCK_INDENT = "    ";
    private static final String PLSQL_PARAM_FIRST  = "      ";
    private static final String PLSQL_PARAM_NEXT   = "    , ";

    /** 서브쿼리 자리표시자 (예: __SQ0__) */
    private static final String SUBQUERY_KEY_PREFIX = "__SQ";
    private static final String SUBQUERY_KEY_SUFFIX = "__";

    /** PL/SQL 블록 끝의 end; (뒤에 / 가 붙은 경우 포함) */
    // 문장 앞 블록 주석 (MyBatis 쿼리ID : /* LOG10000M.insertLog */ insert ...)
    private static final Pattern LEADING_COMMENT = Pattern.compile("(?s)^((?:/\\*.*?\\*/\\s*)+)");

    // insert into 테이블 ( 컬럼 ) values ( 값 )
    private static final Pattern INSERT_HEAD   = Pattern.compile("(?is)^insert\\s+(/\\*.*?\\*/\\s*)?into\\s+([^\\s(]+)\\s*\\(");
    private static final Pattern VALUES_HEAD   = Pattern.compile("(?is)^values\\s*\\(");

    private static final Pattern PLSQL_END = Pattern.compile("(?is)^(.*)\\bend\\b\\s*;?\\s*/?\\s*$");

    /**
     * 비밀번호 평문 로그 노출 방지
     * - 위치 지정 방식 : change_password_p('사용자ID', '비밀번호', ...) 의 두 번째 인자
     * - 이름 지정 방식 : p_password => '비밀번호'
     * - (?:[^']|'')*   : 비밀번호에 작은따옴표가 포함된 경우('' 이스케이프)도 처리
     * 비밀번호를 다루는 프로시저가 추가되면 같은 형식으로 추가
     */
    private static final Pattern[] MASK_PATTERNS = {
        Pattern.compile("(?i)(change_password_p\\s*\\(\\s*'(?:[^']|'')*'\\s*,\\s*)'(?:[^']|'')*'"),
        Pattern.compile("(?i)(p_password\\s*=>\\s*)'(?:[^']|'')*'")
    };

    @Override
    public String formatMessage(
            int connectionId,
            String now,
            long elapsed,
            String category,
            String prepared,
            String sql,
            String url) {

        if (sql == null || sql.trim().isEmpty()) {
            return "";
        }

        String maskedSql = maskSensitive(sql);
        String formattedSql = pretty(maskedSql);

        return "\n\n/* [ 쿼리실행시간 ] : " + elapsed + " ms */\n"
                + formattedSql.trim()
                + "\n";
    }

    /**
     * 민감정보(비밀번호) 마스킹
     */
    private String maskSensitive(String sql) {
        String result = sql;
        for (Pattern pattern : MASK_PATTERNS) {
            result = pattern.matcher(result).replaceAll("$1'********'");
        }
        return result;
    }

    /**
     * SQL 문자열을 포맷팅한다.
     * 1) 괄호 안의 서브쿼리는 자리표시자로 치환하고 재귀적으로 따로 포맷팅한다.
     * 2) UNION / MINUS 등 집합연산자 기준으로 나누어 각 문장을 포맷팅한다.
     * 3) 자리표시자 위치에 포맷팅된 서브쿼리를 들여쓰기하여 되돌려 넣는다.
     * 문자열 리터럴 및 주석 안의 키워드/콤마는 변경하지 않는다.
     */
    private String pretty(String sql) {
        String text = normalizeWhitespace(sql).trim();

        if (text.isEmpty()) {
            return text;
        }

        if (isPlsqlCall(text)) {
            return formatPlsqlCall(text);
        }

        List<String> subqueries = new ArrayList<>();
        text = extractSubqueries(text, subqueries);

        List<String> parts = splitSetOperators(text);
        StringBuilder out = new StringBuilder();
        for (int i = 0; i < parts.size(); i++) {
            if (i % 2 == 0) {
                out.append(formatStatement(parts.get(i)));
            } else {
                // 집합연산자 (union all, minus 등)
                out.append("\n ").append(parts.get(i)).append("\n");
            }
        }

        return restoreSubqueries(out.toString(), subqueries).trim();
    }

    /**
     * 서브쿼리가 제거된 단일 문장을 포맷팅한다.
     */
    private String formatStatement(String sql) {
        String text = sql.trim();

        if (text.isEmpty()) {
            return text;
        }

        // 문장 앞 블록 주석(쿼리ID)은 첫 줄로 분리하고 본문만 포맷팅
        Matcher lead = LEADING_COMMENT.matcher(text);
        if (lead.find()) {
            String comment = lead.group(1).trim();
            String body    = text.substring(lead.end()).trim();
            return body.isEmpty() ? comment : comment + "\n" + formatStatement(body);
        }

        String lower = text.toLowerCase(Locale.ROOT);

        // insert ... values : 컬럼 · 값을 한 줄씩, 값 옆에 컬럼명 주석
        if (lower.startsWith("insert ")) {
            String insert = formatInsertValues(text);
            if (insert != null) {
                return insert;
            }
        }

        // WITH절: CTE 정의부와 본문 select를 분리
        if (lower.startsWith("with ")) {
            int selectIdx = indexOfTopLevelWord(text, "select");
            if (selectIdx > 0) {
                String head = splitTopLevelCommas(text.substring(0, selectIdx).trim());
                return head + "\n" + formatStatement(text.substring(selectIdx));
            }
            return text;
        }

        text = formatKeywords(text, lower.startsWith("update "));
        text = splitTopLevelCommas(text);

        if (lower.startsWith("select ")) {
            text = text.replaceFirst("(?i)^select\\s+", "select\n" + INDENT_SELECT);
            // select 직후 블록 주석(MyBatis 쿼리ID, 힌트 등)은 별도 줄로 분리
            text = text.replaceFirst("(?s)^(select\\n" + INDENT_SELECT + "/\\*.*?\\*/)[ ]*",
                    "$1\n" + INDENT_SELECT);
            text = alignSelectAs(text);
            text = alignJoinCondition(text);
            text = alignWhereCondition(text);
        } else if (lower.startsWith("update ")) {
            text = text.replaceFirst("(?i)\\s+set\\s+", "\n   set ");
            text = alignUpdateSet(text);
            text = alignWhereCondition(text);
        } else if (lower.startsWith("delete")) {
            text = text.replaceFirst("(?i)^delete\\s+", "delete ");
            text = alignWhereCondition(text);
        } else if (lower.startsWith("insert ")) {
            text = text.replaceFirst("(?i)^insert\\s+into\\s+", "insert into ");
            text = text.replaceFirst("(?i)\\s+values\\s*\\(", "\nvalues (\n       ");
        }

        return text.replaceAll("(?i)where\\s+1\\s*=\\s*1", "where 1=1").trim();
    }

    /**
     * insert into 테이블 (컬럼, ...) values (값, ...) 를 한 줄씩 정렬한다.
     * 컬럼 수와 값 수가 같으면 값 오른쪽에 컬럼명을 주석으로 붙인다. 형식이 다르면 null.
     */
    private String formatInsertValues(String text) {
        Matcher head = INSERT_HEAD.matcher(text);
        if (!head.find()) return null;

        int colOpen  = head.end() - 1;
        int colClose = findCloseParen(text, colOpen);
        if (colClose < 0) return null;

        String rest = text.substring(colClose + 1).trim();
        Matcher values = VALUES_HEAD.matcher(rest);
        if (!values.find()) return null;

        int valOpen  = values.end() - 1;
        int valClose = findCloseParen(rest, valOpen);
        if (valClose < 0 || !rest.substring(valClose + 1).trim().replaceAll(";$", "").isEmpty()) return null;

        List<String> cols = splitParameters(text.substring(colOpen + 1, colClose));
        List<String> vals = splitParameters(rest.substring(valOpen + 1, valClose));
        boolean bPair = cols.size() == vals.size();

        int width = 0;
        for (String v : vals) {
            if (v.length() <= 40) width = Math.max(width, v.length());
        }

        // insert /* 쿼리ID */ 는 첫 줄, 테이블은 다음 줄
        String comment = head.group(1) == null ? "" : head.group(1).trim();
        StringBuilder out = comment.isEmpty()
                ? new StringBuilder("insert into ").append(head.group(2)).append("\n")
                : new StringBuilder("insert ").append(comment).append("\n  into ").append(head.group(2)).append("\n");
        for (int i = 0; i < cols.size(); i++) {
            out.append(i == 0 ? "     ( " : "     , ").append(cols.get(i)).append("\n");
        }
        out.append("     )\nvalues\n");
        for (int i = 0; i < vals.size(); i++) {
            String v = vals.get(i);
            out.append(i == 0 ? "     ( " : "     , ").append(v);
            if (bPair) {
                out.append(spaces(Math.max(1, width - v.length() + 1))).append("/* ").append(cols.get(i)).append(" */");
            }
            out.append("\n");
        }
        return out.append("     )").toString();
    }

    // =================================================================================
    // 서브쿼리 / 집합연산자 처리
    // =================================================================================

    /**
     * 괄호 안 내용이 select / with 로 시작하면 서브쿼리로 보고
     * 재귀 포맷팅한 결과를 목록에 담고 원문은 자리표시자로 바꾼다.
     * 함수 괄호 nvl( ... ) 등은 그대로 두되, 그 안의 서브쿼리는 찾아낸다.
     */
    private String extractSubqueries(String text, List<String> subqueries) {
        StringBuilder out = new StringBuilder();
        int i = 0;

        while (i < text.length()) {
            int end = skipLiteral(text, i);
            if (end > i) {
                out.append(text, i, end);
                i = end;
                continue;
            }

            char ch = text.charAt(i);
            if (ch == '(') {
                int close = findCloseParen(text, i);
                if (close > i) {
                    String inner = text.substring(i + 1, close).trim();
                    if (isQuery(inner)) {
                        String key = SUBQUERY_KEY_PREFIX + subqueries.size() + SUBQUERY_KEY_SUFFIX;
                        subqueries.add(pretty(inner));
                        out.append('(').append(key).append(')');
                        i = close + 1;
                        continue;
                    }
                }
            }

            out.append(ch);
            i++;
        }
        return out.toString();
    }

    private boolean isQuery(String text) {
        return text.matches("(?is)^(select|with)\\b.*");
    }

    /**
     * 자리표시자를 포맷팅된 서브쿼리로 되돌린다.
     * 여는 괄호 다음 열을 기준으로 서브쿼리 전체를 들여쓰기하고,
     * 닫는 괄호는 여는 괄호와 같은 열에 맞춘다.
     */
    private String restoreSubqueries(String text, List<String> subqueries) {
        for (int n = 0; n < subqueries.size(); n++) {
            String key = SUBQUERY_KEY_PREFIX + n + SUBQUERY_KEY_SUFFIX;
            int idx = text.indexOf(key);
            if (idx < 0) {
                continue;
            }

            int lineStart = text.lastIndexOf('\n', idx) + 1;
            int col = idx - lineStart;
            String pad = spaces(col);
            String closePad = spaces(Math.max(0, col - 1));

            StringBuilder block = new StringBuilder("\n");
            for (String line : subqueries.get(n).split("\n", -1)) {
                block.append(pad).append(line).append("\n");
            }
            block.append(closePad);

            text = text.substring(0, idx) + block + text.substring(idx + key.length());
        }
        return text;
    }

    /**
     * 최상위(괄호 깊이 0) 집합연산자 기준으로 문장을 나눈다.
     * 반환 목록: [문장, 연산자, 문장, 연산자, 문장 ...]
     */
    private List<String> splitSetOperators(String text) {
        List<String> parts = new ArrayList<>();
        int depth = 0;
        int last = 0;
        int i = 0;

        while (i < text.length()) {
            int end = skipLiteral(text, i);
            if (end > i) {
                i = end;
                continue;
            }

            char ch = text.charAt(i);
            if (ch == '(') {
                depth++;
                i++;
                continue;
            }
            if (ch == ')') {
                depth = Math.max(0, depth - 1);
                i++;
                continue;
            }

            if (Character.isLetter(ch) || ch == '_') {
                int start = i;
                i = readWordEnd(text, i);
                String upper = text.substring(start, i).toUpperCase(Locale.ROOT);

                if (depth == 0 && ("UNION".equals(upper) || "INTERSECT".equals(upper)
                        || "MINUS".equals(upper) || "EXCEPT".equals(upper))) {
                    int opEnd = i;
                    if ("UNION".equals(upper)) {
                        int j = skipWhitespace(text, i);
                        int k = readWordEnd(text, j);
                        if ("ALL".equalsIgnoreCase(text.substring(j, k))) {
                            opEnd = k;
                        }
                    }
                    parts.add(text.substring(last, start).trim());
                    parts.add(text.substring(start, opEnd).replaceAll("\\s+", " "));
                    last = opEnd;
                    i = opEnd;
                }
                continue;
            }
            i++;
        }

        parts.add(text.substring(last).trim());
        return parts;
    }

    /**
     * 최상위(괄호 깊이 0)에서 주어진 단어의 시작 위치를 찾는다. 없으면 -1.
     */
    private int indexOfTopLevelWord(String text, String word) {
        int depth = 0;
        int i = 0;

        while (i < text.length()) {
            int end = skipLiteral(text, i);
            if (end > i) {
                i = end;
                continue;
            }

            char ch = text.charAt(i);
            if (ch == '(') {
                depth++;
            } else if (ch == ')') {
                depth = Math.max(0, depth - 1);
            } else if (Character.isLetter(ch) || ch == '_') {
                int start = i;
                i = readWordEnd(text, i);
                if (depth == 0 && word.equalsIgnoreCase(text.substring(start, i))) {
                    return start;
                }
                continue;
            }
            i++;
        }
        return -1;
    }

    /**
     * i 위치가 문자열/따옴표 식별자/주석의 시작이면 그 끝(다음 위치)을 반환한다.
     * 아니면 -1.
     */
    private int skipLiteral(String text, int i) {
        char ch = text.charAt(i);
        char next = i + 1 < text.length() ? text.charAt(i + 1) : '\0';

        if (ch == '-' && next == '-') {
            int nl = text.indexOf('\n', i);
            return nl < 0 ? text.length() : nl + 1;
        }
        if (ch == '/' && next == '*') {
            int close = text.indexOf("*/", i + 2);
            return close < 0 ? text.length() : close + 2;
        }
        if (ch == '\'' || ch == '"') {
            int j = i + 1;
            while (j < text.length()) {
                if (text.charAt(j) == ch) {
                    if (j + 1 < text.length() && text.charAt(j + 1) == ch) {
                        j += 2;
                        continue;
                    }
                    return j + 1;
                }
                j++;
            }
            return text.length();
        }
        return -1;
    }

    /**
     * 문자열/주석을 고려하여 짝이 맞는 닫는 괄호 위치를 찾는다. 없으면 -1.
     */
    private int findCloseParen(String text, int openIdx) {
        int depth = 0;
        int i = openIdx;

        while (i < text.length()) {
            int end = skipLiteral(text, i);
            if (end > i) {
                i = end;
                continue;
            }

            char ch = text.charAt(i);
            if (ch == '(') {
                depth++;
            } else if (ch == ')' && --depth == 0) {
                return i;
            }
            i++;
        }
        return -1;
    }

    private int readWordEnd(String text, int start) {
        int i = start;
        while (i < text.length()
                && (Character.isLetterOrDigit(text.charAt(i))
                || text.charAt(i) == '_'
                || text.charAt(i) == '$'
                || text.charAt(i) == '#')) {
            i++;
        }
        return i;
    }

    private String spaces(int count) {
        StringBuilder sb = new StringBuilder(count);
        for (int i = 0; i < count; i++) {
            sb.append(' ');
        }
        return sb.toString();
    }

    // =================================================================================
    // 기존 포맷팅 로직
    // =================================================================================

    /**
     * SQL 문자열/주석 영역을 보존하면서 일반 공백만 정리한다.
     */
    private String normalizeWhitespace(String sql) {
        StringBuilder out = new StringBuilder();
        boolean inString = false;
        boolean inQuotedIdentifier = false;
        boolean inLineComment = false;
        boolean inBlockComment = false;
        boolean pendingSpace = false;

        for (int i = 0; i < sql.length(); i++) {
            char ch = sql.charAt(i);
            char next = i + 1 < sql.length() ? sql.charAt(i + 1) : '\0';

            if (inLineComment) {
                out.append(ch);
                if (ch == '\n' || ch == '\r') {
                    inLineComment = false;
                }
                continue;
            }
            if (inBlockComment) {
                out.append(ch);
                if (ch == '*' && next == '/') {
                    out.append(next);
                    i++;
                    inBlockComment = false;
                }
                continue;
            }
            if (inString) {
                out.append(ch);
                if (ch == '\'' && next == '\'') {
                    out.append(next);
                    i++;
                } else if (ch == '\'') {
                    inString = false;
                }
                continue;
            }
            if (inQuotedIdentifier) {
                out.append(ch);
                if (ch == '"' && next == '"') {
                    out.append(next);
                    i++;
                } else if (ch == '"') {
                    inQuotedIdentifier = false;
                }
                continue;
            }

            if (ch == '-' && next == '-') {
                if (pendingSpace && out.length() > 0) out.append(' ');
                pendingSpace = false;
                out.append(ch).append(next);
                i++;
                inLineComment = true;
            } else if (ch == '/' && next == '*') {
                if (pendingSpace && out.length() > 0) out.append(' ');
                pendingSpace = false;
                out.append(ch).append(next);
                i++;
                inBlockComment = true;
            } else if (ch == '\'') {
                if (pendingSpace && out.length() > 0) out.append(' ');
                pendingSpace = false;
                out.append(ch);
                inString = true;
            } else if (ch == '"') {
                if (pendingSpace && out.length() > 0) out.append(' ');
                pendingSpace = false;
                out.append(ch);
                inQuotedIdentifier = true;
            } else if (Character.isWhitespace(ch)) {
                pendingSpace = true;
            } else {
                if (pendingSpace && out.length() > 0
                        && out.charAt(out.length() - 1) != '\n') {
                    out.append(' ');
                }
                pendingSpace = false;
                out.append(ch);
            }
        }
        return out.toString();
    }

    /**
     * SQL 키워드 앞에 개행을 넣는다.
     * 문자열과 주석 내부는 건드리지 않는다.
     */
    private String formatKeywords(String sql, boolean update) {
        StringBuilder out = new StringBuilder();
        boolean inString = false;
        boolean inQuotedIdentifier = false;
        boolean inLineComment = false;
        boolean inBlockComment = false;
        int depth = 0;

        // between 조건의 and 구분 여부
        boolean betweenPending = false;

        for (int i = 0; i < sql.length();) {
            char ch = sql.charAt(i);
            char next = i + 1 < sql.length() ? sql.charAt(i + 1) : '\0';

            if (inLineComment) {
                out.append(ch);
                i++;
                if (ch == '\n' || ch == '\r') {
                    inLineComment = false;
                }
                continue;
            }

            if (inBlockComment) {
                out.append(ch);
                i++;
                if (ch == '*' && next == '/') {
                    out.append(next);
                    i++;
                    inBlockComment = false;
                }
                continue;
            }

            if (inString) {
                out.append(ch);
                i++;
                if (ch == '\'' && next == '\'') {
                    out.append(next);
                    i++;
                } else if (ch == '\'') {
                    inString = false;
                }
                continue;
            }

            if (inQuotedIdentifier) {
                out.append(ch);
                i++;
                if (ch == '"' && next == '"') {
                    out.append(next);
                    i++;
                } else if (ch == '"') {
                    inQuotedIdentifier = false;
                }
                continue;
            }

            if (ch == '-' && next == '-') {
                out.append(ch).append(next);
                i += 2;
                inLineComment = true;
                continue;
            }

            if (ch == '/' && next == '*') {
                out.append(ch).append(next);
                i += 2;
                inBlockComment = true;
                continue;
            }

            if (ch == '\'') {
                out.append(ch);
                i++;
                inString = true;
                continue;
            }

            if (ch == '"') {
                out.append(ch);
                i++;
                inQuotedIdentifier = true;
                continue;
            }

            if (ch == '(') {
                depth++;
            }

            if (ch == ')') {
                depth = Math.max(0, depth - 1);
            }

            if (Character.isLetter(ch) || ch == '_') {
                int start = i;
                i = readWordEnd(sql, i);

                String word = sql.substring(start, i);
                String upper = word.toUpperCase(Locale.ROOT);
                String nextWord = peekNextWord(sql, i).toUpperCase(Locale.ROOT);

                String newline = null;

                // between 조건 확인
                if (depth == 0 && "BETWEEN".equals(upper)) {
                    betweenPending = true;
                }

                if (depth == 0) {
                    if ("FROM".equals(upper)) {
                        newline = "\n  ";
                    } else if ("LEFT".equals(upper) && "JOIN".equals(nextWord)) {
                        newline = "\n ";
                    } else if ("RIGHT".equals(upper) && "JOIN".equals(nextWord)) {
                        newline = "\n ";
                    } else if ("INNER".equals(upper) && "JOIN".equals(nextWord)) {
                        newline = "\n ";
                    } else if ("JOIN".equals(upper)) {
                        newline = "\n ";
                    } else if ("ON".equals(upper)) {
                        newline = "\n   ";
                    } else if ("WHERE".equals(upper)) {
                        newline = "\n ";
                    } else if ("AND".equals(upper)) {
                        if (betweenPending) {
                            // between 조건의 and는 줄바꿈하지 않음
                            newline = null;
                            betweenPending = false;
                        } else {
                            newline = "\n   ";
                        }
                    } else if ("OR".equals(upper)) {
                        newline = "\n    ";
                    } else if ("ORDER".equals(upper) && "BY".equals(nextWord)) {
                        newline = "\n ";
                    } else if ("GROUP".equals(upper) && "BY".equals(nextWord)) {
                        newline = "\n ";
                    } else if ("HAVING".equals(upper)) {
                        newline = "\n ";
                    } else if (update && "SET".equals(upper)) {
                        newline = "\n   ";
                    }
                }

                if (newline != null && out.length() > 0) {
                    trimTrailingSpaces(out);
                    out.append(newline).append(word);

                    // ORDER BY / GROUP BY의 BY 앞 공백을 유지한다.
                    if (("ORDER".equals(upper) || "GROUP".equals(upper))
                            && "BY".equals(nextWord)) {

                        i = skipWhitespace(sql, i);
                        int byStart = i;

                        while (i < sql.length()
                                && Character.isLetter(sql.charAt(i))) {
                            i++;
                        }

                        out.append(' ');
                        out.append(sql, byStart, i);
                    }
                } else {
                    out.append(word);
                }

                continue;
            }

            out.append(ch);
            i++;
        }

        return out.toString();
    }

    private String peekNextWord(String text, int start) {
        int i = skipWhitespace(text, start);
        int begin = i;
        while (i < text.length() && Character.isLetter(text.charAt(i))) i++;
        return text.substring(begin, i);
    }

    private int skipWhitespace(String text, int start) {
        int i = start;
        while (i < text.length() && Character.isWhitespace(text.charAt(i))) i++;
        return i;
    }

    private void trimTrailingSpaces(StringBuilder sb) {
        while (sb.length() > 0 && sb.charAt(sb.length() - 1) == ' ') {
            sb.setLength(sb.length() - 1);
        }
    }

    /**
     * 괄호 깊이가 0인 콤마만 개행 처리한다.
     * 문자열과 주석 안의 콤마는 보존한다.
     */
    private String splitTopLevelCommas(String sql) {
        StringBuilder out = new StringBuilder();
        boolean inString = false;
        boolean inQuotedIdentifier = false;
        boolean inLineComment = false;
        boolean inBlockComment = false;
        int depth = 0;

        for (int i = 0; i < sql.length(); i++) {
            char ch = sql.charAt(i);
            char next = i + 1 < sql.length() ? sql.charAt(i + 1) : '\0';

            if (inLineComment) {
                out.append(ch);
                if (ch == '\n' || ch == '\r') inLineComment = false;
                continue;
            }
            if (inBlockComment) {
                out.append(ch);
                if (ch == '*' && next == '/') {
                    out.append(next);
                    i++;
                    inBlockComment = false;
                }
                continue;
            }
            if (inString) {
                out.append(ch);
                if (ch == '\'' && next == '\'') {
                    out.append(next);
                    i++;
                } else if (ch == '\'') {
                    inString = false;
                }
                continue;
            }
            if (inQuotedIdentifier) {
                out.append(ch);
                if (ch == '"' && next == '"') {
                    out.append(next);
                    i++;
                } else if (ch == '"') {
                    inQuotedIdentifier = false;
                }
                continue;
            }
            if (ch == '-' && next == '-') {
                out.append(ch).append(next);
                i++;
                inLineComment = true;
                continue;
            }
            if (ch == '/' && next == '*') {
                out.append(ch).append(next);
                i++;
                inBlockComment = true;
                continue;
            }
            if (ch == '\'') {
                out.append(ch);
                inString = true;
            } else if (ch == '"') {
                out.append(ch);
                inQuotedIdentifier = true;
            } else if (ch == '(') {
                depth++;
                out.append(ch);
            } else if (ch == ')') {
                depth = Math.max(0, depth - 1);
                out.append(ch);
            } else if (ch == ',' && depth == 0) {
                trimTrailingSpaces(out);
                out.append("\n").append(INDENT_COMMA);
                while (i + 1 < sql.length() && Character.isWhitespace(sql.charAt(i + 1))) i++;
            } else {
                out.append(ch);
            }
        }
        return out.toString();
    }

    private String alignSelectAs(String sql) {
        String[] lines = sql.split("\n", -1);
        int maxLen = 0;

        for (String line : lines) {
            int idx = indexOfOutsideString(line, " as ");
            if (idx >= 0) {
                String expr = line.substring(0, idx).trim().replaceFirst("^,\\s*", "");
                maxLen = Math.max(maxLen, expr.length());
            }
        }

        StringBuilder out = new StringBuilder();
        for (String line : lines) {
            int idx = indexOfOutsideString(line, " as ");
            if (idx >= 0) {
                String left = line.substring(0, idx);
                String alias = line.substring(idx + 4).trim();
                String indent = left.replaceAll("^([^\\S\\r\\n]*).*", "$1");
                String expr = left.trim();
                String comma = "";
                if (expr.startsWith(",")) {
                    comma = ", ";
                    expr = expr.substring(1).trim();
                }
                out.append(indent).append(comma)
                        .append(String.format(Locale.ROOT, "%-" + maxLen + "s as %s", expr, alias));
            } else {
                out.append(line);
            }
            out.append("\n");
        }
        return out.toString().replaceFirst("\\n$", "");
    }

    private int indexOfOutsideString(String text, String target) {
        boolean inString = false;
        boolean inQuotedIdentifier = false;
        boolean inLineComment = false;
        boolean inBlockComment = false;

        for (int i = 0; i <= text.length() - target.length(); i++) {
            char ch = text.charAt(i);
            char next = i + 1 < text.length() ? text.charAt(i + 1) : '\0';

            if (!inString && !inQuotedIdentifier && !inLineComment && !inBlockComment
                    && text.regionMatches(true, i, target, 0, target.length())) {
                return i;
            }
            if (inLineComment) {
                if (ch == '\n' || ch == '\r') inLineComment = false;
                continue;
            }
            if (inBlockComment) {
                if (ch == '*' && next == '/') {
                    inBlockComment = false;
                    i++;
                }
                continue;
            }
            if (inString) {
                if (ch == '\'' && next == '\'') i++;
                else if (ch == '\'') inString = false;
            } else if (inQuotedIdentifier) {
                if (ch == '"' && next == '"') i++;
                else if (ch == '"') inQuotedIdentifier = false;
            } else if (ch == '-' && next == '-') {
                inLineComment = true;
                i++;
            } else if (ch == '/' && next == '*') {
                inBlockComment = true;
                i++;
            } else if (ch == '\'') {
                inString = true;
            } else if (ch == '"') {
                inQuotedIdentifier = true;
            }
        }
        return -1;
    }

    private String alignUpdateSet(String sql) {
        String[] lines = sql.split("\n", -1);
        int maxLen = 0;
        for (String line : lines) {
            String trim = line.trim().toLowerCase(Locale.ROOT);
            if (trim.startsWith("set ") || trim.startsWith(",")) {
                int idx = indexOfOutsideString(line, "=");
                if (idx > 0) {
                    String left = line.substring(0, idx)
                            .replaceFirst("(?i)^\\s*set\\s+", "")
                            .replaceFirst("^\\s*,\\s*", "").trim();
                    maxLen = Math.max(maxLen, left.length());
                }
            }
        }

        StringBuilder out = new StringBuilder();
        for (String line : lines) {
            String trim = line.trim().toLowerCase(Locale.ROOT);
            int idx = indexOfOutsideString(line, "=");
            if ((trim.startsWith("set ") || trim.startsWith(",")) && idx > 0) {
                String left = line.substring(0, idx)
                        .replaceFirst("(?i)^\\s*set\\s+", "")
                        .replaceFirst("^\\s*,\\s*", "").trim();
                String right = line.substring(idx + 1).trim();
                if (trim.startsWith("set ")) {
                    out.append(String.format(Locale.ROOT, "   set %-" + maxLen + "s = %s", left, right));
                } else {
                    out.append(String.format(Locale.ROOT, "     , %-" + maxLen + "s = %s", left, right));
                }
            } else {
                out.append(line);
            }
            out.append("\n");
        }
        return out.toString().replaceFirst("\\n$", "");
    }

    private String alignWhereCondition(String sql) {
        String[] lines = sql.split("\n", -1);
        int maxLen = 0;

        for (String line : lines) {
            String trim = line.trim().toLowerCase(Locale.ROOT);
            if (trim.startsWith("where ") || trim.startsWith("and ") || trim.startsWith("or ")) {
                String expr = trim.replaceFirst("^(where|and|or)\\s+", "");
                int idx = findOperatorOutsideString(expr);
                if (idx >= 0) maxLen = Math.max(maxLen, expr.substring(0, idx).trim().length());
            }
        }

        StringBuilder out = new StringBuilder();
        for (String line : lines) {
            String trim = line.trim();
            String lower = trim.toLowerCase(Locale.ROOT);
            String prefix;
            if (lower.startsWith("where ")) prefix = " where ";
            else if (lower.startsWith("and ")) prefix = "   and ";
            else if (lower.startsWith("or ")) prefix = "    or ";
            else {
                out.append(line).append("\n");
                continue;
            }

            String expr = trim.replaceFirst("(?i)^(where|and|or)\\s+", "");
            int idx = findOperatorOutsideString(expr);
            if (idx >= 0) {
                String op = operatorAt(expr, idx);
                String left = expr.substring(0, idx).trim();
                String right = expr.substring(idx + op.length()).trim();
                out.append(prefix).append(String.format(Locale.ROOT, "%-" + maxLen + "s %s %s", left, op, right));
            } else {
                out.append(line);
            }
            out.append("\n");
        }
        return out.toString().replaceFirst("\\n$", "");
    }

    private int findOperatorOutsideString(String text) {
        String[] operators = {"<=", ">=", "<>", "!=", "=", "<", ">"};
        boolean inString = false;
        boolean inQuotedIdentifier = false;
        for (int i = 0; i < text.length(); i++) {
            char ch = text.charAt(i);
            char next = i + 1 < text.length() ? text.charAt(i + 1) : '\0';
            if (inString) {
                if (ch == '\'' && next == '\'') i++;
                else if (ch == '\'') inString = false;
                continue;
            }
            if (inQuotedIdentifier) {
                if (ch == '"' && next == '"') i++;
                else if (ch == '"') inQuotedIdentifier = false;
                continue;
            }
            if (ch == '\'') {
                inString = true;
                continue;
            }
            if (ch == '"') {
                inQuotedIdentifier = true;
                continue;
            }
            for (String op : operators) {
                if (text.startsWith(op, i)) return i;
            }
        }
        return -1;
    }

    private String operatorAt(String text, int idx) {
        for (String op : new String[]{"<=", ">=", "<>", "!=", "=", "<", ">"}) {
            if (text.startsWith(op, idx)) return op;
        }
        return "=";
    }

    private String alignJoinCondition(String sql) {
        String[] lines = sql.split("\n", -1);
        int maxLen = 0;
        for (String line : lines) {
            String trim = line.trim();
            if (trim.toLowerCase(Locale.ROOT).startsWith("on ")) {
                String expr = trim.substring(3);
                int idx = findOperatorOutsideString(expr);
                if (idx > 0) maxLen = Math.max(maxLen, expr.substring(0, idx).trim().length());
            }
        }

        StringBuilder out = new StringBuilder();
        for (String line : lines) {
            String trim = line.trim();
            if (trim.toLowerCase(Locale.ROOT).startsWith("on ")) {
                String expr = trim.substring(3);
                int idx = findOperatorOutsideString(expr);
                if (idx > 0) {
                    String op = operatorAt(expr, idx);
                    String left = expr.substring(0, idx).trim();
                    String right = expr.substring(idx + op.length()).trim();
                    out.append("   on ").append(String.format(Locale.ROOT, "%-" + maxLen + "s %s %s", left, op, right));
                } else {
                    out.append(line);
                }
            } else {
                out.append(line);
            }
            out.append("\n");
        }
        return out.toString().replaceFirst("\\n$", "");
    }

    // =================================================================================
    // PL/SQL 호출문 처리
    // =================================================================================

    /**
     * PL/SQL 호출문 여부 (앞쪽 주석은 건너뛰고 판단)
     * begin ~ end; / declare ~ / { call ... } / { ? = call ... } / call ...
     */
    private boolean isPlsqlCall(String text) {
        List<String> ignore = new ArrayList<>();
        String rest = text.substring(collectComments(text, 0, ignore)).trim();
        String lower = rest.toLowerCase(Locale.ROOT);

        return lower.matches("(?s)^(begin|declare|call)\\b.*") || lower.startsWith("{");
    }

    /**
     * PL/SQL 호출문을 매개변수 단위로 정렬하고,
     * SQL Developer 등에 바로 붙여 실행할 수 있도록 begin ~ end; 블록으로 통일해 출력한다.
     * 해석 형식
     *   - { call 패키지.프로시저(인자, ...) }      → begin 패키지.프로시저(...); end;
     *   - { ? = call 패키지.함수(인자, ...) }      → begin ? := 패키지.함수(...); end;
     *   - begin [주석] [{ call }] 패키지.프로시저(인자, ...); end;
     *   - 앞쪽 주석(쿼리ID 등)은 begin 다음 줄에 표시
     * declare 블록, 여러 문장이 들어 있는 블록 등 해석할 수 없는 형식은
     * 잘못 바꿔 보여주지 않도록 공백만 정리된 원문을 그대로 반환한다.
     */
    private String formatPlsqlCall(String sql) {
        String text = sql.trim();
        List<String> comments = new ArrayList<>();

        // 1. 앞쪽 주석 분리
        String rest = text.substring(collectComments(text, 0, comments)).trim();
        String lower = rest.toLowerCase(Locale.ROOT);

        if (lower.matches("(?s)^declare\\b.*")) {
            return text;
        }

        // 2. begin ~ end; 블록이면 껍데기를 벗기고 안쪽 문장만 해석
        if (lower.matches("(?s)^begin\\b.*")) {
            Matcher m = PLSQL_END.matcher(rest.substring(5));
            if (!m.matches()) {
                return text;
            }
            rest = m.group(1).trim();
            rest = rest.substring(collectComments(rest, 0, comments)).trim();
        }

        // 3. 호출문 해석
        PlsqlCall call = parseCall(rest);
        if (call == null) {
            return text;
        }

        // 4. 출력 : 항상 실행 가능한 begin ~ end; 블록으로 표시
        String base = PLSQL_BLOCK_INDENT;
        StringBuilder out = new StringBuilder("begin\n");

        for (String comment : comments) {
            out.append(base).append(comment).append("\n");
        }

        out.append(base);
        if (call.returnBind) {
            out.append("? := ");
        }
        out.append(call.name);

        if (call.params == null) {
            // 괄호 없는 호출
        } else if (call.params.isEmpty()) {
            out.append("()");
        } else {
            out.append("(\n");

            int maxLen = 0;
            for (String param : call.params) {
                int idx = namedArrowIndex(param);
                if (idx > 0) {
                    maxLen = Math.max(maxLen, param.substring(0, idx).trim().length());
                }
            }

            for (int i = 0; i < call.params.size(); i++) {
                String param = call.params.get(i);
                out.append(base).append(i == 0 ? PLSQL_PARAM_FIRST : PLSQL_PARAM_NEXT);

                int idx = namedArrowIndex(param);
                if (idx > 0) {
                    String name = param.substring(0, idx).trim();
                    String value = param.substring(idx + 2).trim();
                    out.append(String.format(Locale.ROOT, "%-" + maxLen + "s => %s", name, value));
                } else {
                    out.append(param);
                }
                out.append("\n");
            }
            out.append(base).append(")");
        }

        out.append(";\nend;");
        return out.toString();
    }

    /** 해석된 PL/SQL 호출문 (escape · callKeyword 는 해석 결과 보관용 : 2026.11.30 미사용 경고 제외) */
    @SuppressWarnings("unused")
    private static final class PlsqlCall {
        boolean escape;        // { } 로 감싼 JDBC 호출 구문
        boolean returnBind;    // ? = call (함수 반환값)
        boolean callKeyword;   // call 키워드 사용
        String name;           // 패키지.프로시저
        List<String> params;   // 인자 목록 (괄호 없으면 null)
    }

    /**
     * 단일 호출문을 해석한다. 호출문이 아니거나 문장이 여러 개면 null.
     */
    private PlsqlCall parseCall(String body) {
        PlsqlCall call = new PlsqlCall();
        String text = stripTrailingSemicolons(body.trim());

        // { ... } JDBC 호출 구문
        if (text.startsWith("{")) {
            if (!text.endsWith("}")) {
                return null;
            }
            call.escape = true;
            text = text.substring(1, text.length() - 1).trim();
        }

        // ? = call 함수
        Matcher ret = Pattern.compile("^\\?\\s*=\\s*").matcher(text);
        if (ret.find()) {
            call.returnBind = true;
            text = text.substring(ret.end());
        }

        // call 키워드
        Matcher kw = Pattern.compile("(?i)^call\\s+").matcher(text);
        if (kw.find()) {
            call.callKeyword = true;
            text = text.substring(kw.end());
        }

        // 프로시저명 (스키마.패키지.프로시저)
        int i = 0;
        while (i < text.length()
                && (Character.isLetterOrDigit(text.charAt(i))
                || "_$#.".indexOf(text.charAt(i)) >= 0)) {
            i++;
        }
        if (i == 0) {
            return null;
        }
        call.name = text.substring(0, i);

        int open = skipWhitespace(text, i);
        if (open >= text.length()) {
            call.params = null;
            return call;
        }
        if (text.charAt(open) != '(') {
            return null;
        }

        int close = findCloseParen(text, open);
        if (close < 0) {
            return null;
        }

        // 닫는 괄호 뒤에 다른 문장이 있으면 해석하지 않음
        if (!stripTrailingSemicolons(text.substring(close + 1).trim()).isEmpty()) {
            return null;
        }

        String paramText = text.substring(open + 1, close).trim();
        call.params = paramText.isEmpty() ? new ArrayList<>() : splitParameters(paramText);
        return call;
    }

    /**
     * start 위치부터 이어지는 주석을 모두 모으고, 주석이 끝난 위치를 반환한다.
     */
    private int collectComments(String text, int start, List<String> comments) {
        int i = skipWhitespace(text, start);

        while (i < text.length()) {
            char ch = text.charAt(i);
            char next = i + 1 < text.length() ? text.charAt(i + 1) : '\0';

            if ((ch == '/' && next == '*') || (ch == '-' && next == '-')) {
                int end = skipLiteral(text, i);
                comments.add(text.substring(i, end).trim());
                i = skipWhitespace(text, end);
            } else {
                break;
            }
        }
        return i;
    }

    private String stripTrailingSemicolons(String text) {
        String result = text.trim();
        while (result.endsWith(";")) {
            result = result.substring(0, result.length() - 1).trim();
        }
        return result;
    }

    /**
     * 이름 지정 방식(p_name => 값)의 => 위치. 문자열 안의 => 는 제외. 없으면 -1.
     */
    private int namedArrowIndex(String param) {
        int i = 0;
        while (i < param.length() - 1) {
            int end = skipLiteral(param, i);
            if (end > i) {
                i = end;
                continue;
            }
            if (param.charAt(i) == '=' && param.charAt(i + 1) == '>') {
                return i;
            }
            i++;
        }
        return -1;
    }

    /**
     * 최상위 콤마 기준으로 인자를 나눈다.
     * 문자열, 주석, 함수 괄호 안의 콤마는 분리 기준으로 사용하지 않는다.
     */
    private List<String> splitParameters(String text) {
        List<String> params = new ArrayList<>();
        int depth = 0;
        int last = 0;
        int i = 0;

        while (i < text.length()) {
            int end = skipLiteral(text, i);
            if (end > i) {
                i = end;
                continue;
            }

            char ch = text.charAt(i);
            if (ch == '(') {
                depth++;
            } else if (ch == ')') {
                depth = Math.max(0, depth - 1);
            } else if (ch == ',' && depth == 0) {
                params.add(text.substring(last, i).trim());
                last = i + 1;
            }
            i++;
        }
        params.add(text.substring(last).trim());
        return params;
    }
}