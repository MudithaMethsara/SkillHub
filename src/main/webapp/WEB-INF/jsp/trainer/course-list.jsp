<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="My Courses"/>
</jsp:include>

<div class="page-header">
    <h1>My Assigned Courses</h1>
    <p class="page-subtitle">Courses assigned to you as a trainer</p>
</div>

<section class="card">
    <div class="card-body">
        <c:if test="${empty courses}">
            <p class="text-center">No courses assigned to you.</p>
        </c:if>
        <c:if test="${!empty courses}">
            <div class="table-responsive">
                <table class="data-table" aria-label="Assigned courses">
                    <thead>
                        <tr>
                            <th>Code</th>
                            <th>Title</th>
                            <th>Capacity</th>
                            <th>Enrolled</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="course" items="${courses}">
                            <c:set var="enrolled" value="${enrolmentService.findActiveByCourseId(course.id)}"/>
                            <tr>
                                <td><code><c:out value="${course.code}"/></code></td>
                                <td><c:out value="${course.title}"/></td>
                                <td><c:out value="${course.capacity}"/></td>
                                <td><c:out value="${enrolled.size()}"/></td>
                                <td>
                                    <span class="badge ${course.active ? 'active' : 'inactive'}">
                                        <c:out value="${course.active ? 'Active' : 'Inactive'}"/>
                                    </span>
                                </td>
                                <td class="actions-cell">
                                    <a href="${contextPath}/attendance/mark?courseId=<c:out value="${course.id}"/>" class="btn btn-primary btn-sm">Mark Attendance</a>
                                    <a href="${contextPath}/attendance/view?courseId=<c:out value="${course.id}"/>" class="btn btn-secondary btn-sm">View Attendance</a>
                                    <a href="${contextPath}/enrolments/course?courseId=<c:out value="${course.id}"/>" class="btn btn-ghost btn-sm">Enrolments</a>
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
