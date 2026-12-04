package com.skillhub.listener;

import com.skillhub.store.DataStore;
import com.skillhub.store.SeedData;

import javax.servlet.ServletContext;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * ServletContextListener: runs once when the web application starts / stops.
 * It creates the in-memory DataStore, seeds it, and publishes shared metadata
 * in APPLICATION scope (the ServletContext).
 */
public class AppContextListener implements ServletContextListener {

    public static final String STORE = "store";
    public static final String ACTIVE_SESSIONS = "activeSessions";
    public static final String TOTAL_LOGINS = "totalLogins";

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();

        ctx.setAttribute("academyName", init(ctx, "academyName", "SkillHub Training Academy"));
        ctx.setAttribute("academyTagline", init(ctx, "academyTagline", "Technology, business and professional skills"));
        ctx.setAttribute("currency", init(ctx, "currency", "USD"));
        ctx.setAttribute("startedAt", LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm")));

        DataStore store = new DataStore();
        SeedData.populate(store);
        ctx.setAttribute(STORE, store);

        ctx.setAttribute(ACTIVE_SESSIONS, new AtomicInteger(0));
        ctx.setAttribute(TOTAL_LOGINS, new AtomicInteger(0));

        ctx.log("[SkillHub] Context initialised: " + store.getCourseCount() + " programmes, "
                + store.getTrainerCount() + " trainers, " + store.getStudentCount() + " students seeded.");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        ctx.removeAttribute(STORE);
        ctx.removeAttribute(ACTIVE_SESSIONS);
        ctx.removeAttribute(TOTAL_LOGINS);
        ctx.log("[SkillHub] Context destroyed - in-memory data released.");
    }

    private static String init(ServletContext ctx, String name, String fallback) {
        String v = ctx.getInitParameter(name);
        return (v == null || v.trim().isEmpty()) ? fallback : v.trim();
    }
}
