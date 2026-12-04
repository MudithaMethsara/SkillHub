<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="Login"/>
</jsp:include>

<div class="auth-container">
    <div class="auth-card">
        <div class="auth-header">
            <h1>Welcome Back</h1>
            <p>Sign in to your SkillHub account</p>
        </div>

        <form action="${contextPath}/auth/login" method="post" class="auth-form" novalidate>
            <input type="hidden" name="_csrf" value="${_csrf_token}"/>

            <div class="form-group">
                <label for="username">Username</label>
                <input type="text" id="username" name="username" autocomplete="username" required autofocus
                       placeholder="Enter your username">
            </div>

            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" autocomplete="current-password" required
                       placeholder="Enter your password">
            </div>

            <button type="submit" class="btn btn-primary btn-block">Sign In</button>
        </form>

        <div class="auth-footer">
            <p>Don't have an account? <a href="${contextPath}/auth/register">Register as a Student</a></p>
            <p class="demo-hint">
                <strong>Demo Credentials:</strong><br>
                Admin: <code>admin</code> / <code>Admin@123</code><br>
                Trainer: <code>trainer1</code> / <code>Trainer@123</code><br>
                Student: <code>student1</code> / <code>Student@123</code>
            </p>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
