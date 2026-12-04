package com.skillhub.servlet;

import com.skillhub.model.AttendanceRecord;
import com.skillhub.model.Course;
import com.skillhub.model.User;
import com.skillhub.store.DataStore;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

/**
 * Role-aware dashboard (maps to /dashboard).
 * Normal request  -> RequestDispatcher.forward to dashboard.jsp.
 * /dashboard?fragment=stats -> RequestDispatcher.include of the stats banner only (partial refresh endpoint).
 */
public class DashboardServlet extends BaseServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        DataStore st = store();

        req.setAttribute("totalStudents", st.getStudentCount());
        req.setAttribute("totalTrainers", st.getTrainerCount());
        req.setAttribute("totalCourses", st.getCourseCount());
        req.setAttribute("totalEnrolments", st.getEnrolmentCount());
        req.setAttribute("markedToday", st.attendanceMarkedOn(LocalDate.now()));

        switch (user.getRole()) {
            case ADMIN:
                req.setAttribute("recentStudents", st.recentStudents(5));
                req.setAttribute("courses", st.getCourses());
                req.setAttribute("counts", st.enrolmentCounts());
                break;
            case TRAINER:
                List<Course> mine = st.coursesForTrainer(user.getRefId());
                req.setAttribute("myCourses", mine);
                req.setAttribute("counts", st.enrolmentCounts());
                req.setAttribute("myStudentCount", st.studentsForTrainer(user.getRefId()).size());
                break;
            default: // STUDENT
                req.setAttribute("myCourses", st.coursesForStudent(user.getRefId()));
                List<AttendanceRecord> recs = st.attendanceForStudent(user.getRefId());
                int attended = 0;
                for (AttendanceRecord a : recs) {
                    if (!AttendanceRecord.ABSENT.equals(a.getStatus())) {
                        attended++;
                    }
                }
                req.setAttribute("attTotal", recs.size());
                req.setAttribute("attAttended", attended);
                req.setAttribute("attRate", recs.isEmpty() ? 0 : (attended * 100) / recs.size());
        }

        if ("stats".equals(req.getParameter("fragment"))) {
            resp.setContentType("text/html;charset=UTF-8");
            RequestDispatcher rd = req.getRequestDispatcher(VIEWS + "fragments/stats-banner.jsp");
            rd.include(req, resp);          // <-- RequestDispatcher.include
            return;
        }
        forward(req, resp, "dashboard.jsp"); // <-- RequestDispatcher.forward
    }
}
