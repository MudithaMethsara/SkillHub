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
 * Enrolment Servlet: handles student enrol/unenrol, and admin/trainer enrolment viewing.
 * <p>
 * URL patterns: {@code /enrolments/*}
 * <ul>
 *   <li>{@code GET /enrolments/catalog}      → student browses available courses</li>
 *   <li>{@code POST /enrolments/enrol}       → student enrols in a course</li>
 *   <li>{@code POST /enrolments/unenrol}     → student drops a course</li>
 *   <li>{@code GET /enrolments/my}           → student views own enrolments</li>
 *   <li>{@code GET /enrolments/course}       → admin/trainer views enrolments for a course</li>
 *   <li>{@code GET /enrolments/all}          → admin views all enrolments</li>
 * </ul>
 */
@WebServlet(name = "EnrolmentServlet", urlPatterns = {"/enrolments/*"})
public class EnrolmentServlet extends HttpServlet {

    private EnrolmentService enrolmentService;
    private CourseService courseService;
    private StudentService studentService;

    @Override
    public void init() throws ServletException {
        ServletContext ctx = getServletContext();
        EnrolmentStore enrolmentStore = (EnrolmentStore) ctx.getAttribute(Constants.APP_ENROLMENT_STORE);
        CourseStore courseStore = (CourseStore) ctx.getAttribute(Constants.APP_COURSE_STORE);
        StudentStore studentStore = (StudentStore) ctx.getAttribute(Constants.APP_STUDENT_STORE);
        this.enrolmentService = new EnrolmentService(enrolmentStore, courseStore, studentStore);
        this.courseService = new CourseService(courseStore, (com.skillhub.store.TrainerStore) ctx.getAttribute(Constants.APP_TRAINER_STORE));
        this.studentService = new StudentService(studentStore, (com.skillhub.store.UserStore) ctx.getAttribute(Constants.APP_USER_STORE));
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();
        if (pathInfo == null) pathInfo = "/catalog";

        switch (pathInfo) {
            case "/catalog" -> showCatalog(req, resp);
            case "/my" -> showMyEnrolments(req, resp);
            case "/course" -> showCourseEnrolments(req, resp);
            case "/all" -> showAllEnrolments(req, resp);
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
            case "/enrol" -> enrol(req, resp);
            case "/unenrol" -> unenrol(req, resp);
            default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ---------- Student: Course Catalog ----------

    private void showCatalog(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        // Only students should access catalog (enforced by filter), but handle gracefully
        if (user == null || user.getRole() != com.skillhub.model.Role.STUDENT) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // Get student profile
        Optional<Student> studentOpt = studentService.findByUserId(user.getId());
        if (studentOpt.isEmpty()) {
            setFlashError(req, "Student profile not found");
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }
        Student student = studentOpt.get();

        // Get all active courses
        List<Course> allCourses = courseService.findActive();

        // Get student's active enrolments to mark enrolled courses
        List<Enrolment> myEnrolments = enrolmentService.findActiveByStudentId(student.getId());
        java.util.Set<String> enrolledCourseIds = myEnrolments.stream()
                .map(Enrolment::getCourseId)
                .collect(java.util.stream.Collectors.toSet());

        req.setAttribute("courses", allCourses);
        req.setAttribute("enrolledCourseIds", enrolledCourseIds);
        req.setAttribute("student", student);

        req.getRequestDispatcher("/WEB-INF/jsp/student/course-catalog.jsp").forward(req, resp);
    }

    // ---------- Student: Enrol ----------

    private void enrol(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.STUDENT) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String courseId = req.getParameter("courseId");
        if (ValidationUtil.isBlank(courseId)) {
            setFlashError(req, "Course ID required");
            resp.sendRedirect(req.getContextPath() + "/enrolments/catalog");
            return;
        }

        Optional<Student> studentOpt = studentService.findByUserId(user.getId());
        if (studentOpt.isEmpty()) {
            setFlashError(req, "Student profile not found");
            resp.sendRedirect(req.getContextPath() + "/enrolments/catalog");
            return;
        }

        try {
            enrolmentService.enrol(studentOpt.get().getId(), courseId);
            setFlashMessage(req, "Successfully enrolled in course");
        } catch (IllegalArgumentException e) {
            setFlashError(req, e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/enrolments/catalog");
    }

    // ---------- Student: Unenrol ----------

    private void unenrol(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.STUDENT) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String enrolmentId = req.getParameter("enrolmentId");
        if (ValidationUtil.isBlank(enrolmentId)) {
            setFlashError(req, "Enrolment ID required");
            resp.sendRedirect(req.getContextPath() + "/enrolments/my");
            return;
        }

        // Verify ownership
        Optional<Enrolment> enrolmentOpt = enrolmentService.findById(enrolmentId);
        if (enrolmentOpt.isEmpty()) {
            setFlashError(req, "Enrolment not found");
            resp.sendRedirect(req.getContextPath() + "/enrolments/my");
            return;
        }

        Optional<Student> studentOpt = studentService.findByUserId(user.getId());
        if (studentOpt.isEmpty() || !enrolmentOpt.get().getStudentId().equals(studentOpt.get().getId())) {
            setFlashError(req, "Unauthorized");
            resp.sendRedirect(req.getContextPath() + "/enrolments/my");
            return;
        }

        enrolmentService.drop(enrolmentId);
        setFlashMessage(req, "Successfully unenrolled from course");
        resp.sendRedirect(req.getContextPath() + "/enrolments/my");
    }

    // ---------- Student: My Enrolments ----------

    private void showMyEnrolments(HttpServletRequest req, HttpServletResponse resp)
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
        Student student = studentOpt.get();

        List<Enrolment> activeEnrolments = enrolmentService.findActiveByStudentId(student.getId());
        List<Enrolment> allEnrolments = enrolmentService.findByStudentId(student.getId());

        req.setAttribute("activeEnrolments", activeEnrolments);
        req.setAttribute("allEnrolments", allEnrolments);
        req.setAttribute("student", student);

        req.getRequestDispatcher("/WEB-INF/jsp/student/my-enrolments.jsp").forward(req, resp);
    }

    // ---------- Admin/Trainer: Course Enrolments ----------

    private void showCourseEnrolments(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || (user.getRole() != com.skillhub.model.Role.ADMIN
                && user.getRole() != com.skillhub.model.Role.TRAINER)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String courseId = req.getParameter("courseId");
        if (ValidationUtil.isBlank(courseId)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Optional<Course> courseOpt = courseService.findById(courseId);
        if (courseOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Trainers can only view their own courses
        if (user.getRole() == com.skillhub.model.Role.TRAINER) {
            com.skillhub.model.Trainer trainer = ((com.skillhub.service.TrainerService)
                    getServletContext().getAttribute("trainerService"))
                    .findByUserId(user.getId()).orElse(null);
            if (trainer == null || !trainer.getId().equals(courseOpt.get().getTrainerId())) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
        }

        List<Enrolment> enrolments = enrolmentService.findActiveByCourseId(courseId);

        req.setAttribute("course", courseOpt.get());
        req.setAttribute("enrolments", enrolments);

        req.getRequestDispatcher("/WEB-INF/jsp/admin/enrolment-list.jsp").forward(req, resp);
    }

    // ---------- Admin: All Enrolments ----------

    private void showAllEnrolments(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.ADMIN) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        List<Enrolment> allEnrolments = enrolmentService.findAll();

        req.setAttribute("enrolments", allEnrolments);
        req.getRequestDispatcher("/WEB-INF/jsp/admin/enrolment-list.jsp").forward(req, resp);
    }

    // ---------- Helpers ----------

    private void setFlashMessage(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_MESSAGE, msg);
    }

    private void setFlashError(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_ERROR, msg);
    }
}