<%-- 
    Document   : attendance
    Created on : Jul 10, 2026, 1:31:40 AM
    Author     : RedWolf
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User, model.Course, java.util.List"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Attendance - SkillHub</title>
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
    </head>
    <body class="bg-slate-50 text-slate-800 min-h-screen flex flex-col font-sans">
        <%
            User user = (User) session.getAttribute("loggedInUser");
            List<Course> courses = (List<Course>) request.getAttribute("courses");
            List<User> students = (List<User>) request.getAttribute("students");
            String ok = (String) request.getAttribute("successMessage");
        %>
        <nav class="bg-slate-900 text-white shadow-md">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold text-white">SkillHub <span class="text-indigo-400 font-normal">Academy</span></span>
                <div class="flex space-x-6 items-center text-sm font-medium">
                    <a href="<%=request.getContextPath()%>/dashboard" class="text-slate-300 hover:text-white transition">Dashboard</a>
                    <a href="<%=request.getContextPath()%>/logout" class="px-3 py-1.5 bg-red-600/80 hover:bg-red-600 rounded-lg text-white transition">Logout</a>
                </div>
            </div>
        </nav>

        <main class="max-w-xl w-full mx-auto px-4 py-8 flex-grow">
            <div class="bg-white rounded-2xl shadow-xl border border-slate-100 p-6 md:p-8">
                <h1 class="text-2xl font-bold text-slate-900 mb-6">Mark Attendance</h1>

                <% if (!"STUDENT".equals(user.getRole())) { %>
                <% if (ok != null) {%>
                <div class="mb-6 p-3 bg-emerald-50 border-l-4 border-emerald-500 text-emerald-700 text-sm rounded">
                    <%=ok%>
                </div>
                <% }%>

                <form method="post" action="<%=request.getContextPath()%>/attendance" class="space-y-5">
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Course</label>
                        <select name="courseId" class="w-full px-3 py-2 border border-slate-300 rounded-lg bg-white focus:outline-hidden focus:ring-2 focus:ring-indigo-500">
                            <% for (Course c : courses) {%>
                            <option value="<%=c.getId()%>"><%=c.getName()%></option>
                            <% } %>
                        </select>
                    </div>

                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Student</label>
                        <select name="studentId" class="w-full px-3 py-2 border border-slate-300 rounded-lg bg-white focus:outline-hidden focus:ring-2 focus:ring-indigo-500">
                            <% for (User s : students) {
                                    if ("STUDENT".equals(s.getRole())) {%>
                            <option value="<%=s.getId()%>"><%=s.getFullName()%></option>
                            <%  }
                                } %>
                        </select>
                    </div>

                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Status</label>
                        <select name="status" class="w-full px-3 py-2 border border-slate-300 rounded-lg bg-white focus:outline-hidden focus:ring-2 focus:ring-indigo-500">
                            <option value="PRESENT">Present</option>
                            <option value="ABSENT">Absent</option>
                        </select>
                    </div>

                    <button type="submit" class="w-full mt-2 py-2.5 px-4 bg-indigo-600 hover:bg-indigo-700 text-white font-medium rounded-lg shadow-xs transition">
                        Save Attendance
                    </button>
                </form>
                <% } else { %>
                <div class="p-4 bg-red-50 border border-red-200 text-red-700 rounded-xl text-sm">
                    Only trainers and administrators hold authorization keys to mark attendance metrics.
                </div>
                <% }%>
            </div>
        </main>
    </body>
</html>
