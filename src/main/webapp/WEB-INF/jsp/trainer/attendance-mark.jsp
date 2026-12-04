<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Mark Attendance"/>
</jsp:include>

<div class="page-header">
    <h1>Mark Attendance</h1>
    <p class="page-subtitle">Record attendance for your course sessions</p>
</div>

<form action="${contextPath}/attendance/mark" method="post" class="form" novalidate>
    <input type="hidden" name="_csrf" value="${_csrf_token}"/>

    <div class="form-row">
        <div class="form-group">
            <label for="courseId">Course <span class="required">*</span></label>
            <select id="courseId" name="courseId" required onchange="this.form.submit()">
                <option value="">-- Select Course --</option>
                <c:forEach var="course" items="${trainerCourses}">
                    <option value="<c:out value="${course.id}"/>" <c:if test="${course.id == selectedCourse.id}">selected</c:if>>
                        <c:out value="${course.code}"/> - <c:out value="${course.title}"/>
                    </option>
                </c:forEach>
            </select>
        </div>
        <div class="form-group">
            <label for="date">Session Date <span class="required">*</span></label>
            <input type="date" id="date" name="date" required
                   value="<c:out value="${selectedDate}"/>" max="<c:out value="${java.time.LocalDate.now()}"/>">
        </div>
    </div>

    <c:if test="${selectedCourse != null}">
        <input type="hidden" name="courseId" value="<c:out value="${selectedCourse.id}"/>"/>

        <section class="card">
            <header class="card-header">
                <h2><c:out value="${selectedCourse.code}"/> - <c:out value="${selectedCourse.title}"/></h2>
                <p class="card-subtitle">Session Date: <c:out value="${selectedDate}"/></p>
            </header>
            <div class="card-body">
                <c:if test="${empty enrolments}">
                    <p class="text-center">No students enrolled in this course.</p>
                </c:if>
                <c:if test="${!empty enrolments}">
                    <div class="table-responsive">
                        <table class="data-table attendance-table" aria-label="Attendance marking">
                            <thead>
                                <tr>
                                    <th>Student</th>
                                    <th>Student #</th>
                                    <th>Status <span class="required">*</span></th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="enrolment" items="${enrolments}">
                                    <c:set var="student" value="${studentService.findById(enrolment.studentId)}"/>
                                    <c:set var="studentUser" value="${student != null ? userService.findById(student.userId) : null}"/>
                                    <c:set var="existing" value="${existingAttendance[enrolment.id]}"/>
                                    <tr>
                                        <td><c:out value="${studentUser != null ? studentUser.fullName : 'Unknown'}"/></td>
                                        <td><code><c:out value="${student != null ? student.studentNumber : 'N/A'}"/></code></td>
                                        <td>
                                            <div class="attendance-options">
                                                <label class="radio-inline">
                                                    <input type="radio" name="status_<c:out value="${enrolment.id}/>" value="PRESENT"
                                                           <c:if test="${existing != null && existing.status == 'PRESENT'}">checked</c:if>
                                                           <c:if test="${existing == null}">checked</c:if>>
                                                    <span class="radio-custom present"></span>Present
                                                </label>
                                                <label class="radio-inline">
                                                    <input type="radio" name="status_<c:out value="${enrolment.id}/>" value="LATE"
                                                           <c:if test="${existing != null && existing.status == 'LATE'}">checked</c:if>>
                                                    <span class="radio-custom late"></span>Late
                                                </label>
                                                <label class="radio-inline">
                                                    <input type="radio" name="status_<c:out value="${enrolment.id}/>" value="ABSENT"
                                                           <c:if test="${existing != null && existing.status == 'ABSENT'}">checked</c:if>>
                                                    <span class="radio-custom absent"></span>Absent
                                                </label>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                    <footer class="card-footer">
                        <button type="submit" class="btn btn-primary">Save Attendance</button>
                        <a href="${contextPath}/trainer/dashboard" class="btn btn-secondary">Cancel</a>
                    </footer>
                </c:if>
            </div>
        </section>
    </c:if>
    <c:if test="${selectedCourse == null}">
        <div class="alert alert-info">
            Select a course and date to mark attendance.
        </div>
    </c:if>
</form>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
