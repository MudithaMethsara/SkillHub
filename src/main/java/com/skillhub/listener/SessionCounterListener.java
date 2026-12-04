package com.skillhub.listener;

import com.skillhub.util.Constants;
import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;
import jakarta.servlet.annotation.WebListener;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * HttpSessionListener implementation that tracks active sessions per role in real time.
 * <p>
 * Increments/decrements counters in {@link ServletContext} (application scope) when
 * sessions are created/destroyed. Counters are {@link AtomicInteger} for thread-safety
 * under concurrent login/logout and session expiry.
 * <p>
 * The role is determined from the session attribute {@code userRole} which is set
 * by {@link com.skillhub.filter.AuthenticationFilter} on successful login.
 * <p>
 * Admin dashboard reads these counters to display "Active Sessions" metrics.
 */
@WebListener
public class SessionCounterListener implements HttpSessionListener {

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        // Session just created; role not known yet (login hasn't happened).
        // We only increment total active sessions here.
        ServletContext ctx = se.getSession().getServletContext();
        AtomicInteger total = getCounter(ctx, Constants.APP_ACTIVE_TOTAL);
        total.incrementAndGet();

        // Log for debugging (in production, use SLF4J)
        System.out.println("[SessionCounterListener] Session created: " + se.getSession().getId()
                + " | Total active: " + total.get());
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        // Session invalidated or timed out. Decrement counters based on stored role.
        ServletContext ctx = se.getSession().getServletContext();

        // Retrieve role that was stored in session (set at login)
        String role = (String) se.getSession().getAttribute(Constants.ATTR_USER_ROLE);

        // Decrement total
        AtomicInteger total = getCounter(ctx, Constants.APP_ACTIVE_TOTAL);
        total.decrementAndGet();

        // Decrement role-specific counter if role known
        if (role != null) {
            AtomicInteger roleCounter = switch (role) {
                case Constants.ROLE_ADMIN -> getCounter(ctx, Constants.APP_ACTIVE_ADMINS);
                case Constants.ROLE_TRAINER -> getCounter(ctx, Constants.APP_ACTIVE_TRAINERS);
                case Constants.ROLE_STUDENT -> getCounter(ctx, Constants.APP_ACTIVE_STUDENTS);
                default -> null;
            };
            if (roleCounter != null) {
                roleCounter.decrementAndGet();
            }
        }

        System.out.println("[SessionCounterListener] Session destroyed: " + se.getSession().getId()
                + " | Role: " + role + " | Total active: " + total.get());
    }

    /**
     * Safely retrieves an AtomicInteger counter from ServletContext.
     * Counters are guaranteed to exist because ContextLoaderListener creates them.
     */
    private AtomicInteger getCounter(ServletContext ctx, String name) {
        AtomicInteger counter = (AtomicInteger) ctx.getAttribute(name);
        if (counter == null) {
            // Should never happen if ContextLoaderListener ran first
            counter = new AtomicInteger(0);
            ctx.setAttribute(name, counter);
        }
        return counter;
    }
}