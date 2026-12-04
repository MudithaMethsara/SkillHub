<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
    response.setStatus(500);
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="500 - Server Error"/>
</jsp:include>

<div class="error-container">
    <div class="error-card">
        <div class="error-icon" aria-hidden="true">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                <circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/>
            </svg>
        </div>
        <h1>500 - Internal Server Error</h1>
        <p class="error-message">Something went wrong on our end. We've been notified and will look into it.</p>
        <c:if test="${pageContext.exception != null}">
            <details class="exception-details">
                <summary>Technical Details (for debugging)</summary>
                <pre><c:out value="${pageContext.exception.className}"/></pre>
                <pre><c:out value="${pageContext.exception.message}"/></pre>
            </details>
        </c:if>
        <div class="error-actions">
            <a href="${contextPath}/" class="btn btn-primary">Go Home</a>
            <a href="javascript:history.back()" class="btn btn-secondary">Go Back</a>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
