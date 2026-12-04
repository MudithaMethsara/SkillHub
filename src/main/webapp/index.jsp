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
    <title>SkillHub Training Academy</title>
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
                <li><a href="${contextPath}/auth/login" class="btn btn-primary">Login</a></li>
                <li><a href="${contextPath}/auth/register" class="btn btn-outline">Register</a></li>
            </ul>
        </nav>
    </div>
</header>

<main class="site-main">
    <section class="hero">
        <div class="container">
            <div class="hero-content">
                <h1>SkillHub Training Academy</h1>
                <p class="hero-tagline">Professional training management for modern learning</p>
                <div class="hero-actions">
                    <a href="${contextPath}/auth/register" class="btn btn-primary btn-lg">Get Started Free</a>
                    <a href="${contextPath}/auth/login" class="btn btn-outline btn-lg">Sign In</a>
                </div>
            </div>
        </div>
    </section>

    <section class="features">
        <div class="container">
            <h2>Features</h2>
            <div class="features-grid">
                <article class="feature-card">
                    <div class="feature-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                        </svg>
                    </div>
                    <h3>Student Management</h3>
                    <p>Self-registration, enrolment, attendance tracking, and profile management.</p>
                </article>
                <article class="feature-card">
                    <div class="feature-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M12 20h9"/><path d="M20 6h-9"/><path d="M14 6v14"/><path d="M2 6v14"/><path d="M6 10h.01"/><path d="M10 10h.01"/>
                        </svg>
                    </div>
                    <h3>Trainer Tools</h3>
                    <p>Mark attendance, view course rosters, and manage assigned courses.</p>
                </article>
                <article class="feature-card">
                    <div class="feature-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="2" y="3" width="20" height="14" rx="2"/><path d="M8 21h8"/><path d="M12 17v4"/>
                        </svg>
                    </div>
                    <h3>Admin Dashboard</h3>
                    <p>User management, course creation, enrolment oversight, session monitoring.</p>
                </article>
                <article class="feature-card">
                    <div class="feature-icon" aria-hidden="true">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                        </svg>
                    </div>
                    <h3>Secure & Compliant</h3>
                    <p>Role-based access, CSRF protection, session fixation prevention, hashed passwords.</p>
                </article>
            </div>
        </div>
    </section>

    <section class="demo-section">
        <div class="container">
            <h2>Demo Credentials</h2>
            <div class="demo-grid">
                <div class="demo-card admin">
                    <h3>Admin</h3>
                    <code>admin / Admin@123</code>
                    <p>Full system access</p>
                </div>
                <div class="demo-card trainer">
                    <h3>Trainer</h3>
                    <code>trainer1 / Trainer@123</code>
                    <p>Mark attendance, view courses</p>
                </div>
                <div class="demo-card student">
                    <h3>Student</h3>
                    <code>student1 / Student@123</code>
                    <p>Enrol, view attendance</p>
                </div>
            </div>
        </div>
    </section>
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
            &copy; 2026 SkillHub Training Academy. HF2J Web Component Development I Assessment Project.
        </p>
    </div>
</footer>

<script src="${contextPath}/js/app.js"></script>
</body>
</html>