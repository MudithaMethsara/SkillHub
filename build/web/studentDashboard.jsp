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
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
    </head>
    <body class="bg-slate-50 text-slate-800 min-h-screen flex flex-col font-sans">
        <%
            User user = (User) session.getAttribute("loggedInUser");
            List<Course> myCourses = (List<Course>) request.getAttribute("myCourses");
        %>
        <nav class="bg-slate-900 text-white shadow-md">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold tracking-tight text-white">SkillHub <span class="text-indigo-400 font-normal">Academy</span></span>
                <div class="flex space-x-6 items-center text-sm font-medium">
                    <a href="<%=request.getContextPath()%>/courses" class="text-slate-300 hover:text-white transition">Browse Courses</a>
                    <a href="<%=request.getContextPath()%>/logout" class="px-3 py-1.5 bg-red-600/80 hover:bg-red-600 rounded-lg text-white transition">Logout</a>
                </div>
            </div>
        </nav>

        <main class="max-w-7xl w-full mx-auto px-4 py-8 flex-grow">
            <div class="bg-white rounded-2xl p-6 shadow-xs border border-slate-200/80 mb-8">
                <h1 class="text-3xl font-extrabold text-slate-900 tracking-tight">Welcome, <%=user.getFullName()%></h1>
                <p class="mt-1 inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-emerald-50 text-emerald-700 border border-emerald-200">
                    Role: Student
                </p>
            </div>

            <h2 class="text-xl font-bold text-slate-900 mb-4 tracking-tight">My Enrolled Courses</h2>

            <% if (myCourses == null || myCourses.isEmpty()) {%>
            <div class="bg-white rounded-xl p-8 text-center border border-dashed border-slate-300">
                <p class="text-slate-600 mb-4">You are not enrolled in any course yet.</p>
                <a href="<%=request.getContextPath()%>/courses" class="inline-flex items-center px-4 py-2 bg-indigo-600 hover:bg-indigo-700 text-white font-medium rounded-lg shadow-xs text-sm transition">
                    Browse available courses
                </a>
            </div>
            <% } else { %>
            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                <% for (Course c : myCourses) {%>
                <div class="bg-white p-6 rounded-xl border border-slate-200 shadow-xs flex flex-col justify-between">
                    <div>
                        <h3 class="text-lg font-bold text-slate-900"><%=c.getName()%></h3>
                        <p class="text-slate-600 text-sm mt-2 line-clamp-3"><%=c.getDescription()%></p>
                    </div>
                    <div class="mt-4 pt-4 border-t border-slate-100 text-xs text-slate-500 font-medium">
                        Trainer: <span class="text-slate-800"><%=c.getTrainerName()%></span>
                    </div>
                </div>
                <% } %>
            </div>
            <% }%>
        </main>
    </body>
</html>
