package com.skillhub.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * Helper utilities for CSRF token handling in JSPs and servlets.
 * <p>
 * The token is stored in session by {@link com.skillhub.filter.CsrfFilter}.
 * JSPs should include the token as a hidden field in every POST form:
 * <pre>
 * &lt;input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" /&gt;
 * </pre>
 * This class provides programmatic access for servlets that need to render forms
 * or validate tokens manually (though CsrfFilter handles validation automatically).
 */
public final class CsrfUtil {

    private CsrfUtil() { /* utility */ }

    /**
     * Returns the CSRF token from the session, generating one if absent.
     * @return the token string (never null)
     */
    public static String getToken(HttpSession session) {
        String attrName = Constants.ATTR_CSRF_TOKEN;
        String token = (String) session.getAttribute(attrName);
        if (token == null) {
            token = PasswordUtil.generateToken(32);
            session.setAttribute(attrName, token);
        }
        return token;
    }

    /**
     * Returns the token parameter name (default "_csrf").
     * Allows JSPs to use ${_csrf.parameterName} via a request attribute.
     */
    public static String getParameterName() {
        return Constants.PARAM_CSRF;
    }

    /**
     * Validates a submitted token against the session token.
     * Used by servlets that need manual validation (e.g., AJAX endpoints).
     * @return true if token matches, false otherwise
     */
    public static boolean validateToken(HttpServletRequest request, String submittedToken) {
        HttpSession session = request.getSession(false);
        if (session == null) return false;
        String sessionToken = (String) session.getAttribute(Constants.ATTR_CSRF_TOKEN);
        return sessionToken != null && sessionToken.equals(submittedToken);
    }

    /**
     * Rotates the CSRF token (generates a new one, invalidates old).
     * Call after sensitive operations like password change or privilege escalation.
     */
    public static void rotateToken(HttpSession session) {
        String newToken = PasswordUtil.generateToken(32);
        session.setAttribute(Constants.ATTR_CSRF_TOKEN, newToken);
    }
}