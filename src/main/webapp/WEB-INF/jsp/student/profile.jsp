<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="My Profile"/>
</jsp:include>

<div class="page-header">
    <h1>My Profile</h1>
    <p class="page-subtitle">Manage your account settings</p>
</div>

<div class="form-container">
    <!-- Profile Form -->
    <section class="card">
        <header class="card-header">
            <h2>Profile Information</h2>
        </header>
        <div class="card-body">
            <form action="${contextPath}/student/profile/update" method="post" class="form" novalidate>
                <input type="hidden" name="_csrf" value="${_csrf_token}"/>

                <div class="form-row">
                    <div class="form-group">
                        <label for="username">Username</label>
                        <input type="text" id="username" value="<c:out value="${user.username}"/>" readonly>
                        <small class="form-hint">Username cannot be changed</small>
                    </div>
                    <div class="form-group">
                        <label for="studentNumber">Student Number</label>
                        <input type="text" id="studentNumber" value="<c:out value="${student.studentNumber}"/>" readonly>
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
                           value="<c:out value="${user.email}"/>" placeholder="you@example.com">
                </div>

                <button type="submit" class="btn btn-primary">Save Changes</button>
            </form>
        </div>
    </section>

    <!-- Change Password Form -->
    <section class="card">
        <header class="card-header">
            <h2>Change Password</h2>
        </header>
        <div class="card-body">
            <form action="${contextPath}/student/password" method="post" class="form" novalidate>
                <input type="hidden" name="_csrf" value="${_csrf_token}"/>

                <div class="form-group">
                    <label for="currentPassword">Current Password <span class="required">*</span></label>
                    <input type="password" id="currentPassword" name="currentPassword" required autocomplete="current-password">
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="newPassword">New Password <span class="required">*</span></label>
                        <input type="password" id="newPassword" name="newPassword" required minlength="8" autocomplete="new-password">
                    </div>
                    <div class="form-group">
                        <label for="confirmPassword">Confirm New Password <span class="required">*</span></label>
                        <input type="password" id="confirmPassword" name="confirmPassword" required autocomplete="new-password">
                    </div>
                </div>

                <button type="submit" class="btn btn-primary">Change Password</button>
            </form>
        </div>
    </section>

    <!-- Account Info -->
    <section class="card">
        <header class="card-header">
            <h2>Account Information</h2>
        </header>
        <div class="card-body">
            <dl class="info-list">
                <dt>Role</dt>
                <dd><span class="badge role-student">STUDENT</span></dd>
                <dt>Status</dt>
                <dd><span class="badge ${user.active ? 'active' : 'inactive'}"><c:out value="${user.active ? 'Active' : 'Inactive'}"/></span></dd>
                <dt>Account Created</dt>
                <dd><fmt:formatDate value="${user.createdAt}" pattern="yyyy-MM-dd HH:mm"/></dd>
                <dt>Last Updated</dt>
                <dd><fmt:formatDate value="${user.updatedAt}" pattern="yyyy-MM-dd HH:mm"/></dd>
            </dl>
        </div>
    </section>
</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
