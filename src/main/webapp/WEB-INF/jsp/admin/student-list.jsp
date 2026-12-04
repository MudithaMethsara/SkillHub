<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="User Management"/>
</jsp:include>

<div class="page-header">
    <h1>User Management</h1>
    <p class="page-subtitle">Manage all system users (admins, trainers, students)</p>
    <a href="${contextPath}/admin/users/new" class="btn btn-primary">Add New User</a>
</div>

<section class="card">
    <div class="card-body">
        <div class="table-responsive">
            <table class="data-table" aria-label="Users list">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Username</th>
                        <th>Full Name</th>
                        <th>Email</th>
                        <th>Role</th>
                        <th>Status</th>
                        <th>Created</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="user" items="${users}">
                        <tr>
                            <td><code><c:out value="${user.id}"/></code></td>
                            <td><c:out value="${user.username}"/></td>
                            <td><c:out value="${user.fullName}"/></td>
                            <td><c:out value="${user.email}"/></td>
                            <td>
                                <span class="badge role-${user.role.name().toLowerCase()}"><c:out value="${user.role}"/></span>
                            </td>
                            <td>
                                <span class="badge ${user.active ? 'active' : 'inactive'}">
                                    <c:out value="${user.active ? 'Active' : 'Inactive'}"/>
                                </span>
                            </td>
                            <td><fmt:formatDate value="${user.createdAt}" pattern="yyyy-MM-dd HH:mm"/></td>
                            <td class="actions-cell">
                                <a href="${contextPath}/admin/users/edit?id=<c:out value="${user.id}"/>" class="btn btn-ghost btn-sm" title="Edit">Edit</a>
                                <form action="${contextPath}/admin/users/toggle" method="post" style="display:inline" onsubmit="return confirm('Toggle user status?');">
                                    <input type="hidden" name="_csrf" value="${sessionScope._csrf_token}"/>
                                    <input type="hidden" name="id" value="<c:out value="${user.id}"/>"/>
                                    <button type="submit" class="btn btn-ghost btn-sm" title="${user.active ? 'Deactivate' : 'Activate'}">
                                        <c:out value="${user.active ? 'Deactivate' : 'Activate'}"/>
                                    </button>
                                </form>
                                <button type="button" class="btn btn-ghost btn-sm btn-danger" title="Reset Password"
                                        onclick="resetPassword('<c:out value="${user.id}"/>', '<c:out value="${user.username}"/>')">
                                    Reset Pwd
                                </button>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty users}">
                        <tr><td colspan="8" class="text-center">No users found</td></tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </div>
</section>

<!-- Reset Password Modal -->
<div id="resetPwdModal" class="modal" role="dialog" aria-modal="true" aria-labelledby="modal-title" hidden>
    <div class="modal-overlay" tabindex="-1"></div>
    <div class="modal-dialog">
        <header class="modal-header">
            <h3 id="modal-title">Reset Password</h3>
            <button type="button" class="modal-close" aria-label="Close">&times;</button>
        </header>
        <form id="resetPwdForm" action="${contextPath}/admin/users/resetpwd" method="post">
            <input type="hidden" name="_csrf" value="${sessionScope._csrf_token}"/>
            <input type="hidden" name="id" id="resetUserId"/>
            <div class="modal-body">
                <p>Set new password for <strong id="resetUsername"></strong></p>
                <div class="form-group">
                    <label for="newPassword">New Password <span class="required">*</span></label>
                    <input type="password" id="newPassword" name="newPassword" required minlength="8" autocomplete="new-password">
                </div>
            </div>
            <footer class="modal-footer">
                <button type="button" class="btn btn-secondary modal-close">Cancel</button>
                <button type="submit" class="btn btn-primary">Reset Password</button>
            </footer>
        </form>
    </div>
</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
