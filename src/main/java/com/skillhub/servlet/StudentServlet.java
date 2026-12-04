package com.skillhub.servlet;

import com.skillhub.model.Course;
import com.skillhub.model.Enrolment;
import com.skillhub.model.Student;
import com.skillhub.model.User;
import com.skillhub.service.CourseService;
import com.skillhub.service.EnrolmentService;
import com.skillhub.service.StudentService;
import com.skillhub.store.CourseStore;
import com.skillhub.store.EnrolmentStore;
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
import java.util.List;
import java.util.Optional;

/**
 * Student Servlet: student dashboard, course catalogue, enrolments, attendance.
 * <p>
 * URL patterns: {@code /student/*}
 * <ul>
 *   <li>{@code GET /student/dashboard}        → student dashboard</li>
 *   <li>{@code GET /student/catalog}          → browse courses (redirects to enrolments/catalog)</li>
 *   <li>{@code GET /student/enrolments}       → my enrolments (redirects to enrolments/my)</li>
 *   <li>{@code GET /student/attendance}       → my attendance (redirects to attendance/my)</li>
 *   <li>{@code GET /student/profile}          → view/edit profile</li>
 *   <li>{@code POST /student/profile/update}  → update profile</li>
 *   <li>{@code POST /student/password}        → change password</li>
 * </ul>
 */
@WebServlet(name = "StudentServlet", urlPatterns = {"/student/*"})
public class StudentServlet extends HttpServlet {

    private StudentService studentService;
    private CourseService courseService;
    private EnrolmentService enrolmentService;

    @Override
    public void init() throws ServletException {
        ServletContext ctx = getServletContext();
        StudentStore studentStore = (StudentStore) ctx.getAttribute(Constants.APP_STUDENT_STORE);
        CourseStore courseStore = (CourseStore) ctx.getAttribute(Constants.APP_COURSE_STORE);
        EnrolmentStore enrolmentStore = (EnrolmentStore) ctx.getAttribute(Constants.APP_ENROLMENT_STORE);
        com.skillhub.store.UserStore userStore = (com.skillhub.store.UserStore) ctx.getAttribute(Constants.APP_USER_STORE);

        this.studentService = new StudentService(studentStore, userStore);
        this.courseService = new CourseService(courseStore, (com.skillhub.store.TrainerStore) ctx.getAttribute(Constants.APP_TRAINER_STORE));
        this.enrolmentService = new EnrolmentService(enrolmentStore, courseStore, studentStore);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();
        if (pathInfo == null) pathInfo = "/dashboard";

        switch (pathInfo) {
            case "/dashboard" -> dashboard(req, resp);
            case "/catalog" -> resp.sendRedirect(req.getContextPath() + "/enrolments/catalog");
            case "/enrolments" -> resp.sendRedirect(req.getContextPath() + "/enrolments/my");
            case "/attendance" -> resp.sendRedirect(req.getContextPath() + "/attendance/my");
            case "/profile" -> showProfile(req, resp);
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
            case "/profile/update" -> updateProfile(req, resp);
            case "/password" -> changePassword(req, resp);
            default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ---------- Dashboard ----------

    private void dashboard(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.STUDENT) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Optional<Student> studentOpt = studentService.findByUserId(user.getId());
        if (studentOpt.isEmpty()) {
            setFlashError(req, "Student profile not found");
            resp.sendRedirect(req.getContextPath() + "/auth/logout");
            return;
        }

        Student student = studentOpt.get();
        List<Enrolment> activeEnrolments = enrolmentService.findActiveByStudentId(student.getId());
        List<Course> availableCourses = courseService.findActive();

        // Count courses student is NOT enrolled in
        java.util.Set<String> enrolledCourseIds = activeEnrolments.stream()
                .map(Enrolment::getCourseId)
                .collect(java.util.stream.Collectors.toSet());
        long availableCount = availableCourses.stream()
                .filter(c -> !enrolledCourseIds.contains(c.getId()))
                .count();

        req.setAttribute("student", student);
        req.setAttribute("activeEnrolments", activeEnrolments);
        req.setAttribute("enrolledCount", activeEnrolments.size());
        req.setAttribute("availableCount", availableCount);

        req.getRequestDispatcher("/WEB-INF/jsp/student/dashboard.jsp").forward(req, resp);
    }

    // ---------- Profile ----------

    private void showProfile(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.STUDENT) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Optional<Student> studentOpt = studentService.findByUserId(user.getId());
        if (studentOpt.isEmpty()) {
            setFlashError(req, "Student profile not found");
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }

        req.setAttribute("user", user);
        req.setAttribute("student", studentOpt.get());
        req.setAttribute("_csrf", CsrfUtil.getParameterName());
        req.setAttribute("_csrf_token", CsrfUtil.getToken(session));

        req.getRequestDispatcher("/WEB-INF/jsp/student/profile.jsp").forward(req, resp);
    }

    private void updateProfile(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.STUDENT) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");

        if (ValidationUtil.isBlank(fullName) || ValidationUtil.isBlank(email)) {
            setFlashError(req, "Full name and email are required");
            resp.sendRedirect(req.getContextPath() + "/student/profile");
            return;
        }
        if (!ValidationUtil.isValidEmail(email)) {
            setFlashError(req, "Invalid email format");
            resp.sendRedirect(req.getContextPath() + "/student/profile");
            return;
        }
        if (!ValidationUtil.isValidFullName(fullName)) {
            setFlashError(req, "Full name too long (max 100 chars)");
            resp.sendRedirect(req.getContextPath() + "/student/profile");
            return;
        }

        com.skillhub.service.UserService userService = (com.skillhub.service.UserService)
                getServletContext().getAttribute("userService");
        user.setFullName(fullName.trim());
        user.setEmail(email.trim());
        userService.update(user);

        // Also update student profile if needed (studentNumber not editable here)
        setFlashMessage(req, "Profile updated successfully");
        resp.sendRedirect(req.getContextPath() + "/student/profile");
    }

    private void changePassword(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String currentPassword = req.getParameter("currentPassword");
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        if (ValidationUtil.isBlank(currentPassword) || ValidationUtil.isBlank(newPassword)
                || ValidationUtil.isBlank(confirmPassword)) {
            setFlashError(req, "All password fields are required");
            resp.sendRedirect(req.getContextPath() + "/student/profile");
            return;
        }
        if (!newPassword.equals(confirmPassword)) {
            setFlashError(req, "New passwords do not match");
            resp.sendRedirect(req.getContextPath() + "/student/profile");
            return;
        }
        if (!ValidationUtil.isValidPassword(newPassword, 8)) {
            setFlashError(req, "New password must be at least 8 characters");
            resp.sendRedirect(req.getContextPath() + "/student/profile");
            return;
        }

        com.skillhub.service.UserService userService = (com.skillhub.service.UserService)
                getServletContext().getAttribute("userService");
        boolean ok = userService.changePassword(user.getId(), currentPassword, newPassword);

        if (ok) {
            setFlashMessage(req, "Password changed successfully");
        } else {
            setFlashError(req, "Current password is incorrect");
        }
        resp.sendRedirect(req.getContextPath() + "/student/profile");
    }

    // ---------- Helpers ----------

    private void setFlashMessage(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_MESSAGE, msg);
    }

    private void setFlashError(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_ERROR, msg);
    }
}