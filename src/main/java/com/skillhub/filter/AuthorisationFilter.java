package com.skillhub.filter;

import com.skillhub.model.Role;
import com.skillhub.model.User;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

/**
 * Role-based access control (runs after AuthenticationFilter).
 * Read access (GET) is open to every logged-in role; state-changing requests (POST) are
 * limited per route. Every POST must also carry the session's CSRF token.
 * Fine-grained ownership checks (e.g. "student edits only own profile") are done in the servlets.
 */
public class AuthorisationFilter implements Filter {

    /** key = servletPath + ":W" for write (non-GET) requests. */
    private static final Map<String, Set<Role>> WRITE_RULES = new HashMap<>();

    static {
        WRITE_RULES.put("/courses:W", roles(Role.ADMIN, Role.STUDENT));
        WRITE_RULES.put("/students:W", roles(Role.ADMIN, Role.STUDENT));
        WRITE_RULES.put("/trainers:W", roles(Role.ADMIN));
        WRITE_RULES.put("/attendance:W", roles(Role.ADMIN, Role.TRAINER));
    }

    private static Set<Role> roles(Role... r) {
        return Collections.unmodifiableSet(new HashSet<>(Arrays.asList(r)));
    }

    @Override
    public void init(FilterConfig config) { }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");
        if (user == null) { // should already be handled by AuthenticationFilter
            resp.sendRedirect(req.getContextPath() + "/login?msg=login_required");
            return;
        }

        String method = req.getMethod();
        boolean write = !("GET".equalsIgnoreCase(method) || "HEAD".equalsIgnoreCase(method));

        if (write) {
            String expected = (String) session.getAttribute("csrfToken");
            String actual = req.getParameter("csrf");
            if (expected == null || actual == null || !MessageDigest.isEqual(
                    expected.getBytes(StandardCharsets.UTF_8), actual.getBytes(StandardCharsets.UTF_8))) {
                deny(req, resp, "Your security token is missing or has expired. Please reload the page and try again.");
                return;
            }
            Set<Role> allowed = WRITE_RULES.get(req.getServletPath() + ":W");
            if (allowed != null && !allowed.contains(user.getRole())) {
                deny(req, resp, "Your role (" + user.getRole() + ") is not permitted to perform this action.");
                return;
            }
        }
        chain.doFilter(request, response);
    }

    private void deny(HttpServletRequest req, HttpServletResponse resp, String reason)
            throws ServletException, IOException {
        req.getServletContext().log("[SkillHub] Access denied: " + req.getMethod() + " " + req.getRequestURI() + " - " + reason);
        req.setAttribute("reason", reason);
        resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
        req.getRequestDispatcher("/WEB-INF/views/access-denied.jsp").forward(req, resp);
    }

    @Override
    public void destroy() { }
}
