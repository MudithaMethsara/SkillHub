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
        <nav class="matte-navbar bg-[#08080A] border-b border-[#1F1F26] text-[#F4F4F6] sticky top-0 z-50">
            <div class="saas-container max-w-[1280px] mx-auto px-4 sm:px-6 lg:px-8 h-16 flex justify-between items-center">
                <span class="inline-flex items-center gap-2.5 text-xl font-bold tracking-tight text-[#F4F4F6]">
                    <span class="matte-icon-chip w-8 h-8 rounded-lg inline-flex items-center justify-center shrink-0">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M12 14l9-5-9-5-9 5 9 5z"/>
                            <path stroke-linecap="round" stroke-linejoin="round" d="M12 14l6.16-3.422a12.083 12.083 0 01.665 6.479A11.952 11.952 0 0012 20.055a11.952 11.952 0 00-6.824-2.998 12.078 12.078 0 01.665-6.479L12 14z"/>
                        </svg>
                    </span>
                    <span>SkillHub <span class="text-[#DC2626] font-semibold">Academy</span></span>
                </span>
                <div class="flex space-x-3 sm:space-x-4 items-center text-sm font-medium">
                    <a href="<%=request.getContextPath()%>/dashboard" class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-[#A1A1AA] hover:text-[#F4F4F6] hover:bg-[#141418] transition">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <rect x="3" y="3" width="7" height="9" rx="1"/>
                            <rect x="14" y="3" width="7" height="5" rx="1"/>
                            <rect x="14" y="12" width="7" height="9" rx="1"/>
                            <rect x="3" y="16" width="7" height="5" rx="1"/>
                        </svg>
                        <span>Dashboard</span>
                    </a>
                    <a href="<%=request.getContextPath()%>/logout" class="matte-btn-primary inline-flex items-center gap-1.5 px-3.5 py-1.5 bg-[#DC2626] hover:bg-[#B91C1C] rounded-lg text-white font-bold transition">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                            <polyline points="16 17 21 12 16 7"/>
                            <line x1="21" y1="12" x2="9" y2="12"/>
                        </svg>
                        <span>Logout</span>
                    </a>
                </div>
            </div>
        </nav>

        <main class="max-w-xl w-full mx-auto px-4 py-10 flex-grow flex items-center justify-center">
            <div class="matte-card w-full bg-[#141418] rounded-2xl shadow-[0_8px_24px_rgba(0,0,0,0.45)] border border-[#24242B] p-6 md:p-8">
                <div class="text-center mb-6">
                    <div class="matte-icon-chip w-12 h-12 rounded-xl inline-flex items-center justify-center mx-auto mb-3.5">
                        <svg class="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <rect x="8" y="2" width="8" height="4" rx="1" ry="1"/>
                            <path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"/>
                            <path d="m9 14 2 2 4-4"/>
                        </svg>
                    </div>
                    <h1 class="text-2xl font-bold tracking-tight text-[#F4F4F6]">Mark Attendance</h1>
                    <p class="text-xs text-[#71717A] mt-1.5">Record student session attendance across active academy courses</p>
                </div>

                <% if (!"STUDENT".equals(user.getRole())) { %>
                <% if (ok != null) {%>
                <div class="mb-6 p-3 bg-emerald-500/10 border border-emerald-500/25 border-l-4 border-l-emerald-500 text-emerald-400 text-sm rounded">
                    <%=ok%>
                </div>
                <% }%>

                <form method="post" action="<%=request.getContextPath()%>/attendance" class="space-y-5">
                    <div>
                        <label class="block text-sm font-medium text-[#A1A1AA] mb-1">Course</label>
                        <select name="courseId" class="matte-select w-full px-3.5 py-2.5 border border-[#2E2E36] rounded-lg bg-[#1B1B20] text-[#F4F4F6] focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                            <% for (Course c : courses) {%>
                            <option value="<%=c.getId()%>"><%=c.getName()%></option>
                            <% } %>
                        </select>
                    </div>

                    <div>
                        <label class="block text-sm font-medium text-[#A1A1AA] mb-1">Student</label>
                        <select name="studentId" class="matte-select w-full px-3.5 py-2.5 border border-[#2E2E36] rounded-lg bg-[#1B1B20] text-[#F4F4F6] focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                            <% for (User s : students) {
                                    if ("STUDENT".equals(s.getRole())) {%>
                            <option value="<%=s.getId()%>"><%=s.getFullName()%></option>
                            <%  }
                                } %>
                        </select>
                    </div>

                    <div>
                        <label class="block text-sm font-medium text-[#A1A1AA] mb-1">Status</label>
                        <select name="status" class="matte-select w-full px-3.5 py-2.5 border border-[#2E2E36] rounded-lg bg-[#1B1B20] text-[#F4F4F6] focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                            <option value="PRESENT">Present</option>
                            <option value="ABSENT">Absent</option>
                        </select>
                    </div>

                    <button type="submit" class="matte-btn-primary w-full mt-2 py-2.5 px-4 bg-[#DC2626] hover:bg-[#B91C1C] text-white font-bold rounded-lg transition cursor-pointer inline-flex items-center justify-center gap-2">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2">
                            <polyline points="20 6 9 17 4 12"/>
                        </svg>
                        <span>Save Attendance</span>
                    </button>
                </form>
                <% } else { %>
                <div class="p-4 bg-[#DC2626]/12 border border-[#DC2626]/30 text-[#F87171] rounded-xl text-sm">
                    Only trainers and administrators hold authorization keys to mark attendance metrics.
                </div>
                <% }%>
            </div>
        </main>

        <footer class="matte-footer bg-[#08080A] border-t border-[#1F1F26] mt-auto">
            <div class="saas-container max-w-[1280px] mx-auto px-4 sm:px-6 lg:px-8 py-4 flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-[#71717A]">
                <span>SkillHub Training Academy &bull; Enterprise Learning Management Portal</span>
                <span class="font-mono text-[#71717A]">Attendance Operations</span>
            </div>
        </footer>
    </body>
</html>
