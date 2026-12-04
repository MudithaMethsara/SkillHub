<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Course Catalogue"/>
</jsp:include>

<div class="page-header">
    <h1>Course Catalogue</h1>
    <p class="page-subtitle">Browse and enrol in available courses</p>
</div>

<c:if test="${empty courses}">
    <div class="alert alert-info text-center">No courses currently available.</div>
</c:if>

<c:if test="${!empty courses}">
    <div class="course-grid">
        <c:forEach var="course" items="${courses}">
            <c:set var="enrolled" value="${enrolledCourseIds.contains(course.id)}"/>
            <c:set var="trainer" value="${course.trainerId != null ? trainerService.findById(course.trainerId) : null}"/>
            <c:set var="trainerUser" value="${trainer != null ? userService.findById(trainer.userId) : null}"/>
            <c:set var="enrolledCount" value="${enrolmentService.findActiveByCourseId(course.id).size()}"/>
            <article class="course-card ${enrolled ? 'enrolled' : ''}">
                <header class="course-header">
                    <span class="course-code"><c:out value="${course.code}"/></span>
                    <c:if test="${enrolled}">
                        <span class="badge enrolled">Enrolled</span>
                    </c:if>
                </header>
                <h3 class="course-title"><c:out value="${course.title}"/></h3>
                <p class="course-desc"><c:out value="${course.description}"/></p>
                <footer class="course-footer">
                    <span class="course-meta">Trainer: <c:out value="${trainerUser != null ? trainerUser.fullName : 'Unassigned'}"/></span>
                    <span class="course-meta"><c:out value="${enrolledCount}"/> / <c:out value="${course.capacity}"/> seats</span>
                </footer>
                <div class="course-actions">
                    <c:if test="${enrolled}">
                        <span class="btn btn-secondary btn-sm disabled">Already Enrolled</span>
                    </c:if>
                    <c:if test="${!enrolled && enrolledCount < course.capacity}">
                        <form action="${contextPath}/enrolments/enrol" method="post" style="display:inline">
                            <input type="hidden" name="_csrf" value="${sessionScope._csrf_token}"/>
                            <input type="hidden" name="courseId" value="<c:out value="${course.id}"/>"/>
                            <button type="submit" class="btn btn-primary btn-sm">Enrol Now</button>
                        </form>
                    </c:if>
                    <c:if test="${!enrolled && enrolledCount >= course.capacity}">
                        <span class="btn btn-secondary btn-sm disabled">Full</span>
                    </c:if>
                </div>
            </article>
        </c:forEach>
    </div>
</c:if>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
