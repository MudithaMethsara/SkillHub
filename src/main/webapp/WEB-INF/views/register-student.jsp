<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<jsp:include page="/WEB-INF/views/fragments/header.jsp">
    <jsp:param name="title" value="${publicMode ? 'Student registration' : 'Students'}"/>
    <jsp:param name="active" value="${publicMode ? 'register' : 'students'}"/>
</jsp:include>

<c:set var="canCreate" value="${publicMode or sessionScope.role eq 'ADMIN'}"/>

<div class="page-header">
    <h1 class="page-title"><c:out value="${publicMode ? 'Student registration' : (sessionScope.role eq 'STUDENT' ? 'My profile' : 'Registered students')}"/></h1>
    <p class="page-subtitle"><c:out value="${publicMode ? 'Create your student account to enrol in programmes' : (sessionScope.role eq 'STUDENT' ? 'Manage your profile information' : 'View and manage all registered students')}"/></p>
</div>

<c:if test="${not empty errors}">
    <div class="alert alert-error alert-dismissible" role="alert">
        <div class="alert-content">
            <strong>Please fix the following:</strong>
            <ul class="alert-list">
                <c:forEach var="e" items="${errors}"><li><c:out value="${e}"/></li></c:forEach>
            </ul>
        </div>
        <button type="button" class="alert-close" aria-label="Dismiss"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg></button>
    </div>
</c:if>

<c:if test="${canCreate}">
    <div class="card" style="margin-bottom: 2rem;">
        <div class="card-header">
            <h2 class="card-title"><c:out value="${publicMode ? 'Create your student account' : 'Register a new student'}"/></h2>
        </div>
        <div class="card-body">
            <form class="stack" method="post" action="${ctx}${formAction}" data-validate="true" novalidate>
                <c:if test="${not publicMode}">
                    <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="create">
                </c:if>

                <div class="form-row">
                    <div class="form-group">
                        <label for="fullName" class="form-label"><span class="required">Full name</span></label>
                        <input type="text" id="fullName" name="fullName" class="form-input" value="<c:out value='${form.fullName}'/>" required maxlength="60" minlength="2" autocomplete="name" aria-describedby="fullName-hint">
                        <span id="fullName-hint" class="form-hint">2-60 characters</span>
                    </div>
                    <div class="form-group">
                        <label for="email" class="form-label"><span class="required">Email</span></label>
                        <input type="email" id="email" name="email" class="form-input" value="<c:out value='${form.email}'/>" required autocomplete="email" aria-describedby="email-hint">
                        <span id="email-hint" class="form-hint">Enter a valid email address</span>
                    </div>
                    <div class="form-group">
                        <label for="phone" class="form-label"><span class="required">Phone</span></label>
                        <input type="tel" id="phone" name="phone" class="form-input" value="<c:out value='${form.phone}'/>" required autocomplete="tel" aria-describedby="phone-hint" pattern="[+0-9 ()-]{7,20}">
                        <span id="phone-hint" class="form-hint">7-20 digits, may include + ( ) - and spaces</span>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="interest" class="form-label"><span class="required">Area of interest</span></label>
                        <select id="interest" name="interest" class="form-select" required aria-describedby="interest-hint">
                            <option value="">Choose...</option>
                            <c:forTokens var="opt" items="Technology,Business,Professional Development" delims=",">
                                <option value="${opt}" ${form.interest eq opt ? 'selected' : ''}><c:out value="${opt}"/></option>
                            </c:forTokens>
                        </select>
                        <span id="interest-hint" class="form-hint">Select your primary programme area</span>
                    </div>
                    <div class="form-group">
                        <label for="username" class="form-label"><span class="required">Username</span></label>
                        <input type="text" id="username" name="username" class="form-input" value="<c:out value='${form.username}'/>" required pattern="[A-Za-z0-9_]{3,20}" minlength="3" maxlength="20" autocomplete="username" aria-describedby="username-hint">
                        <span id="username-hint" class="form-hint">3-20 letters, digits or underscores</span>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="password" class="form-label"><span class="required">Password</span></label>
                        <input type="password" id="password" name="password" class="form-input" minlength="6" required autocomplete="new-password" aria-describedby="password-hint" data-strength="true">
                        <span id="password-hint" class="form-hint">At least 6 characters</span>
                    </div>
                    <div class="form-group">
                        <label for="confirm" class="form-label"><span class="required">Confirm password</span></label>
                        <input type="password" id="confirm" name="confirm" class="form-input" minlength="6" required autocomplete="new-password" aria-describedby="confirm-hint">
                        <span id="confirm-hint" class="form-hint">Must match password above</span>
                    </div>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary btn-lg">
                        <c:out value="${publicMode ? 'Register' : 'Register student'}"/>
                    </button>
                    <c:if test="${publicMode}">
                        <a href="${ctx}/login" class="btn btn-secondary btn-lg">Already registered? Sign in</a>
                    </c:if>
                </div>
            </form>
        </div>
    </div>
</c:if>

<c:if test="${not publicMode}">
    <c:if test="${sessionScope.role eq 'TRAINER'}">
        <div class="alert alert-info" role="status" style="margin-bottom: 1.5rem;">
            <svg class="alert-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="12" cy="12" r="10"></circle><line x1="12" y1="16" x2="12" y2="12"></line><line x1="12" y1="8" x2="12.01" y2="8"></line></svg>
            <div class="alert-content">
                <p class="alert-message" style="margin: 0;">Showing students enrolled in your programmes.</p>
            </div>
        </div>
    </c:if>

    <div class="card">
        <div class="card-header">
            <h2 class="card-title"><c:out value="${sessionScope.role eq 'STUDENT' ? 'My Profile' : 'Student List'}"/></h2>
        </div>
        <div class="card-body" style="padding: 0;">
            <c:if test="${empty students}">
                <div class="empty-state" style="padding: 3rem;">
                    <div class="empty-state-icon" aria-hidden="true"><svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="8.5" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg></div>
                    <p class="empty-state-title">No students to show</p>
                    <p class="empty-state-message"><c:out value="${sessionScope.role eq 'STUDENT' ? 'Your profile will appear here once registered' : 'No students match the current criteria'}"/></p>
                </div>
            </c:if>

            <c:if test="${not empty students}">
                <div class="table-wrapper">
                    <table class="table table-striped" role="table">
                        <thead>
                            <tr>
                                <th scope="col">ID</th>
                                <th scope="col">Name</th>
                                <th scope="col">Username</th>
                                <th scope="col">Interest</th>
                                <th scope="col">Registered</th>
                                <th scope="col">Contact</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="s" items="${students}">
                                <tr>
                                    <td><code style="font-size: var(--text-sm);"><c:out value="${s.id}"/></code></td>
                                    <td><strong><c:out value="${s.fullName}"/></strong></td>
                                    <td><c:out value="${s.username}"/></td>
                                    <td><span class="badge badge-neutral"><c:out value="${s.programmeInterest}"/></span></td>
                                    <td><c:out value="${s.registeredOn}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${sessionScope.role eq 'ADMIN' or s.id eq sessionScope.user.refId}">
                                                <form method="post" action="${ctx}/students" class="form-row form-row-4" style="gap: 0.5rem; margin: 0;">
                                                    <input type="hidden" name="csrf" value="${sessionScope.csrfToken}">
                                                    <input type="hidden" name="action" value="update">
                                                    <input type="hidden" name="studentId" value="${s.id}">
                                                    <div class="form-group" style="margin: 0;">
                                                        <label for="email-${s.id}" class="form-label" style="display: none;">Email</label>
                                                        <input type="email" id="email-${s.id}" name="email" class="form-input form-input-sm" value="<c:out value='${s.email}'/>" required aria-label="Email for <c:out value="${s.fullName}"/>">
                                                    </div>
                                                    <div class="form-group" style="margin: 0;">
                                                        <label for="phone-${s.id}" class="form-label" style="display: none;">Phone</label>
                                                        <input type="tel" id="phone-${s.id}" name="phone" class="form-input form-input-sm" value="<c:out value='${s.phone}'/>" required aria-label="Phone for <c:out value="${s.fullName}"/>">
                                                    </div>
                                                    <div class="form-group" style="margin: 0;">
                                                        <button type="submit" class="btn btn-secondary btn-sm" style="height: 100%;">Save</button>
                                                    </div>
                                                </form>
                                            </c:when>
                                            <c:otherwise>
                                                <div>
                                                    <div><c:out value="${s.email}"/></div>
                                                    <div class="muted" style="font-size: var(--text-sm);"><c:out value="${s.phone}"/></div>
                                                </div>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:if>
        </div>
    </div>
</c:if>

<jsp:include page="/WEB-INF/views/fragments/footer.jsp"/>