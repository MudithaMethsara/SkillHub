/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package listener;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpSessionEvent;
import javax.servlet.http.HttpSessionListener;

/**
 *
 * @author RedWolf
 */
public class SessionTrackerListener implements HttpSessionListener {
    @Override
    public void sessionCreated(HttpSessionEvent se) {
        ServletContext ctx = se.getSession().getServletContext();
        Integer count = (Integer) ctx.getAttribute("activeSessionCount");
        if (count == null) {
            count = 0;
        }
        ctx.setAttribute("activeSessionCount", count + 1);
        System.out.println("[SkillHub] Session created: " + se.getSession().getId());
    }

    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        ServletContext ctx = se.getSession().getServletContext();
        Integer count = (Integer) ctx.getAttribute("activeSessionCount");
        if (count == null || count <= 0) {
            count = 1;
        }
        ctx.setAttribute("activeSessionCount", count - 1);
        System.out.println("[SkillHub] Session destroyed: " + se.getSession().getId());
    }
}
