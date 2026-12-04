package com.skillhub.servlet;

import com.skillhub.model.AttendanceRecord;
import com.skillhub.model.Course;
import com.skillhub.model.Role;
import com.skillhub.model.Student;
import com.skillhub.model.User;
import com.skillhub.store.DataStore;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Attendance (maps to /attendance).
 * ADMIN / TRAINER : choose programme + date, mark the roster, review history (trainers: own programmes only).
 * STUDENT         : read-only view of their own records.
 */
public class AttendanceServlet extends BaseServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        DataStore st = store();

        Map<String, String> courseTitles = new HashMap<>();
        for (Course c : st.getCourses()) {
            courseTitles.put(c.getId(), c.getTitle());
        }
        req.setAttribute("courseTitles", courseTitles);
        req.setAttribute("today", LocalDate.now().toString());

        if (user.getRole() == Role.STUDENT) {
            List<AttendanceRecord> mine = st.attendanceForStudent(user.getRefId());
            int attended = 0;
            for (AttendanceRecord a : mine) {
                if (!AttendanceRecord.ABSENT.equals(a.getStatus())) {
                    attended++;
                }
            }
            req.setAttribute("myRecords", mine);
            req.setAttribute("attRate", mine.isEmpty() ? 0 : (attended * 100) / mine.size());
            forward(req, resp, "attendance.jsp");
            return;
        }

        // Staff view
        List<Course> selectable = (user.getRole() == Role.ADMIN)
                ? st.getCourses() : st.coursesForTrainer(user.getRefId());
        req.setAttribute("selectable", selectable);

        LocalDate date = parseDate(req.getParameter("date"));
        req.setAttribute("date", date.toString());

        Course selected = null;
        String courseId = trim(req.getParameter("courseId"));
        for (Course c : selectable) {
            if (c.getId().equals(courseId)) {
                selected = c;
            }
        }
        if (selected == null && !selectable.isEmpty() && courseId.isEmpty()) {
            selected = selectable.get(0);
        }
        if (selected == null && !courseId.isEmpty()) {
            deny(req, resp, "You are not assigned to that programme.");
            return;
        }

        if (selected != null) {
            Map<String, String> studentNames = new HashMap<>();
            List<Student> roster = st.studentsInCourse(selected.getId());
            for (Student s : st.getStudents()) {
                studentNames.put(s.getId(), s.getFullName());
            }
            req.setAttribute("selected", selected);
            req.setAttribute("roster", roster);
            req.setAttribute("recordMap", st.attendanceOn(selected.getId(), date));
            req.setAttribute("history", st.attendanceForCourse(selected.getId()));
            req.setAttribute("studentNames", studentNames);
        }
        forward(req, resp, "attendance.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        DataStore st = store();
        String courseId = trim(req.getParameter("courseId"));
        Course course = st.getCourse(courseId);

        if (user.getRole() == Role.STUDENT) {
            deny(req, resp, "Students cannot record attendance.");
            return;
        }
        if (course == null) {
            flash(req, "error", "Programme not found.");
            redirect(req, resp, "/attendance");
            return;
        }
        if (user.getRole() == Role.TRAINER && !user.getRefId().equals(course.getTrainerId())) {
            deny(req, resp, "You can only record attendance for programmes assigned to you.");
            return;
        }

        LocalDate date = parseDate(req.getParameter("date"));
        if (date.isAfter(LocalDate.now())) {
            flash(req, "error", "Attendance cannot be recorded for a future date.");
            redirect(req, resp, "/attendance?courseId=" + courseId);
            return;
        }

        int saved = 0;
        for (Student s : st.studentsInCourse(courseId)) {
            String status = trim(req.getParameter("status_" + s.getId()));
            if (AttendanceRecord.isValidStatus(status)) {
                st.markAttendance(courseId, date, s.getId(), status, user.getUsername());
                saved++;
            }
        }
        flash(req, saved > 0 ? "success" : "info",
                saved > 0 ? "Attendance saved for " + saved + " student(s) on " + date + "."
                          : "No students to record for this programme.");
        redirect(req, resp, "/attendance?courseId=" + courseId + "&date=" + date);
    }

    private static LocalDate parseDate(String s) {
        try {
            return (s == null || s.trim().isEmpty()) ? LocalDate.now() : LocalDate.parse(s.trim());
        } catch (DateTimeParseException e) {
            return LocalDate.now();
        }
    }
}
