<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
</main>

<footer class="footer" role="contentinfo">
    <div class="footer-inner">
        <div class="footer-brand">
            <strong><c:out value="${applicationScope.academyName}"/></strong>
            <span class="muted" style="margin-left: 1rem;">&copy; <c:out value="${applicationScope.startedAt.substring(0,4)}"/></span>
        </div>
        <nav class="footer-links" aria-label="Footer navigation">
            <a href="${pageContext.request.contextPath}/" class="${param.active == 'home' ? 'active' : ''}">Home</a>
            <c:if test="${not empty sessionScope.user}">
                <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
                <a href="${pageContext.request.contextPath}/courses">Programmes</a>
                <a href="${pageContext.request.contextPath}/trainers">Trainers</a>
            </c:if>
        </nav>
        <div class="footer-stats muted">
            Active sessions: <strong><c:out value="${applicationScope.activeSessions}"/></strong>
        </div>
    </div>
</footer>

</body>
</html>