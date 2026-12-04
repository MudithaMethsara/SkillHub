<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/fragments/header.jsp">
    <jsp:param name="title" value="Attendance"/>
    <jsp:param name="active" value="attendance"/>
</jsp:include>

<div class="page-header">
    <h1 class="page-title">Attendance</h1>
    <p class="page-subtitle"><c:choose>
        <c:when test="${sessionScope.role eq 'STUDENT'}">View your attendance records</c:when>
        <c:otherwise>Record and review attendance for your programmes</c:otherwise>
    </c:choose></p>
</div>

<c:choose>
    <%-- ============ STUDENT: read-only own records ============ --%>
    <c:when test="${sessionScope.role eq 'STUDENT'}">
        <div class="card" style="margin-bottom: 1.5rem;">
            <div class="card-body" style="display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 1rem;">
                <div>
                    <h2 style="margin: 0 0 0.5rem; font-size: var(--text-xl);">Overall Attendance</h2>
                    <div style="font-size: 3rem; font-weight: 800; color: var(--color-primary);"><c:out value="${attRate}"/>%</div>
                </div>
                <div class="muted">
                    <p style="margin: 0;"><strong><c:out value="${attAttended}"/></strong> of <strong><c:out value="${attTotal}"/></strong> sessions attended</p>
                </div>
            </div>
        </div>

        <c:if test="${empty myRecords}">
            <div class="card">
                <div class="empty-state">
                    <div class="empty-state-icon" aria-hidden="true"><svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="3" y="4" width="18" height="18" rx="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg></div>
                    <p class="empty-state-title">No attendance records yet</p>
                    <p class="empty-state-message">Your attendance will appear here once your trainer marks it.</p>
                </div>
            </div>
        </c:if>

        <c:if test="${not empty myRecords}">
            <div class="card">
                <div class="table-wrapper">
                    <table class="table table-striped" role="table">
                        <thead>
                            <tr>
                                <th scope="col">Date</th>
                                <th scope="col">Programme</th>
                                <th scope="col">Status</th>
                                <th scope="col">Recorded by</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="r" items="${myRecords}">
                                <tr>
                                    <td><c:out value="${r.date}"/></td>
                                    <td><c:out value="${courseTitles[r.courseId]}"/></td>
                                    <td><span class="badge badge-status badge-status-${r.status.toLowerCase()}"><c:out value="${r.status}"/></span></td>
                                    <td><c:out value="${r.markedBy}"/></td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:if>
    </c:when>

    <%-- ============ ADMIN / TRAINER: mark + review ============ --%>
    <c:otherwise>
        <c:if test="${empty selectable}">
            <div class="card">
                <div class="empty-state">
                    <div class="empty-state-icon" aria-hidden="true"><svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg></div>
                    <p class="empty-state-title">No programmes assigned</p>
                    <p class="empty-state-message">You have no programmes assigned to manage attendance for.</p>
                </div>
            </div>
        </c:if>

        <c:if test="${not empty selectable}">
            <div class="card" style="margin-bottom: 1.5rem;">
                <div class="card-header">
                    <h2 class="card-title">Select Programme & Date</h2>
                </div>
                <div class="card-body">
                    <form method="get" action="${ctx}/attendance" class="filter-bar" style="padding: 0; border: none; background: transparent;">
                        <div class="form-field" style="flex: 1; min-width: 250px;">
                            <label for="courseId" class="form-label">Programme</label>
                            <select id="courseId" name="courseId" class="form-select" aria-describedby="courseId-hint">
                                <c:forEach var="c" items="${selectable}">
                                    <option value="${c.id}" ${c.id eq selected.id ? 'selected' : ''}><c:out value="${c.id}"/> - <c:out value="${c.title}"/></option>
                                </c:forEach>
                            </select>
                            <span id="courseId-hint" class="form-hint">Choose a programme to manage attendance</span>
                        </div>
                        <div class="form-field" style="min-width: 180px;">
                            <label for="date" class="form-label"><span class="required">Date</span></label>
                            <input type="date" id="date" name="date" class="form-input" value="${date}" max="${today}" required aria-describedby="date-hint">
                            <span id="date-hint" class="form-hint">Cannot select future dates</span>
                        </div>
                        <div style="flex: 0;">
                            <button type="submit" class="btn btn-primary" style="height: 42px;">Load</button>
                        </div>
                    </form>
                </div>
            </div>

            <c:if test="${not empty selected}">
                <div class="card" style="margin-bottom: 1.5rem;">
                    <div class="card-header">
                        <h2 class="card-title">Roster &ndash; <c:out value="${selected.title}"/> on <c:out value="${date}"/></h2>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty roster}">
                            <div class="alert alert-info" role="status">
                                <svg class="alert-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="10"></circle><line x1="12" y1="16" x2="12" y2="12"></line><line x1="12" y1="8" x2="12.01" y2="8"></line></svg>
                                <div class="alert-content"><p class="alert-message" style="margin: 0;">No students are enrolled in this programme yet.</p></div>
                            </div>
                        </c:if>

                        <c:if test="${not empty roster}">
                            <form method="post" action="${ctx}/attendance" class="stack" data-validate="true" novalidate>
                                <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                                <input type="hidden" name="courseId" value="${selected.id}">
                                <input type="hidden" name="date" value="${date}">

                                <div class="table-wrapper">
                                    <table class="table" role="table">
                                        <thead>
                                            <tr>
                                                <th scope="col" style="width: 60%;">Student</th>
                                                <th scope="col">Status</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="s" items="${roster}">
                                                <c:set var="cur" value="${empty recordMap[s.id] ? 'PRESENT' : recordMap[s.id].status}"/>
                                                <tr>
                                                    <td>
                                                        <div style="display: flex; align-items: center; gap: 0.75rem;">
                                                            <div class="user-avatar" style="width: 36px; height: 36px; font-size: 0.875rem;"><c:out value="${s.fullName.substring(0,1).toUpperCase()}"/></div>
                                                            <div>
                                                                <strong style="color: var(--text-primary);"><c:out value="${s.fullName}"/></strong>
                                                                <div class="muted" style="font-size: var(--text-xs);"><c:out value="${s.id}"/></div>
                                                            </div>
                                                        </div>
                                                    </td>
                                                    <td>
                                                        <div class="radio-group" role="radiogroup" aria-label="Attendance status for <c:out value="${s.fullName}"/>">
                                                            <label class="radio-item ${cur eq 'PRESENT' ? 'checked' : ''}">
                                                                <input type="radio" class="radio-input" name="status_${s.id}" value="PRESENT" ${cur eq 'PRESENT' ? 'checked' : ''} aria-label="Present">
                                                                <span class="radio-label">
                                                                    <span class="radio-indicator"></span>
                                                                    Present
                                                                </span>
                                                            </label>
                                                            <label class="radio-item ${cur eq 'LATE' ? 'checked' : ''}">
                                                                <input type="radio" class="radio-input" name="status_${s.id}" value="LATE" ${cur eq 'LATE' ? 'checked' : ''} aria-label="Late">
                                                                <span class="radio-label">
                                                                    <span class="radio-indicator"></span>
                                                                    Late
                                                                </span>
                                                            </label>
                                                            <label class="radio-item ${cur eq 'ABSENT' ? 'checked' : ''}">
                                                                <input type="radio" class="radio-input" name="status_${s.id}" value="ABSENT" ${cur eq 'ABSENT' ? 'checked' : ''} aria-label="Absent">
                                                                <span class="radio-label">
                                                                    <span class="radio-indicator"></span>
                                                                    Absent
                                                                </span>
                                                            </label>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>

                                <div class="form-actions">
                                    <button type="submit" class="btn btn-primary btn-lg">
                                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M19 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11l5 5v11a2 2 0 0 1-2 2z"></path><polyline points="17 21 17 13 7 13 7 21"></polyline><polyline points="7 3 7 8 15 8"></polyline></svg>
                                        Save attendance
                                    </button>
                                </div>
                            </form>
                        </c:if>
                    </div>
                </div>

                <div class="card">
                    <div class="card-header">
                        <h2 class="card-title">Attendance History</h2>
                    </div>
                    <div class="card-body" style="padding: 0;">
                        <c:if test="${empty history}">
                            <div class="empty-state" style="padding: 2rem;">
                                <p class="muted" style="margin: 0;">No records yet for this programme.</p>
                            </div>
                        </c:if>

                        <c:if test="${not empty history}">
                            <div class="table-wrapper">
                                <table class="table table-striped" role="table">
                                    <thead>
                                        <tr>
                                            <th scope="col">Date</th>
                                            <th scope="col">Student</th>
                                            <th scope="col">Status</th>
                                            <th scope="col">Recorded by</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="r" items="${history}">
                                            <tr>
                                                <td><c:out value="${r.date}"/></td>
                                                <td><c:out value="${studentNames[r.studentId]}"/></td>
                                                <td><span class="badge badge-status badge-status-${r.status.toLowerCase()}"><c:out value="${r.status}"/></span></td>
                                                <td><c:out value="${r.markedBy}"/></td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:if>
                    </div>
                </div>
            </c:if>
        </c:if>
    </c:otherwise>
</c:choose>

<jsp:include page="/WEB-INF/views/fragments/footer.jsp"/>