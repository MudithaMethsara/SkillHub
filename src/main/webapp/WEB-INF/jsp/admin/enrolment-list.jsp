<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Enrolment Management"/>
</jsp:include>

<div class="page-header">
    <h1><c:out value="${course != null ? 'Enrolments for ' + course.title : 'All Enrolments'}"/></h1>
    <c:if test="${course != null}">
        <p class="page-subtitle">Course: <c:out value="${course.code}"/> - <c:out value="${course.title}"/></p>
        <a href="${contextPath}/enrolments/all" class="btn btn-secondary">Back to All</a>
    </c:if>
</div>

<section class="card">
    <div class="card-body">
        <div class="table-responsive">
            <table class="data-table" aria-label="Enrolments list">
                <thead>
                    <tr>
                        <th>Student</th>
                        <th>Student #</th>
                        <th>Email</th>
                        <th>Course</th>
                        <th>Enrolled</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="enrolment" items="${enrolments}">
                        <c:set var="student" value="${studentService.findById(enrolment.studentId)}"/>
                        <c:set var="studentUser" value="${student != null ? userService.findById(student.userId) : null}"/>
                        <c:set var="courseObj" value="${courseService.findById(enrolment.courseId)}"/>
                        <tr>
                            <td><c:out value="${studentUser != null ? studentUser.fullName : 'Unknown'}"/></td>
                            <td><code><c:out value="${student != null ? student.studentNumber : 'N/A'}"/></code></td>
                            <td><c:out value="${studentUser != null ? studentUser.email : 'N/A'}"/></td>
                            <td><c:out value="${courseObj != null ? courseObj.title : 'Unknown'}"/></td>
                            <td><fmt:formatDate value="${enrolment.enrolledAt}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td>
                                <span class="badge ${enrolment.active ? 'active' : 'dropped'}">
                                    <c:out value="${enrolment.status}"/>
                                </span>
                            </td>
                            <td class="actions-cell">
                                <c:if test="${enrolment.active}">
                                    <form action="${contextPath}/enrolments/unenrol" method="post" style="display:inline"
                                          onsubmit="return confirm('Drop this enrolment?');">
                                        <input type="hidden" name="_csrf" value="${sessionScope._csrf_token}"/>
                                        <input type="hidden" name="enrolmentId" value="<c:out value="${enrolment.id}"/>"/>
                                        <button type="submit" class="btn btn-ghost btn-sm btn-danger">Drop</button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty enrolments}">
                        <tr><td colspan="7" class="text-center">No enrolments found</td></tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </div>
</section>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
