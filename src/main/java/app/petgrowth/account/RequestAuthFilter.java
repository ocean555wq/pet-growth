package app.petgrowth.account;

import app.petgrowth.common.Api;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.web.servlet.HandlerExceptionResolver;

import java.io.IOException;
import java.util.Set;

@Component
@Order(20)
class RequestAuthFilter extends OncePerRequestFilter {
    private static final String API = "/api/v1";
    private static final Set<String> PUBLIC = Set.of(API + "/auth/register", API + "/auth/login",
            API + "/auth/refresh");
    private static final Set<String> ACCOUNT_POSTS = Set.of(API + "/auth/logout", API + "/families",
            API + "/families/join");

    private final AccountService accounts;
    private final HandlerExceptionResolver exceptions;

    RequestAuthFilter(AccountService accounts,
                      @Qualifier("handlerExceptionResolver") HandlerExceptionResolver exceptions) {
        this.accounts = accounts;
        this.exceptions = exceptions;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = path(request);
        return !path.startsWith(API + "/") || "OPTIONS".equals(request.getMethod())
                || "POST".equals(request.getMethod()) && PUBLIC.contains(path);
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        try {
            String authorization = request.getHeader("Authorization");
            if (authorization == null || !authorization.regionMatches(true, 0, "Bearer ", 0, 7)) {
                throw SessionTokens.expired();
            }
            String path = path(request);
            boolean familyRequired = !path.equals(API + "/config/recognize")
                    && !("POST".equals(request.getMethod()) && ACCOUNT_POSTS.contains(path));
            AccountService.Access access = accounts.access(authorization.substring(7).strip(), familyRequired);
            if (familyRequired && access.actor().familyId() == null) {
                if (access.dissolved()) {
                    throw Api.fail(403, 20007, "家庭已解散");
                }
                throw Api.fail(404, 20008, "当前用户无家庭");
            }
            request.setAttribute("actor", access.actor());
        } catch (RuntimeException exception) {
            if (exceptions.resolveException(request, response, null, exception) == null) {
                throw exception;
            }
            return;
        }
        chain.doFilter(request, response);
    }

    private static String path(HttpServletRequest request) {
        return request.getRequestURI().substring(request.getContextPath().length());
    }
}
