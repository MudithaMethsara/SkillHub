<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="My Enrolments"/>
</jsp:include>

<div class="page-header">
    <h1>My Enrolments</h1>
    <p class="page-subtitle">Manage your course enrolments</p>
</div>

<section class="card">
    <header class="card-header">
        <h2>Active Enrolments</h2>
    </header>
    <div class="card-body">
        <c:if test="${empty activeEnrolments}">
            <p class="text-center">No active enrolments.</p>
            <a href="${contextPath}/enrolments/catalog" class="btn btn-primary">Browse Courses</a>
        </c:if>
        <c:if test="${!empty activeEnrolments}">
            <div class="table-responsive">
                <table class="data-table" aria-label="Active enrolments">
                    <thead>
                        <tr>
                            <th>Course</th>
                            <th>Trainer</th>
                            <th>Enrolled</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="enrolment" items="${activeEnrolments}">
                            <c:set var="course" value="${courseService.findById(enrolment.courseId)}"/>
                            <c:set var="trainer" value="${course != null && course.trainerId != null ? trainerService.findById(course.trainerId) : null}"/>
                            <c:set var="trainerUser" value="${trainer != null ? userService.findById(trainer.userId) : null}"/>
                            <tr>
                                <td><c:out value="${course != null ? course.title : 'Unknown'}"/></td>
                                <td><c:out value="${trainerUser != null ? trainerUser.fullName : 'Unassigned'}"/></td>
                                <td><fmt:formatDate value="${enrolment.enrolledAt}" pattern="yyyy-MM-dd"/></td>
                                <td class="actions-cell">
                                    <form action="${contextPath}/enrolments/unenrol" method="post" style="display:inline"
                                          onsubmit="return confirm('Unenrol from this course?');">
                                        <input type="hidden" name="_csrf" value="${sessionScope._csrf_token}"/>
                                        <input type="hidden" name="enrolmentId" value="<c:out value="${enrolment.id}"/>"/>
                                        <button type="submit" class="btn btn-ghost btn-sm btn-danger">Unenrol</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:if>
    </div>
</section>

<section class="card">
    <header class="card-header">
        <h2>Enrolment History (Including Dropped)</h2>
    </header>
    <div class="card-body">
        <c:if test="${empty allEnrolments}">
            <p class="text-center">No enrolment history.</p>
        </c:if>
        <c:if test="${!empty allEnrolments}">
            <div class="table-responsive">
                <table class="data-table" aria-label="All enrolments">
                    <thead>
                        <tr>
                            <th>Course</th>
                            <th>Enrolled</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="enrolment" items="${allEnrolments}">
                            <c:set var="course" value="${courseService.findById(enrolment.courseId)}"/>
                            <tr>
                                <td><c:out value="${course != null ? course.title : 'Unknown'}"/></td>
                                <td><fmt:formatDate value="${enrolment.enrolledAt}" pattern="yyyy-MM-dd"/></td>
                                <td>
                                    <span class="badge ${enrolment.active ? 'active' : 'dropped'}">
                                        <c:out value="${enrolment.status}"/>
                                    </span>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:if>
    </div>
</section>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
