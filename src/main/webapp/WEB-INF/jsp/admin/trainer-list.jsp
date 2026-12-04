<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Trainer Management"/>
</jsp:include>

<div class="page-header">
    <h1>Trainer Management</h1>
    <p class="page-subtitle">View and manage trainer profiles</p>
</div>

<section class="card">
    <div class="card-body">
        <div class="table-responsive">
            <table class="data-table" aria-label="Trainers list">
                <thead>
                    <tr>
                        <th>Trainer ID</th>
                        <th>Name</th>
                        <th>Email</th>
                        <th>Specialisation</th>
                        <th>Courses Assigned</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="trainer" items="${trainers}">
                        <c:set var="trainerUser" value="${userService.findById(trainer.userId)}"/>
                        <c:set var="courses" value="${courseService.findByTrainerId(trainer.id)}"/>
                        <tr>
                            <td><code><c:out value="${trainer.id}"/></code></td>
                            <td><c:out value="${trainerUser != null ? trainerUser.fullName : 'Unknown'}"/></td>
                            <td><c:out value="${trainerUser != null ? trainerUser.email : 'N/A'}"/></td>
                            <td><c:out value="${trainer.specialisation}"/></td>
                            <td><c:out value="${courses.size()}"/></td>
                            <td>
                                <span class="badge ${trainerUser != null && trainerUser.active ? 'active' : 'inactive'}">
                                    <c:out value="${trainerUser != null && trainerUser.active ? 'Active' : 'Inactive'}"/>
                                </span>
                            </td>
                            <td class="actions-cell">
                                <a href="${contextPath}/admin/users/edit?id=<c:out value="${trainer.userId}"/>" class="btn btn-ghost btn-sm">Edit User</a>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty trainers}">
                        <tr><td colspan="7" class="text-center">No trainers found</td></tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </div>
</section>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
