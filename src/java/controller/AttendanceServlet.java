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

@WebServlet(name = "AttendanceServlet", urlPatterns = {"/attendance"})
public class AttendanceServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        DataStore store = (DataStore) getServletContext().getAttribute("dataStore");
        request.setAttribute("courses", store.getCourses());
        request.setAttribute("students", store.getUsers());

        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/attendance.jsp");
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

        String studentIdStr = request.getParameter("studentId");
        String courseIdStr = request.getParameter("courseId");
        String status = request.getParameter("status");

        if (studentIdStr == null || studentIdStr.trim().isEmpty()
                || courseIdStr == null || courseIdStr.trim().isEmpty()
                || status == null || status.trim().isEmpty()) {
            request.setAttribute("errorMessage", "All fields are required.");
            doGet(request, response);
            return;
        }

        int studentId, courseId;
        try {
            studentId = Integer.parseInt(studentIdStr.trim());
            courseId = Integer.parseInt(courseIdStr.trim());
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "Invalid student or course ID.");
            doGet(request, response);
            return;
        }

        DataStore store = (DataStore) getServletContext().getAttribute("dataStore");
        if (store.findUserById(studentId) == null || store.findCourseById(courseId) == null) {
            request.setAttribute("errorMessage", "Student or course not found.");
            doGet(request, response);
            return;
        }

        if (!"PRESENT".equals(status) && !"ABSENT".equals(status)) {
            request.setAttribute("errorMessage", "Invalid status value.");
            doGet(request, response);
            return;
        }

        store.markAttendance(studentId, courseId, status);

        request.setAttribute("successMessage", "Attendance recorded.");
        request.setAttribute("courses", store.getCourses());
        request.setAttribute("students", store.getUsers());

        RequestDispatcher rd = request.getRequestDispatcher("/WEB-INF/attendance.jsp");
        rd.forward(request, response);
    }
}