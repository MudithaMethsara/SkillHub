package com.skillhub.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.Duration;
import java.util.Enumeration;

/**
 * Filter that logs every incoming request and response with timing information.
 * <p>
 * Positioned first in the filter chain (see web.xml) so it wraps all downstream
 * filters, servlets, and JSPs. Logs:
 * <ul>
 *   <li>HTTP method, request URI, query string</li>
 *   <li>Remote IP, User-Agent</li>
 *   <li>Session ID (if exists)</li>
 *   <li>Response status code</li>
 *   <li>Processing time in milliseconds</li>
 * </ul>
 * <p>
 * Configured via init-parameters in web.xml:
 * <ul>
 *   <li>{@code logRequestBody} — if true, logs POST body (caution: may contain passwords)</li>
 *   <li>{@code logResponseTime} — if true, logs elapsed time</li>
 * </ul>
 */
@WebFilter(filterName = "LoggingFilter", urlPatterns = {"/*"})
public class LoggingFilter implements Filter {

    private boolean logRequestBody;
    private boolean logResponseTime;

    @Override
    public void init(FilterConfig config) throws ServletException {
        this.logRequestBody = Boolean.parseBoolean(
                config.getInitParameter("logRequestBody"));
        this.logResponseTime = Boolean.parseBoolean(
                config.getInitParameter("logResponseTime"));
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) resp;

        long startNs = System.nanoTime();
        String sessionId = (request.getSession(false) != null)
                ? request.getSession(false).getId() : "no-session";

        // Pre-request log
        StringBuilder preLog = new StringBuilder();
        preLog.append("[REQUEST] ")
              .append(request.getMethod()).append(" ")
              .append(request.getRequestURI());
        if (request.getQueryString() != null) {
            preLog.append("?").append(request.getQueryString());
        }
        preLog.append(" | IP: ").append(request.getRemoteAddr())
              .append(" | UA: ").append(request.getHeader("User-Agent"))
              .append(" | Session: ").append(sessionId);

        // Optionally log headers (debug)
        // Enumeration<String> headers = request.getHeaderNames();
        // while (headers.hasMoreElements()) { ... }

        System.out.println(preLog);

        try {
            chain.doFilter(request, response);
        } finally {
            long elapsedMs = Duration.ofNanos(System.nanoTime() - startNs).toMillis();
            int status = response.getStatus();

            StringBuilder postLog = new StringBuilder();
            postLog.append("[RESPONSE] ")
                   .append(request.getMethod()).append(" ")
                   .append(request.getRequestURI())
                   .append(" | Status: ").append(status)
                   .append(" | Session: ").append(sessionId);
            if (logResponseTime) {
                postLog.append(" | Time: ").append(elapsedMs).append(" ms");
            }
            System.out.println(postLog);
        }
    }

    @Override
    public void destroy() {
        // No resources to clean up
    }
}