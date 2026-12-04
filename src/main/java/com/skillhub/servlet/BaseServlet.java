package com.skillhub.servlet;

import com.skillhub.listener.AppContextListener;
import com.skillhub.model.User;
import com.skillhub.store.DataStore;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/** Shared helpers: store lookup (application scope), current user (session scope), forward, flash messages. */
public abstract class BaseServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected static final String VIEWS = "/WEB-INF/views/";

    /** The shared in-memory repository held in the ServletContext (application scope). */
    protected DataStore store() {
        return (DataStore) getServletContext().getAttribute(AppContextListener.STORE);
    }

    protected User currentUser(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s == null) ? null : (User) s.getAttribute("user");
    }

    /** RequestDispatcher.forward to a JSP under /WEB-INF/views (never directly reachable by URL). */
    protected void forward(HttpServletRequest req, HttpServletResponse resp, String view)
            throws ServletException, IOException {
        moveFlash(req);
        req.getRequestDispatcher(VIEWS + view).forward(req, resp);
    }

    protected void redirect(HttpServletRequest req, HttpServletResponse resp, String path) throws IOException {
        resp.sendRedirect(req.getContextPath() + path);
    }

    protected void deny(HttpServletRequest req, HttpServletResponse resp, String reason)
            throws ServletException, IOException {
        req.setAttribute("reason", reason);
        resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
        forward(req, resp, "access-denied.jsp");
    }

    /** Stores a one-shot message in the session (survives a redirect). type: success | error | info. */
    protected void flash(HttpServletRequest req, String type, String message) {
        HttpSession s = req.getSession(true);
        s.setAttribute("flash", message);
        s.setAttribute("flashType", type);
    }

    /** Moves the flash message from the session to request scope so the JSP shows it exactly once. */
    protected void moveFlash(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s != null && s.getAttribute("flash") != null) {
            req.setAttribute("flash", s.getAttribute("flash"));
            req.setAttribute("flashType", s.getAttribute("flashType"));
            s.removeAttribute("flash");
            s.removeAttribute("flashType");
        }
    }

    protected static String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
