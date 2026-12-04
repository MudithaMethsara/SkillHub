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
 * Filter that enforces authentication on protected resources.
 * <p>
 * Operation:
 * <ol>
 *   <li>Checks for {@code currentUser} attribute in session.</li>
 *   <li>If present, allows request to proceed (user is authenticated).</li>
 *   <li>If absent, saves the original request URL in session ({@code redirectAfterLogin}),
 *       then redirects to the login page ({@code /auth/login}).</li>
 * </ol>
 * <p>
 * Excluded paths (login, register, logout, static resources) are configured via
 * init-param {@code excludedPaths} (comma-separated).
 * <p>
 * This filter demonstrates:
 * <ul>
 *   <li>Session-based authentication state</li>
 *   <li>Redirect-after-login pattern (preserves deep links)</li>
 *   <li>Integration with HttpSession for session fixation protection (handled in AuthServlet)</li>
 * </ul>
 */
@WebFilter(filterName = "AuthenticationFilter", urlPatterns = {"/*"})
public class AuthenticationFilter implements Filter {

    private String loginPage;
    private Set<String> excludedPaths;

    @Override
    public void init(FilterConfig config) throws ServletException {
        this.loginPage = config.getInitParameter("loginPage");
        if (this.loginPage == null || this.loginPage.isBlank()) {
            this.loginPage = "/WEB-INF/jsp/auth/login.jsp";
        }

        String excluded = config.getInitParameter("excludedPaths");
        this.excludedPaths = new HashSet<>();
        if (excluded != null && !excluded.isBlank()) {
            Arrays.stream(excluded.split(","))
                  .map(String::trim)
                  .filter(s -> !s.isEmpty())
                  .forEach(this.excludedPaths::add);
        }
        // Always allow auth endpoints and static resources
        this.excludedPaths.addAll(Set.of(
                "/auth/login", "/auth/register", "/auth/logout",
                "/css/", "/js/", "/favicon.ico", "/index.jsp"
        ));
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) resp;
        HttpSession session = request.getSession(false);

        String requestUri = request.getRequestURI();
        String contextPath = request.getContextPath();
        String path = requestUri.substring(contextPath.length());

        // 1. Skip authentication for excluded paths
        if (isExcluded(path)) {
            chain.doFilter(request, response);
            return;
        }

        // 2. Check if user is authenticated (currentUser in session)
        boolean authenticated = (session != null && session.getAttribute(Constants.ATTR_CURRENT_USER) != null);

        if (authenticated) {
            // User is logged in — proceed
            chain.doFilter(request, response);
            return;
        }

        // 3. Not authenticated — save original URL for post-login redirect
        // Include query string for deep linking
        String queryString = request.getQueryString();
        String fullUrl = requestUri + (queryString != null ? "?" + queryString : "");
        if (session == null) {
            session = request.getSession(true); // create session to store redirect
        }
        session.setAttribute("redirectAfterLogin", fullUrl);

        // 4. Redirect to login page (use sendRedirect so browser URL changes)
        String loginUrl = response.encodeRedirectURL(contextPath + loginPage);
        response.sendRedirect(loginUrl);
    }

    private boolean isExcluded(String path) {
        for (String excluded : excludedPaths) {
            if (path.equals(excluded) || path.startsWith(excluded)) {
                return true;
            }
        }
        return false;
    }

    @Override
    public void destroy() {
        // No resources
    }
}