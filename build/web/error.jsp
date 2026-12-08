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
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
    </head>
    <body class="bg-slate-50 text-slate-800 min-h-screen flex flex-col font-sans">
        <nav class="bg-white border-b border-slate-200 shadow-xs">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold text-red-600">SkillHub Systems</span>
                <a href="<%=request.getContextPath()%>/index.jsp" class="text-sm font-medium text-slate-600 hover:text-indigo-600 transition">Home</a>
            </div>
        </nav>

        <main class="flex-grow flex items-center justify-center px-4 py-12">
            <div class="max-w-md w-full bg-white p-8 rounded-2xl shadow-xl border border-slate-100 text-center">
                <div class="h-12 w-12 bg-red-100 rounded-full flex items-center justify-center mx-auto mb-4 text-red-600">
                    <svg class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"/>
                    </svg>
                </div>

                <h1 class="text-2xl font-bold text-slate-900 mb-2">Something went wrong</h1>

                <div class="bg-red-50 text-red-700 p-4 rounded-xl text-sm mb-6 font-medium break-words">
                    <% if (exception != null) {%>
                    <%=exception.getMessage()%>
                    <% } else { %>
                    An unexpected network or system processing exception occurred. Please try again.
                    <% }%>
                </div>

                <a href="<%=request.getContextPath()%>/index.jsp" class="inline-flex items-center justify-center px-4 py-2 border border-transparent text-sm font-medium rounded-lg text-white bg-slate-800 hover:bg-slate-900 transition shadow-xs">
                    Return Home
                </a>
            </div>
        </main>
    </body>
</html>
