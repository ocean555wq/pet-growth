package app.petgrowth.common;

import java.math.BigInteger;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.List;
import java.util.Locale;
import java.util.Map;

public final class Values {
    public static final ZoneId ZONE = ZoneId.of("Asia/Shanghai");
    private static final DateTimeFormatter DATE_TIME = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private Values() {}

    public static String text(Map<String, Object> data, String key, int min, int max) {
        String value = optional(data, key, max);
        if (value == null || value.codePointCount(0, value.length()) < min) {
            throw invalid(key);
        }
        return value;
    }

    public static String optional(Map<String, Object> data, String key, int max) {
        Object raw = data.get(key);
        if (raw == null) {
            return null;
        }
        if (!(raw instanceof String value)) {
            throw invalid(key);
        }
        value = value.strip();
        if (value.codePointCount(0, value.length()) > max) {
            throw invalid(key);
        }
        return value;
    }

    public static long id(Map<String, Object> data, String key) {
        Object value = data.get(key);
        if (!(value instanceof Integer || value instanceof Long || value instanceof BigInteger)
                && !(value instanceof String)) {
            throw invalid(key);
        }
        try {
            long id = Long.parseLong(value.toString());
            if (id > 0) {
                return id;
            }
        } catch (NumberFormatException ignored) {
            throw invalid(key);
        }
        throw invalid(key);
    }

    public static LocalDate date(Object raw, String key) {
        if (raw == null) {
            return null;
        }
        if (raw instanceof String s && s.matches("[1-9][0-9]{3}-[0-9]{2}-[0-9]{2}")) {
            try {
                return LocalDate.parse(s);
            } catch (DateTimeParseException ignored) {
                throw invalid(key);
            }
        }
        throw invalid(key);
    }

    public static String dateTime(Timestamp timestamp) {
        return timestamp == null ? null : DATE_TIME.format(timestamp.toLocalDateTime());
    }

    public static Timestamp now() {
        return Timestamp.valueOf(LocalDateTime.now(ZONE));
    }

    public static String displayName(String nickname, String account) {
        if (nickname != null && !nickname.isBlank()) {
            return nickname;
        }
        if (account == null || account.isBlank()) {
            return "用户";
        }
        if (account.matches("[0-9]{11}")) {
            return account.substring(0, 3) + "****" + account.substring(7);
        }
        int at = account.indexOf('@');
        return at > 0 ? account.substring(0, 1) + "***" + account.substring(at) : "用户";
    }

    public static Page page(Integer requestedPage, Integer requestedSize, String requestedSort,
                            String defaultSort, Map<String, String> columns) {
        int page = requestedPage == null ? 1 : requestedPage;
        int size = requestedSize == null ? 20 : Math.min(requestedSize, 100);
        if (page < 1 || size < 1) {
            throw invalid("page/size");
        }
        String[] sort = (requestedSort == null ? defaultSort : requestedSort).split(",", -1);
        if (sort.length != 2 || !columns.containsKey(sort[0])) {
            throw invalid("sort");
        }
        String direction = sort[1].toUpperCase(Locale.ROOT);
        if (!"ASC".equals(direction) && !"DESC".equals(direction)) {
            throw invalid("sort");
        }
        String order = columns.get(sort[0]) + " " + direction;
        if (!"id".equals(sort[0])) {
            order += ", " + columns.get("id") + " " + direction;
        }
        return new Page(page, size, (page - 1L) * size, order);
    }

    private static ApiException invalid(String field) {
        return Api.fail(400, 10005, "参数不合法：" + field);
    }

    public record Page(int page, int size, long offset, String orderBy) {
        public Map<String, Object> result(List<?> list, long total) {
            return Api.fields("list", list, "total", total, "page", page, "size", size);
        }
    }
}
