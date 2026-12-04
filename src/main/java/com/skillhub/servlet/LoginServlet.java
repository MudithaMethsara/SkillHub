package com.skillhub.servlet;

import com.skillhub.listener.AppContextListener;
import com.skillhub.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

/** Authenticates users and creates the HttpSession (maps to /login). */
public class LoginServlet extends BaseServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (currentUser(req) != null) {
            redirect(req, resp, "/dashboard");
            return;
        }
        String msg = trim(req.getParameter("msg"));
        if ("login_required".equals(msg)) {
            req.setAttribute("info", "Please sign in to continue.");
        } else if ("loggedout".equals(msg)) {
            req.setAttribute("info", "You have been signed out successfully.");
        } else if ("registered".equals(msg)) {
            req.setAttribute("info", "Registration complete - you can now sign in with your new account.");
        } else if ("timeout".equals(msg)) {
            req.setAttribute("info", "Your session expired. Please sign in again.");
        }
        forward(req, resp, "login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = trim(req.getParameter("username"));
        String password = req.getParameter("password");

        User user = (username.isEmpty() || password == null || password.isEmpty())
                ? null : store().authenticate(username, password);

        if (user == null) {
            req.setAttribute("error", "Invalid username or password.");
            req.setAttribute("username", username);
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            forward(req, resp, "login.jsp");
            return;
        }

        // Prevent session fixation: discard any old session and issue a brand new one.
        HttpSession old = req.getSession(false);
        if (old != null) {
            old.invalidate();
        }
        HttpSession session = req.getSession(true);
        session.setAttribute("user", user);
        session.setAttribute("role", user.getRole().name());
        session.setAttribute("loginTime", LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm")));
        session.setAttribute("csrfToken", UUID.randomUUID().toString());

        AtomicInteger logins = (AtomicInteger) getServletContext().getAttribute(AppContextListener.TOTAL_LOGINS);
        if (logins != null) {
            logins.incrementAndGet();
        }
        getServletContext().log("[SkillHub] Login OK: " + user.getUsername() + " (" + user.getRole() + ")");
        redirect(req, resp, "/dashboard");
    }
}
