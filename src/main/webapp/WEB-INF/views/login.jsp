<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="/WEB-INF/views/fragments/header.jsp">
    <jsp:param name="title" value="Sign in"/>
    <jsp:param name="active" value="login"/>
</jsp:include>

<div class="login-page" role="main">
    <div class="login-card">
        <header class="login-header">
            <div class="login-logo" aria-hidden="true">SH</div>
            <h1 class="login-title">Welcome back</h1>
            <p class="login-subtitle">Sign in to your SkillHub Training Academy account</p>
        </header>

        <div class="login-body">
            <c:if test="${not empty error}">
                <div class="alert alert-error alert-dismissible" role="alert">
                    <div class="alert-content">
                        <c:out value="${error}"/>
                    </div>
                    <button type="button" class="alert-close" aria-label="Dismiss">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
                    </button>
                </div>
            </c:if>

            <c:if test="${not empty info}">
                <div class="alert alert-info alert-dismissible" role="status">
                    <div class="alert-content">
                        <c:out value="${info}"/>
                    </div>
                    <button type="button" class="alert-close" aria-label="Dismiss">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
                    </button>
                </div>
            </c:if>

            <form class="login-form" method="post" action="${pageContext.request.contextPath}/login" data-validate="true" novalidate>
                <div class="form-group">
                    <label for="username" class="form-label"><span class="required">Username</span></label>
                    <input type="text" id="username" name="username" class="form-input" value="<c:out value='${username}'/>" required autocomplete="username" autofocus aria-describedby="username-hint">
                    <span id="username-hint" class="form-hint">Enter your registered username</span>
                </div>

                <div class="form-group">
                    <label for="password" class="form-label"><span class="required">Password</span></label>
                    <input type="password" id="password" name="password" class="form-input" required autocomplete="current-password" aria-describedby="password-hint">
                    <span id="password-hint" class="form-hint">Enter your password</span>
                </div>

                <button type="submit" class="btn btn-primary btn-block btn-lg">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"></path><polyline points="10 17 15 12 10 7"></polyline><line x1="15" y1="12" x2="3" y2="12"></line></svg>
                    Sign in
                </button>
            </form>

            <div style="margin-top: 1.5rem; padding-top: 1.5rem; border-top: 1px solid var(--border-light); text-align: center;">
                <p class="muted" style="margin: 0;">Don't have an account?</p>
                <a href="${pageContext.request.contextPath}/register" class="btn btn-secondary" style="margin-top: 0.75rem;">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="8.5" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg>
                    Register as Student
                </a>
            </div>
        </div>

        <footer class="login-footer">
            <p class="login-footer-text">
                <c:out value="${applicationScope.academyName}"/> &middot;
                <a href="${pageContext.request.contextPath}/" class="login-footer-link">Back to home</a>
            </p>
        </footer>
    </div>
</div>

<jsp:include page="/WEB-INF/views/fragments/footer.jsp"/>