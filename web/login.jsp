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
    <nav class="matte-navbar bg-[#08080A] border-b border-[#1F1F26]">
        <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
            <span class="text-xl font-bold tracking-tight text-[#F4F4F6]">SkillHub <span class="text-[#DC2626] font-semibold">Training Academy</span></span>
            <a href="<%=request.getContextPath()%>/index.jsp" class="text-sm font-medium text-[#A1A1AA] hover:text-[#F4F4F6] transition">Home</a>
        </div>
    </nav>

    <main class="flex-grow flex items-center justify-center px-4 py-12">
        <div class="matte-card max-w-md w-full bg-[#141418] p-8 rounded-2xl shadow-[0_8px_24px_rgba(0,0,0,0.45)] border border-[#24242B]">
            <h1 class="text-2xl font-bold tracking-tight text-[#F4F4F6] text-center mb-6">Log in to your account</h1>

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
                    <input type="text" name="username" required class="matte-input w-full px-3 py-2 bg-[#1B1B20] border border-[#2E2E36] text-[#F4F4F6] rounded-lg focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                </div>
                <div>
                    <label class="block text-sm font-medium text-[#A1A1AA] mb-1">Password</label>
                    <input type="password" name="password" required class="matte-input w-full px-3 py-2 bg-[#1B1B20] border border-[#2E2E36] text-[#F4F4F6] rounded-lg focus:outline-hidden focus:border-[#DC2626] focus:ring-[3px] focus:ring-[#DC2626]/20 transition">
                </div>
                <button type="submit" class="matte-btn-primary w-full py-2.5 px-4 bg-[#DC2626] hover:bg-[#B91C1C] text-white font-bold rounded-lg transition cursor-pointer">
                    Login
                </button>
            </form>

            <div class="matte-inset mt-6 p-4 rounded-xl border border-[#24242B] bg-[#101014] text-xs text-[#71717A] space-y-1">
                <span class="font-semibold block mb-1.5 text-[#A1A1AA]">Demo Accounts:</span>
                <p>Admin: <span class="font-mono text-[#F4F4F6]">admin / admin123</span></p>
                <p>Trainer: <span class="font-mono text-[#F4F4F6]">trainer1 / train123</span></p>
                <p>Student: <span class="font-mono text-[#F4F4F6]">student1 / stud123</span></p>
            </div>
            
            <p class="mt-6 text-center text-sm text-[#A1A1AA]">
                No account? <a href="<%=request.getContextPath()%>/register.jsp" class="text-[#DC2626] hover:text-[#F87171] hover:underline font-medium transition">Register here</a>
            </p>
        </div>
    </main>
</body>
</html>
