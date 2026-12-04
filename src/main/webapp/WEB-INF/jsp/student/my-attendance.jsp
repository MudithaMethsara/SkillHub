<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="My Attendance"/>
</jsp:include>

<div class="page-header">
    <h1>My Attendance Records</h1>
    <p class="page-subtitle">View your attendance for all enrolled courses</p>
</div>

<c:if test="${empty enrolments}">
    <div class="alert alert-info text-center">You are not enrolled in any courses.</div>
</c:if>

<c:if test="${!empty enrolments}">
    <c:forEach var="enrolment" items="${enrolments}">
        <c:set var="course" value="${courseService.findById(enrolment.courseId)}"/>
        <c:set var="records" value="${attendanceByEnrolment[enrolment.id]}"/>
        <c:if test="${course != null}">
            <section class="card">
                <header class="card-header">
                    <h2><c:out value="${course.code}"/> - <c:out value="${course.title}"/></h2>
                    <span class="badge ${enrolment.active ? 'active' : 'dropped'}"><c:out value="${enrolment.status}"/></span>
                </header>
                <div class="card-body">
                    <c:if test="${empty records}">
                        <p class="text-center">No attendance records yet.</p>
                    </c:if>
                    <c:if test="${!empty records}">
                        <div class="table-responsive">
                            <table class="data-table" aria-label="Attendance for <c:out value="${course.title}"/>">
                                <thead>
                                    <tr>
                                        <th>Session Date</th>
                                        <th>Status</th>
                                        <th>Marked By</th>
                                        <th>Marked At</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="record" items="${records}">
                                        <c:set var="marker" value="${userService.findById(record.markedBy)}"/>
                                        <tr>
                                            <td><fmt:formatDate value="${record.sessionDate}" pattern="yyyy-MM-dd"/></td>
                                            <td><span class="badge status-${record.status.toLowerCase()}"><c:out value="${record.status}"/></span></td>
                                            <td><c:out value="${marker != null ? marker.fullName : 'Unknown'}"/></td>
                                            <td><fmt:formatDate value="${record.markedAt}" pattern="yyyy-MM-dd HH:mm"/></td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:if>
                </div>
            </section>
        </c:if>
    </c:forEach>
</c:if>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
