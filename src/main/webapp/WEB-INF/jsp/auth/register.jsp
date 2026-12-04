<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Student Registration"/>
</jsp:include>

<div class="auth-container">
    <div class="auth-card">
        <div class="auth-header">
            <h1>Student Registration</h1>
            <p>Create your SkillHub student account</p>
        </div>

        <form action="${contextPath}/auth/register" method="post" class="auth-form" novalidate>
            <input type="hidden" name="_csrf" value="${_csrf_token}"/>

            <div class="form-row">
                <div class="form-group">
                    <label for="username">Username <span class="required">*</span></label>
                    <input type="text" id="username" name="username" autocomplete="username" required
                           placeholder="3-30 chars, letters, numbers, _ -"
                           pattern="[A-Za-z0-9_-]{3,30}"
                           title="3-30 characters, alphanumeric, underscore, hyphen only">
                </div>
                <div class="form-group">
                    <label for="studentNumber">Student Number <span class="required">*</span></label>
                    <input type="text" id="studentNumber" name="studentNumber" required
                           placeholder="e.g., STU1000"
                           pattern="STU\d+"
                           title="Format: STU followed by digits (e.g., STU1000)">
                </div>
            </div>

            <div class="form-group">
                <label for="fullName">Full Name <span class="required">*</span></label>
                <input type="text" id="fullName" name="fullName" required
                       placeholder="Your full name" maxlength="100">
            </div>

            <div class="form-group">
                <label for="email">Email <span class="required">*</span></label>
                <input type="email" id="email" name="email" autocomplete="email" required
                       placeholder="you@example.com">
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="password">Password <span class="required">*</span></label>
                    <input type="password" id="password" name="password" autocomplete="new-password" required
                           placeholder="At least 8 characters" minlength="8">
                </div>
                <div class="form-group">
                    <label for="confirmPassword">Confirm Password <span class="required">*</span></label>
                    <input type="password" id="confirmPassword" name="confirmPassword" autocomplete="new-password" required
                           placeholder="Confirm password">
                </div>
            </div>

            <button type="submit" class="btn btn-primary btn-block">Create Account</button>
        </form>

        <div class="auth-footer">
            <p>Already have an account? <a href="${contextPath}/auth/login">Sign In</a></p>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
