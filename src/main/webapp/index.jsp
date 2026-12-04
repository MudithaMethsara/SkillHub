<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- Public landing page. Reads shared data directly from APPLICATION scope (ServletContext). --%>
<jsp:include page="/WEB-INF/views/fragments/header.jsp">
    <jsp:param name="title" value="Welcome"/>
    <jsp:param name="active" value="home"/>
</jsp:include>

<section class="hero" aria-labelledby="hero-title">
    <div class="hero-content">
        <h1 id="hero-title" class="hero-title"><c:out value="${applicationScope.academyName}"/></h1>
        <p class="hero-subtitle"><c:out value="${applicationScope.academyTagline}"/></p>
        <div class="hero-actions">
            <a href="${pageContext.request.contextPath}/courses" class="btn btn-primary btn-lg">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg>
                Browse Programmes
            </a>
            <a href="${pageContext.request.contextPath}/register" class="btn btn-secondary btn-lg">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="8.5" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg>
                Register as Student
            </a>
        </div>
    </div>
</section>

<div class="container">
    <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div class="card">
            <div class="card-header">
                <h2 class="card-title">Our Programmes</h2>
            </div>
            <div class="card-body">
                <c:if test="${empty applicationScope.store.courses}">
                    <div class="empty-state">
                        <div class="empty-state-icon" aria-hidden="true">
                            <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg>
                        </div>
                        <p class="empty-state-message">No programmes available at the moment.</p>
                    </div>
                </c:if>
                <div class="grid gap-4">
                    <c:forEach var="c" items="${applicationScope.store.courses}">
                        <article class="course-card">
                            <header class="course-card-header">
                                <span class="badge badge-primary">${c.category}</span>
                                <h3 class="course-card-title"><c:out value="${c.title}"/></h3>
                            </header>
                            <div class="course-card-body">
                                <p class="course-card-description"><c:out value="${c.description}"/></p>
                                <div class="course-card-meta">
                                    <span class="course-card-meta-item">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="10"></circle><polyline points="12 6 12 12 16 14"></polyline></svg>
                                        <strong><c:out value="${c.durationWeeks}"/></strong> weeks
                                    </span>
                                    <span class="course-card-meta-item">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><line x1="12" y1="1" x2="12" y2="23"></line><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"></path></svg>
                                        <c:out value="${applicationScope.currency}"/> <fmt:formatNumber value="${c.fee}" maxFractionDigits="0"/>
                                    </span>
                                </div>
                            </div>
                            <footer class="course-card-footer">
                                <c:choose>
                                    <c:when test="${not empty sessionScope.user and sessionScope.role eq 'STUDENT'}">
                                        <form method="post" action="${pageContext.request.contextPath}/courses" class="btn-block">
                                            <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                                            <input type="hidden" name="courseId" value="${c.id}">
                                            <c:choose>
                                                <c:when test="${myCourseIds.contains(c.id)}">
                                                    <input type="hidden" name="action" value="drop">
                                                    <button type="submit" class="btn btn-danger btn-block">Withdraw</button>
                                                </c:when>
                                                <c:when test="${(c.capacity - counts[c.id]) le 0}">
                                                    <button type="button" class="btn btn-secondary btn-block" disabled>Full</button>
                                                </c:when>
                                                <c:otherwise>
                                                    <input type="hidden" name="action" value="enrol">
                                                    <button type="submit" class="btn btn-primary btn-block">Enrol Now</button>
                                                </c:otherwise>
                                            </c:choose>
                                        </form>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${pageContext.request.contextPath}/login?msg=login_required" class="btn btn-primary btn-block">Sign in to enrol</a>
                                    </c:otherwise>
                                </c:choose>
                            </footer>
                        </article>
                    </c:forEach>
                </div>
            </div>
        </div>

        <div class="card" style="grid-column: 1 / -1;">
            <div class="card-header">
                <h2 class="card-title">Why Choose SkillHub?</h2>
            </div>
            <div class="card-body">
                <div class="grid grid-cols-1 sm:grid-cols-3 gap-6">
                    <div class="text-center p-4">
                        <div class="stat-icon stat-icon--primary mx-auto mb-3">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"></polygon></svg>
                        </div>
                        <h3 style="margin-bottom: 0.5rem;">Expert Trainers</h3>
                        <p class="muted" style="margin: 0;">Learn from industry professionals with real-world experience.</p>
                    </div>
                    <div class="text-center p-4">
                        <div class="stat-icon stat-icon--success mx-auto mb-3">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"></path></svg>
                        </div>
                        <h3 style="margin-bottom: 0.5rem;">Flexible Learning</h3>
                        <p class="muted" style="margin: 0;">Study at your own pace with online and hybrid options.</p>
                    </div>
                    <div class="text-center p-4">
                        <div class="stat-icon stat-icon--info mx-auto mb-3">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"></path><polyline points="3.27 6.96 12 12.01 20.73 6.96"></polyline><line x1="12" y1="22.08" x2="12" y2="12"></line></svg>
                        </div>
                        <h3 style="margin-bottom: 0.5rem;">Career Support</h3>
                        <p class="muted" style="margin: 0;">Job placement assistance and networking opportunities.</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 mt-8">
        <div class="card">
            <div class="card-header">
                <h2 class="card-title">Quick Stats</h2>
            </div>
            <div class="card-body">
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon stat-icon--primary" aria-hidden="true">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="8.5" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg>
                        </div>
                        <div class="stat-value"><c:out value="${applicationScope.store.studentCount}"/></div>
                        <div class="stat-label">Registered Students</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon stat-icon--success" aria-hidden="true">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                        </div>
                        <div class="stat-value"><c:out value="${applicationScope.store.trainerCount}"/></div>
                        <div class="stat-label">Expert Trainers</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon stat-icon--info" aria-hidden="true">
                            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"></circle><polyline points="12 6 12 12 16 14"></polyline></svg>
                        </div>
                        <div class="stat-value"><c:out value="${applicationScope.activeSessions}"/></div>
                        <div class="stat-label">Active Sessions</div>
                    </div>
                </div>
            </div>
        </div>

        <div class="card" style="grid-column: 1 / -1;">
            <div class="card-header">
                <h2 class="card-title">Get Started Today</h2>
            </div>
            <div class="card-body">
                <div style="display: flex; flex-wrap: wrap; gap: 1rem; align-items: center; justify-content: center;">
                    <p class="lead" style="margin: 0;">Ready to advance your career?</p>
                    <a href="${pageContext.request.contextPath}/register" class="btn btn-primary btn-lg">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="8.5" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg>
                        Create Free Account
                    </a>
                    <a href="${pageContext.request.contextPath}/courses" class="btn btn-secondary btn-lg">Explore Programmes</a>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/fragments/footer.jsp"/>