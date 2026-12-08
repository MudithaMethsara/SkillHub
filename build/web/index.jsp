<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>SkillHub Training Academy</title>
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
    </head>
    <body class="bg-slate-50 text-slate-800 min-h-screen flex flex-col font-sans">
       
        <nav class="bg-white border-b border-slate-200 sticky top-0 z-50 shadow-xs">
            <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex justify-between items-center">
                <span class="text-xl font-extrabold tracking-tight text-indigo-600">SkillHub Training Academy</span>
                <div class="flex space-x-4">
                    <a href="${pageContext.request.contextPath}/login.jsp" class="px-4 py-2 text-sm font-medium text-slate-600 hover:text-indigo-600 transition">Login</a>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="px-4 py-2 text-sm font-medium text-white bg-indigo-600 rounded-lg hover:bg-indigo-700 shadow-sm transition">Register</a>
                </div>
            </div>
        </nav>
        
        <main class="flex-grow flex items-center justify-center px-4 py-12">
            <div class="max-w-2xl text-center">
                <span class="px-3 py-1 text-xs font-semibold uppercase tracking-wider text-indigo-700 bg-indigo-100 rounded-full">Empower Your Career</span>
                <h1 class="text-4xl sm:text-5xl font-extrabold tracking-tight text-slate-900 mt-4 mb-6 leading-tight">
                    Welcome to SkillHub Training Academy
                </h1>
                <p class="text-lg text-slate-600 mb-8 leading-relaxed max-w-xl mx-auto">
                    SkillHub delivers elite technology, business, and professional development training programmes. This portal lets students register, enrol in courses, track attendance, and enables trainers and administrators to seamlessly manage the academy online.
                </p>
                <div>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="inline-flex items-center justify-center px-6 py-3 border border-transparent text-base font-medium rounded-xl text-white bg-indigo-600 hover:bg-indigo-700 shadow-md transition-all transform hover:-translate-y-0.5">
                        Get Started - Login
                    </a>
                </div>
            </div>
        </main>
    </body>
</html>
