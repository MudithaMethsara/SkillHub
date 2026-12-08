<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Error - SkillHub</title>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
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
                <a href="${pageContext.request.contextPath}/index.jsp" class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-sm font-medium text-[#A1A1AA] hover:text-[#F4F4F6] hover:bg-[#141418] transition">
                    <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                        <path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>
                        <polyline points="9 22 9 12 15 12 15 22"/>
                    </svg>
                    <span>Home</span>
                </a>
            </div>
        </nav>

        <main class="flex-grow flex items-center justify-center px-4 py-12">
            <div class="matte-card max-w-md w-full bg-[#141418] p-8 rounded-2xl shadow-[0_8px_24px_rgba(0,0,0,0.45)] border border-[#24242B] text-center">
                <div class="matte-badge-crimson h-12 w-12 bg-[#DC2626]/12 border border-[#DC2626]/30 rounded-full flex items-center justify-center mx-auto mb-4 text-[#F87171]">
                    <svg class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-3L13.732 4c-.77-1.333-2.694-1.333-3.464 0L3.34 16c-.77 1.333.192 3 1.732 3z"/>
                    </svg>
                </div>

                <h1 class="text-2xl font-bold tracking-tight text-[#F4F4F6] mb-2">Something went wrong</h1>

                <div class="bg-[#DC2626]/12 border border-[#DC2626]/30 text-[#F87171] p-4 rounded-xl text-sm mb-6 font-medium break-words">
                    <c:choose>
                        <c:when test="${exception != null}">
                            <c:out value="${exception.message}"/>
                        </c:when>
                        <c:when test="${requestScope['javax.servlet.error.message'] != null}">
                            <c:out value="${requestScope['javax.servlet.error.message']}"/>
                        </c:when>
                        <c:otherwise>
                            An unexpected error occurred. Please try again.
                        </c:otherwise>
                    </c:choose>
                </div>

                <a href="${pageContext.request.contextPath}/index.jsp" class="matte-btn-primary inline-flex items-center justify-center gap-2 px-5 py-2.5 border border-transparent text-sm font-bold rounded-lg text-white bg-[#DC2626] hover:bg-[#B91C1C] transition">
                    <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                        <path d="m3 9 9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>
                        <polyline points="9 22 9 12 15 12 15 22"/>
                    </svg>
                    <span>Return Home</span>
                </a>
            </div>
        </main>

        <footer class="matte-footer bg-[#08080A] border-t border-[#1F1F26] mt-auto">
            <div class="saas-container max-w-[1280px] mx-auto px-4 sm:px-6 lg:px-8 py-4 flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-[#71717A]">
                <span>SkillHub Training Academy &bull; Training Management Portal</span>
                <span class="font-mono text-[#71717A]">System Status</span>
            </div>
        </footer>
    </body>
</html>