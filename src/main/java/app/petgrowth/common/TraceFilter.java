package app.petgrowth.common;

import java.io.IOException;
import java.util.Locale;
import java.util.UUID;
import java.util.concurrent.TimeUnit;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.slf4j.MDC;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 10)
public class TraceFilter extends OncePerRequestFilter {
    private static final Logger log = LoggerFactory.getLogger(TraceFilter.class);

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String traceId = normalize(request.getHeader("X-Trace-Id"));
        long started = System.nanoTime();
        MDC.put("traceId", traceId);
        response.setHeader("X-Trace-Id", traceId);
        try {
            chain.doFilter(request, response);
        } finally {
            if (request.getRequestURI().startsWith("/api/v1/")) {
                log.info("{} {} {} {}ms traceId={}", request.getMethod(), request.getRequestURI(),
                        response.getStatus(), TimeUnit.NANOSECONDS.toMillis(System.nanoTime() - started), traceId);
            }
            MDC.remove("traceId");
        }
    }

    private String normalize(String header) {
        if (header != null && header.matches("(?i)([0-9a-f]{1,32}|[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12})")) {
            return header.replace("-", "").toLowerCase(Locale.ROOT);
        }
        return UUID.randomUUID().toString().replace("-", "");
    }
}
