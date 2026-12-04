<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="/WEB-INF/views/fragments/header.jsp">
    <jsp:param name="title" value="Access denied"/>
</jsp:include>

<div class="container" style="display: flex; align-items: center; justify-content: center; min-height: 60vh; text-align: center;">
    <div class="card" style="max-width: 500px; width: 100%;">
        <div class="card-body" style="padding: 3rem 2rem;">
            <div class="stat-icon stat-icon--error mx-auto mb-4" aria-hidden="true" style="width: 72px; height: 72px; font-size: 1.5rem;">
                <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="12" cy="12" r="10"></circle><line x1="4.93" y1="4.93" x2="19.07" y2="19.07"></line></svg>
            </div>

            <h1 style="margin: 0 0 1rem; font-size: var(--text-3xl);">403</h1>
            <h2 style="margin: 0 0 1rem; font-size: var(--text-xl); font-weight: 600; color: var(--text-secondary);">Access denied</h2>
            <p class="muted" style="margin: 0 0 2rem;"><c:out value="${empty reason ? 'You do not have permission to view this page.' : reason}"/></p>

            <c:if test="${not empty sessionScope.user}">
                <div style="padding: 1rem; background: var(--bg-tertiary); border-radius: var(--radius-md); margin-bottom: 2rem;">
                    <p class="muted" style="margin: 0;">Signed in as <strong><c:out value="${sessionScope.user.username}"/></strong> (<span class="badge badge-${sessionScope.role.toLowerCase()}"><c:out value="${sessionScope.role}"/></span>).</p>
                </div>
            </c:if>

            <div style="display: flex; flex-wrap: wrap; gap: 1rem; justify-content: center;">
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">
                        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-primary btn-lg">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="3" y="3" width="7" height="7" rx="1"></rect><rect x="14" y="3" width="7" height="7" rx="1"></rect><rect x="3" y="14" width="7" height="7" rx="1"></rect><rect x="14" y="14" width="7" height="7" rx="1"></rect></svg>
                            Back to dashboard
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="btn btn-primary btn-lg">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"></path><polyline points="10 17 15 12 10 7"></polyline><line x1="15" y1="12" x2="3" y2="12"></line></svg>
                            Sign in
                        </a>
                    </c:otherwise>
                </c:choose>
                <a href="${pageContext.request.contextPath}/" class="btn btn-secondary btn-lg">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path><polyline points="9 22 9 12 15 12 15 22"></polyline></svg>
                    Home
                </a>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/fragments/footer.jsp"/>