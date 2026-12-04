package com.skillhub.filter;

import com.skillhub.util.Constants;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

/**
 * Filter that validates CSRF tokens on state-changing requests (POST, PUT, DELETE, PATCH).
 * <p>
 * Operation:
 * <ol>
 *   <li>On every request, ensures a CSRF token exists in the session (generates if absent).</li>
 *   <li>For non-safe HTTP methods (not GET, HEAD, OPTIONS, TRACE), compares the token
 *       submitted in request parameter {@code _csrf} (configurable) against the session token.</li>
 *   <li>If missing or mismatch, rejects with HTTP 403 and forwards to error page.</li>
 * </ol>
 * <p>
 * Excluded paths (login, register, static resources) are configured via init-param
 * {@code excludedPaths} (comma-separated).
 * <p>
 * Token is stored in session attribute {@code _csrf_token} (configurable).
 */
@WebFilter(filterName = "CsrfFilter", urlPatterns = {"/*"})
public class CsrfFilter implements Filter {

    private String tokenParameterName;
    private String tokenSessionAttributeName;
    private Set<String> excludedPaths;

    @Override
    public void init(FilterConfig config) throws ServletException {
        this.tokenParameterName = config.getInitParameter("tokenParameterName");
        if (this.tokenParameterName == null || this.tokenParameterName.isBlank()) {
            this.tokenParameterName = Constants.PARAM_CSRF;
        }

        this.tokenSessionAttributeName = config.getInitParameter("tokenSessionAttributeName");
        if (this.tokenSessionAttributeName == null || this.tokenSessionAttributeName.isBlank()) {
            this.tokenSessionAttributeName = Constants.ATTR_CSRF_TOKEN;
        }

        String excluded = config.getInitParameter("excludedPaths");
        this.excludedPaths = new HashSet<>();
        if (excluded != null && !excluded.isBlank()) {
            Arrays.stream(excluded.split(","))
                  .map(String::trim)
                  .filter(s -> !s.isEmpty())
                  .forEach(this.excludedPaths::add);
        }
        // Always exclude static resources and auth endpoints
        this.excludedPaths.addAll(Set.of("/css/", "/js/", "/favicon.ico", "/index.jsp"));
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) resp;
        HttpSession session = request.getSession(false);

        // 1. Ensure CSRF token exists in session (for subsequent form renders)
        if (session != null && session.getAttribute(tokenSessionAttributeName) == null) {
            String token = generateToken();
            session.setAttribute(tokenSessionAttributeName, token);
        }

        // 2. Skip validation for excluded paths
        String requestUri = request.getRequestURI();
        String contextPath = request.getContextPath();
        String path = requestUri.substring(contextPath.length());

        if (isExcluded(path)) {
            chain.doFilter(request, response);
            return;
        }

        // 3. Only validate unsafe methods
        String method = request.getMethod();
        if (!isUnsafeMethod(method)) {
            chain.doFilter(request, response);
            return;
        }

        // 4. Validate token
        String submittedToken = request.getParameter(tokenParameterName);
        String sessionToken = (session != null)
                ? (String) session.getAttribute(tokenSessionAttributeName)
                : null;

        if (sessionToken == null || !sessionToken.equals(submittedToken)) {
            // CSRF validation failed
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            request.setAttribute("errorMessage", "Invalid or missing CSRF token. Please refresh the page and try again.");
            request.getRequestDispatcher("/WEB-INF/jsp/error/403.jsp").forward(request, response);
            return;
        }

        // 5. Token valid — continue chain
        chain.doFilter(request, response);
    }

    private boolean isExcluded(String path) {
        for (String excluded : excludedPaths) {
            if (path.equals(excluded) || path.startsWith(excluded)) {
                return true;
            }
        }
        return false;
    }

    private boolean isUnsafeMethod(String method) {
        return !("GET".equalsIgnoreCase(method)
                || "HEAD".equalsIgnoreCase(method)
                || "OPTIONS".equalsIgnoreCase(method)
                || "TRACE".equalsIgnoreCase(method));
    }

    /**
     * Generates a cryptographically strong random token.
     * Uses SecureRandom via UUID (sufficient for assessment; production may use SecureRandom directly).
     */
    private String generateToken() {
        return java.util.UUID.randomUUID().toString().replace("-", "");
    }

    @Override
    public void destroy() {
        // No resources
    }
}