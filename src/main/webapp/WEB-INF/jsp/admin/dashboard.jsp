<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Admin Dashboard"/>
</jsp:include>

<div class="page-header">
    <h1>Admin Dashboard</h1>
    <p class="page-subtitle">System overview and quick actions</p>
</div>

<div class="stats-grid">
    <article class="stat-card">
        <div class="stat-icon users" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${userCount}"/></span>
            <span class="stat-label">Total Users</span>
        </div>
    </article>

    <article class="stat-card">
        <div class="stat-icon trainers" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M12 20h9"/><path d="M20 6h-9"/><path d="M14 6v14"/><path d="M2 6v14"/><path d="M6 10h.01"/><path d="M10 10h.01"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${trainerCount}"/></span>
            <span class="stat-label">Trainers</span>
        </div>
    </article>

    <article class="stat-card">
        <div class="stat-icon courses" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${courseCount}"/></span>
            <span class="stat-label">Courses</span>
        </div>
    </article>

    <article class="stat-card">
        <div class="stat-icon enrolments" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/><polyline points="10 9 9 9 8 9"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${enrolmentCount}"/></span>
            <span class="stat-label">Enrolments</span>
        </div>
    </article>
</div>

<section class="card">
    <header class="card-header">
        <h2>Active Sessions (Real-time)</h2>
    </header>
    <div class="card-body">
        <div class="session-monitor">
            <div class="session-stat">
                <span class="session-value"><c:out value="${activeTotal}"/></span>
                <span class="session-label">Total Active</span>
            </div>
            <div class="session-stat">
                <span class="session-value admin"><c:out value="${activeAdmins}"/></span>
                <span class="session-label">Admins</span>
            </div>
            <div class="session-stat">
                <span class="session-value trainer"><c:out value="${activeTrainers}"/></span>
                <span class="session-label">Trainers</span>
            </div>
            <div class="session-stat">
                <span class="session-value student"><c:out value="${activeStudents}"/></span>
                <span class="session-label">Students</span>
            </div>
        </div>
        <p class="session-note">Session timeout: <c:out value="${sessionTimeoutMinutes}"/> minutes. Data from <code>HttpSessionListener</code>.</p>
    </div>
</section>

<div class="action-grid">
    <a href="${contextPath}/admin/users/new" class="action-card">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/>
        </svg>
        <span>Add User</span>
    </a>
    <a href="${contextPath}/courses/new" class="action-card">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"/>
        </svg>
        <span>Create Course</span>
    </a>
    <a href="${contextPath}/admin/trainers" class="action-card">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path d="M12 20h9"/><path d="M20 6h-9"/><path d="M14 6v14"/><path d="M2 6v14"/><path d="M6 10h.01"/><path d="M10 10h.01"/>
        </svg>
        <span>Manage Trainers</span>
    </a>
    <a href="${contextPath}/enrolments/all" class="action-card">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/>
        </svg>
        <span>View All Enrolments</span>
    </a>
</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
