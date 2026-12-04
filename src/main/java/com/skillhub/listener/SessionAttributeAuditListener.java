package com.skillhub.listener;

import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpSessionAttributeListener;
import jakarta.servlet.http.HttpSessionBindingEvent;
import jakarta.servlet.annotation.WebListener;
import java.time.LocalDateTime;

/**
 * HttpSessionAttributeListener that audits changes to security-sensitive session attributes.
 * <p>
 * Listens for {@code attributeAdded}, {@code attributeRemoved}, and {@code attributeReplaced}
 * events on {@link jakarta.servlet.http.HttpSession}.
 * <p>
 * Logs an audit record (to console / SLF4J) whenever the following attributes change:
 * <ul>
 *   <li>{@code currentUser} — the logged-in User object</li>
 *   <li>{@code userRole} — the user's role (ADMIN/TRAINER/STUDENT)</li>
 *   <li>{@code _csrf_token} — CSRF token (rotation detection)</li>
 * </ul>
 * <p>
 * This demonstrates the listener lifecycle and provides a security audit trail
 * required by the assessment. In production, these events would be written to
 * a SIEM or audit log database.
 */
@WebListener
public class SessionAttributeAuditListener implements HttpSessionAttributeListener {

    // Attributes we consider security-sensitive
    private static final java.util.Set<String> SENSITIVE_ATTRS = java.util.Set.of(
            "currentUser",
            "userRole",
            "_csrf_token"
    );

    @Override
    public void attributeAdded(HttpSessionBindingEvent event) {
        String name = event.getName();
        if (SENSITIVE_ATTRS.contains(name)) {
            logAudit(event.getSession().getId(), name, "ADDED", event.getValue(), event.getSession().getServletContext());
        }
    }

    @Override
    public void attributeRemoved(HttpSessionBindingEvent event) {
        String name = event.getName();
        if (SENSITIVE_ATTRS.contains(name)) {
            logAudit(event.getSession().getId(), name, "REMOVED", event.getValue(), event.getSession().getServletContext());
        }
    }

    @Override
    public void attributeReplaced(HttpSessionBindingEvent event) {
        String name = event.getName();
        if (SENSITIVE_ATTRS.contains(name)) {
            logAudit(event.getSession().getId(), name, "REPLACED", event.getValue(), event.getSession().getServletContext());
        }
    }

    /**
     * Emits a structured audit log line.
     * Format: [AUDIT] sessionId=<id> attr=<name> action=<ADD/REMOVE/REPLACE> value=<toString> timestamp=<ISO> ip=<remoteAddr>
     * <p>
     * Note: HttpSessionBindingEvent does not expose the request, so IP is not directly available.
     * In a real filter, we could store remoteAddr in session at login and read it here.
     */
    private void logAudit(String sessionId, String attrName, String action, Object value, ServletContext ctx) {
        String valueStr = (value == null) ? "null" : maskSensitive(value.toString(), attrName);
        String logLine = String.format("[AUDIT] sessionId=%s attr=%s action=%s value=%s timestamp=%s",
                sessionId, attrName, action, valueStr, LocalDateTime.now().toString());

        // Print to console (captured by Tomcat logs). In production, use SLF4J/Log4j2.
        System.out.println(logLine);

        // Optionally, also store in application-scoped audit buffer for admin UI
        // (omitted for brevity; could use a ConcurrentLinkedQueue in ServletContext)
    }

    /**
     * Masks sensitive values in logs (e.g., password hashes, CSRF tokens).
     */
    private String maskSensitive(String value, String attrName) {
        if (attrName.equals("_csrf_token") && value.length() > 8) {
            return value.substring(0, 4) + "****" + value.substring(value.length() - 4);
        }
        if (attrName.equals("currentUser")) {
            // value is User.toString(); don't log password hash
            return value.replaceAll("passwordHash=[^,]+", "passwordHash=****");
        }
        return value;
    }
}