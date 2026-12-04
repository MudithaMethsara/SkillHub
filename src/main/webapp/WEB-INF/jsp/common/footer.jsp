<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
%>
    </main>

<footer class="site-footer" role="contentinfo">
    <div class="container footer-inner">
        <div class="footer-brand">
            <svg class="logo-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                <path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"/>
            </svg>
            <span>SkillHub Training Academy</span>
        </div>
        <p class="footer-copy">
            &copy; <c:out value="${java.time.Year.now()}"/> SkillHub Training Academy.
            HF2J Web Component Development I Assessment Project.
        </p>
        <nav class="footer-links" aria-label="Footer links">
            <a href="${contextPath}/">Home</a>
            <a href="${contextPath}/auth/login">Login</a>
            <c:if test="${sessionScope.currentUser != null}">
                <a href="${contextPath}/auth/logout">Logout</a>
            </c:if>
        </nav>
    </div>
</footer>

<script src="${contextPath}/js/app.js"></script>
</body>
</html>
