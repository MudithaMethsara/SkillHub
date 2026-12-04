<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Session Monitor"/>
</jsp:include>

<div class="page-header">
    <h1>Active Session Monitor</h1>
    <p class="page-subtitle">Real-time view of active user sessions (via HttpSessionListener)</p>
</div>

<div class="stats-grid">
    <article class="stat-card large">
        <div class="stat-icon total" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${activeTotal}"/></span>
            <span class="stat-label">Total Active Sessions</span>
        </div>
    </article>

    <article class="stat-card">
        <div class="stat-icon admin" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <circle cx="12" cy="12" r="3"/><path d="M12 1v4M12 19v4M4.93 4.93l2.83 2.83M16.24 16.24l2.83 2.83M2 12h4M18 12h4M4.93 19.07l2.83-2.83M16.24 7.76l2.83-2.83"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${activeAdmins}"/></span>
            <span class="stat-label">Admins</span>
        </div>
    </article>

    <article class="stat-card">
        <div class="stat-icon trainer" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M12 20h9"/><path d="M20 6h-9"/><path d="M14 6v14"/><path d="M2 6v14"/><path d="M6 10h.01"/><path d="M10 10h.01"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${activeTrainers}"/></span>
            <span class="stat-label">Trainers</span>
        </div>
    </article>

    <article class="stat-card">
        <div class="stat-icon student" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${activeStudents}"/></span>
            <span class="stat-label">Students</span>
        </div>
    </article>
</div>

<section class="card">
    <header class="card-header">
        <h2>Session Configuration</h2>
    </header>
    <div class="card-body">
        <dl class="config-list">
            <dt>Session Timeout</dt>
            <dd><c:out value="${sessionTimeoutMinutes}"/> minutes (<c:out value="${sessionTimeoutMinutes * 60}"/> seconds)</dd>
            <dt>Cookie Name</dt>
            <dd>JSESSIONID</dd>
            <dt>Cookie HttpOnly</dt>
            <dd>Yes (prevents XSS cookie theft)</dd>
            <dt>Cookie Secure</dt>
            <dd>Configurable (set to true in production with HTTPS)</dd>
            <dt>Tracking Modes</dt>
            <dd>COOKIE, URL (URL rewriting fallback enabled)</dd>
        </dl>
        <p class="config-note">
            <strong>How it works:</strong> The <code>SessionCounterListener</code> (implements <code>HttpSessionListener</code>)
            increments/decrements <code>AtomicInteger</code> counters in <code>ServletContext</code> on
            <code>sessionCreated</code> and <code>sessionDestroyed</code>. Role-specific counters are updated
            when the <code>userRole</code> session attribute is set (at login) and cleared (at logout/timeout).
        </p>
    </div>
</section>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
