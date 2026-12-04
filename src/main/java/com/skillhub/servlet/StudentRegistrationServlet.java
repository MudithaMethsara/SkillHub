package com.skillhub.servlet;

import com.skillhub.model.Role;
import com.skillhub.model.Student;
import com.skillhub.model.User;
import com.skillhub.store.DataStore;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

/**
 * Student registration and profile management.
 *   /register  (public)    - self-registration form
 *   /students  (protected) - admin registers/lists students, trainers see their students,
 *                            students manage their own profile.
 */
public class StudentRegistrationServlet extends BaseServlet {

    private static final long serialVersionUID = 1L;
    private static final Pattern EMAIL = Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    private static final Pattern PHONE = Pattern.compile("^[+0-9 ()-]{7,20}$");
    private static final Pattern USERNAME = Pattern.compile("^[A-Za-z0-9_]{3,20}$");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        boolean publicMode = "/register".equals(req.getServletPath());
        User user = currentUser(req);
        if (publicMode && user != null) {
            redirect(req, resp, "/students");
            return;
        }
        showPage(req, resp, publicMode, user, new HashMap<String, String>(), new ArrayList<String>());
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        boolean publicMode = "/register".equals(req.getServletPath());
        User user = currentUser(req);
        DataStore st = store();

        if (publicMode) {
            if (user != null) {
                redirect(req, resp, "/students");
                return;
            }
            handleCreate(req, resp, true, null);
            return;
        }

        String action = trim(req.getParameter("action"));
        if ("create".equals(action)) {
            if (user.getRole() != Role.ADMIN) {
                deny(req, resp, "Only administrators can register students.");
                return;
            }
            handleCreate(req, resp, false, user);
        } else if ("update".equals(action)) {
            String id = trim(req.getParameter("studentId"));
            boolean own = user.getRole() == Role.STUDENT && id.equals(user.getRefId());
            if (!(own || user.getRole() == Role.ADMIN)) {
                deny(req, resp, "You can only update your own profile.");
                return;
            }
            String email = trim(req.getParameter("email"));
            String phone = trim(req.getParameter("phone"));
            if (st.getStudent(id) == null) {
                flash(req, "error", "Student not found.");
            } else if (!EMAIL.matcher(email).matches() || !PHONE.matcher(phone).matches()) {
                flash(req, "error", "Enter a valid email address and phone number.");
            } else {
                st.updateStudentContact(id, email, phone);
                flash(req, "success", "Contact details updated.");
            }
            redirect(req, resp, "/students");
        } else {
            flash(req, "error", "Unknown action.");
            redirect(req, resp, "/students");
        }
    }

    private void handleCreate(HttpServletRequest req, HttpServletResponse resp, boolean publicMode, User user)
            throws ServletException, IOException {
        DataStore st = store();
        Map<String, String> form = new HashMap<>();
        for (String f : new String[]{"fullName", "email", "phone", "interest", "username"}) {
            form.put(f, trim(req.getParameter(f)));
        }
        String password = req.getParameter("password") == null ? "" : req.getParameter("password");
        String confirm = req.getParameter("confirm") == null ? "" : req.getParameter("confirm");

        List<String> errors = new ArrayList<>();
        if (form.get("fullName").length() < 2 || form.get("fullName").length() > 60) {
            errors.add("Full name must be 2-60 characters.");
        }
        if (!EMAIL.matcher(form.get("email")).matches()) {
            errors.add("Enter a valid email address.");
        }
        if (!PHONE.matcher(form.get("phone")).matches()) {
            errors.add("Enter a valid phone number (7-20 digits, may include + ( ) - and spaces).");
        }
        if (form.get("interest").isEmpty()) {
            errors.add("Choose a programme area of interest.");
        }
        if (!USERNAME.matcher(form.get("username")).matches()) {
            errors.add("Username must be 3-20 letters, digits or underscores.");
        } else if (st.usernameTaken(form.get("username"))) {
            errors.add("That username is already taken.");
        }
        if (password.length() < 6) {
            errors.add("Password must be at least 6 characters.");
        }
        if (!password.equals(confirm)) {
            errors.add("Passwords do not match.");
        }

        if (!errors.isEmpty()) {
            resp.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            showPage(req, resp, publicMode, user, form, errors);
            return;
        }

        try {
            Student s = st.registerStudent(form.get("fullName"), form.get("email"), form.get("phone"),
                    form.get("interest"), form.get("username"), password);
            if (publicMode) {
                redirect(req, resp, "/login?msg=registered");
            } else {
                flash(req, "success", "Student " + s.getId() + " (" + s.getFullName() + ") registered.");
                redirect(req, resp, "/students");
            }
        } catch (IllegalArgumentException e) { // lost a race on the username
            errors.add(e.getMessage());
            resp.setStatus(HttpServletResponse.SC_CONFLICT);
            showPage(req, resp, publicMode, user, form, errors);
        }
    }

    private void showPage(HttpServletRequest req, HttpServletResponse resp, boolean publicMode, User user,
                          Map<String, String> form, List<String> errors) throws ServletException, IOException {
        DataStore st = store();
        List<Student> students;
        if (publicMode || user == null) {
            students = new ArrayList<>();
        } else if (user.getRole() == Role.ADMIN) {
            students = st.getStudents();
        } else if (user.getRole() == Role.TRAINER) {
            students = st.studentsForTrainer(user.getRefId());
        } else {
            students = new ArrayList<>();
            Student me = st.getStudent(user.getRefId());
            if (me != null) {
                students.add(me);
            }
        }
        req.setAttribute("publicMode", publicMode);
        req.setAttribute("formAction", publicMode ? "/register" : "/students");
        req.setAttribute("students", students);
        req.setAttribute("form", form);
        req.setAttribute("errors", errors);
        forward(req, resp, "register-student.jsp");
    }
}
