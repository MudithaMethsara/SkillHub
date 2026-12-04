package com.skillhub.servlet;

import com.skillhub.model.Attendance;
import com.skillhub.model.Course;
import com.skillhub.model.Enrolment;
import com.skillhub.model.User;
import com.skillhub.service.AttendanceService;
import com.skillhub.service.CourseService;
import com.skillhub.service.EnrolmentService;
import com.skillhub.store.AttendanceStore;
import com.skillhub.store.CourseStore;
import com.skillhub.store.EnrolmentStore;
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
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

/**
 * Attendance Servlet: handles marking and viewing attendance.
 * <p>
 * URL patterns: {@code /attendance/*}
 * <ul>
 *   <li>{@code GET /attendance/mark}           → trainer: show mark attendance form for a course/date</li>
 *   <li>{@code POST /attendance/mark}          → trainer: submit attendance for a course/date</li>
 *   <li>{@code GET /attendance/view}           → trainer/student/admin: view attendance</li>
 *   <li>{@code GET /attendance/my}             → student: view own attendance</li>
 * </ul>
 */
@WebServlet(name = "AttendanceServlet", urlPatterns = {"/attendance/*"})
public class AttendanceServlet extends HttpServlet {

    private AttendanceService attendanceService;
    private CourseService courseService;
    private EnrolmentService enrolmentService;

    @Override
    public void init() throws ServletException {
        ServletContext ctx = getServletContext();
        AttendanceStore attendanceStore = (AttendanceStore) ctx.getAttribute(Constants.APP_ATTENDANCE_STORE);
        CourseStore courseStore = (CourseStore) ctx.getAttribute(Constants.APP_COURSE_STORE);
        EnrolmentStore enrolmentStore = (EnrolmentStore) ctx.getAttribute(Constants.APP_ENROLMENT_STORE);
        this.attendanceService = new AttendanceService(attendanceStore, enrolmentStore, courseStore);
        this.courseService = new CourseService(courseStore, (com.skillhub.store.TrainerStore) ctx.getAttribute(Constants.APP_TRAINER_STORE));
        this.enrolmentService = new EnrolmentService(enrolmentStore, courseStore, (com.skillhub.store.StudentStore) ctx.getAttribute(Constants.APP_STUDENT_STORE));
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();
        if (pathInfo == null) pathInfo = "/view";

        switch (pathInfo) {
            case "/mark" -> showMarkForm(req, resp);
            case "/view" -> viewAttendance(req, resp);
            case "/my" -> viewMyAttendance(req, resp);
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
            case "/mark" -> markAttendance(req, resp);
            default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ---------- Trainer: Mark Attendance Form ----------

    private void showMarkForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.TRAINER) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String courseId = req.getParameter("courseId");
        String dateStr = req.getParameter("date");

        // Get trainer's courses
        com.skillhub.model.Trainer trainer = ((com.skillhub.service.TrainerService)
                getServletContext().getAttribute("trainerService"))
                .findByUserId(user.getId()).orElse(null);

        if (trainer == null) {
            setFlashError(req, "Trainer profile not found");
            resp.sendRedirect(req.getContextPath() + "/trainer/dashboard");
            return;
        }

        List<Course> trainerCourses = courseService.findByTrainerId(trainer.getId());

        Course selectedCourse = null;
        LocalDate selectedDate = null;
        List<Enrolment> enrolments = List.of();
        Map<String, Attendance> existingAttendance = Map.of();

        if (ValidationUtil.isNotBlank(courseId)) {
            Optional<Course> courseOpt = courseService.findById(courseId);
            if (courseOpt.isPresent() && courseOpt.get().getTrainerId().equals(trainer.getId())) {
                selectedCourse = courseOpt.get();
                enrolments = enrolmentService.findActiveByCourseId(courseId);

                if (ValidationUtil.isNotBlank(dateStr) && ValidationUtil.isValidDate(dateStr)) {
                    selectedDate = LocalDate.parse(dateStr);
                    // Fetch existing attendance for this course/date
                    List<Attendance> records = attendanceService.findByCourseAndDate(courseId, selectedDate);
                    existingAttendance = records.stream()
                            .collect(Collectors.toMap(
                                    a -> a.getEnrolmentId(),
                                    a -> a,
                                    (a1, a2) -> a1
                            ));
                }
            }
        }

        req.setAttribute("trainerCourses", trainerCourses);
        req.setAttribute("selectedCourse", selectedCourse);
        req.setAttribute("selectedDate", selectedDate != null ? selectedDate.format(DateTimeFormatter.ISO_LOCAL_DATE) : "");
        req.setAttribute("enrolments", enrolments);
        req.setAttribute("existingAttendance", existingAttendance);
        req.setAttribute("_csrf", CsrfUtil.getParameterName());
        req.setAttribute("_csrf_token", CsrfUtil.getToken(session));

        req.getRequestDispatcher("/WEB-INF/jsp/trainer/attendance-mark.jsp").forward(req, resp);
    }

    // ---------- Trainer: Submit Attendance ----------

    private void markAttendance(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.TRAINER) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String courseId = req.getParameter("courseId");
        String dateStr = req.getParameter("date");

        if (ValidationUtil.isBlank(courseId) || ValidationUtil.isBlank(dateStr)
                || !ValidationUtil.isValidDate(dateStr)) {
            setFlashError(req, "Course and valid date are required");
            resp.sendRedirect(req.getContextPath() + "/attendance/mark?courseId=" + courseId + "&date=" + dateStr);
            return;
        }

        LocalDate sessionDate = LocalDate.parse(dateStr);

        // Verify trainer owns this course
        com.skillhub.model.Trainer trainer = ((com.skillhub.service.TrainerService)
                getServletContext().getAttribute("trainerService"))
                .findByUserId(user.getId()).orElse(null);

        if (trainer == null) {
            setFlashError(req, "Trainer profile not found");
            resp.sendRedirect(req.getContextPath() + "/trainer/dashboard");
            return;
        }

        Optional<Course> courseOpt = courseService.findById(courseId);
        if (courseOpt.isEmpty() || !courseOpt.get().getTrainerId().equals(trainer.getId())) {
            setFlashError(req, "Unauthorized: not your course");
            resp.sendRedirect(req.getContextPath() + "/trainer/dashboard");
            return;
        }

        // Process each enrolment's attendance
        List<Enrolment> enrolments = enrolmentService.findActiveByCourseId(courseId);
        int marked = 0;
        int errors = 0;

        for (Enrolment enrolment : enrolments) {
            String status = req.getParameter("status_" + enrolment.getId());
            if (ValidationUtil.isNotBlank(status) && ValidationUtil.isValidAttendanceStatus(status)) {
                try {
                    attendanceService.markAttendance(enrolment.getId(), sessionDate, status, user.getId());
                    marked++;
                } catch (IllegalArgumentException e) {
                    errors++;
                }
            }
        }

        if (marked > 0) {
            setFlashMessage(req, "Attendance marked for " + marked + " student(s)");
        }
        if (errors > 0) {
            setFlashError(req, errors + " record(s) had errors");
        }

        // Redirect back to mark form with same course/date (PRG)
        resp.sendRedirect(req.getContextPath() + "/attendance/mark?courseId=" + courseId + "&date=" + dateStr);
    }

    // ---------- View Attendance (Trainer/Admin) ----------

    private void viewAttendance(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || (user.getRole() != com.skillhub.model.Role.TRAINER
                && user.getRole() != com.skillhub.model.Role.ADMIN)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String courseId = req.getParameter("courseId");
        String dateStr = req.getParameter("date");

        List<Course> courses;
        if (user.getRole() == com.skillhub.model.Role.ADMIN) {
            courses = courseService.findAll();
        } else {
            com.skillhub.model.Trainer trainer = ((com.skillhub.service.TrainerService)
                    getServletContext().getAttribute("trainerService"))
                    .findByUserId(user.getId()).orElse(null);
            courses = trainer != null ? courseService.findByTrainerId(trainer.getId()) : List.of();
        }

        List<Attendance> records = List.of();
        Course selectedCourse = null;
        LocalDate selectedDate = null;

        if (ValidationUtil.isNotBlank(courseId)) {
            Optional<Course> courseOpt = courseService.findById(courseId);
            if (courseOpt.isPresent()) {
                selectedCourse = courseOpt.get();

                // Trainer can only view their own courses
                if (user.getRole() == com.skillhub.model.Role.TRAINER) {
                    com.skillhub.model.Trainer trainer = ((com.skillhub.service.TrainerService)
                            getServletContext().getAttribute("trainerService"))
                            .findByUserId(user.getId()).orElse(null);
                    if (trainer == null || !trainer.getId().equals(selectedCourse.getTrainerId())) {
                        resp.sendError(HttpServletResponse.SC_FORBIDDEN);
                        return;
                    }
                }

                if (ValidationUtil.isNotBlank(dateStr) && ValidationUtil.isValidDate(dateStr)) {
                    selectedDate = LocalDate.parse(dateStr);
                    records = attendanceService.findByCourseAndDate(courseId, selectedDate);
                } else {
                    // Show all attendance for this course (grouped by date)
                    records = attendanceService.findAll().stream()
                            .filter(a -> {
                                Optional<Enrolment> e = enrolmentService.findById(a.getEnrolmentId());
                                return e.isPresent() && e.get().getCourseId().equals(courseId);
                            })
                            .toList();
                }
            }
        }

        req.setAttribute("courses", courses);
        req.setAttribute("selectedCourse", selectedCourse);
        req.setAttribute("selectedDate", selectedDate != null ? selectedDate.format(DateTimeFormatter.ISO_LOCAL_DATE) : "");
        req.setAttribute("attendanceRecords", records);

        req.getRequestDispatcher("/WEB-INF/jsp/trainer/attendance-view.jsp").forward(req, resp);
    }

    // ---------- Student: My Attendance ----------

    private void viewMyAttendance(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.STUDENT) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        com.skillhub.service.StudentService studentService = (com.skillhub.service.StudentService)
                getServletContext().getAttribute("studentService");
        Optional<com.skillhub.model.Student> studentOpt = studentService.findByUserId(user.getId());

        if (studentOpt.isEmpty()) {
            setFlashError(req, "Student profile not found");
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }

        com.skillhub.model.Student student = studentOpt.get();
        List<Enrolment> enrolments = enrolmentService.findByStudentId(student.getId());

        // Build attendance map: enrolmentId -> List<Attendance>
        Map<String, List<Attendance>> attendanceByEnrolment = enrolments.stream()
                .collect(Collectors.toMap(
                        Enrolment::getId,
                        e -> attendanceService.findByEnrolmentId(e.getId()),
                        (a1, a2) -> a1
                ));

        req.setAttribute("student", student);
        req.setAttribute("enrolments", enrolments);
        req.setAttribute("attendanceByEnrolment", attendanceByEnrolment);

        req.getRequestDispatcher("/WEB-INF/jsp/student/my-attendance.jsp").forward(req, resp);
    }

    // ---------- Helpers ----------

    private void setFlashMessage(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_MESSAGE, msg);
    }

    private void setFlashError(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_ERROR, msg);
    }
}