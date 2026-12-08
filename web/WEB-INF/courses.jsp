<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Courses - SkillHub</title>
        <link rel="preconnect" href="https://fonts.googleapis.com">
        <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
        <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
        <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/theme.css">
    </head>
    <body class="bg-[#0B0B0D] text-[#A1A1AA] min-h-screen flex flex-col font-sans antialiased">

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
                    <a href="${pageContext.request.contextPath}/dashboard" class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-[#A1A1AA] hover:text-[#F4F4F6] hover:bg-[#141418] transition">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <rect x="3" y="3" width="7" height="9" rx="1"/>
                            <rect x="14" y="3" width="7" height="5" rx="1"/>
                            <rect x="14" y="12" width="7" height="9" rx="1"/>
                            <rect x="3" y="16" width="7" height="5" rx="1"/>
                        </svg>
                        <span>Dashboard</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/logout" class="matte-btn-primary inline-flex items-center gap-1.5 px-3.5 py-1.5 bg-[#DC2626] hover:bg-[#B91C1C] rounded-lg text-white font-bold transition">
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
            <div class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 border-b border-[#1F1F26] pb-4 mb-8">
                <div>
                    <div class="flex items-center gap-2.5">
                        <svg class="w-6 h-6 text-[#F87171]" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/>
                            <path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/>
                        </svg>
                        <h1 class="text-2xl sm:text-3xl font-extrabold text-[#F4F4F6] tracking-tight">Available Courses</h1>
                    </div>
                    <p class="text-sm text-[#71717A] mt-1">Explore academy curriculum modules and enrol directly into active cohorts</p>
                </div>
                <span class="self-start sm:self-center text-[11px] font-mono uppercase tracking-wider px-2.5 py-1 rounded bg-[#141418] border border-[#24242B] text-[#71717A]">LMS Catalog</span>
            </div>

            <c:if test="${not empty requestScope.successMessage}">
            <div class="mb-6 p-3 bg-emerald-500/10 border border-emerald-500/25 border-l-4 border-l-emerald-500 text-emerald-400 text-sm rounded">
                <c:out value="${requestScope.successMessage}"/>
            </div>
            </c:if>

            <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                <c:forEach var="c" items="${requestScope.allCourses}">
                <div class="matte-course-card bg-[#141418] rounded-xl border border-[#24242B] shadow-[0_8px_24px_rgba(0,0,0,0.45)] flex flex-col justify-between overflow-hidden">
                    <div class="h-[2px] w-full bg-[#DC2626]"></div>
                    <div class="p-6 flex-grow flex flex-col justify-between">
                        <div>
                            <div class="flex items-center justify-between gap-2 mb-3">
                                <span class="matte-badge-crimson inline-flex items-center px-2 py-0.5 rounded text-[10px] font-semibold uppercase tracking-wider">Module</span>
                            </div>
                            <h3 class="text-lg font-bold tracking-tight text-[#F4F4F6]"><c:out value="${c.name}"/></h3>
                            <p class="text-[#A1A1AA] text-sm mt-2 mb-4 leading-relaxed"><c:out value="${c.description}"/></p>
                        </div>

                        <div class="mt-4 pt-4 border-t border-[#222228] flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3">
                            <div class="text-xs text-[#71717A] inline-flex items-center gap-1.5">
                                <svg class="w-3.5 h-3.5 text-[#71717A] shrink-0" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                                    <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2"/>
                                    <circle cx="12" cy="7" r="4"/>
                                </svg>
                                <span>Trainer: <span class="text-[#F4F4F6] font-medium"><c:out value="${c.trainerName}"/></span></span>
                            </div>

                            <c:if test="${sessionScope.loggedInUser != null and sessionScope.loggedInUser.role == 'STUDENT'}">
                            <form method="post" action="${pageContext.request.contextPath}/courses">
                                <input type="hidden" name="courseId" value="${c.id}">
                                <button type="submit" class="matte-btn-primary w-full sm:w-auto px-4 py-1.5 bg-[#DC2626] hover:bg-[#B91C1C] text-white text-xs font-bold rounded-lg transition cursor-pointer inline-flex items-center justify-center gap-1.5">
                                    <span>Enrol</span>
                                    <svg class="w-3.5 h-3.5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2">
                                        <line x1="5" y1="12" x2="19" y2="12"/>
                                        <polyline points="12 5 19 12 12 19"/>
                                    </svg>
                                </button>
                            </form>
                            </c:if>
                        </div>
                    </div>
                </div>
                </c:forEach>
            </div>
        </main>

        <footer class="matte-footer bg-[#08080A] border-t border-[#1F1F26] mt-auto">
            <div class="saas-container max-w-[1280px] mx-auto px-4 sm:px-6 lg:px-8 py-4 flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-[#71717A]">
                <span>SkillHub Training Academy &bull; Training Management Portal</span>
                <span class="font-mono text-[#71717A]">Course Directory</span>
            </div>
        </footer>
    </body>
</html>