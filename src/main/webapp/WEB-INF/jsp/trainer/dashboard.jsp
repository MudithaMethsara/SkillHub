<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Trainer Dashboard"/>
</jsp:include>

<div class="page-header">
    <h1>Trainer Dashboard</h1>
    <p class="page-subtitle">Welcome, <c:out value="${trainer != null ? trainer.getUserId() : ''}"/></p>
</div>

<div class="stats-grid">
    <article class="stat-card">
        <div class="stat-icon courses" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${courseCount}"/></span>
            <span class="stat-label">Assigned Courses</span>
        </div>
    </article>

    <article class="stat-card">
        <div class="stat-icon students" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${totalEnrolled}"/></span>
            <span class="stat-label">Total Enrolled Students</span>
        </div>
    </article>
</div>

<section class="card">
    <header class="card-header">
        <h2>My Courses</h2>
        <a href="${contextPath}/trainer/courses" class="btn btn-ghost btn-sm">View All</a>
    </header>
    <div class="card-body">
        <c:if test="${empty courses}">
            <p class="text-center">No courses assigned</p>
        </c:if>
        <c:if test="${!empty courses}">
            <div class="course-grid">
                <c:forEach var="course" items="${courses}">
                    <c:set var="enrolled" value="${enrolmentService.findActiveByCourseId(course.id)}"/>
                    <article class="course-card">
                        <header class="course-header">
                            <span class="course-code"><c:out value="${course.code}"/></span>
                            <span class="badge ${course.active ? 'active' : 'inactive'}"><c:out value="${course.active ? 'Active' : 'Inactive'}"/></span>
                        </header>
                        <h3 class="course-title"><c:out value="${course.title}"/></h3>
                        <p class="course-desc"><c:out value="${course.description}"/></p>
                        <footer class="course-footer">
                            <span class="course-meta">Capacity: <c:out value="${course.capacity}"/></span>
                            <span class="course-meta enrolled">Enrolled: <c:out value="${enrolled.size()}"/></span>
                        </footer>
                        <div class="course-actions">
                            <a href="${contextPath}/attendance/mark?courseId=<c:out value="${course.id}"/>" class="btn btn-primary btn-sm">Mark Attendance</a>
                            <a href="${contextPath}/attendance/view?courseId=<c:out value="${course.id}"/>" class="btn btn-secondary btn-sm">View Attendance</a>
                            <a href="${contextPath}/enrolments/course?courseId=<c:out value="${course.id}"/>" class="btn btn-ghost btn-sm">View Enrolments</a>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </c:if>
    </div>
</section>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
