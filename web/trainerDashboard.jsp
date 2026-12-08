<%-- 
    Document   : trainerDashboard
    Created on : Jul 10, 2026, 1:33:42 AM
    Author     : RedWolf
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User, model.Course, java.util.List"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Trainer Dashboard - SkillHub</title>
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
    </head>
    <body class="bg-slate-50 text-slate-800 min-h-screen flex flex-col font-sans">
        <%
            User user = (User) session.getAttribute("loggedInUser");
            List<Course> courses = (List<Course>) request.getAttribute("courses");
        %>
        <nav class="bg-slate-900 text-white shadow-md">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold tracking-tight text-white">SkillHub <span class="text-indigo-400 font-normal">Academy</span></span>
                <div class="flex space-x-6 items-center text-sm font-medium">
                    <a href="<%=request.getContextPath()%>/attendance" class="text-slate-300 hover:text-white transition">Mark Attendance</a>
                    <a href="<%=request.getContextPath()%>/logout" class="px-3 py-1.5 bg-red-600/80 hover:bg-red-600 rounded-lg text-white transition">Logout</a>
                </div>
            </div>
        </nav>

        <main class="max-w-7xl w-full mx-auto px-4 py-8 flex-grow">
            <div class="bg-white rounded-2xl p-6 shadow-xs border border-slate-200/80 mb-8">
                <h1 class="text-3xl font-extrabold text-slate-900 tracking-tight">Welcome, <%=user.getFullName()%></h1>
                <p class="mt-1 inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-amber-50 text-amber-700 border border-amber-200">
                    Role: Trainer
                </p>
            </div>

            <h2 class="text-xl font-bold text-slate-900 mb-4 tracking-tight">Courses You Teach</h2>

            <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                <% for (Course c : courses) {%>
                <div class="bg-white p-6 rounded-xl border border-slate-200 shadow-xs flex flex-col justify-between">
                    <div>
                        <div class="flex justify-between items-start">
                            <h3 class="text-lg font-bold text-slate-900"><%=c.getName()%></h3>
                            <span class="text-xs bg-slate-100 border border-slate-200 px-2 py-0.5 rounded text-slate-600 font-mono">ID: <%=c.getId()%></span>
                        </div>
                        <p class="text-slate-600 text-sm mt-2"><%=c.getDescription()%></p>
                    </div>
                </div>
                <% }%>
            </div>
        </main>
    </body>
</html>
