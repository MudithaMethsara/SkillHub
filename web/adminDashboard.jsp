<%-- 
    Document   : adminDashboard
    Created on : Jul 10, 2026, 1:31:07 AM
    Author     : RedWolf
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Admin Dashboard - SkillHub</title>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/css/theme.css">
    </head>
    <body class="bg-[#0B0B0D] text-[#A1A1AA] min-h-screen flex flex-col font-sans antialiased">
        <%
            User user = (User) session.getAttribute("loggedInUser");
        %>
        
        <nav class="matte-navbar bg-[#08080A] border-b border-[#1F1F26] text-[#F4F4F6]">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold tracking-tight text-[#F4F4F6]">SkillHub <span class="text-[#DC2626] font-semibold">Academy</span></span>
                <div class="flex space-x-6 items-center text-sm font-medium">
                    <a href="<%=request.getContextPath()%>/courses" class="text-[#A1A1AA] hover:text-[#F4F4F6] transition">Courses</a>
                    <a href="<%=request.getContextPath()%>/attendance" class="text-[#A1A1AA] hover:text-[#F4F4F6] transition">Attendance</a>
                    <a href="<%=request.getContextPath()%>/logout" class="matte-btn-primary px-3 py-1.5 bg-[#DC2626] hover:bg-[#B91C1C] rounded-lg text-white font-bold transition">Logout</a>
                </div>
            </div>
        </nav>

        <main class="max-w-7xl w-full mx-auto px-4 py-8 flex-grow">
            <div class="matte-card bg-[#141418] rounded-2xl p-6 md:p-8 shadow-[0_8px_24px_rgba(0,0,0,0.45)] border border-[#24242B] mb-8">
                <h1 class="text-3xl font-extrabold text-[#F4F4F6] tracking-tight">Welcome, <%=user.getFullName()%></h1>
                <p class="matte-badge-crimson mt-2 inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-[#DC2626]/12 text-[#F87171] border border-[#DC2626]/30">
                    Role: Administrator
                </p>
            </div>

            <h2 class="text-xl font-bold text-[#F4F4F6] mb-4 tracking-tight">System Overview</h2>

            <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
                <div class="matte-card bg-[#141418] p-6 rounded-xl border border-[#24242B] shadow-[0_8px_24px_rgba(0,0,0,0.45)] flex flex-col justify-between">
                    <span class="text-sm font-medium text-[#71717A] uppercase tracking-wider">Total Registered Users</span>
                    <span class="text-3xl font-bold text-[#F4F4F6] mt-2"><%=request.getAttribute("totalUsers")%></span>
                </div>
                <div class="matte-card bg-[#141418] p-6 rounded-xl border border-[#24242B] shadow-[0_8px_24px_rgba(0,0,0,0.45)] flex flex-col justify-between">
                    <span class="text-sm font-medium text-[#71717A] uppercase tracking-wider">Total Courses Offered</span>
                    <span class="text-3xl font-bold text-[#F4F4F6] mt-2"><%=request.getAttribute("totalCourses")%></span>
                </div>
                <div class="matte-card-active bg-[#141418] p-6 rounded-xl border border-[#DC2626] shadow-[0_8px_24px_rgba(0,0,0,0.45)] flex flex-col justify-between">
                    <span class="text-sm font-medium text-[#F87171] uppercase tracking-wider">Active Sessions Right Now</span>
                    <span class="text-3xl font-bold text-[#F4F4F6] mt-2"><%=request.getAttribute("activeSessions")%></span>
                </div>
            </div>

            <div class="matte-inset bg-[#101014] rounded-lg p-4 text-xs text-[#A1A1AA] max-w-2xl border border-[#24242B]">
                <strong class="text-[#F4F4F6] block mb-1">Architecture Architecture Note:</strong>
                "Active Sessions" is maintained dynamically by <code class="matte-code font-mono bg-[#DC2626]/12 text-[#F87171] border border-[#DC2626]/30 px-1.5 py-0.5 rounded">SessionTrackerListener</code> (<code class="matte-code font-mono bg-[#DC2626]/12 text-[#F87171] border border-[#DC2626]/30 px-1.5 py-0.5 rounded">HttpSessionListener</code>) and application scoped inside <code class="matte-code font-mono bg-[#DC2626]/12 text-[#F87171] border border-[#DC2626]/30 px-1.5 py-0.5 rounded">ServletContext</code>.
            </div>
        </main>
    </body>
</html>
