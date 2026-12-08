<%-- 
    Document   : register
    Created on : Jul 10, 2026, 1:33:11 AM
    Author     : RedWolf
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Register - SkillHub</title>
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
    </head>
    <body class="bg-slate-50 text-slate-800 min-h-screen flex flex-col font-sans">
        <nav class="bg-white border-b border-slate-200 shadow-xs">
            <div class="max-w-7xl mx-auto px-4 h-16 flex justify-between items-center">
                <span class="text-xl font-bold text-indigo-600">SkillHub Training Academy</span>
                <a href="<%=request.getContextPath()%>/index.jsp" class="text-sm font-medium text-slate-600 hover:text-indigo-600 transition">Home</a>
            </div>
        </nav>

        <main class="flex-grow flex items-center justify-center px-4 py-12">
            <div class="max-w-md w-full bg-white p-8 rounded-2xl shadow-xl border border-slate-100">
                <h1 class="text-2xl font-bold text-slate-900 text-center mb-6">Student Registration</h1>

                <%
                    String err = (String) request.getAttribute("errorMessage");
                    String ok = (String) request.getAttribute("successMessage");
                    if (err != null) {
                %>
                <div class="mb-4 p-3 bg-red-50 border-l-4 border-red-500 text-red-700 text-sm rounded">
                    <%=err%>
                </div>
                <% }
                    if (ok != null) {
                %>
                <div class="mb-4 p-3 bg-emerald-50 border-l-4 border-emerald-500 text-emerald-700 text-sm rounded">
                    <%=ok%>
                </div>
                <% }%>

                <form method="post" action="<%=request.getContextPath()%>/RegisterServlet" class="space-y-4">
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Full Name</label>
                        <input type="text" name="fullName" required class="w-full px-3 py-2 border border-slate-300 rounded-lg focus:outline-hidden focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 transition">
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Username</label>
                        <input type="text" name="username" required class="w-full px-3 py-2 border border-slate-300 rounded-lg focus:outline-hidden focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 transition">
                    </div>
                    <div>
                        <label class="block text-sm font-medium text-slate-700 mb-1">Password</label>
                        <input type="password" name="password" required class="w-full px-3 py-2 border border-slate-300 rounded-lg focus:outline-hidden focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 transition">
                    </div>
                    <button type="submit" class="w-full py-2.5 px-4 bg-indigo-600 hover:bg-indigo-700 text-white font-medium rounded-lg shadow-sm transition">
                        Register
                    </button>
                </form>

                <p class="mt-6 text-center text-sm text-slate-600">
                    Already have an account? <a href="<%=request.getContextPath()%>/login.jsp" class="text-indigo-600 hover:underline font-medium">Login</a>
                </p>
            </div>
        </main>
    </body>
</html>
