/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import java.io.IOException;
import java.io.PrintWriter;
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

/**
 *
 * @author RedWolf
 */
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
                target = "/adminDashboard.jsp";
                break;
            case "TRAINER":
                request.setAttribute("courses", store.getCourses());
                target = "/trainerDashboard.jsp";
                break;
            default: // STUDENT
                List<Course> myCourses = store.getCoursesForStudent(user.getId());
                request.setAttribute("myCourses", myCourses);
                target = "/studentDashboard.jsp";
                break;
        }

        RequestDispatcher rd = request.getRequestDispatcher(target);
        rd.forward(request, response);
    }

}
