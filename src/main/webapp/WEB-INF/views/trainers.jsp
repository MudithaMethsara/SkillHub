<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/fragments/header.jsp">
    <jsp:param name="title" value="Trainers"/>
    <jsp:param name="active" value="trainers"/>
</jsp:include>

<div class="page-header">
    <h1 class="page-title">Trainer Directory</h1>
    <p class="page-subtitle">Meet our expert trainers</p>
</div>

<c:if test="${empty trainers}">
    <div class="card">
        <div class="empty-state">
            <div class="empty-state-icon" aria-hidden="true"><svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg></div>
            <p class="empty-state-title">No trainers yet</p>
            <p class="empty-state-message">Trainers will appear here once added by an administrator.</p>
        </div>
    </div>
</c:if>

<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
    <c:forEach var="t" items="${trainers}">
        <article class="trainer-card">
            <header class="trainer-card-header">
                <div class="trainer-avatar" aria-hidden="true"><c:out value="${t.name.substring(0,1).toUpperCase()}"/></div>
                <div class="trainer-info">
                    <h3 class="trainer-name">
                        <c:out value="${t.name}"/>
                        <c:if test="${t.id eq sessionScope.user.refId}">
                            <span class="badge badge-info" style="margin-left: 0.5rem; font-size: var(--text-xs);">You</span>
                        </c:if>
                    </h3>
                    <p class="trainer-speciality"><c:out value="${t.speciality}"/> &middot; <c:out value="${t.id}"/></p>
                </div>
            </header>
            <p class="trainer-bio"><c:out value="${t.bio}"/></p>
            <a href="mailto:${t.email}" class="trainer-email">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path><polyline points="22,6 12,13 2,6"></polyline></svg>
                <c:out value="${t.email}"/>
            </a>

            <h4 class="trainer-courses-title">Assigned programmes</h4>
            <c:choose>
                <c:when test="${empty coursesByTrainer[t.id]}">
                    <p class="trainer-courses-empty">No programmes assigned yet.</p>
                </c:when>
                <c:otherwise>
                    <ul class="trainer-courses-list">
                        <c:forEach var="c" items="${coursesByTrainer[t.id]}">
                            <li><c:out value="${c.title}"/></li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
        </article>
    </c:forEach>
</div>

<c:if test="${sessionScope.role eq 'ADMIN'}">
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6" style="margin-top: 2rem;">
        <div class="card">
            <div class="card-header">
                <h2 class="card-title">Assign Trainer to Programme</h2>
            </div>
            <div class="card-body">
                <form class="stack" method="post" action="${ctx}/trainers" data-validate="true" novalidate>
                    <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="assign">

                    <div class="form-group">
                        <label for="courseId" class="form-label"><span class="required">Programme</span></label>
                        <select id="courseId" name="courseId" class="form-select" required aria-describedby="courseId-hint">
                            <option value="">Select a programme</option>
                            <c:forEach var="c" items="${allCourses}">
                                <option value="${c.id}"><c:out value="${c.id}"/> - <c:out value="${c.title}"/></option>
                            </c:forEach>
                        </select>
                        <span id="courseId-hint" class="form-hint">Choose the programme to assign</span>
                    </div>

                    <div class="form-group">
                        <label for="trainerId" class="form-label"><span class="required">Trainer</span></label>
                        <select id="trainerId" name="trainerId" class="form-select" required aria-describedby="trainerId-hint">
                            <option value="">Select a trainer</option>
                            <c:forEach var="t" items="${trainers}">
                                <option value="${t.id}"><c:out value="${t.name}"/></option>
                            </c:forEach>
                        </select>
                        <span id="trainerId-hint" class="form-hint">Choose the trainer to assign</span>
                    </div>

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="8.5" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg>
                            Assign
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <div class="card">
            <div class="card-header">
                <h2 class="card-title">Add Trainer</h2>
            </div>
            <div class="card-body">
                <form class="stack" method="post" action="${ctx}/trainers" data-validate="true" novalidate>
                    <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="add">

                    <div class="form-row">
                        <div class="form-group">
                            <label for="name" class="form-label"><span class="required">Name</span></label>
                            <input type="text" id="name" name="name" class="form-input" required maxlength="60" autocomplete="name" aria-describedby="name-hint">
                            <span id="name-hint" class="form-hint">Trainer's full name</span>
                        </div>
                        <div class="form-group">
                            <label for="speciality" class="form-label"><span class="required">Speciality</span></label>
                            <input type="text" id="speciality" name="speciality" class="form-input" required maxlength="60" autocomplete="off" aria-describedby="speciality-hint">
                            <span id="speciality-hint" class="form-hint">Area of expertise</span>
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label for="email" class="form-label"><span class="required">Email</span></label>
                            <input type="email" id="email" name="email" class="form-input" required autocomplete="email" aria-describedby="email-hint">
                            <span id="email-hint" class="form-hint">Contact email</span>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="bio" class="form-label">Short bio</label>
                        <textarea id="bio" name="bio" class="form-textarea" maxlength="250" rows="3" aria-describedby="bio-hint"></textarea>
                        <span id="bio-hint" class="form-hint">Brief professional background (max 250 characters)</span>
                    </div>

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                            Add trainer
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</c:if>

<jsp:include page="/WEB-INF/views/fragments/footer.jsp"/>