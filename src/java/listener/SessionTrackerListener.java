package listener;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpSessionEvent;
import javax.servlet.http.HttpSessionListener;
import javax.servlet.annotation.WebListener;

@WebListener
public class SessionTrackerListener implements HttpSessionListener {

    @Override
    public void sessionCreated(HttpSessionEvent se) {
        ServletContext ctx = se.getSession().getServletContext();
        Integer count = (Integer) ctx.getAttribute("activeSessionCount");
        if (count == null) {
            count = 0;
        }
        ctx.setAttribute("activeSessionCount", count + 1);
        System.out.println("[SkillHub] Session created: " + se.getSession().getId() + " (active: " + (count + 1) + ")");
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        ServletContext ctx = se.getSession().getServletContext();
        Integer count = (Integer) ctx.getAttribute("activeSessionCount");
        if (count == null || count <= 0) {
            count = 1;
        }
        ctx.setAttribute("activeSessionCount", count - 1);
        System.out.println("[SkillHub] Session destroyed: " + se.getSession().getId() + " (active: " + (count - 1) + ")");
    }
}