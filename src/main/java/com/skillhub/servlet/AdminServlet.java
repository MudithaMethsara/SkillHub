package com.skillhub.servlet;

import com.skillhub.model.Course;
import com.skillhub.model.Enrolment;
import com.skillhub.model.Trainer;
import com.skillhub.model.User;
import com.skillhub.service.CourseService;
import com.skillhub.service.EnrolmentService;
import com.skillhub.service.TrainerService;
import com.skillhub.service.UserService;
import com.skillhub.store.CourseStore;
import com.skillhub.store.EnrolmentStore;
import com.skillhub.store.TrainerStore;
import com.skillhub.store.UserStore;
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
import java.util.List;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Admin Servlet: admin dashboard, user management, session monitoring.
 * <p>
 * URL patterns: {@code /admin/*}
 * <ul>
 *   <li>{@code GET /admin/dashboard}         → admin dashboard with stats</li>
 *   <li>{@code GET /admin/users}             → list all users</li>
 *   <li>{@code GET /admin/users/new}         → show create user form</li>
 *   <li>{@code POST /admin/users/create}     → create user (admin/trainer/student)</li>
 *   <li>{@code GET /admin/users/edit}        → show edit user form</li>
 *   <li>{@code POST /admin/users/update}     → update user</li>
 *   <li>{@code POST /admin/users/toggle}     → activate/deactivate user</li>
 *   <li>{@code POST /admin/users/resetpwd}   → reset user password</li>
 *   <li>{@code GET /admin/trainers}          → list trainers</li>
 *   <li>{@code GET /admin/sessions}          → active session monitor</li>
 * </ul>
 */
@WebServlet(name = "AdminServlet", urlPatterns = {"/admin/*"})
public class AdminServlet extends HttpServlet {

    private UserService userService;
    private TrainerService trainerService;
    private CourseService courseService;
    private EnrolmentService enrolmentService;

    @Override
    public void init() throws ServletException {
        ServletContext ctx = getServletContext();
        UserStore userStore = (UserStore) ctx.getAttribute(Constants.APP_USER_STORE);
        TrainerStore trainerStore = (TrainerStore) ctx.getAttribute(Constants.APP_TRAINER_STORE);
        CourseStore courseStore = (CourseStore) ctx.getAttribute(Constants.APP_COURSE_STORE);
        EnrolmentStore enrolmentStore = (EnrolmentStore) ctx.getAttribute(Constants.APP_ENROLMENT_STORE);

        this.userService = new UserService(userStore);
        this.trainerService = new TrainerService(trainerStore, userStore);
        this.courseService = new CourseService(courseStore, trainerStore);
        this.enrolmentService = new EnrolmentService(enrolmentStore, courseStore,
                (com.skillhub.store.StudentStore) ctx.getAttribute(Constants.APP_STUDENT_STORE));
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();
        if (pathInfo == null) pathInfo = "/dashboard";

        switch (pathInfo) {
            case "/dashboard" -> dashboard(req, resp);
            case "/users" -> listUsers(req, resp);
            case "/users/new" -> showCreateUserForm(req, resp);
            case "/users/edit" -> showEditUserForm(req, resp);
            case "/trainers" -> listTrainers(req, resp);
            case "/sessions" -> sessionMonitor(req, resp);
            default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();
        if (pathInfo == null) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        switch (pathInfo) {
            case "/users/create" -> createUser(req, resp);
            case "/users/update" -> updateUser(req, resp);
            case "/users/toggle" -> toggleUser(req, resp);
            case "/users/resetpwd" -> resetPassword(req, resp);
            default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ---------- Dashboard ----------

    private void dashboard(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        ServletContext ctx = getServletContext();

        // Stats
        long userCount = userService.count();
        long trainerCount = trainerService.count();
        long courseCount = courseService.count();
        long enrolmentCount = enrolmentService.count();

        // Active sessions from context (updated by SessionCounterListener)
        AtomicInteger totalSessions = (AtomicInteger) ctx.getAttribute(Constants.APP_ACTIVE_TOTAL);
        AtomicInteger adminSessions = (AtomicInteger) ctx.getAttribute(Constants.APP_ACTIVE_ADMINS);
        AtomicInteger trainerSessions = (AtomicInteger) ctx.getAttribute(Constants.APP_ACTIVE_TRAINERS);
        AtomicInteger studentSessions = (AtomicInteger) ctx.getAttribute(Constants.APP_ACTIVE_STUDENTS);

        req.setAttribute("userCount", userCount);
        req.setAttribute("trainerCount", trainerCount);
        req.setAttribute("courseCount", courseCount);
        req.setAttribute("enrolmentCount", enrolmentCount);
        req.setAttribute("activeTotal", totalSessions != null ? totalSessions.get() : 0);
        req.setAttribute("activeAdmins", adminSessions != null ? adminSessions.get() : 0);
        req.setAttribute("activeTrainers", trainerSessions != null ? trainerSessions.get() : 0);
        req.setAttribute("activeStudents", studentSessions != null ? studentSessions.get() : 0);

        req.getRequestDispatcher("/WEB-INF/jsp/admin/dashboard.jsp").forward(req, resp);
    }

    // ---------- User Management ----------

    private void listUsers(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        List<User> users = userService.findAll();
        req.setAttribute("users", users);
        req.getRequestDispatcher("/WEB-INF/jsp/admin/student-list.jsp").forward(req, resp);
    }

    private void showCreateUserForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setAttribute("roles", com.skillhub.model.Role.values());
        req.setAttribute("_csrf", CsrfUtil.getParameterName());
        req.setAttribute("_csrf_token", CsrfUtil.getToken(req.getSession()));

        req.getRequestDispatcher("/WEB-INF/jsp/admin/user-form.jsp").forward(req, resp);
    }

    private void showEditUserForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String id = req.getParameter("id");
        if (ValidationUtil.isBlank(id)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Optional<User> userOpt = userService.findById(id);
        if (userOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        req.setAttribute("user", userOpt.get());
        req.setAttribute("roles", com.skillhub.model.Role.values());
        req.setAttribute("_csrf", CsrfUtil.getParameterName());
        req.setAttribute("_csrf_token", CsrfUtil.getToken(req.getSession()));

        req.getRequestDispatcher("/WEB-INF/jsp/admin/user-form.jsp").forward(req, resp);
    }

    private void createUser(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");
        String roleStr = req.getParameter("role");

        // Validation
        if (ValidationUtil.isBlank(username) || ValidationUtil.isBlank(password)
                || ValidationUtil.isBlank(fullName) || ValidationUtil.isBlank(email)
                || ValidationUtil.isBlank(roleStr)) {
            setFlashError(req, "All fields are required");
            resp.sendRedirect(req.getContextPath() + "/admin/users/new");
            return;
        }

        com.skillhub.model.Role role;
        try {
            role = com.skillhub.model.Role.fromString(roleStr);
        } catch (IllegalArgumentException e) {
            setFlashError(req, "Invalid role");
            resp.sendRedirect(req.getContextPath() + "/admin/users/new");
            return;
        }

        User user = new User();
        user.setUsername(username.trim());
        user.setPasswordHash(password); // will be hashed by service
        user.setFullName(fullName.trim());
        user.setEmail(email.trim());
        user.setRole(role);

        try {
            userService.create(user);

            // If trainer or student, create profile
            if (role == com.skillhub.model.Role.TRAINER) {
                String specialisation = req.getParameter("specialisation");
                if (ValidationUtil.isNotBlank(specialisation)) {
                    trainerService.createWithUser(username.trim(), password, fullName.trim(),
                            email.trim(), specialisation.trim());
                }
            } else if (role == com.skillhub.model.Role.STUDENT) {
                String studentNumber = req.getParameter("studentNumber");
                if (ValidationUtil.isNotBlank(studentNumber)) {
                    com.skillhub.service.StudentService studentService = (com.skillhub.service.StudentService)
                            getServletContext().getAttribute("studentService");
                    studentService.createWithUser(username.trim(), password, fullName.trim(),
                            email.trim(), studentNumber.trim().toUpperCase());
                }
            }

            setFlashMessage(req, "User created successfully");
            resp.sendRedirect(req.getContextPath() + "/admin/users");
        } catch (IllegalArgumentException e) {
            setFlashError(req, e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/admin/users/new");
        }
    }

    private void updateUser(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String id = req.getParameter("id");
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");
        String roleStr = req.getParameter("role");
        String activeStr = req.getParameter("active");

        if (ValidationUtil.isBlank(id)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Optional<User> opt = userService.findById(id);
        if (opt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        User user = opt.get();
        if (ValidationUtil.isNotBlank(fullName)) user.setFullName(fullName.trim());
        if (ValidationUtil.isNotBlank(email)) user.setEmail(email.trim());
        if (ValidationUtil.isNotBlank(roleStr)) {
            try {
                user.setRole(com.skillhub.model.Role.fromString(roleStr));
            } catch (IllegalArgumentException ignored) {}
        }
        if (ValidationUtil.isNotBlank(activeStr)) {
            user.setActive("true".equalsIgnoreCase(activeStr) || "on".equalsIgnoreCase(activeStr));
        }

        try {
            userService.update(user);
            setFlashMessage(req, "User updated successfully");
        } catch (IllegalArgumentException e) {
            setFlashError(req, e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/admin/users");
    }

    private void toggleUser(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String id = req.getParameter("id");
        if (ValidationUtil.isBlank(id)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Optional<User> opt = userService.findById(id);
        if (opt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        User user = opt.get();
        user.setActive(!user.isActive());
        userService.update(user);

        setFlashMessage(req, "User " + (user.isActive() ? "activated" : "deactivated"));
        resp.sendRedirect(req.getContextPath() + "/admin/users");
    }

    private void resetPassword(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String id = req.getParameter("id");
        String newPassword = req.getParameter("newPassword");

        if (ValidationUtil.isBlank(id) || ValidationUtil.isBlank(newPassword)) {
            setFlashError(req, "User ID and new password required");
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            return;
        }

        if (!ValidationUtil.isValidPassword(newPassword, 8)) {
            setFlashError(req, "Password must be at least 8 characters");
            resp.sendRedirect(req.getContextPath() + "/admin/users");
            return;
        }

        boolean ok = userService.resetPassword(id, newPassword);
        if (ok) {
            setFlashMessage(req, "Password reset successfully");
        } else {
            setFlashError(req, "Failed to reset password");
        }
        resp.sendRedirect(req.getContextPath() + "/admin/users");
    }

    // ---------- Trainers ----------

    private void listTrainers(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        List<Trainer> trainers = trainerService.findAll();
        req.setAttribute("trainers", trainers);
        req.getRequestDispatcher("/WEB-INF/jsp/admin/trainer-list.jsp").forward(req, resp);
    }

    // ---------- Session Monitor ----------

    private void sessionMonitor(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        ServletContext ctx = getServletContext();

        AtomicInteger total = (AtomicInteger) ctx.getAttribute(Constants.APP_ACTIVE_TOTAL);
        AtomicInteger admins = (AtomicInteger) ctx.getAttribute(Constants.APP_ACTIVE_ADMINS);
        AtomicInteger trainers = (AtomicInteger) ctx.getAttribute(Constants.APP_ACTIVE_TRAINERS);
        AtomicInteger students = (AtomicInteger) ctx.getAttribute(Constants.APP_ACTIVE_STUDENTS);

        req.setAttribute("activeTotal", total != null ? total.get() : 0);
        req.setAttribute("activeAdmins", admins != null ? admins.get() : 0);
        req.setAttribute("activeTrainers", trainers != null ? trainers.get() : 0);
        req.setAttribute("activeStudents", students != null ? students.get() : 0);

        // Also show session timeout config
        req.setAttribute("sessionTimeoutMinutes", getServletContext().getSessionTimeout());

        req.getRequestDispatcher("/WEB-INF/jsp/admin/session-monitor.jsp").forward(req, resp);
    }

    // ---------- Helpers ----------

    private void setFlashMessage(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_MESSAGE, msg);
    }

    private void setFlashError(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_ERROR, msg);
    }
}