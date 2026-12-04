package com.skillhub.servlet;

import com.skillhub.model.Course;
import com.skillhub.model.User;
import com.skillhub.service.CourseService;
import com.skillhub.service.TrainerService;
import com.skillhub.store.CourseStore;
import com.skillhub.store.TrainerStore;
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
 * Course Servlet: handles course listing (all roles) and CRUD (ADMIN only).
 * <p>
 * URL patterns: {@code /courses/*}
 * <ul>
 *   <li>{@code GET /courses}           → list all active courses (all roles)</li>
 *   <li>{@code GET /courses/list}      → same as above</li>
 *   <li>{@code GET /courses/new}       → show create form (ADMIN)</li>
 *   <li>{@code POST /courses/create}   → create course (ADMIN)</li>
 *   <li>{@code GET /courses/edit}      → show edit form (ADMIN)</li>
 *   <li>{@code POST /courses/update}   → update course (ADMIN)</li>
 *   <li>{@code POST /courses/delete}   → deactivate course (ADMIN)</li>
 * </ul>
 * <p>
 * Uses RequestDispatcher.forward() for controller→view.
 * Uses RequestDispatcher.include() for shared header/footer (via JSP includes).
 */
@WebServlet(name = "CourseServlet", urlPatterns = {"/courses/*"})
public class CourseServlet extends HttpServlet {

    private CourseService courseService;
    private TrainerService trainerService;

    @Override
    public void init() throws ServletException {
        ServletContext ctx = getServletContext();
        CourseStore courseStore = (CourseStore) ctx.getAttribute(Constants.APP_COURSE_STORE);
        TrainerStore trainerStore = (TrainerStore) ctx.getAttribute(Constants.APP_TRAINER_STORE);
        this.courseService = new CourseService(courseStore, trainerStore);
        this.trainerService = new TrainerService(trainerStore, (com.skillhub.store.UserStore) ctx.getAttribute(Constants.APP_USER_STORE));
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/") || pathInfo.equals("/list")) {
            listCourses(req, resp);
        } else {
            switch (pathInfo) {
                case "/new" -> showCreateForm(req, resp);
                case "/edit" -> showEditForm(req, resp);
                default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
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
            case "/create" -> createCourse(req, resp);
            case "/update" -> updateCourse(req, resp);
            case "/delete" -> deleteCourse(req, resp);
            default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ---------- List (all roles) ----------

    private void listCourses(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        List<Course> courses;
        if (user != null && user.getRole() == com.skillhub.model.Role.TRAINER) {
            // Trainer sees only their assigned courses
            com.skillhub.model.Trainer trainer = trainerService.findByUserId(user.getId()).orElse(null);
            if (trainer != null) {
                courses = courseService.findByTrainerId(trainer.getId());
            } else {
                courses = List.of();
            }
        } else {
            // Admin and students see all active courses
            courses = courseService.findActive();
        }

        req.setAttribute("courses", courses);
        req.setAttribute("currentUser", user);
        req.getRequestDispatcher("/WEB-INF/jsp/course-list.jsp").forward(req, resp);
    }

    // ---------- Create (ADMIN) ----------

    private void showCreateForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Populate trainer dropdown
        List<com.skillhub.model.Trainer> trainers = trainerService.findAll();
        req.setAttribute("trainers", trainers);
        req.setAttribute("_csrf", CsrfUtil.getParameterName());
        req.setAttribute("_csrf_token", CsrfUtil.getToken(req.getSession()));

        req.getRequestDispatcher("/WEB-INF/jsp/admin/course-form.jsp").forward(req, resp);
    }

    private void createCourse(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String code = req.getParameter("code");
        String title = req.getParameter("title");
        String description = req.getParameter("description");
        String capacityStr = req.getParameter("capacity");
        String trainerId = req.getParameter("trainerId");

        // Validation
        if (ValidationUtil.isBlank(code) || ValidationUtil.isBlank(title)
                || ValidationUtil.isBlank(capacityStr)) {
            setFlashError(req, "Code, title, and capacity are required");
            resp.sendRedirect(req.getContextPath() + "/courses/new");
            return;
        }
        if (!ValidationUtil.isValidCourseCode(code)) {
            setFlashError(req, "Invalid course code format (e.g., CS101)");
            resp.sendRedirect(req.getContextPath() + "/courses/new");
            return;
        }
        int capacity;
        try {
            capacity = Integer.parseInt(capacityStr);
        } catch (NumberFormatException e) {
            setFlashError(req, "Capacity must be a number");
            resp.sendRedirect(req.getContextPath() + "/courses/new");
            return;
        }
        if (!ValidationUtil.isValidCapacity(capacity)) {
            setFlashError(req, "Capacity must be 1-500");
            resp.sendRedirect(req.getContextPath() + "/courses/new");
            return;
        }

        Course course = new Course();
        course.setCode(code.trim().toUpperCase());
        course.setTitle(title.trim());
        course.setDescription(description != null ? description.trim() : "");
        course.setCapacity(capacity);
        if (ValidationUtil.isNotBlank(trainerId)) {
            course.setTrainerId(trainerId);
        }

        try {
            courseService.create(course);
            setFlashMessage(req, "Course created successfully");
            resp.sendRedirect(req.getContextPath() + "/courses/list");
        } catch (IllegalArgumentException e) {
            setFlashError(req, e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/courses/new");
        }
    }

    // ---------- Edit/Update (ADMIN) ----------

    private void showEditForm(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String id = req.getParameter("id");
        if (ValidationUtil.isBlank(id)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Optional<Course> courseOpt = courseService.findById(id);
        if (courseOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        List<com.skillhub.model.Trainer> trainers = trainerService.findAll();
        req.setAttribute("course", courseOpt.get());
        req.setAttribute("trainers", trainers);
        req.setAttribute("_csrf", CsrfUtil.getParameterName());
        req.setAttribute("_csrf_token", CsrfUtil.getToken(req.getSession()));

        req.getRequestDispatcher("/WEB-INF/jsp/admin/course-form.jsp").forward(req, resp);
    }

    private void updateCourse(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String id = req.getParameter("id");
        String code = req.getParameter("code");
        String title = req.getParameter("title");
        String description = req.getParameter("description");
        String capacityStr = req.getParameter("capacity");
        String trainerId = req.getParameter("trainerId");
        String activeStr = req.getParameter("active");

        if (ValidationUtil.isBlank(id)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Optional<Course> opt = courseService.findById(id);
        if (opt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Course course = opt.get();
        if (ValidationUtil.isNotBlank(code)) course.setCode(code.trim().toUpperCase());
        if (ValidationUtil.isNotBlank(title)) course.setTitle(title.trim());
        if (description != null) course.setDescription(description.trim());
        if (ValidationUtil.isNotBlank(capacityStr)) {
            try {
                course.setCapacity(Integer.parseInt(capacityStr));
            } catch (NumberFormatException ignored) {}
        }
        course.setTrainerId(ValidationUtil.isNotBlank(trainerId) ? trainerId : null);
        if (ValidationUtil.isNotBlank(activeStr)) {
            course.setActive("true".equalsIgnoreCase(activeStr) || "on".equalsIgnoreCase(activeStr));
        }

        try {
            courseService.update(course);
            setFlashMessage(req, "Course updated successfully");
        } catch (IllegalArgumentException e) {
            setFlashError(req, e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/courses/list");
    }

    // ---------- Delete/Deactivate (ADMIN) ----------

    private void deleteCourse(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        String id = req.getParameter("id");
        if (ValidationUtil.isBlank(id)) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        courseService.deactivate(id);
        setFlashMessage(req, "Course deactivated");
        resp.sendRedirect(req.getContextPath() + "/courses/list");
    }

    // ---------- Helpers ----------

    private void setFlashMessage(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_MESSAGE, msg);
    }

    private void setFlashError(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_ERROR, msg);
    }
}