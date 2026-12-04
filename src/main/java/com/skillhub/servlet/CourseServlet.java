package com.skillhub.servlet;

import com.skillhub.model.Course;
import com.skillhub.model.Role;
import com.skillhub.model.Trainer;
import com.skillhub.model.User;
import com.skillhub.store.DataStore;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;

/** Programme catalogue, student enrolment/withdrawal and admin course creation (maps to /courses). */
public class CourseServlet extends BaseServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        DataStore st = store();

        String category = trim(req.getParameter("category"));
        String q = trim(req.getParameter("q")).toLowerCase();

        Set<String> categories = new TreeSet<>();
        List<Course> shown = new ArrayList<>();
        for (Course c : st.getCourses()) {
            categories.add(c.getCategory());
            boolean catOk = category.isEmpty() || category.equals(c.getCategory());
            boolean qOk = q.isEmpty() || c.getTitle().toLowerCase().contains(q)
                    || c.getDescription().toLowerCase().contains(q);
            if (catOk && qOk) {
                shown.add(c);
            }
        }

        Map<String, String> trainerNames = new HashMap<>();
        for (Trainer t : st.getTrainers()) {
            trainerNames.put(t.getId(), t.getName());
        }

        Set<String> myCourseIds = new HashSet<>();
        if (user.getRole() == Role.STUDENT) {
            for (Course c : st.coursesForStudent(user.getRefId())) {
                myCourseIds.add(c.getId());
            }
        }

        req.setAttribute("courses", shown);
        req.setAttribute("categories", categories);
        req.setAttribute("selectedCategory", category);
        req.setAttribute("q", trim(req.getParameter("q")));
        req.setAttribute("counts", st.enrolmentCounts());
        req.setAttribute("trainerNames", trainerNames);
        req.setAttribute("myCourseIds", myCourseIds);
        req.setAttribute("trainers", st.getTrainers());
        forward(req, resp, "courses.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        DataStore st = store();
        String action = trim(req.getParameter("action"));
        String courseId = trim(req.getParameter("courseId"));

        switch (action) {
            case "enrol": {
                if (user.getRole() != Role.STUDENT) {
                    deny(req, resp, "Only students can enrol in programmes.");
                    return;
                }
                String err = st.enrol(user.getRefId(), courseId);
                if (err == null) {
                    flash(req, "success", "You are now enrolled in " + st.getCourse(courseId).getTitle() + ".");
                } else {
                    flash(req, "error", err);
                }
                break;
            }
            case "drop": {
                if (user.getRole() != Role.STUDENT) {
                    deny(req, resp, "Only students can withdraw from programmes.");
                    return;
                }
                if (st.drop(user.getRefId(), courseId)) {
                    flash(req, "info", "You have withdrawn from the programme.");
                } else {
                    flash(req, "error", "You were not enrolled in that programme.");
                }
                break;
            }
            case "add": {
                if (user.getRole() != Role.ADMIN) {
                    deny(req, resp, "Only administrators can create programmes.");
                    return;
                }
                String title = trim(req.getParameter("title"));
                String category = trim(req.getParameter("category"));
                String description = trim(req.getParameter("description"));
                try {
                    int weeks = Integer.parseInt(trim(req.getParameter("weeks")));
                    double fee = Double.parseDouble(trim(req.getParameter("fee")));
                    int capacity = Integer.parseInt(trim(req.getParameter("capacity")));
                    if (title.isEmpty() || category.isEmpty() || description.isEmpty()
                            || weeks < 1 || weeks > 104 || fee < 0 || capacity < 1 || capacity > 500) {
                        throw new NumberFormatException("range");
                    }
                    Course c = st.addCourse(title, category, description, weeks, fee, capacity,
                            trim(req.getParameter("trainerId")));
                    flash(req, "success", "Programme " + c.getId() + " - " + c.getTitle() + " created.");
                } catch (NumberFormatException e) {
                    flash(req, "error", "Please complete all fields with valid values (weeks 1-104, fee >= 0, capacity 1-500).");
                }
                break;
            }
            default:
                flash(req, "error", "Unknown action.");
        }
        redirect(req, resp, "/courses");
    }
}
