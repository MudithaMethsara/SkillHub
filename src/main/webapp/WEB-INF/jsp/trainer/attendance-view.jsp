<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="View Attendance"/>
</jsp:include>

<div class="page-header">
    <h1>Attendance Records</h1>
    <p class="page-subtitle">View attendance for your courses</p>
</div>

<form action="${contextPath}/attendance/view" method="get" class="form filter-form">
    <div class="form-row">
        <div class="form-group">
            <label for="courseId">Course</label>
            <select id="courseId" name="courseId" onchange="this.form.submit()">
                <option value="">-- All Courses --</option>
                <c:forEach var="course" items="${courses}">
                    <option value="<c:out value="${course.id}/>" <c:if test="${course.id == selectedCourse.id}">selected</c:if>>
                        <c:out value="${course.code}"/> - <c:out value="${course.title}"/>
                    </option>
                </c:forEach>
            </select>
        </div>
        <div class="form-group">
            <label for="date">Session Date</label>
            <input type="date" id="date" name="date" value="<c:out value="${selectedDate}"/>">
        </div>
    </div>
</form>

<c:if test="${selectedCourse != null}">
    <section class="card">
        <header class="card-header">
            <h2><c:out value="${selectedCourse.code}"/> - <c:out value="${selectedCourse.title}"/></h2>
            <p class="card-subtitle">
                <c:if test="${selectedDate != null}">Date: <c:out value="${selectedDate}"/><c:else>All Dates</c:if>
            </p>
        </header>
        <div class="card-body">
            <c:if test="${empty attendanceRecords}">
                <p class="text-center">No attendance records found for this selection.</p>
            </c:if>
            <c:if test="${!empty attendanceRecords}">
                <div class="table-responsive">
                    <table class="data-table" aria-label="Attendance records">
                        <thead>
                            <tr>
                                <th>Student</th>
                                <th>Student #</th>
                                <th>Session Date</th>
                                <th>Status</th>
                                <th>Marked By</th>
                                <th>Marked At</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="record" items="${attendanceRecords}">
                                <c:set var="enrolment" value="${enrolmentService.findById(record.enrolmentId)}"/>
                                <c:set var="student" value="${enrolment != null ? studentService.findById(enrolment.studentId) : null}"/>
                                <c:set var="studentUser" value="${student != null ? userService.findById(student.userId) : null}"/>
                                <c:set var="marker" value="${userService.findById(record.markedBy)}"/>
                                <tr>
                                    <td><c:out value="${studentUser != null ? studentUser.fullName : 'Unknown'}"/></td>
                                    <td><code><c:out value="${student != null ? student.studentNumber : 'N/A'}"/></code></td>
                                    <td><fmt:formatDate value="${record.sessionDate}" pattern="yyyy-MM-dd"/></td>
                                    <td>
                                        <span class="badge status-${record.status.toLowerCase()}"><c:out value="${record.status}"/></span>
                                    </td>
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
<c:if test="${selectedCourse == null}">
    <div class="alert alert-info">
        Select a course to view attendance records.
    </div>
</c:if>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
