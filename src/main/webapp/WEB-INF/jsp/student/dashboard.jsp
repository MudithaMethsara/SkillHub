<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Student Dashboard"/>
</jsp:include>

<div class="page-header">
    <h1>Student Dashboard</h1>
    <p class="page-subtitle">Welcome, <c:out value="${student != null ? student.getUserId() : ''}"/></p>
</div>

<div class="stats-grid">
    <article class="stat-card">
        <div class="stat-icon enrolled" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/><polyline points="10 9 9 9 8 9"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${enrolledCount}"/></span>
            <span class="stat-label">Enrolled Courses</span>
        </div>
    </article>

    <article class="stat-card">
        <div class="stat-icon available" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="16"/><line x1="8" y1="12" x2="16" y2="12"/>
            </svg>
        </div>
        <div class="stat-content">
            <span class="stat-value"><c:out value="${availableCount}"/></span>
            <span class="stat-label">Available Courses</span>
        </div>
    </article>
</div>

<section class="card">
    <header class="card-header">
        <h2>My Active Enrolments</h2>
        <a href="${contextPath}/enrolments/my" class="btn btn-ghost btn-sm">View All</a>
    </header>
    <div class="card-body">
        <c:if test="${empty activeEnrolments}">
            <p class="text-center">You are not enrolled in any courses yet.</p>
            <a href="${contextPath}/enrolments/catalog" class="btn btn-primary">Browse Courses</a>
        </c:if>
        <c:if test="${!empty activeEnrolments}">
            <div class="course-grid">
                <c:forEach var="enrolment" items="${activeEnrolments}">
                    <c:set var="course" value="${courseService.findById(enrolment.courseId)}"/>
                    <article class="course-card">
                        <header class="course-header">
                            <span class="course-code"><c:out value="${course != null ? course.code : 'N/A'}"/></span>
                        </header>
                        <h3 class="course-title"><c:out value="${course != null ? course.title : 'Unknown Course'}"/></h3>
                        <p class="course-desc"><c:out value="${course != null ? course.description : ''}"/></p>
                        <footer class="course-footer">
                            <c:if test="${course != null}">
                                <c:set var="trainer" value="${course.trainerId != null ? trainerService.findById(course.trainerId) : null}"/>
                                <c:set var="trainerUser" value="${trainer != null ? userService.findById(trainer.userId) : null}"/>
                                <span class="course-meta">Trainer: <c:out value="${trainerUser != null ? trainerUser.fullName : 'Unassigned'}"/></span>
                            </c:if>
                        </footer>
                        <div class="course-actions">
                            <a href="${contextPath}/attendance/my" class="btn btn-secondary btn-sm">My Attendance</a>
                            <form action="${contextPath}/enrolments/unenrol" method="post" style="display:inline"
                                  onsubmit="return confirm('Unenrol from this course?');">
                                <input type="hidden" name="_csrf" value="${sessionScope._csrf_token}"/>
                                <input type="hidden" name="enrolmentId" value="<c:out value="${enrolment.id}"/>"/>
                                <button type="submit" class="btn btn-ghost btn-sm btn-danger">Unenrol</button>
                            </form>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </c:if>
    </div>
</section>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
