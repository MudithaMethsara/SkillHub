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
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
    </head>
    <body class="bg-slate-50 text-slate-800 min-h-screen flex flex-col font-sans">
        <%
            User user = (User) session.getAttribute("loggedInUser");
        %>
        
        <nav class="bg-slate-900 text-white shadow-md">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold tracking-tight text-white">SkillHub <span class="text-indigo-400 font-normal">Academy</span></span>
                <div class="flex space-x-6 items-center text-sm font-medium">
                    <a href="<%=request.getContextPath()%>/courses" class="text-slate-300 hover:text-white transition">Courses</a>
                    <a href="<%=request.getContextPath()%>/attendance" class="text-slate-300 hover:text-white transition">Attendance</a>
                    <a href="<%=request.getContextPath()%>/logout" class="px-3 py-1.5 bg-red-600/80 hover:bg-red-600 rounded-lg text-white transition">Logout</a>
                </div>
            </div>
        </nav>

        <main class="max-w-7xl w-full mx-auto px-4 py-8 flex-grow">
            <div class="bg-white rounded-2xl p-6 md:p-8 shadow-xs border border-slate-200/80 mb-8">
                <h1 class="text-3xl font-extrabold text-slate-900 tracking-tight">Welcome, <%=user.getFullName()%></h1>
                <p class="mt-1 text-slate-500 inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-indigo-50 text-indigo-700 border border-indigo-200">
                    Role: Administrator
                </p>
            </div>

            <h2 class="text-xl font-bold text-slate-900 mb-4 tracking-tight">System Overview</h2>

            <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-6">
                <div class="bg-white p-6 rounded-xl border border-slate-200 shadow-xs flex flex-col justify-between">
                    <span class="text-sm font-medium text-slate-500 uppercase tracking-wider">Total Registered Users</span>
                    <span class="text-3xl font-bold text-slate-900 mt-2"><%=request.getAttribute("totalUsers")%></span>
                </div>
                <div class="bg-white p-6 rounded-xl border border-slate-200 shadow-xs flex flex-col justify-between">
                    <span class="text-sm font-medium text-slate-500 uppercase tracking-wider">Total Courses Offered</span>
                    <span class="text-3xl font-bold text-slate-900 mt-2"><%=request.getAttribute("totalCourses")%></span>
                </div>
                <div class="bg-white p-6 rounded-xl border border-indigo-200 bg-indigo-50/40 shadow-xs flex flex-col justify-between">
                    <span class="text-sm font-medium text-indigo-700 uppercase tracking-wider">Active Sessions Right Now</span>
                    <span class="text-3xl font-bold text-indigo-900 mt-2"><%=request.getAttribute("activeSessions")%></span>
                </div>
            </div>

            <div class="bg-slate-100 rounded-lg p-4 text-xs text-slate-500 max-w-2xl border border-slate-200">
                <strong class="text-slate-700 block mb-1">Architecture Architecture Note:</strong>
                "Active Sessions" is maintained dynamically by <code class="font-mono bg-slate-200 px-1 py-0.5 rounded text-slate-800">SessionTrackerListener</code> (<code class="font-mono">HttpSessionListener</code>) and application scoped inside <code class="font-mono">ServletContext</code>.
            </div>
        </main>
    </body>
</html>
