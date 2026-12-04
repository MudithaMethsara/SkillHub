<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
    boolean isEdit = (request.getAttribute("course") != null);
%>
<jsp:include page="/WEB-INF/jsp/common/header.jsp">
    <jsp:param name="title" value="<c:out value="${isEdit ? 'Edit Course' : 'Create Course'}"/>"/>
</jsp:include>

<div class="form-container">
    <div class="page-header">
        <h1><c:out value="${isEdit ? 'Edit Course' : 'Create New Course'}"/></h1>
    </div>

    <form action="${contextPath}/courses/<c:out value="${isEdit ? 'update' : 'create'}"/>" method="post" class="form" novalidate>
        <input type="hidden" name="_csrf" value="${_csrf_token}"/>
        <c:if test="${isEdit}">
            <input type="hidden" name="id" value="<c:out value="${course.id}"/>"/>
        </c:if>

        <div class="form-row">
            <div class="form-group">
                <label for="code">Course Code <span class="required">*</span></label>
                <input type="text" id="code" name="code" required
                       value="<c:out value="${course.code}"/>"
                       <c:if test="${isEdit}">readonly</c:if>
                       placeholder="e.g., CS101"
                       pattern="[A-Z]{2,4}\d{3,4}"
                       title="2-4 uppercase letters followed by 3-4 digits">
                <small class="form-hint">Format: 2-4 letters + 3-4 digits (e.g., CS101, WEB201)</small>
            </div>
            <div class="form-group">
                <label for="capacity">Capacity <span class="required">*</span></label>
                <input type="number" id="capacity" name="capacity" required min="1" max="500"
                       value="<c:out value="${course.capacity}"/>">
            </div>
        </div>

        <div class="form-group">
            <label for="title">Title <span class="required">*</span></label>
            <input type="text" id="title" name="title" required
                   value="<c:out value="${course.title}"/>" placeholder="Course title" maxlength="150">
        </div>

        <div class="form-group">
            <label for="description">Description</label>
            <textarea id="description" name="description" rows="4" placeholder="Course description"><c:out value="${course.description}"/></textarea>
        </div>

        <div class="form-group">
            <label for="trainerId">Assigned Trainer</label>
            <select id="trainerId" name="trainerId">
                <option value="">-- Unassigned --</option>
                <c:forEach var="trainer" items="${trainers}">
                    <c:set var="trainerUser" value="${userService.findById(trainer.userId)}"/>
                    <option value="<c:out value="${trainer.id}"/>" <c:if test="${course.trainerId == trainer.id}">selected</c:if>>
                        <c:out value="${trainerUser != null ? trainerUser.fullName : 'Unknown'}"/> (<c:out value="${trainer.specialisation}"/>)
                    </option>
                </c:forEach>
            </select>
        </div>

        <c:if test="${isEdit}">
            <div class="form-group checkbox-group">
                <label class="checkbox-label">
                    <input type="checkbox" name="active" value="true" <c:if test="${course.active}">checked</c:if>>
                    <span class="checkbox-custom"></span>
                    Active
                </label>
            </div>
        </c:if>

        <div class="form-actions">
            <a href="${contextPath}/courses/list" class="btn btn-secondary">Cancel</a>
            <button type="submit" class="btn btn-primary"><c:out value="${isEdit ? 'Update' : 'Create'}"/> Course</button>
        </div>
    </form>
</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp"/>
