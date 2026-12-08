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
                    <a href="<%=request.getContextPath()%>/courses" class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-[#A1A1AA] hover:text-[#F4F4F6] hover:bg-[#141418] transition">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/>
                            <path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/>
                        </svg>
                        <span>Courses</span>
                    </a>
                    <a href="<%=request.getContextPath()%>/attendance" class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-[#A1A1AA] hover:text-[#F4F4F6] hover:bg-[#141418] transition">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <rect x="8" y="2" width="8" height="4" rx="1" ry="1"/>
                            <path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"/>
                            <path d="m9 14 2 2 4-4"/>
                        </svg>
                        <span>Attendance</span>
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

        <main class="saas-container max-w-[1280px] w-full mx-auto px-4 sm:px-6 lg:px-8 py-8 flex-grow">
            <div class="matte-hero-banner bg-[#141418] rounded-2xl p-6 md:p-8 shadow-[0_8px_24px_rgba(0,0,0,0.45)] border border-[#24242B] mb-8 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
                <div class="flex items-center gap-4">
                    <div class="js-avatar-initial w-14 h-14 rounded-full bg-[#DC2626]/15 border border-[#DC2626]/40 text-[#F87171] font-extrabold text-xl flex items-center justify-center shrink-0">
                        <svg class="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/>
                            <circle cx="12" cy="7" r="4"/>
                        </svg>
                    </div>
                    <div>
                        <h1 class="text-2xl sm:text-3xl font-extrabold text-[#F4F4F6] tracking-tight">Welcome, <span class="js-user-name"><%=user.getFullName()%></span></h1>
                        <p class="matte-badge-crimson mt-2 inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-xs font-medium bg-[#DC2626]/12 text-[#F87171] border border-[#DC2626]/30">
                            <svg class="w-3.5 h-3.5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                                <path stroke-linecap="round" stroke-linejoin="round" d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                            </svg>
                            <span>Role: Administrator</span>
                        </p>
                    </div>
                </div>
                <div class="inline-flex items-center gap-2 self-start sm:self-center px-3 py-1.5 rounded-full bg-[#101014] border border-[#24242B] text-xs font-medium text-[#A1A1AA]">
                    <span class="w-2 h-2 rounded-full bg-emerald-500"></span>
                    <span>System Active</span>
                </div>
            </div>

            <div class="flex items-center justify-between border-b border-[#1F1F26] pb-3 mb-6">
                <div class="flex items-center gap-2.5">
                    <svg class="w-5 h-5 text-[#F87171]" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                        <polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/>
                    </svg>
                    <h2 class="text-xl font-bold text-[#F4F4F6] tracking-tight">System Overview</h2>
                </div>
                <span class="text-[11px] font-mono uppercase tracking-wider px-2.5 py-1 rounded bg-[#141418] border border-[#24242B] text-[#71717A]">Live Telemetry</span>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
                <div class="matte-card bg-[#141418] p-6 rounded-xl border border-[#24242B] shadow-[0_8px_24px_rgba(0,0,0,0.45)] flex flex-col justify-between">
                    <div class="flex items-start justify-between gap-3">
                        <span class="text-xs font-semibold text-[#71717A] uppercase tracking-wider">Total Registered Users</span>
                        <span class="matte-icon-chip w-9 h-9 rounded-lg inline-flex items-center justify-center shrink-0">
                            <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                                <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                                <circle cx="9" cy="7" r="4"/>
                                <path d="M22 21v-2a4 4 0 0 0-3-3.87"/>
                                <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                            </svg>
                        </span>
                    </div>
                    <span class="text-3xl sm:text-4xl font-extrabold text-[#F4F4F6] mt-3 tracking-tight"><%=request.getAttribute("totalUsers")%></span>
                    <span class="text-xs text-[#71717A] mt-2">Verified platform accounts</span>
                </div>
                <div class="matte-card bg-[#141418] p-6 rounded-xl border border-[#24242B] shadow-[0_8px_24px_rgba(0,0,0,0.45)] flex flex-col justify-between">
                    <div class="flex items-start justify-between gap-3">
                        <span class="text-xs font-semibold text-[#71717A] uppercase tracking-wider">Total Courses Offered</span>
                        <span class="matte-icon-chip w-9 h-9 rounded-lg inline-flex items-center justify-center shrink-0">
                            <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                                <path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/>
                                <path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/>
                            </svg>
                        </span>
                    </div>
                    <span class="text-3xl sm:text-4xl font-extrabold text-[#F4F4F6] mt-3 tracking-tight"><%=request.getAttribute("totalCourses")%></span>
                    <span class="text-xs text-[#71717A] mt-2">Active curriculum modules</span>
                </div>
                <div class="matte-card-active bg-[#141418] p-6 rounded-xl border border-[#DC2626] shadow-[0_8px_24px_rgba(0,0,0,0.45)] flex flex-col justify-between">
                    <div class="flex items-start justify-between gap-3">
                        <span class="text-xs font-semibold text-[#F87171] uppercase tracking-wider">Active Sessions Right Now</span>
                        <span class="matte-icon-chip w-9 h-9 rounded-lg inline-flex items-center justify-center shrink-0">
                            <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                                <polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/>
                            </svg>
                        </span>
                    </div>
                    <span class="text-3xl sm:text-4xl font-extrabold text-[#F4F4F6] mt-3 tracking-tight"><%=request.getAttribute("activeSessions")%></span>
                    <span class="text-xs text-[#A1A1AA] mt-2">Live servlet session monitor</span>
                </div>
            </div>

            <div class="matte-inset bg-[#101014] rounded-xl p-5 text-xs text-[#A1A1AA] max-w-3xl border border-[#24242B] flex items-start gap-3.5">
                <div class="w-9 h-9 rounded-lg bg-[#1B1B20] border border-[#2E2E36] text-[#F87171] inline-flex items-center justify-center shrink-0 mt-0.5">
                    <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                        <polyline points="4 17 10 11 4 5"/>
                        <line x1="12" y1="19" x2="20" y2="19"/>
                    </svg>
                </div>
                <div class="leading-relaxed">
                    <span class="block font-mono text-[10px] uppercase tracking-widest text-[#71717A] mb-1">System Telemetry</span>
                    <strong class="text-[#F4F4F6] block mb-1.5 text-sm">Architecture Architecture Note:</strong>
                    "Active Sessions" is maintained dynamically by <code class="matte-code font-mono bg-[#DC2626]/12 text-[#F87171] border border-[#DC2626]/30 px-1.5 py-0.5 rounded">SessionTrackerListener</code> (<code class="matte-code font-mono bg-[#DC2626]/12 text-[#F87171] border border-[#DC2626]/30 px-1.5 py-0.5 rounded">HttpSessionListener</code>) and application scoped inside <code class="matte-code font-mono bg-[#DC2626]/12 text-[#F87171] border border-[#DC2626]/30 px-1.5 py-0.5 rounded">ServletContext</code>.
                </div>
            </div>
        </main>

        <footer class="matte-footer bg-[#08080A] border-t border-[#1F1F26] mt-auto">
            <div class="saas-container max-w-[1280px] mx-auto px-4 sm:px-6 lg:px-8 py-4 flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-[#71717A]">
                <span>SkillHub Training Academy &bull; Enterprise Learning Management Portal</span>
                <span class="font-mono text-[#71717A]">Administrator Console</span>
            </div>
        </footer>
        <script>
            (function(){var n=document.querySelector('.js-user-name'),a=document.querySelector('.js-avatar-initial');if(n&&a){var t=n.textContent.trim();if(t){a.textContent=t.charAt(0).toUpperCase();}}})();
        </script>
    </body>
</html>
