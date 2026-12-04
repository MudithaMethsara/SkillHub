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
 * Filter that enforces role-based authorisation on protected URL namespaces.
 * <p>
 * Mapping (see web.xml):
 * <ul>
 *   <li>{@code /admin/*}   → requires {@code ADMIN}</li>
 *   <li>{@code /trainer/*} → requires {@code TRAINER}</li>
 *   <li>{@code /student/*} → requires {@code STUDENT}</li>
 * </ul>
 * <p>
 * Operation:
 * <ol>
 *   <li>Assumes AuthenticationFilter has already run (user is authenticated).</li>
 *   <li>Reads {@code userRole} from session (set at login).</li>
 *   <li>Compares against required role for the requested path prefix.</li>
 *   <li>If authorised, continues chain; otherwise forwards to 403 error page.</li>
 * </ol>
 * <p>
 * This demonstrates <b>programmatic authorisation</b> complementing the
 * <b>declarative <security-constraint></b> in web.xml. Both layers exist:
 * declarative for container-managed security (if Realm configured), programmatic
 * for fine-grained control without container config.
 */
@WebFilter(filterName = "RoleAuthorisationFilter", urlPatterns = {"/admin/*", "/trainer/*", "/student/*"})
public class RoleAuthorisationFilter implements Filter {

    private Set<String> adminPaths;
    private Set<String> trainerPaths;
    private Set<String> studentPaths;
    private String accessDeniedPage;

    @Override
    public void init(FilterConfig config) throws ServletException {
        this.adminPaths = parsePaths(config.getInitParameter("adminPaths"));
        this.trainerPaths = parsePaths(config.getInitParameter("trainerPaths"));
        this.studentPaths = parsePaths(config.getInitParameter("studentPaths"));

        this.accessDeniedPage = config.getInitParameter("accessDeniedPage");
        if (this.accessDeniedPage == null || this.accessDeniedPage.isBlank()) {
            this.accessDeniedPage = "/WEB-INF/jsp/error/403.jsp";
        }

        // Defaults if not provided
        if (adminPaths.isEmpty()) adminPaths.add("/admin/");
        if (trainerPaths.isEmpty()) trainerPaths.add("/trainer/");
        if (studentPaths.isEmpty()) studentPaths.add("/student/");
    }

    private Set<String> parsePaths(String param) {
        Set<String> set = new HashSet<>();
        if (param != null && !param.isBlank()) {
            Arrays.stream(param.split(","))
                  .map(String::trim)
                  .filter(s -> !s.isEmpty())
                  .forEach(set::add);
        }
        return set;
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) resp;
        HttpSession session = request.getSession(false);

        // Should never happen: AuthenticationFilter should have redirected unauthenticated users
        if (session == null || session.getAttribute(Constants.ATTR_CURRENT_USER) == null) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Authentication required");
            return;
        }

        String userRole = (String) session.getAttribute(Constants.ATTR_USER_ROLE);
        if (userRole == null) {
            // Defensive: role not set (should not happen if login sets it)
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Role not assigned");
            return;
        }

        String requestUri = request.getRequestURI();
        String contextPath = request.getContextPath();
        String path = requestUri.substring(contextPath.length());

        // Determine required role for this path
        String requiredRole = null;
        if (matchesAny(path, adminPaths)) {
            requiredRole = Constants.ROLE_ADMIN;
        } else if (matchesAny(path, trainerPaths)) {
            requiredRole = Constants.ROLE_TRAINER;
        } else if (matchesAny(path, studentPaths)) {
            requiredRole = Constants.ROLE_STUDENT;
        }

        // If no role required (shouldn't happen given url-patterns), allow
        if (requiredRole == null) {
            chain.doFilter(request, response);
            return;
        }

        // Check authorisation
        if (requiredRole.equals(userRole)) {
            chain.doFilter(request, response);
        } else {
            // Forbidden: wrong role
            request.setAttribute("errorMessage",
                    "Access denied. Required role: " + requiredRole + ", your role: " + userRole);
            request.setAttribute("requiredRole", requiredRole);
            request.setAttribute("yourRole", userRole);
            request.getRequestDispatcher(accessDeniedPage).forward(request, response);
        }
    }

    private boolean matchesAny(String path, Set<String> prefixes) {
        for (String prefix : prefixes) {
            if (path.equals(prefix) || path.startsWith(prefix)) {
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