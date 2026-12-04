<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${param.title}"/> - SkillHub Training Academy</title>
    <link rel="stylesheet" href="${contextPath}/css/style.css">
    <link rel="icon" href="${contextPath}/favicon.ico" type="image/x-icon">
</head>
<body>
<header class="site-header">
    <div class="container header-inner">
        <a href="${contextPath}/" class="logo" aria-label="SkillHub Home">
            <svg class="logo-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                <path d="M12 2L2 7l10 5 10-5-10-5zM2 17l10 5 10-5M2 12l10 5 10-5"/>
            </svg>
            <span class="logo-text">SkillHub</span>
        </a>

        <nav class="main-nav" aria-label="Main navigation">
            <ul class="nav-list">
                <c:choose>
                    <c:when test="${sessionScope.currentUser != null}">
                        <c:set var="role" value="${sessionScope.userRole}"/>
                        <c:choose>
                            <c:when test="${role == 'ADMIN'}">
                                <li><a href="${contextPath}/admin/dashboard">Dashboard</a></li>
                                <li><a href="${contextPath}/admin/users">Users</a></li>
                                <li><a href="${contextPath}/admin/trainers">Trainers</a></li>
                                <li><a href="${contextPath}/courses/list">Courses</a></li>
                                <li><a href="${contextPath}/enrolments/all">Enrolments</a></li>
                                <li><a href="${contextPath}/admin/sessions">Sessions</a></li>
                            </c:when>
                            <c:when test="${role == 'TRAINER'}">
                                <li><a href="${contextPath}/trainer/dashboard">Dashboard</a></li>
                                <li><a href="${contextPath}/trainer/courses">My Courses</a></li>
                                <li><a href="${contextPath}/attendance/mark">Mark Attendance</a></li>
                                <li><a href="${contextPath}/attendance/view">View Attendance</a></li>
                            </c:when>
                            <c:when test="${role == 'STUDENT'}">
                                <li><a href="${contextPath}/student/dashboard">Dashboard</a></li>
                                <li><a href="${contextPath}/enrolments/catalog">Browse Courses</a></li>
                                <li><a href="${contextPath}/enrolments/my">My Enrolments</a></li>
                                <li><a href="${contextPath}/attendance/my">My Attendance</a></li>
                                <li><a href="${contextPath}/student/profile">Profile</a></li>
                            </c:when>
                        </c:choose>
                        <li class="nav-user">
                            <span class="user-badge role-${role.toLowerCase()}"><c:out value="${role}"/></span>
                            <form action="${contextPath}/auth/logout" method="post" style="display:inline">
                                <input type="hidden" name="_csrf" value="${sessionScope._csrf_token}"/>
                                <button type="submit" class="btn btn-ghost btn-sm">Logout</button>
                            </form>
                        </li>
                    </c:when>
                    <c:otherwise>
                        <li><a href="${contextPath}/auth/login" class="btn btn-primary">Login</a></li>
                        <li><a href="${contextPath}/auth/register" class="btn btn-outline">Register</a></li>
                    </c:otherwise>
                </c:choose>
            </ul>
        </nav>

        <button class="mobile-menu-toggle" aria-expanded="false" aria-controls="main-nav" aria-label="Toggle menu">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                <line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/>
            </svg>
        </button>
    </div>
</header>

<main class="site-main container" role="main">
    <c:if test="${sessionScope.flashMessage != null}">
        <div class="alert alert-success" role="alert">
            <c:out value="${sessionScope.flashMessage}"/>
            <button type="button" class="alert-close" aria-label="Dismiss">&times;</button>
        </div>
        <c:remove var="flashMessage" scope="session"/>
    </c:if>
    <c:if test="${sessionScope.flashError != null}">
        <div class="alert alert-error" role="alert">
            <c:out value="${sessionScope.flashError}"/>
            <button type="button" class="alert-close" aria-label="Dismiss">&times;</button>
        </div>
        <c:remove var="flashError" scope="session"/>
    </c:if>
    <c:if test="${param.error != null}">
        <div class="alert alert-error" role="alert">
            Invalid username or password.
            <button type="button" class="alert-close" aria-label="Dismiss">&times;</button>
        </div>
    </c:if>
    <c:if test="${param.logout != null}">
        <div class="alert alert-info" role="alert">
            You have been logged out successfully.
            <button type="button" class="alert-close" aria-label="Dismiss">&times;</button>
        </div>
    </c:if>
