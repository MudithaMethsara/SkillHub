package com.skillhub.listener;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpSessionEvent;
import javax.servlet.http.HttpSessionListener;
import java.util.concurrent.atomic.AtomicInteger;

/** HttpSessionListener: keeps an application-wide count of live sessions in the ServletContext. */
public class SessionCounterListener implements HttpSessionListener {

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        AtomicInteger counter = counter(se.getSession().getServletContext());
        if (counter != null) {
            int n = counter.incrementAndGet();
            se.getSession().getServletContext().log("[SkillHub] Session created. Active sessions = " + n);
        }
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        ServletContext ctx = se.getSession().getServletContext();
        AtomicInteger counter = counter(ctx);
        if (counter != null) {
            int n = counter.updateAndGet(v -> v > 0 ? v - 1 : 0);
            ctx.log("[SkillHub] Session destroyed. Active sessions = " + n);
        }
    }

    private static AtomicInteger counter(ServletContext ctx) {
        Object o = ctx.getAttribute(AppContextListener.ACTIVE_SESSIONS);
        return (o instanceof AtomicInteger) ? (AtomicInteger) o : null;
    }
}
