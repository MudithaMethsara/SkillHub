<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="/WEB-INF/views/fragments/header.jsp">
    <jsp:param name="title" value="Error"/>
</jsp:include>

<div class="container" style="display: flex; align-items: center; justify-content: center; min-height: 60vh; text-align: center;">
    <div class="card" style="max-width: 500px; width: 100%;">
        <div class="card-body" style="padding: 3rem 2rem;">
            <div class="stat-icon stat-icon--error mx-auto mb-4" aria-hidden="true" style="width: 72px; height: 72px; font-size: 1.5rem;">
                <c:choose>
                    <c:when test="${errorCode == 404}"><svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg></c:when>
                    <c:when test="${errorCode == 403}"><svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="12" r="10"></circle><line x1="4.93" y1="4.93" x2="19.07" y2="19.07"></line></svg></c:when>
                    <c:otherwise><svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="12" r="10"></circle><line x1="12" y1="8" x2="12" y2="12"></line><line x1="12" y1="16" x2="12.01" y2="16"></line></svg></c:otherwise>
                </c:choose>
            </div>

            <h1 style="margin: 0 0 1rem; font-size: var(--text-3xl);"><c:out value="${empty errorCode ? 500 : errorCode}"/></h1>
            <h2 style="margin: 0 0 1rem; font-size: var(--text-xl); font-weight: 600; color: var(--text-secondary);"><c:out value="${empty errorTitle ? 'Something went wrong' : errorTitle}"/></h2>
            <p class="muted" style="margin: 0 0 2rem;"><c:out value="${empty errorMessage ? 'An unexpected error occurred.' : errorMessage}"/></p>

            <c:if test="${not empty errorUri}">
                <p class="muted" style="margin: 0 0 2rem; font-size: var(--text-sm);">Requested: <code style="background: var(--bg-tertiary); padding: 0.125rem 0.375rem; border-radius: var(--radius-sm);"><c:out value="${errorUri}"/></code></p>
            </c:if>

            <div style="display: flex; flex-wrap: wrap; gap: 1rem; justify-content: center;">
                <a href="${pageContext.request.contextPath}/" class="btn btn-primary btn-lg">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path><polyline points="9 22 9 12 15 12 15 22"></polyline></svg>
                    Return home
                </a>
                <button type="button" onclick="history.back()" class="btn btn-secondary btn-lg">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><line x1="19" y1="12" x2="5" y2="12"></line><polyline points="12 19 5 12 12 5"></polyline></svg>
                    Go back
                </button>
            </div>

            <c:if test="${not empty errorType}">
                <details style="margin-top: 2rem; text-align: left;">
                    <summary class="muted" style="cursor: pointer; font-size: var(--text-sm);">Technical details</summary>
                    <pre style="margin: 1rem 0 0; padding: 1rem; background: var(--bg-tertiary); border-radius: var(--radius-md); font-size: var(--text-xs); overflow: auto; white-space: pre-wrap; word-break: break-word;"><c:out value="${errorType}"/></pre>
                </details>
            </c:if>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/fragments/footer.jsp"/>