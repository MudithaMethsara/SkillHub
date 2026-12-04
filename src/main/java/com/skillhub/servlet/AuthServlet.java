package com.skillhub.servlet;

import com.skillhub.model.User;
import com.skillhub.model.Role;
import com.skillhub.service.UserService;
import com.skillhub.service.StudentService;
import com.skillhub.store.UserStore;
import com.skillhub.store.StudentStore;
import com.skillhub.util.Constants;
import com.skillhub.util.CsrfUtil;
import com.skillhub.util.ValidationUtil;
import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Optional;

/**
 * Authentication Servlet: handles login, logout, and student self-registration.
 * <p>
 * URL patterns (via web.xml): {@code /auth/*}
 * <ul>
 *   <li>{@code GET /auth/login}      → show login form</li>
 *   <li>{@code POST /auth/login}     → process login</li>
 *   <li>{@code GET /auth/register}   → show registration form (student only)</li>
 *   <li>{@code POST /auth/register}  → process registration</li>
 *   <li>{@code GET /auth/logout}     → invalidate session, redirect to login</li>
 * </ul>
 * <p>
 * Session fixation protection: on successful login, invalidate existing session
 * and create a new one before storing user attributes.
 */
@WebServlet(name = "AuthServlet", urlPatterns = {"/auth/*"})
public class AuthServlet extends HttpServlet {

    private UserService userService;
    private StudentService studentService;

    @Override
    public void init() throws ServletException {
        ServletContext ctx = getServletContext();
        UserStore userStore = (UserStore) ctx.getAttribute(Constants.APP_USER_STORE);
        StudentStore studentStore = (StudentStore) ctx.getAttribute(Constants.APP_STUDENT_STORE);
        this.userService = new UserService(userStore);
        this.studentService = new StudentService(studentStore, userStore);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo(); // e.g., "/login", "/register", "/logout"
        if (pathInfo == null) pathInfo = "/login";

        switch (pathInfo) {
            case "/login" -> showLogin(req, resp);
            case "/register" -> showRegister(req, resp);
            case "/logout" -> doLogout(req, resp);
            default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();
        if (pathInfo == null) pathInfo = "/login";

        switch (pathInfo) {
            case "/login" -> processLogin(req, resp);
            case "/register" -> processRegister(req, resp);
            default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ---------- Login ----------

    private void showLogin(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // If already logged in, redirect to role-appropriate dashboard
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute(Constants.ATTR_CURRENT_USER) != null) {
            redirectToDashboard(session, resp);
            return;
        }

        // Expose CSRF token for form
        req.setAttribute("_csrf", CsrfUtil.getParameterName());
        req.setAttribute("_csrf_token", CsrfUtil.getToken(req.getSession(true)));

        req.getRequestDispatcher("/WEB-INF/jsp/auth/login.jsp").forward(req, resp);
    }

    private void processLogin(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        // Basic validation
        if (ValidationUtil.isBlank(username) || ValidationUtil.isBlank(password)) {
            setFlashError(req, "Username and password are required");
            resp.sendRedirect(req.getContextPath() + "/auth/login");
            return;
        }

        // Authenticate
        Optional<User> userOpt = userService.authenticate(username.trim(), password);
        if (userOpt.isEmpty()) {
            setFlashError(req, "Invalid username or password");
            resp.sendRedirect(req.getContextPath() + "/auth/login");
            return;
        }

        User user = userOpt.get();

        // SESSION FIXATION PROTECTION: invalidate old session, create new
        HttpSession oldSession = req.getSession(false);
        if (oldSession != null) {
            oldSession.invalidate();
        }
        HttpSession newSession = req.getSession(true);

        // Store user info in new session
        newSession.setAttribute(Constants.ATTR_CURRENT_USER, user);
        newSession.setAttribute(Constants.ATTR_USER_ROLE, user.getRole().name());
        // CSRF token will be generated by CsrfFilter on next request

        // Redirect to saved URL or role dashboard
        String redirectUrl = (String) newSession.getAttribute("redirectAfterLogin");
        newSession.removeAttribute("redirectAfterLogin");

        if (redirectUrl != null && !redirectUrl.isBlank()) {
            resp.sendRedirect(redirectUrl);
        } else {
            redirectToDashboard(newSession, resp);
        }
    }

    private void redirectToDashboard(HttpSession session, HttpServletResponse resp)
            throws IOException {
        String role = (String) session.getAttribute(Constants.ATTR_USER_ROLE);
        String contextPath = session.getServletContext().getContextPath();
        String target = switch (role) {
            case Constants.ROLE_ADMIN -> contextPath + "/admin/dashboard";
            case Constants.ROLE_TRAINER -> contextPath + "/trainer/dashboard";
            case Constants.ROLE_STUDENT -> contextPath + "/student/dashboard";
            default -> contextPath + "/auth/login";
        };
        resp.sendRedirect(target);
    }

    // ---------- Registration (Student Self-Register) ----------

    private void showRegister(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Only allow registration for STUDENT role (public)
        req.setAttribute("_csrf", CsrfUtil.getParameterName());
        req.setAttribute("_csrf_token", CsrfUtil.getToken(req.getSession(true)));

        req.getRequestDispatcher("/WEB-INF/jsp/auth/register.jsp").forward(req, resp);
    }

    private void processRegister(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");
        String studentNumber = req.getParameter("studentNumber");

        // Validation
        if (ValidationUtil.isBlank(username) || ValidationUtil.isBlank(password)
                || ValidationUtil.isBlank(fullName) || ValidationUtil.isBlank(email)
                || ValidationUtil.isBlank(studentNumber)) {
            setFlashError(req, "All fields are required");
            redirectBack(req, resp, "/auth/register");
            return;
        }
        if (!password.equals(confirmPassword)) {
            setFlashError(req, "Passwords do not match");
            redirectBack(req, resp, "/auth/register");
            return;
        }
        if (!ValidationUtil.isValidUsername(username)) {
            setFlashError(req, "Invalid username (3-30 chars, alphanumeric, underscore, hyphen)");
            redirectBack(req, resp, "/auth/register");
            return;
        }
        if (!ValidationUtil.isValidEmail(email)) {
            setFlashError(req, "Invalid email format");
            redirectBack(req, resp, "/auth/register");
            return;
        }
        if (!ValidationUtil.isValidPassword(password, 8)) {
            setFlashError(req, "Password must be at least 8 characters");
            redirectBack(req, resp, "/auth/register");
            return;
        }
        if (!ValidationUtil.isValidStudentNumber(studentNumber)) {
            setFlashError(req, "Invalid student number (format: STU followed by digits, e.g., STU1000)");
            redirectBack(req, resp, "/auth/register");
            return;
        }

        try {
            // Create student + user via service
            studentService.createWithUser(username.trim(), password, fullName.trim(),
                    email.trim(), studentNumber.trim().toUpperCase());

            setFlashMessage(req, "Registration successful. Please log in.");
            resp.sendRedirect(req.getContextPath() + "/auth/login");
        } catch (IllegalArgumentException e) {
            setFlashError(req, e.getMessage());
            redirectBack(req, resp, "/auth/register");
        }
    }

    // ---------- Logout ----------

    private void doLogout(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession session = req.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        // Redirect to login with logout message
        resp.sendRedirect(req.getContextPath() + "/auth/login?logout=true");
    }

    // ---------- Helpers ----------

    private void setFlashMessage(HttpServletRequest req, String msg) {
        HttpSession session = req.getSession(true);
        session.setAttribute(Constants.ATTR_FLASH_MESSAGE, msg);
    }

    private void setFlashError(HttpServletRequest req, String msg) {
        HttpSession session = req.getSession(true);
        session.setAttribute(Constants.ATTR_FLASH_ERROR, msg);
    }

    private void redirectBack(HttpServletRequest req, HttpServletResponse resp, String path)
            throws IOException {
        resp.sendRedirect(req.getContextPath() + path);
    }
}