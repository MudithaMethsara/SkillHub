<%-- 
    Document   : studentDashboard
    Created on : Jul 10, 2026, 1:33:26 AM
    Author     : RedWolf
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User, model.Course, java.util.List"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Student Dashboard - SkillHub</title>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/css/theme.css">
    </head>
    <body class="bg-[#0B0B0D] text-[#A1A1AA] min-h-screen flex flex-col font-sans antialiased">
        <%
            User user = (User) session.getAttribute("loggedInUser");
            List<Course> myCourses = (List<Course>) request.getAttribute("myCourses");
        %>
        <nav class="matte-navbar bg-[#08080A] border-b border-[#1F1F26] text-[#F4F4F6]">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold tracking-tight text-[#F4F4F6]">SkillHub <span class="text-[#DC2626] font-semibold">Academy</span></span>
                <div class="flex space-x-6 items-center text-sm font-medium">
                    <a href="<%=request.getContextPath()%>/courses" class="text-[#A1A1AA] hover:text-[#F4F4F6] transition">Browse Courses</a>
                    <a href="<%=request.getContextPath()%>/logout" class="matte-btn-primary px-3 py-1.5 bg-[#DC2626] hover:bg-[#B91C1C] rounded-lg text-white font-bold transition">Logout</a>
                </div>
            </div>
        </nav>

        <main class="max-w-7xl w-full mx-auto px-4 py-8 flex-grow">
            <div class="matte-card bg-[#141418] rounded-2xl p-6 shadow-[0_8px_24px_rgba(0,0,0,0.45)] border border-[#24242B] mb-8">
                <h1 class="text-3xl font-extrabold text-[#F4F4F6] tracking-tight">Welcome, <%=user.getFullName()%></h1>
                <p class="matte-badge-crimson mt-2 inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-[#DC2626]/12 text-[#F87171] border border-[#DC2626]/30">
                    Role: Student
                </p>
            </div>

            <h2 class="text-xl font-bold text-[#F4F4F6] mb-4 tracking-tight">My Enrolled Courses</h2>

            <% if (myCourses == null || myCourses.isEmpty()) {%>
            <div class="matte-empty-box bg-[#101014] rounded-xl p-8 text-center border border-dashed border-[#2E2E36]">
                <p class="text-[#A1A1AA] mb-4">You are not enrolled in any course yet.</p>
                <a href="<%=request.getContextPath()%>/courses" class="matte-btn-primary inline-flex items-center px-4 py-2 bg-[#DC2626] hover:bg-[#B91C1C] text-white font-bold rounded-lg text-sm transition">
                    Browse available courses
                </a>
            </div>
            <% } else { %>
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                <% for (Course c : myCourses) {%>
                <div class="matte-course-card bg-[#141418] p-6 rounded-xl border border-[#24242B] hover:border-[#DC2626]/60 shadow-[0_8px_24px_rgba(0,0,0,0.45)] flex flex-col justify-between transition">
                    <div>
                        <h3 class="text-lg font-bold tracking-tight text-[#F4F4F6]"><%=c.getName()%></h3>
                        <p class="text-[#A1A1AA] text-sm mt-2 line-clamp-3 leading-relaxed"><%=c.getDescription()%></p>
                    </div>
                    <div class="mt-4 pt-4 border-t border-[#24242B] text-xs text-[#71717A] font-medium">
                        Trainer: <span class="text-[#F4F4F6]"><%=c.getTrainerName()%></span>
                    </div>
                </div>
                <% } %>
            </div>
            <% }%>
        </main>
    </body>
</html>
