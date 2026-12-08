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
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/css/theme.css">
    </head>
    <body class="bg-[#0B0B0D] text-[#A1A1AA] min-h-screen flex flex-col font-sans antialiased">
        <%
            User user = (User) session.getAttribute("loggedInUser");
            List<Course> allCourses = (List<Course>) request.getAttribute("allCourses");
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

        <main class="max-w-7xl w-full mx-auto px-4 py-8 flex-grow">
            <h1 class="text-3xl font-extrabold text-[#F4F4F6] tracking-tight mb-6">Available Courses</h1>

            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                <% for (Course c : allCourses) {%>
                <div class="matte-course-card bg-[#141418] rounded-xl border border-[#24242B] hover:border-[#DC2626]/60 shadow-[0_8px_24px_rgba(0,0,0,0.45)] p-6 flex flex-col justify-between transition">
                    <div>
                        <h3 class="text-lg font-bold tracking-tight text-[#F4F4F6]"><%=c.getName()%></h3>
                        <p class="text-[#A1A1AA] text-sm mt-2 mb-4 leading-relaxed"><%=c.getDescription()%></p>
                    </div>

                    <div class="mt-4 pt-4 border-t border-[#24242B] flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                        <div class="text-xs text-[#71717A]">
                            Trainer: <span class="text-[#F4F4F6] font-medium"><%=c.getTrainerName()%></span>
                        </div>

                        <% if ("STUDENT".equals(user.getRole())) {%>
                        <form method="post" action="<%=request.getContextPath()%>/courses">
                            <input type="hidden" name="courseId" value="<%=c.getId()%>">
                            <button type="submit" class="matte-btn-primary w-full sm:w-auto px-4 py-1.5 bg-[#DC2626] hover:bg-[#B91C1C] text-white text-xs font-bold rounded-lg transition cursor-pointer">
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
