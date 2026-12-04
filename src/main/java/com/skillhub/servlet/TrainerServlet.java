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
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** Trainer directory, programme assignments, and (admin) trainer creation / assignment (maps to /trainers). */
public class TrainerServlet extends BaseServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        DataStore st = store();
        Map<String, List<Course>> byTrainer = new HashMap<>();
        for (Trainer t : st.getTrainers()) {
            byTrainer.put(t.getId(), st.coursesForTrainer(t.getId()));
        }
        req.setAttribute("trainers", st.getTrainers());
        req.setAttribute("coursesByTrainer", byTrainer);
        req.setAttribute("allCourses", st.getCourses());
        forward(req, resp, "trainers.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = currentUser(req);
        if (user.getRole() != Role.ADMIN) {
            deny(req, resp, "Only administrators can manage trainers.");
            return;
        }
        DataStore st = store();
        String action = trim(req.getParameter("action"));

        if ("assign".equals(action)) {
            String courseId = trim(req.getParameter("courseId"));
            String trainerId = trim(req.getParameter("trainerId"));
            if (st.assignTrainer(courseId, trainerId)) {
                flash(req, "success", st.getTrainer(trainerId).getName() + " is now assigned to "
                        + st.getCourse(courseId).getTitle() + ".");
            } else {
                flash(req, "error", "Could not assign that trainer to that programme.");
            }
        } else if ("add".equals(action)) {
            String name = trim(req.getParameter("name"));
            String speciality = trim(req.getParameter("speciality"));
            String email = trim(req.getParameter("email"));
            String bio = trim(req.getParameter("bio"));
            if (name.length() < 2 || speciality.isEmpty() || !email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
                flash(req, "error", "Provide a name, speciality and a valid email for the trainer.");
            } else {
                Trainer t = st.addTrainer(name, speciality, email, bio);
                flash(req, "success", "Trainer " + t.getId() + " (" + t.getName() + ") added.");
            }
        } else {
            flash(req, "error", "Unknown action.");
        }
        redirect(req, resp, "/trainers");
    }
}
