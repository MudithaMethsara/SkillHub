package controller;

import java.io.IOException;
import java.util.List;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Course;
import model.DataStore;
import model.User;

@WebServlet(name = "DashboardServlet", urlPatterns = {"/dashboard"})
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedInUser") : null;

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        DataStore store = (DataStore) getServletContext().getAttribute("dataStore");
        String target;

        switch (user.getRole()) {
            case "ADMIN":
                request.setAttribute("totalUsers", store.getUsers().size());
                request.setAttribute("totalCourses", store.getCourses().size());
                request.setAttribute("activeSessions", getServletContext().getAttribute("activeSessionCount"));
                target = "/WEB-INF/adminDashboard.jsp";
                break;
            case "TRAINER":
                request.setAttribute("courses", store.getCourses());
                target = "/WEB-INF/trainerDashboard.jsp";
                break;
            default:
                List<Course> myCourses = store.getCoursesForStudent(user.getId());
                request.setAttribute("myCourses", myCourses);
                target = "/WEB-INF/studentDashboard.jsp";
                break;
        }

        RequestDispatcher rd = request.getRequestDispatcher(target);
        rd.forward(request, response);
    }
}