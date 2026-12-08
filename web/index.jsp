<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>SkillHub Training Academy</title>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
    </head>
    <body class="bg-[#0B0B0D] text-[#A1A1AA] min-h-screen flex flex-col font-sans antialiased">
       
        <nav class="matte-navbar bg-[#08080A] border-b border-[#1F1F26] sticky top-0 z-50">
            <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex justify-between items-center">
                <span class="text-xl font-extrabold tracking-tight text-[#F4F4F6]">SkillHub <span class="text-[#DC2626] font-bold">Training Academy</span></span>
                <div class="flex space-x-4 items-center">
                    <a href="${pageContext.request.contextPath}/login.jsp" class="px-4 py-2 text-sm font-medium text-[#A1A1AA] hover:text-[#F4F4F6] transition">Login</a>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="matte-btn-primary px-4 py-2 text-sm font-bold text-white bg-[#DC2626] rounded-lg hover:bg-[#B91C1C] transition">Register</a>
                </div>
            </div>
        </nav>
        
        <main class="flex-grow flex items-center justify-center px-4 py-12">
            <div class="max-w-2xl text-center">
                <span class="matte-badge-crimson inline-block px-3 py-1 text-xs font-semibold uppercase tracking-wider text-[#F87171] bg-[#DC2626]/12 border border-[#DC2626]/30 rounded-full">Empower Your Career</span>
                <h1 class="text-4xl sm:text-5xl font-extrabold tracking-tight text-[#F4F4F6] mt-4 mb-6 leading-tight">
                    Welcome to SkillHub Training Academy
                </h1>
                <p class="text-lg text-[#A1A1AA] mb-8 leading-relaxed max-w-xl mx-auto">
                    SkillHub delivers elite technology, business, and professional development training programmes. This portal lets students register, enrol in courses, track attendance, and enables trainers and administrators to seamlessly manage the academy online.
                </p>
                <div>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="matte-btn-primary inline-flex items-center justify-center px-6 py-3 border border-transparent text-base font-bold rounded-xl text-white bg-[#DC2626] hover:bg-[#B91C1C] shadow-[0_8px_24px_rgba(0,0,0,0.45)] transition-all transform hover:-translate-y-0.5">
                        Get Started - Login
                    </a>
                </div>
            </div>
        </main>
    </body>
</html>
