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
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/css/theme.css">
    </head>
    <body class="bg-[#0B0B0D] text-[#A1A1AA] min-h-screen flex flex-col font-sans antialiased">
        <%
            User user = (User) session.getAttribute("loggedInUser");
            List<Course> courses = (List<Course>) request.getAttribute("courses");
            List<User> students = (List<User>) request.getAttribute("students");
            String ok = (String) request.getAttribute("successMessage");
        %>
        <nav class="matte-navbar bg-[#08080A] border-b border-[#1F1F26] text-[#F4F4F6]">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold tracking-tight text-[#F4F4F6]">SkillHub <span class="text-[#DC2626] font-semibold">Academy</span></span>
                <div class="flex space-x-6 items-center text-sm font-medium">
                    <a href="<%=request.getContextPath()%>/dashboard" class="text-[#A1A1AA] hover:text-[#F4F4F6] transition">Dashboard</a>
                    <a href="<%=request.getContextPath()%>/logout" class="matte-btn-primary px-3 py-1.5 bg-[#DC2626] hover:bg-[#B91C1C] rounded-lg text-white font-bold transition">Logout</a>
                </div>
            </div>
        </nav>

        <main class="max-w-xl w-full mx-auto px-4 py-8 flex-grow">
            <div class="matte-card bg-[#141418] rounded-2xl shadow-[0_8px_24px_rgba(0,0,0,0.45)] border border-[#24242B] p-6 md:p-8">
                <h1 class="text-2xl font-bold tracking-tight text-[#F4F4F6] mb-6">Mark Attendance</h1>

                <% if (!"STUDENT".equals(user.getRole())) { %>
                <% if (ok != null) {%>
                <div class="mb-6 p-3 bg-emerald-500/10 border border-emerald-500/25 border-l-4 border-l-emerald-500 text-emerald-400 text-sm rounded">
                    <%=ok%>
                </div>
                <% }%>

                <form method="post" action="<%=request.getContextPath()%>/attendance" class="space-y-5">
                    <div>
                        <label class="block text-sm font-medium text-[#A1A1AA] mb-1">Course</label>
                        <select name="courseId" class="matte-select w-full px-3 py-2 border border-[#2E2E36] rounded-lg bg-[#1B1B20] text-[#F4F4F6] focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                            <% for (Course c : courses) {%>
                            <option value="<%=c.getId()%>"><%=c.getName()%></option>
                            <% } %>
                        </select>
                    </div>

                    <div>
                        <label class="block text-sm font-medium text-[#A1A1AA] mb-1">Student</label>
                        <select name="studentId" class="matte-select w-full px-3 py-2 border border-[#2E2E36] rounded-lg bg-[#1B1B20] text-[#F4F4F6] focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                            <% for (User s : students) {
                                    if ("STUDENT".equals(s.getRole())) {%>
                            <option value="<%=s.getId()%>"><%=s.getFullName()%></option>
                            <%  }
                                } %>
                        </select>
                    </div>

                    <div>
                        <label class="block text-sm font-medium text-[#A1A1AA] mb-1">Status</label>
                        <select name="status" class="matte-select w-full px-3 py-2 border border-[#2E2E36] rounded-lg bg-[#1B1B20] text-[#F4F4F6] focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                            <option value="PRESENT">Present</option>
                            <option value="ABSENT">Absent</option>
                        </select>
                    </div>

                    <button type="submit" class="matte-btn-primary w-full mt-2 py-2.5 px-4 bg-[#DC2626] hover:bg-[#B91C1C] text-white font-bold rounded-lg transition cursor-pointer">
                        Save Attendance
                    </button>
                </form>
                <% } else { %>
                <div class="p-4 bg-[#DC2626]/12 border border-[#DC2626]/30 text-[#F87171] rounded-xl text-sm">
                    Only trainers and administrators hold authorization keys to mark attendance metrics.
                </div>
                <% }%>
            </div>
        </main>
    </body>
</html>
