package app.petgrowth.common;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;

import org.slf4j.MDC;
import org.springframework.http.ResponseEntity;

public final class Api {
    private Api() {}

    public static ResponseEntity<Map<String, Object>> ok(Object data) {
        return status(200, data);
    }

    public static ResponseEntity<Map<String, Object>> created(Object data) {
        return status(201, data);
    }

    public static ResponseEntity<Map<String, Object>> noContent() {
        return ResponseEntity.noContent().build();
    }

    public static ResponseEntity<Map<String, Object>> status(int status, Object data) {
        return ResponseEntity.status(status).body(fields(
                "code", 0, "message", "ok", "data", data, "traceId", traceId()));
    }

    public static ApiException fail(int status, int code, String message) {
        return new ApiException(status, code, message);
    }

    public static Map<String, Object> error(int code, String message) {
        return fields("code", code, "message", message, "data", null, "traceId", traceId());
    }

    public static Map<String, Object> fields(Object... pairs) {
        if (pairs.length % 2 != 0) {
            throw new IllegalArgumentException("Every key needs a value");
        }
        Map<String, Object> result = new LinkedHashMap<>();
        for (int index = 0; index < pairs.length; index += 2) {
            result.put((String) pairs[index], pairs[index + 1]);
        }
        return result;
    }

    public static String traceId() {
        String traceId = MDC.get("traceId");
        return traceId == null ? UUID.randomUUID().toString().replace("-", "") : traceId;
    }
}
