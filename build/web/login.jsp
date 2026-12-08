<%-- 
    Document   : login
    Created on : Jul 10, 2026, 1:32:53 AM
    Author     : RedWolf
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Login - SkillHub</title>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/css/theme.css">
    </head>
    <body class="bg-[#0B0B0D] text-[#A1A1AA] min-h-screen flex flex-col font-sans antialiased">
    <nav class="matte-navbar bg-[#08080A] border-b border-[#1F1F26] sticky top-0 z-50">
        <div class="saas-container max-w-[1280px] mx-auto px-4 sm:px-6 lg:px-8 h-16 flex justify-between items-center">
            <span class="inline-flex items-center gap-2.5 text-xl font-bold tracking-tight text-[#F4F4F6]">
                <span class="matte-icon-chip w-8 h-8 rounded-lg inline-flex items-center justify-center shrink-0">
                    <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M12 14l9-5-9-5-9 5 9 5z"/>
                        <path stroke-linecap="round" stroke-linejoin="round" d="M12 14l6.16-3.422a12.083 12.083 0 01.665 6.479A11.952 11.952 0 0012 20.055a11.952 11.952 0 00-6.824-2.998 12.078 12.078 0 01.665-6.479L12 14z"/>
                    </svg>
                </span>
                <span>SkillHub <span class="text-[#DC2626] font-semibold">Training Academy</span></span>
            </span>
            <a href="<%=request.getContextPath()%>/index.jsp" class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-sm font-medium text-[#A1A1AA] hover:text-[#F4F4F6] hover:bg-[#141418] transition">
                <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                    <path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>
                    <polyline points="9 22 9 12 15 12 15 22"/>
                </svg>
                <span>Home</span>
            </a>
        </div>
    </nav>

    <main class="flex-grow flex items-center justify-center px-4 py-12">
        <div class="matte-card max-w-md w-full bg-[#141418] p-8 rounded-2xl shadow-[0_8px_24px_rgba(0,0,0,0.45)] border border-[#24242B]">
            <div class="text-center mb-6">
                <div class="matte-icon-chip w-12 h-12 rounded-xl inline-flex items-center justify-center mx-auto mb-3.5">
                    <svg class="w-6 h-6" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                        <path stroke-linecap="round" stroke-linejoin="round" d="m9 12 2 2 4-4"/>
                    </svg>
                </div>
                <h1 class="text-2xl font-bold tracking-tight text-[#F4F4F6]">Log in to your account</h1>
                <p class="text-xs text-[#71717A] mt-1.5">Enter your SkillHub portal credentials to access your dashboard</p>
            </div>

            <%
                String err = (String) request.getAttribute("errorMessage");
                if (err != null) {
            %>
                <div class="mb-4 p-3 bg-[#DC2626]/12 border border-[#DC2626]/30 border-l-4 border-l-[#DC2626] text-[#F87171] text-sm rounded">
                    <%=err%>
                </div>
            <% } %>

            <% if ("session".equals(request.getParameter("error"))) { %>
                <div class="mb-4 p-3 bg-amber-500/10 border border-amber-500/25 border-l-4 border-l-amber-500 text-amber-300 text-sm rounded">
                    Please log in to continue.
                </div>
            <% } %>

            <% if ("loggedout".equals(request.getParameter("msg"))) { %>
                <div class="mb-4 p-3 bg-emerald-500/10 border border-emerald-500/25 border-l-4 border-l-emerald-500 text-emerald-400 text-sm rounded">
                    You have been successfully logged out.
                </div>
            <% } %>

            <form method="post" action="<%=request.getContextPath()%>/login" class="space-y-4">
                <div>
                    <label class="block text-sm font-medium text-[#A1A1AA] mb-1">Username</label>
                    <input type="text" name="username" required class="matte-input w-full px-3.5 py-2.5 bg-[#1B1B20] border border-[#2E2E36] text-[#F4F4F6] rounded-lg focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                </div>
                <div>
                    <label class="block text-sm font-medium text-[#A1A1AA] mb-1">Password</label>
                    <input type="password" name="password" required class="matte-input w-full px-3.5 py-2.5 bg-[#1B1B20] border border-[#2E2E36] text-[#F4F4F6] rounded-lg focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                </div>
                <button type="submit" class="matte-btn-primary w-full py-2.5 px-4 bg-[#DC2626] hover:bg-[#B91C1C] text-white font-bold rounded-lg transition cursor-pointer inline-flex items-center justify-center gap-2">
                    <span>Login</span>
                    <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/>
                        <polyline points="10 17 15 12 10 7"/>
                        <line x1="15" y1="12" x2="3" y2="12"/>
                    </svg>
                </button>
            </form>

            <div class="matte-inset mt-6 p-4 rounded-xl border border-[#24242B] bg-[#101014] text-xs text-[#71717A] space-y-2">
                <span class="font-semibold flex items-center gap-1.5 mb-2 text-[#A1A1AA] uppercase tracking-wider text-[11px]">
                    <svg class="w-3.5 h-3.5 text-[#F87171]" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                        <path stroke-linecap="round" stroke-linejoin="round" d="m15.5 7.5 2.3 2.3a1 1 0 0 0 1.4 0l2.1-2.1a1 1 0 0 0 0-1.4L19 4"/>
                        <path stroke-linecap="round" stroke-linejoin="round" d="m21 2-9.6 9.6"/>
                        <circle cx="7.5" cy="15.5" r="5.5"/>
                    </svg>
                    <span>Demo Accounts:</span>
                </span>
                <p class="flex items-center justify-between gap-2"><span>Admin:</span> <span class="font-mono text-[#F4F4F6] bg-[#1B1B20] border border-[#2E2E36] px-2 py-0.5 rounded">admin / admin123</span></p>
                <p class="flex items-center justify-between gap-2"><span>Trainer:</span> <span class="font-mono text-[#F4F4F6] bg-[#1B1B20] border border-[#2E2E36] px-2 py-0.5 rounded">trainer1 / train123</span></p>
                <p class="flex items-center justify-between gap-2"><span>Student:</span> <span class="font-mono text-[#F4F4F6] bg-[#1B1B20] border border-[#2E2E36] px-2 py-0.5 rounded">student1 / stud123</span></p>
            </div>
            
            <p class="mt-6 text-center text-sm text-[#A1A1AA]">
                No account? <a href="<%=request.getContextPath()%>/register.jsp" class="text-[#DC2626] hover:text-[#F87171] hover:underline font-medium transition">Register here</a>
            </p>
        </div>
    </main>

    <footer class="matte-footer bg-[#08080A] border-t border-[#1F1F26] mt-auto">
        <div class="saas-container max-w-[1280px] mx-auto px-4 sm:px-6 lg:px-8 py-4 flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-[#71717A]">
            <span>SkillHub Training Academy &bull; Enterprise Learning Management Portal</span>
            <span class="font-mono text-[#71717A]">Authenticated Access</span>
        </div>
    </footer>
</body>
</html>
