<%-- 
    Document   : error
    Created on : Jul 10, 2026, 1:32:24 AM
    Author     : RedWolf
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Error - SkillHub</title>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/css/theme.css">
    </head>
    <body class="bg-[#0B0B0D] text-[#A1A1AA] min-h-screen flex flex-col font-sans antialiased">
        <nav class="matte-navbar bg-[#08080A] border-b border-[#1F1F26]">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold tracking-tight text-[#F4F4F6]">SkillHub <span class="text-[#DC2626] font-semibold">Systems</span></span>
                <a href="<%=request.getContextPath()%>/index.jsp" class="text-sm font-medium text-[#A1A1AA] hover:text-[#F4F4F6] transition">Home</a>
            </div>
        </nav>

        <main class="flex-grow flex items-center justify-center px-4 py-12">
            <div class="matte-card max-w-md w-full bg-[#141418] p-8 rounded-2xl shadow-[0_8px_24px_rgba(0,0,0,0.45)] border border-[#24242B] text-center">
                <div class="matte-badge-crimson h-12 w-12 bg-[#DC2626]/12 border border-[#DC2626]/30 rounded-full flex items-center justify-center mx-auto mb-4 text-[#F87171]">
                    <svg class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"/>
                    </svg>
                </div>

                <h1 class="text-2xl font-bold tracking-tight text-[#F4F4F6] mb-2">Something went wrong</h1>

                <div class="bg-[#DC2626]/12 border border-[#DC2626]/30 text-[#F87171] p-4 rounded-xl text-sm mb-6 font-medium break-words">
                    <% if (exception != null) {%>
                    <%=exception.getMessage()%>
                    <% } else { %>
                    An unexpected network or system processing exception occurred. Please try again.
                    <% }%>
                </div>

                <a href="<%=request.getContextPath()%>/index.jsp" class="matte-btn-primary inline-flex items-center justify-center px-4 py-2 border border-transparent text-sm font-bold rounded-lg text-white bg-[#DC2626] hover:bg-[#B91C1C] transition">
                    Return Home
                </a>
            </div>
        </main>
    </body>
</html>
