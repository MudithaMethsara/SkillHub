<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/fragments/header.jsp">
    <jsp:param name="title" value="Programmes"/>
    <jsp:param name="active" value="courses"/>
</jsp:include>

<div class="page-header">
    <h1 class="page-title">Programme Catalogue</h1>
    <p class="page-subtitle">Browse and enrol in available programmes</p>
</div>

<div class="filter-bar" role="search" aria-label="Filter programmes">
    <form method="get" action="${ctx}/courses" class="flex flex-wrap gap-3" style="width: 100%;">
        <div class="form-field" style="flex: 1; min-width: 200px;">
            <label for="q" class="form-label">Search</label>
            <input type="search" id="q" name="q" class="form-input" value="<c:out value='${q}'/>" placeholder="e.g. Java, leadership, management" aria-describedby="q-hint">
            <span id="q-hint" class="form-hint">Search by title or description</span>
        </div>
        <div class="form-field" style="min-width: 180px;">
            <label for="category" class="form-label">Category</label>
            <select id="category" name="category" class="form-select" aria-describedby="category-hint">
                <option value="">All categories</option>
                <c:forEach var="cat" items="${categories}">
                    <option value="${cat}" ${cat eq selectedCategory ? 'selected' : ''}><c:out value="${cat}"/></option>
                </c:forEach>
            </select>
            <span id="category-hint" class="form-hint">Filter by category</span>
        </div>
        <div style="flex: 0;">
            <button type="submit" class="btn btn-primary" style="height: 42px;">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                Filter
            </button>
        </div>
    </form>
</div>

<c:if test="${empty courses}">
    <div class="card">
        <div class="empty-state">
            <div class="empty-state-icon" aria-hidden="true"><svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg></div>
            <p class="empty-state-title">No programmes match your search</p>
            <p class="empty-state-message">Try adjusting your filters or search terms.</p>
            <a href="${ctx}/courses" class="btn btn-primary" style="margin-top: 1rem;">Clear filters</a>
        </div>
    </div>
</c:if>

<c:if test="${not empty courses}">
    <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        <c:forEach var="c" items="${courses}">
            <c:set var="taken" value="${counts[c.id]}"/>
            <c:set var="left" value="${c.capacity - taken}"/>
            <article class="course-card">
                <header class="course-card-header">
                    <span class="badge badge-primary"><c:out value="${c.category}"/></span>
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
                        <span class="course-card-meta-item">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>
                            Trainer: <c:out value="${empty trainerNames[c.trainerId] ? 'To be assigned' : trainerNames[c.trainerId]}"/>
                        </span>
                        <span class="course-card-meta-item">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="2" y="7" width="20" height="14" rx="2"></rect><path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"></path></svg>
                            <strong><c:out value="${left}"/></strong> of <c:out value="${c.capacity}"/> seats
                        </span>
                    </div>
                </div>
                <footer class="course-card-footer">
                    <c:if test="${sessionScope.role eq 'STUDENT'}">
                        <form method="post" action="${ctx}/courses" class="w-full">
                            <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="courseId" value="${c.id}">
                            <c:choose>
                                <c:when test="${myCourseIds.contains(c.id)}">
                                    <input type="hidden" name="action" value="drop">
                                    <button type="submit" class="btn btn-danger btn-block">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
                                        Withdraw
                                    </button>
                                </c:when>
                                <c:when test="${left le 0}">
                                    <button type="button" class="btn btn-secondary btn-block" disabled>
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="10"></circle><line x1="15" y1="9" x2="9" y2="15"></line><line x1="9" y1="9" x2="15" y2="15"></line></svg>
                                        Full
                                    </button>
                                </c:when>
                                <c:otherwise>
                                    <input type="hidden" name="action" value="enrol">
                                    <button type="submit" class="btn btn-primary btn-block">
                                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                                        Enrol now
                                    </button>
                                </c:otherwise>
                            </c:choose>
                        </form>
                    </c:if>
                    <c:if test="${not empty sessionScope.user and sessionScope.role ne 'STUDENT'}">
                        <div class="muted" style="font-size: var(--text-sm); text-align: center;">
                            <c:choose>
                                <c:when test="${sessionScope.role eq 'TRAINER' and c.trainerId eq sessionScope.user.refId}"><span class="badge badge-info">Your programme</span></c:when>
                                <c:when test="${sessionScope.role eq 'ADMIN'}"><span class="badge badge-neutral">Admin view</span></c:when>
                                <c:otherwise><span class="badge badge-neutral"><c:out value="${left}"/> seats available</span></c:otherwise>
                            </c:choose>
                        </div>
                    </c:if>
                    <c:if test="${empty sessionScope.user}">
                        <p class="muted" style="margin: 0; font-size: var(--text-sm); text-align: center;">Sign in to enrol in this programme</p>
                    </c:if>
                </footer>
            </article>
        </c:forEach>
    </div>
</c:if>

<c:if test="${sessionScope.role eq 'ADMIN'}">
    <div class="card" style="margin-top: 2rem;">
        <div class="card-header">
            <h2 class="card-title">Add a Programme</h2>
        </div>
        <div class="card-body">
            <form class="stack" method="post" action="${ctx}/courses" data-validate="true" novalidate>
                <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                <input type="hidden" name="action" value="add">

                <div class="form-row">
                    <div class="form-group">
                        <label for="title" class="form-label"><span class="required">Title</span></label>
                        <input type="text" id="title" name="title" class="form-input" required maxlength="80" autocomplete="off" aria-describedby="title-hint">
                        <span id="title-hint" class="form-hint">Programme title (max 80 characters)</span>
                    </div>
                    <div class="form-group">
                        <label for="cat" class="form-label"><span class="required">Category</span></label>
                        <input type="text" id="cat" name="category" class="form-input" required list="catlist" maxlength="40" autocomplete="off" aria-describedby="cat-hint">
                        <datalist id="catlist">
                            <c:forEach var="cat" items="${categories}"><option value="${cat}"></option></c:forEach>
                        </datalist>
                        <span id="cat-hint" class="form-hint">Select or enter a category</span>
                    </div>
                </div>

                <div class="form-group">
                    <label for="desc" class="form-label"><span class="required">Description</span></label>
                    <textarea id="desc" name="description" class="form-textarea" required maxlength="300" rows="3" aria-describedby="desc-hint"></textarea>
                    <span id="desc-hint" class="form-hint">Brief description of the programme (max 300 characters)</span>
                </div>

                <div class="form-row form-row-4">
                    <div class="form-group">
                        <label for="weeks" class="form-label"><span class="required">Weeks</span></label>
                        <input type="number" id="weeks" name="weeks" class="form-input" min="1" max="104" value="8" required aria-describedby="weeks-hint">
                        <span id="weeks-hint" class="form-hint">1-104 weeks</span>
                    </div>
                    <div class="form-group">
                        <label for="fee" class="form-label"><span class="required">Fee (<c:out value="${applicationScope.currency}"/>)</span></label>
                        <input type="number" id="fee" name="fee" class="form-input" min="0" step="0.01" value="300" required aria-describedby="fee-hint">
                        <span id="fee-hint" class="form-hint">Course fee</span>
                    </div>
                    <div class="form-group">
                        <label for="cap" class="form-label"><span class="required">Capacity</span></label>
                        <input type="number" id="cap" name="capacity" class="form-input" min="1" max="500" value="20" required aria-describedby="cap-hint">
                        <span id="cap-hint" class="form-hint">1-500 students</span>
                    </div>
                    <div class="form-group">
                        <label for="tr" class="form-label">Trainer</label>
                        <select id="tr" name="trainerId" class="form-select" aria-describedby="tr-hint">
                            <option value="">Assign later</option>
                            <c:forEach var="t" items="${trainers}"><option value="${t.id}"><c:out value="${t.name}"/></option></c:forEach>
                        </select>
                        <span id="tr-hint" class="form-hint">Optional: assign a trainer now</span>
                    </div>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary btn-lg">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><line x1="12" y1="5" x2="12" y2="19"></line><line x1="5" y1="12" x2="19" y2="12"></line></svg>
                        Create programme
                    </button>
                </div>
            </form>
        </div>
    </div>
</c:if>

<jsp:include page="/WEB-INF/views/fragments/footer.jsp"/>