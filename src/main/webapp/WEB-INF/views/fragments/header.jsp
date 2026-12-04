<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><c:out value="${param.title}"/> | <c:out value="${applicationScope.academyName}"/></title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/assets/style.css">
    <script defer src="${ctx}/assets/app.js"></script>
</head>
<body>
<header class="topbar" role="banner">
    <div class="topbar-inner">
        <a class="brand" href="${ctx}/" aria-label="SkillHub Training Academy - Home">
            <span class="brand-icon" aria-hidden="true">SH</span>
            <span class="brand-text">Skill<span class="brand-accent">Hub</span></span>
        </a>

        <button class="nav-toggle" aria-expanded="false" aria-controls="main-nav" aria-label="Open navigation menu">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <line x1="3" y1="12" x2="21" y2="12"></line>
                <line x1="3" y1="6" x2="21" y2="6"></line>
                <line x1="3" y1="18" x2="21" y2="18"></line>
            </svg>
        </button>

        <nav class="nav" id="main-nav" role="navigation" aria-label="Main navigation">
            <ul class="nav-list">
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">
                        <li><a href="${ctx}/dashboard" class="nav-link ${param.active == 'dashboard' ? 'active' : ''}"><svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="3" y="3" width="7" height="7" rx="1"></rect><rect x="14" y="3" width="7" height="7" rx="1"></rect><rect x="3" y="14" width="7" height="7" rx="1"></rect><rect x="14" y="14" width="7" height="7" rx="1"></rect></svg>Dashboard</a></li>
                        <li><a href="${ctx}/courses" class="nav-link ${param.active == 'courses' ? 'active' : ''}"><svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"></path><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"></path></svg>Programmes</a></li>
                        <li><a href="${ctx}/trainers" class="nav-link ${param.active == 'trainers' ? 'active' : ''}"><svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg>Trainers</a></li>
                        <li><a href="${ctx}/attendance" class="nav-link ${param.active == 'attendance' ? 'active' : ''}"><svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"></rect><line x1="16" y1="2" x2="16" y2="6"></line><line x1="8" y1="2" x2="8" y2="6"></line><line x1="3" y1="10" x2="21" y2="10"></line></svg>Attendance</a></li>
                        <li><a href="${ctx}/students" class="nav-link ${param.active == 'students' ? 'active' : ''}"><svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="9" cy="7" r="4"></circle><path d="M23 21v-2a4 4 0 0 0-3-3.87"></path><path d="M16 3.13a4 4 0 0 1 0 7.75"></path></svg><c:out value="${sessionScope.role eq 'STUDENT' ? 'My Profile' : 'Students'}"/></a></li>
                    </c:when>
                    <c:otherwise>
                        <li><a href="${ctx}/" class="nav-link ${param.active == 'home' ? 'active' : ''}"><svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"></path><polyline points="9 22 9 12 15 12 15 22"></polyline></svg>Home</a></li>
                        <li><a href="${ctx}/login" class="nav-link ${param.active == 'login' ? 'active' : ''}"><svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"></path><polyline points="10 17 15 12 10 7"></polyline><line x1="15" y1="12" x2="3" y2="12"></line></svg>Sign in</a></li>
                        <li><a href="${ctx}/register" class="nav-link ${param.active == 'register' ? 'active' : ''}"><svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"></path><circle cx="8.5" cy="7" r="4"></circle><line x1="20" y1="8" x2="20" y2="14"></line><line x1="23" y1="11" x2="17" y2="11"></line></svg>Register</a></li>
                    </c:otherwise>
                </c:choose>
            </ul>

            <c:if test="${not empty sessionScope.user}">
                <div class="user-menu">
                    <div class="user-info">
                        <div class="user-avatar" aria-hidden="true"><c:out value="${sessionScope.user.fullName.substring(0,1).toUpperCase()}"/></div>
                        <span class="user-name"><c:out value="${sessionScope.user.fullName}"/></span>
                        <span class="user-role user-role--${sessionScope.role.toLowerCase()}"><c:out value="${sessionScope.role}"/></span>
                    </div>
                    <a href="${ctx}/logout" class="btn-logout">
                        <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"></path><polyline points="16 17 21 12 16 7"></polyline><line x1="21" y1="12" x2="9" y2="12"></line></svg>
                        Sign out
                    </a>
                </div>
            </c:if>
        </nav>
    </div>
</header>

<main class="main-content" role="main" id="main-content">
    <c:if test="${not empty flash}">
        <div class="alert ${empty flashType ? 'info' : flashType} alert-dismissible" role="status">
            <div class="alert-content">
                <c:out value="${flash}"/>
            </div>
            <button type="button" class="alert-close" aria-label="Dismiss">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>
            </button>
        </div>
    </c:if>