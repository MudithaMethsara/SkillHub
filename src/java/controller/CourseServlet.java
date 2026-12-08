package controller;

import java.io.IOException;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.DataStore;
import model.User;

@WebServlet(name = "CourseServlet", urlPatterns = {"/courses"})
public class CourseServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        DataStore store = (DataStore) getServletContext().getAttribute("dataStore");
        request.setAttribute("allCourses", store.getCourses());

        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/courses.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedInUser") : null;

        if (user == null || !"STUDENT".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only students can enrol in courses.");
            return;
        }

        String courseIdStr = request.getParameter("courseId");
        if (courseIdStr == null || courseIdStr.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Course ID is required.");
            return;
        }

        int courseId;
        try {
            courseId = Integer.parseInt(courseIdStr.trim());
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid course ID.");
            return;
        }

        DataStore store = (DataStore) getServletContext().getAttribute("dataStore");
        if (store.findCourseById(courseId) == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Course not found.");
            return;
        }

        store.enrollStudent(user.getId(), courseId);

        request.setAttribute("successMessage", "Successfully enrolled in course!");
        request.setAttribute("allCourses", store.getCourses());

        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/courses.jsp");
        rd.include(request, response);
    }
}