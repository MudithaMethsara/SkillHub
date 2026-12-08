/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import java.io.IOException;
import java.io.PrintWriter;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.DataStore;
import model.User;

/**
 *
 * @author RedWolf
 */
@WebServlet(name = "AttendanceServlet", urlPatterns = {"/attendance"})
public class AttendanceServlet extends HttpServlet {

   @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        DataStore store = (DataStore) getServletContext().getAttribute("dataStore");
        request.setAttribute("courses", store.getCourses());
        request.setAttribute("students", store.getUsers());

        RequestDispatcher rd = request.getRequestDispatcher("/attendance.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedInUser") : null;

        if (user == null || "STUDENT".equals(user.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only trainers/admins can mark attendance.");
            return;
        }

        int studentId = Integer.parseInt(request.getParameter("studentId"));
        int courseId = Integer.parseInt(request.getParameter("courseId"));
        String status = request.getParameter("status");

        DataStore store = (DataStore) getServletContext().getAttribute("dataStore");
        store.markAttendance(studentId, courseId, status);

        request.setAttribute("successMessage", "Attendance recorded.");
        request.setAttribute("courses", store.getCourses());
        request.setAttribute("students", store.getUsers());

        RequestDispatcher rd = request.getRequestDispatcher("/attendance.jsp");
        rd.forward(request, response);
    }
}
