<%-- 
    Document   : courses
    Created on : Jul 10, 2026, 1:32:02 AM
    Author     : RedWolf
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User, model.Course, java.util.List"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Courses - SkillHub</title>
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
    </head>
    <body class="bg-slate-50 text-slate-800 min-h-screen flex flex-col font-sans">
        <%
            User user = (User) session.getAttribute("loggedInUser");
            List<Course> allCourses = (List<Course>) request.getAttribute("allCourses");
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

        <main class="max-w-7xl w-full mx-auto px-4 py-8 flex-grow">
            <h1 class="text-3xl font-extrabold text-slate-900 tracking-tight mb-6">Available Courses</h1>

            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                <% for (Course c : allCourses) {%>
                <div class="bg-white rounded-xl border border-slate-200 shadow-xs p-6 flex flex-col justify-between">
                    <div>
                        <h3 class="text-lg font-bold text-slate-900"><%=c.getName()%></h3>
                        <p class="text-slate-600 text-sm mt-2 mb-4 leading-relaxed"><%=c.getDescription()%></p>
                    </div>

                    <div class="mt-4 pt-4 border-t border-slate-100 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                        <div class="text-xs text-slate-500">
                            Trainer: <span class="text-slate-800 font-medium"><%=c.getTrainerName()%></span>
                        </div>

                        <% if ("STUDENT".equals(user.getRole())) {%>
                        <form method="post" action="<%=request.getContextPath()%>/courses">
                            <input type="hidden" name="courseId" value="<%=c.getId()%>">
                            <button type="submit" class="w-full sm:w-auto px-4 py-1.5 bg-indigo-600 hover:bg-indigo-700 text-white text-xs font-semibold rounded-lg shadow-xs transition">
                                Enrol
                            </button>
                        </form>
                        <% } %>
                    </div>
                </div>
                <% }%>
            </div>
        </main>
    </body>
</html>
