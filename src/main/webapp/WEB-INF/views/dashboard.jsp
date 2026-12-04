<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<jsp:include page="/WEB-INF/views/fragments/header.jsp">
    <jsp:param name="title" value="Dashboard"/>
    <jsp:param name="active" value="dashboard"/>
</jsp:include>

<div class="dashboard-welcome">
    <h1 class="dashboard-welcome-title">Welcome, <c:out value="${sessionScope.user.fullName}"/></h1>
    <p class="dashboard-welcome-meta">
        <span class="badge badge-${sessionScope.role.toLowerCase()}"><c:out value="${sessionScope.role}"/></span>
        <span>Signed in since <c:out value="${sessionScope.loginTime}"/></span>
    </p>
</div>

<%-- Shared summary widget (also served alone at /dashboard?fragment=stats via RequestDispatcher.include) --%>
<jsp:include page="/WEB-INF/views/fragments/stats-banner.jsp"/>

<c:choose>
    <c:when test="${sessionScope.role eq 'ADMIN'}">
        <div class="quick-actions">
            <a href="${pageContext.request.contextPath}/courses" class="quick-action" data-confirm="false">
                <div class="quick-action-icon" aria-hidden="true"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg></div>
                <span class="quick-action-title">Manage Programmes</span>
                <span class="quick-action-desc">Create, edit, and view all courses</span>
            </a>
            <a href="${pageContext.request.contextPath}/students" class="quick-action" data-confirm="false">
                <div class="quick-action-icon" aria-hidden="true"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="8.5" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg></div>
                <span class="quick-action-title">Manage Students</span>
                <span class="quick-action-desc">Register and manage student accounts</span>
            </a>
            <a href="${pageContext.request.contextPath}/trainers" class="quick-action" data-confirm="false">
                <div class="quick-action-icon" aria-hidden="true"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg></div>
                <span class="quick-action-title">Manage Trainers</span>
                <span class="quick-action-desc">Add trainers and assign to courses</span>
            </a>
            <a href="${pageContext.request.contextPath}/attendance" class="quick-action" data-confirm="false">
                <div class="quick-action-icon" aria-hidden="true"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg></div>
                <span class="quick-action-title">Attendance</span>
                <span class="quick-action-desc">View and manage all attendance records</span>
            </a>
        </div>

        <div class="dashboard-section">
            <div class="dashboard-section-header">
                <h2 class="dashboard-section-title">Programme Enrolment</h2>
            </div>
            <div class="card">
                <div class="table-wrapper">
                    <table class="table table-striped" role="table">
                        <thead>
                            <tr>
                                <th scope="col">Programme</th>
                                <th scope="col">Enrolled</th>
                                <th scope="col">Capacity</th>
                                <th scope="col">Availability</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="c" items="${courses}">
                                <c:set var="enrolled" value="${counts[c.id]}"/>
                                <c:set var="left" value="${c.capacity - enrolled}"/>
                                <tr>
                                    <td><strong><c:out value="${c.title}"/></strong></td>
                                    <td><c:out value="${enrolled}"/></td>
                                    <td><c:out value="${c.capacity}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${left le 0}"><span class="badge badge-error">Full</span></c:when>
                                            <c:when test="${left le 5}"><span class="badge badge-warning">${left} seats left</span></c:when>
                                            <c:otherwise><span class="badge badge-success">${left} seats available</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="dashboard-section">
            <div class="dashboard-section-header">
                <h2 class="dashboard-section-title">Latest Registrations</h2>
                <a href="${pageContext.request.contextPath}/students" class="btn btn-ghost btn-sm">View all</a>
            </div>
            <div class="card">
                <c:if test="${empty recentStudents}">
                    <div class="empty-state" style="padding: 2rem;">
                        <p class="muted" style="margin: 0;">No recent student registrations.</p>
                    </div>
                </c:if>
                <c:forEach var="s" items="${recentStudents}" varStatus="loop">
                    <div style="display: flex; align-items: center; justify-content: space-between; padding: 1rem; border-bottom: 1px solid var(--border-light);">
                        <div style="display: flex; align-items: center; gap: 1rem;">
                            <div class="user-avatar" style="width: 44px; height: 44px; font-size: 1.1rem;"><c:out value="${s.fullName.substring(0,1).toUpperCase()}"/></div>
                            <div>
                                <strong style="color: var(--text-primary);"><c:out value="${s.fullName}"/></strong>
                                <div class="muted" style="font-size: var(--text-sm);"><c:out value="${s.id}"/> &middot; <c:out value="${s.registeredOn}"/></div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
                <div style="padding: 1rem; background: var(--bg-tertiary); border-radius: 0 0 var(--radius-lg) var(--radius-lg);">
                    <p class="muted" style="margin: 0;">Attendance records for today: <strong><c:out value="${markedToday}"/></strong></p>
                </div>
            </div>
        </div>
    </c:when>

    <c:when test="${sessionScope.role eq 'TRAINER'}">
        <div class="quick-actions">
            <a href="${pageContext.request.contextPath}/attendance" class="quick-action" data-confirm="false">
                <div class="quick-action-icon" aria-hidden="true"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg></div>
                <span class="quick-action-title">Mark Attendance</span>
                <span class="quick-action-desc">Record attendance for your courses</span>
            </a>
            <a href="${pageContext.request.contextPath}/courses" class="quick-action" data-confirm="false">
                <div class="quick-action-icon" aria-hidden="true"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg></div>
                <span class="quick-action-title">My Programmes</span>
                <span class="quick-action-desc">View assigned courses and rosters</span>
            </a>
        </div>

        <div class="dashboard-section">
            <div class="dashboard-section-header">
                <h2 class="dashboard-section-title">My Programmes (<c:out value="${myStudentCount}"/> students total)</h2>
            </div>
            <c:if test="${empty myCourses}">
                <div class="card">
                    <div class="empty-state">
                        <div class="empty-state-icon" aria-hidden="true"><svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg></div>
                        <p class="empty-state-title">No programmes assigned yet</p>
                        <p class="empty-state-message">Contact an administrator to be assigned to a programme.</p>
                    </div>
                </div>
            </c:if>
            <c:forEach var="c" items="${myCourses}">
                <div class="card" style="margin-bottom: 1rem;">
                    <div style="display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 1rem; padding: 1.25rem;">
                        <div style="display: flex; align-items: center; gap: 1rem;">
                            <div class="stat-icon stat-icon--primary" aria-hidden="true"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg></div>
                            <div>
                                <h3 style="margin: 0 0 0.25rem; font-size: var(--text-lg);"><c:out value="${c.title}"/></h3>
                                <p class="muted" style="margin: 0; font-size: var(--text-sm);"><c:out value="${c.category}"/> &middot; <c:out value="${c.durationWeeks}"/> weeks</p>
                            </div>
                        </div>
                        <div style="display: flex; align-items: center; gap: 1rem;">
                            <span class="badge badge-info"><c:out value="${counts[c.id]}"/> / <c:out value="${c.capacity}"/> enrolled</span>
                            <a href="${pageContext.request.contextPath}/attendance?courseId=${c.id}" class="btn btn-primary btn-sm">Mark Attendance</a>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </c:when>

    <c:otherwise>
        <div class="quick-actions">
            <a href="${pageContext.request.contextPath}/courses" class="quick-action" data-confirm="false">
                <div class="quick-action-icon" aria-hidden="true"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg></div>
                <span class="quick-action-title">Browse Programmes</span>
                <span class="quick-action-desc">Find and enrol in new courses</span>
            </a>
            <a href="${pageContext.request.contextPath}/attendance" class="quick-action" data-confirm="false">
                <div class="quick-action-icon" aria-hidden="true"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg></div>
                <span class="quick-action-title">My Attendance</span>
                <span class="quick-action-desc">View your attendance records</span>
            </a>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div class="dashboard-section">
                <div class="dashboard-section-header">
                    <h2 class="dashboard-section-title">My Enrolled Programmes</h2>
                </div>
                <div class="card">
                    <c:if test="${empty myCourses}">
                        <div class="empty-state">
                            <div class="empty-state-icon" aria-hidden="true"><svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg></div>
                            <p class="empty-state-title">Not enrolled in any programmes yet</p>
                            <p class="empty-state-message">Browse available programmes and enrol to start learning.</p>
                            <a href="${pageContext.request.contextPath}/courses" class="btn btn-primary" style="margin-top: 1rem;">Browse Programmes</a>
                        </div>
                    </c:if>
                    <c:forEach var="c" items="${myCourses}">
                        <div style="padding: 1rem; border-bottom: 1px solid var(--border-light);">
                            <strong style="color: var(--text-primary);"><c:out value="${c.title}"/></strong>
                            <div class="muted" style="font-size: var(--text-sm); margin-top: 0.25rem;"><c:out value="${c.category}"/> &middot; <c:out value="${c.durationWeeks}"/> weeks</div>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <div class="dashboard-section">
                <div class="dashboard-section-header">
                    <h2 class="dashboard-section-title">My Attendance</h2>
                </div>
                <div class="card" style="text-align: center; padding: 2rem;">
                    <div style="font-size: 4rem; font-weight: 800; color: var(--color-primary); line-height: 1; margin-bottom: 0.5rem;"><c:out value="${attRate}"/>%</div>
                    <p class="muted" style="margin: 0 0 1.5rem;"><c:out value="${attAttended}"/> of <c:out value="${attTotal}"/> sessions attended</p>
                    <a href="${pageContext.request.contextPath}/attendance" class="btn btn-primary">View Full Records</a>
                </div>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<jsp:include page="/WEB-INF/views/fragments/footer.jsp"/>