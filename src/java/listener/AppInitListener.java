/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package listener;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;
import model.DataStore;

/**
 *
 * @author RedWolf
 */
@WebListener
public class AppInitListener implements ServletContextListener{
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        DataStore store = new DataStore();
        store.seedDemoData();
        sce.getServletContext().setAttribute("dataStore", store);
        sce.getServletContext().setAttribute("activeSessionCount", 0);
        System.out.println("[SkillHub] Application started - DataStore initialised with demo data.");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("[SkillHub] Application stopped - DataStore released.");
    }
}
