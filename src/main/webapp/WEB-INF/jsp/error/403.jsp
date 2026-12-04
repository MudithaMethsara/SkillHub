<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
    response.setStatus(403);
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="403 - Access Denied"/>
</jsp:include>

<div class="error-container">
    <div class="error-card">
        <div class="error-icon" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <circle cx="12" cy="12" r="10"/><line x1="4.93" y1="4.93" x2="19.07" y2="19.07"/>
            </svg>
        </div>
        <h1>403 - Access Denied</h1>
        <p class="error-message">
            <c:choose>
                <c:when test="${sessionScope.currentUser != null}">
                    You don't have permission to access this resource.
                    <br>Your role: <strong><c:out value="${sessionScope.userRole}"/></strong>
                    <c:if test="${requiredRole != null}"><br>Required: <strong><c:out value="${requiredRole}"/></strong></c:if>
                </c:when>
                <c:otherwise>
                    Please <a href="${contextPath}/auth/login">log in</a> to access this page.
                </c:otherwise>
            </c:choose>
        </p>
        <c:if test="${errorMessage != null}">
            <div class="alert alert-error"><c:out value="${errorMessage}"/></div>
        </c:if>
        <div class="error-actions">
            <a href="${contextPath}/" class="btn btn-primary">Go Home</a>
            <c:if test="${sessionScope.currentUser != null}">
                <a href="javascript:history.back()" class="btn btn-secondary">Go Back</a>
            </c:if>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
