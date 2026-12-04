<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
    boolean isEdit = (request.getAttribute("user") != null);
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="<c:out value="${isEdit ? 'Edit User' : 'Create User'}"/>"/>
</jsp:include>

<div class="form-container">
    <div class="page-header">
        <h1><c:out value="${isEdit ? 'Edit User' : 'Create New User'}"/></h1>
    </div>

    <form action="${contextPath}/admin/users/<c:out value="${isEdit ? 'update' : 'create'}"/>" method="post" class="form" novalidate>
        <input type="hidden" name="_csrf" value="${_csrf_token}"/>
        <c:if test="${isEdit}">
            <input type="hidden" name="id" value="<c:out value="${user.id}"/>"/>
        </c:if>

        <div class="form-row">
            <div class="form-group">
                <label for="username">Username <span class="required">*</span></label>
                <input type="text" id="username" name="username" required
                       value="<c:out value="${user.username}"/>"
                       <c:if test="${isEdit}">readonly</c:if>
                       placeholder="3-30 chars, alphanumeric, _ -"
                       pattern="[A-Za-z0-9_-]{3,30}">
                <c:if test="${isEdit}"><small class="form-hint">Username cannot be changed</small></c:if>
            </div>
            <div class="form-group">
                <label for="role">Role <span class="required">*</span></label>
                <select id="role" name="role" required onchange="toggleRoleFields(this.value)">
                    <c:forEach var="r" items="${roles}">
                        <option value="<c:out value="${r}"/>" <c:if test="${user.role == r}">selected</c:if>><c:out value="${r}"/></option>
                    </c:forEach>
                </select>
            </div>
        </div>

        <div class="form-group">
            <label for="fullName">Full Name <span class="required">*</span></label>
            <input type="text" id="fullName" name="fullName" required
                   value="<c:out value="${user.fullName}"/>" placeholder="Full name" maxlength="100">
        </div>

        <div class="form-group">
            <label for="email">Email <span class="required">*</span></label>
            <input type="email" id="email" name="email" required
                   value="<c:out value="${user.email}"/>" placeholder="user@example.com">
        </div>

        <!-- Password field (only for create, or optional for edit) -->
        <div class="form-group" id="passwordGroup" style="display: <c:out value="${isEdit ? 'none' : 'block'}"/>;">
            <label for="password">Password <span class="required">*</span></label>
            <input type="password" id="password" name="password" <c:if test="${!isEdit}">required</c:if>
                   placeholder="<c:out value="${isEdit ? 'Leave blank to keep current' : 'At least 8 characters'}">" minlength="8" autocomplete="new-password">
            <small class="form-hint"><c:out value="${isEdit ? 'Leave blank to keep current password' : 'Minimum 8 characters'}"/></small>
        </div>

        <!-- Trainer-specific field -->
        <div class="form-group" id="specialisationGroup" style="display: none;">
            <label for="specialisation">Specialisation <span class="required">*</span></label>
            <input type="text" id="specialisation" name="specialisation" placeholder="e.g., Java EE & Servlets" maxlength="100">
            <small class="form-hint">Required for TRAINER role</small>
        </div>

        <!-- Student-specific field -->
        <div class="form-group" id="studentNumberGroup" style="display: none;">
            <label for="studentNumber">Student Number <span class="required">*</span></label>
            <input type="text" id="studentNumber" name="studentNumber" placeholder="e.g., STU1000" pattern="STU\d+">
            <small class="form-hint">Format: STU followed by digits. Required for STUDENT role</small>
        </div>

        <div class="form-group checkbox-group">
            <label class="checkbox-label">
                <input type="checkbox" name="active" value="true" <c:if test="${!isEdit || user.active}">checked</c:if>>
                <span class="checkbox-custom"></span>
                Active
            </label>
        </div>

        <div class="form-actions">
            <a href="${contextPath}/admin/users" class="btn btn-secondary">Cancel</a>
            <button type="submit" class="btn btn-primary"><c:out value="${isEdit ? 'Update' : 'Create'}"/> User</button>
        </div>
    </form>
</div>

<script>
function toggleRoleFields(role) {
    const specGroup = document.getElementById('specialisationGroup');
    const stuGroup = document.getElementById('studentNumberGroup');
    specGroup.style.display = role === 'TRAINER' ? 'block' : 'none';
    stuGroup.style.display = role === 'STUDENT' ? 'block' : 'none';
    // Set required attributes
    document.getElementById('specialisation').required = role === 'TRAINER';
    document.getElementById('studentNumber').required = role === 'STUDENT';
}

// Initialize on load
document.addEventListener('DOMContentLoaded', () => {
    const roleSelect = document.getElementById('role');
    if (roleSelect) toggleRoleFields(roleSelect.value);
});
</script>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
