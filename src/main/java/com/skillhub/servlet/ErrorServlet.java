package com.skillhub.servlet;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** Target of the web.xml error-page mappings (400/403/404/500 and java.lang.Throwable). */
public class ErrorServlet extends BaseServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer code = (Integer) req.getAttribute("javax.servlet.error.status_code");
        String uri = (String) req.getAttribute("javax.servlet.error.request_uri");
        Throwable ex = (Throwable) req.getAttribute("javax.servlet.error.exception");
        if (code == null) {
            code = 404; // direct visit to /error-handler
        }

        String title;
        String message;
        switch (code) {
            case 400: title = "Bad request";    message = "The request could not be understood by the server."; break;
            case 403: title = "Access denied";  message = "You do not have permission to view this resource."; break;
            case 404: title = "Page not found"; message = "The page you requested does not exist or has moved."; break;
            default:  title = "Something went wrong";
                      message = "An unexpected error occurred. Please try again or contact the administrator.";
        }
        if (ex != null) {
            getServletContext().log("[SkillHub] Unhandled exception at " + uri, ex);
            req.setAttribute("errorType", ex.getClass().getSimpleName()); // never expose stack traces
        }

        req.setAttribute("errorCode", code);
        req.setAttribute("errorTitle", title);
        req.setAttribute("errorMessage", message);
        req.setAttribute("errorUri", uri);
        resp.setStatus(code);
        if (code == 403) {
            req.setAttribute("reason", message);
            forward(req, resp, "access-denied.jsp");
        } else {
            forward(req, resp, "error.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doGet(req, resp);
    }
}
