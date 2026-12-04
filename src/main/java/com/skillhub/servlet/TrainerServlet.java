package com.skillhub.servlet;

import com.skillhub.model.Course;
import com.skillhub.model.Trainer;
import com.skillhub.model.User;
import com.skillhub.service.CourseService;
import com.skillhub.service.TrainerService;
import com.skillhub.store.CourseStore;
import com.skillhub.store.TrainerStore;
import com.skillhub.util.Constants;
import com.skillhub.util.CsrfUtil;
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
 * Trainer Servlet: trainer dashboard and assigned courses.
 * <p>
 * URL patterns: {@code /trainer/*}
 * <ul>
 *   <li>{@code GET /trainer/dashboard}     → trainer dashboard with stats</li>
 *   <li>{@code GET /trainer/courses}       → list assigned courses</li>
 * </ul>
 */
@WebServlet(name = "TrainerServlet", urlPatterns = {"/trainer/*"})
public class TrainerServlet extends HttpServlet {

    private TrainerService trainerService;
    private CourseService courseService;

    @Override
    public void init() throws ServletException {
        ServletContext ctx = getServletContext();
        TrainerStore trainerStore = (TrainerStore) ctx.getAttribute(Constants.APP_TRAINER_STORE);
        CourseStore courseStore = (CourseStore) ctx.getAttribute(Constants.APP_COURSE_STORE);
        this.trainerService = new TrainerService(trainerStore, (com.skillhub.store.UserStore) ctx.getAttribute(Constants.APP_USER_STORE));
        this.courseService = new CourseService(courseStore, trainerStore);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();
        if (pathInfo == null) pathInfo = "/dashboard";

        switch (pathInfo) {
            case "/dashboard" -> dashboard(req, resp);
            case "/courses" -> listCourses(req, resp);
            default -> resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    // ---------- Dashboard ----------

    private void dashboard(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.TRAINER) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Optional<Trainer> trainerOpt = trainerService.findByUserId(user.getId());
        if (trainerOpt.isEmpty()) {
            setFlashError(req, "Trainer profile not found");
            resp.sendRedirect(req.getContextPath() + "/auth/logout");
            return;
        }

        Trainer trainer = trainerOpt.get();
        List<Course> courses = courseService.findByTrainerId(trainer.getId());

        // Count active students across all courses
        com.skillhub.service.EnrolmentService enrolmentService = (com.skillhub.service.EnrolmentService)
                getServletContext().getAttribute("enrolmentService");
        int totalEnrolled = courses.stream()
                .mapToInt(c -> enrolmentService.findActiveByCourseId(c.getId()).size())
                .sum();

        req.setAttribute("trainer", trainer);
        req.setAttribute("courses", courses);
        req.setAttribute("courseCount", courses.size());
        req.setAttribute("totalEnrolled", totalEnrolled);

        req.getRequestDispatcher("/WEB-INF/jsp/trainer/dashboard.jsp").forward(req, resp);
    }

    // ---------- Assigned Courses ----------

    private void listCourses(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute(Constants.ATTR_CURRENT_USER) : null;

        if (user == null || user.getRole() != com.skillhub.model.Role.TRAINER) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        Optional<Trainer> trainerOpt = trainerService.findByUserId(user.getId());
        if (trainerOpt.isEmpty()) {
            setFlashError(req, "Trainer profile not found");
            resp.sendRedirect(req.getContextPath() + "/trainer/dashboard");
            return;
        }

        Trainer trainer = trainerOpt.get();
        List<Course> courses = courseService.findByTrainerId(trainer.getId());

        req.setAttribute("trainer", trainer);
        req.setAttribute("courses", courses);

        req.getRequestDispatcher("/WEB-INF/jsp/trainer/course-list.jsp").forward(req, resp);
    }

    // ---------- Helpers ----------

    private void setFlashMessage(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_MESSAGE, msg);
    }

    private void setFlashError(HttpServletRequest req, String msg) {
        req.getSession().setAttribute(Constants.ATTR_FLASH_ERROR, msg);
    }
}