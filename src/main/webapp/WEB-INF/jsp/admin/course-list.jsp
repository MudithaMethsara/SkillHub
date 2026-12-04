<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Course Management"/>
</jsp:include>

<div class="page-header">
    <h1>Course Management</h1>
    <p class="page-subtitle">Create and manage training courses</p>
    <a href="${contextPath}/courses/new" class="btn btn-primary">Add New Course</a>
</div>

<section class="card">
    <div class="card-body">
        <div class="table-responsive">
            <table class="data-table" aria-label="Courses list">
                <thead>
                    <tr>
                        <th>Code</th>
                        <th>Title</th>
                        <th>Trainer</th>
                        <th>Capacity</th>
                        <th>Enrolled</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="course" items="${courses}">
                        <c:set var="enrolledCount" value="${0}"/>
                        <c:if test="${course.id != null}">
                            <c:set var="enrolments" value="${enrolmentService.findActiveByCourseId(course.id)}"/>
                            <c:set var="enrolledCount" value="${enrolments.size()}"/>
                        </c:if>
                        <tr>
                            <td><code><c:out value="${course.code}"/></code></td>
                            <td><c:out value="${course.title}"/></td>
                            <td>
                                <c:if test="${course.trainerId != null}">
                                    <c:set var="trainer" value="${trainerService.findById(course.trainerId)}"/>
                                    <c:if test="${trainer != null}">
                                        <c:set var="trainerUser" value="${userService.findById(trainer.userId)}"/>
                                        <c:out value="${trainerUser != null ? trainerUser.fullName : 'Unknown'}"/>
                                    </c:if>
                                </c:if>
                                <c:if test="${course.trainerId == null}"><em>Unassigned</em></c:if>
                            </td>
                            <td><c:out value="${course.capacity}"/></td>
                            <td>
                                <span class="badge ${enrolledCount >= course.capacity ? 'full' : ''}">
                                    <c:out value="${enrolledCount}"/> / <c:out value="${course.capacity}"/>
                                </span>
                            </td>
                            <td>
                                <span class="badge ${course.active ? 'active' : 'inactive'}">
                                    <c:out value="${course.active ? 'Active' : 'Inactive'}"/>
                                </span>
                            </td>
                            <td class="actions-cell">
                                <a href="${contextPath}/courses/edit?id=<c:out value="${course.id}"/>" class="btn btn-ghost btn-sm">Edit</a>
                                <form action="${contextPath}/courses/delete" method="post" style="display:inline"
                                      onsubmit="return confirm('Deactivate this course?');">
                                    <input type="hidden" name="_csrf" value="${sessionScope._csrf_token}"/>
                                    <input type="hidden" name="id" value="<c:out value="${course.id}"/>"/>
                                    <button type="submit" class="btn btn-ghost btn-sm btn-danger">Deactivate</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty courses}">
                        <tr><td colspan="7" class="text-center">No courses found</td></tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </div>
</section>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
