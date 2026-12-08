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
            <div class="saas-container max-w-[1280px] mx-auto px-4 sm:px-6 lg:px-8 h-16 flex justify-between items-center">
                <span class="inline-flex items-center gap-2.5 text-xl font-extrabold tracking-tight text-[#F4F4F6]">
                    <span class="matte-icon-chip w-8 h-8 rounded-lg inline-flex items-center justify-center shrink-0">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M12 14l9-5-9-5-9 5 9 5z"/>
                            <path stroke-linecap="round" stroke-linejoin="round" d="M12 14l6.16-3.422a12.083 12.083 0 01.665 6.479A11.952 11.952 0 0012 20.055a11.952 11.952 0 00-6.824-2.998 12.078 12.078 0 01.665-6.479L12 14z"/>
                        </svg>
                    </span>
                    <span>SkillHub <span class="text-[#DC2626] font-bold">Training Academy</span></span>
                </span>
                <div class="flex space-x-3 items-center">
                    <a href="${pageContext.request.contextPath}/login.jsp" class="inline-flex items-center gap-1.5 px-3.5 py-2 text-sm font-medium text-[#A1A1AA] hover:text-[#F4F4F6] hover:bg-[#141418] rounded-lg transition">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/>
                            <polyline points="10 17 15 12 10 7"/>
                            <line x1="15" y1="12" x2="3" y2="12"/>
                        </svg>
                        <span>Login</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="matte-btn-primary inline-flex items-center gap-1.5 px-4 py-2 text-sm font-bold text-white bg-[#DC2626] rounded-lg hover:bg-[#B91C1C] transition">
                        <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/>
                            <circle cx="9" cy="7" r="4"/>
                            <line x1="19" y1="8" x2="19" y2="14"/>
                            <line x1="22" y1="11" x2="16" y2="11"/>
                        </svg>
                        <span>Register</span>
                    </a>
                </div>
            </div>
        </nav>
        
        <main class="flex-grow flex flex-col items-center justify-center px-4 sm:px-6 lg:px-8 py-14">
            <div class="saas-container max-w-[1280px] mx-auto flex flex-col items-center">
                <div class="max-w-2xl text-center">
                    <span class="matte-badge-crimson inline-flex items-center gap-2 px-3.5 py-1 text-xs font-semibold uppercase tracking-wider text-[#F87171] bg-[#DC2626]/12 border border-[#DC2626]/30 rounded-full">
                        <span class="w-1.5 h-1.5 rounded-full bg-[#DC2626]"></span>
                        Empower Your Career
                    </span>
                    <h1 class="text-4xl sm:text-5xl font-extrabold tracking-tight text-[#F4F4F6] mt-5 mb-6 leading-tight">
                        Welcome to SkillHub Training Academy
                    </h1>
                    <p class="text-base sm:text-lg text-[#A1A1AA] mb-8 leading-relaxed max-w-xl mx-auto">
                        SkillHub delivers elite technology, business, and professional development training programmes. This portal lets students register, enrol in courses, track attendance, and enables trainers and administrators to seamlessly manage the academy online.
                    </p>
                    <div>
                        <a href="${pageContext.request.contextPath}/login.jsp" class="matte-btn-primary inline-flex items-center justify-center gap-2 px-7 py-3.5 border border-transparent text-base font-bold rounded-xl text-white bg-[#DC2626] hover:bg-[#B91C1C] shadow-[0_8px_24px_rgba(0,0,0,0.45)] transition-all transform hover:-translate-y-0.5">
                            <span>Get Started - Login</span>
                            <svg class="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2">
                                <line x1="5" y1="12" x2="19" y2="12"/>
                                <polyline points="12 5 19 12 12 19"/>
                            </svg>
                        </a>
                    </div>
                </div>

                <section class="w-full grid grid-cols-1 md:grid-cols-3 gap-6 mt-14 pt-10 border-t border-[#1F1F26]">
                    <div class="matte-card bg-[#141418] border border-[#24242B] rounded-xl p-6 transition hover:border-[#DC2626]/60">
                        <div class="matte-icon-chip w-10 h-10 rounded-xl inline-flex items-center justify-center mb-4">
                            <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                                <path stroke-linecap="round" stroke-linejoin="round" d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
                                <path stroke-linecap="round" stroke-linejoin="round" d="m9 12 2 2 4-4"/>
                            </svg>
                        </div>
                        <h2 class="text-base font-bold text-[#F4F4F6] mb-1.5">Role-Based Portals</h2>
                        <p class="text-sm text-[#A1A1AA] leading-relaxed">Dedicated executive workspaces tailored for academy administrators, trainers, and enrolled students.</p>
                    </div>

                    <div class="matte-card bg-[#141418] border border-[#24242B] rounded-xl p-6 transition hover:border-[#DC2626]/60">
                        <div class="matte-icon-chip w-10 h-10 rounded-xl inline-flex items-center justify-center mb-4">
                            <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                                <rect x="8" y="2" width="8" height="4" rx="1" ry="1"/>
                                <path d="M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2"/>
                                <path d="m9 14 2 2 4-4"/>
                            </svg>
                        </div>
                        <h2 class="text-base font-bold text-[#F4F4F6] mb-1.5">Real-Time Attendance</h2>
                        <p class="text-sm text-[#A1A1AA] leading-relaxed">Streamlined attendance logging across active cohorts with instant authorization checks and feedback.</p>
                    </div>

                    <div class="matte-card bg-[#141418] border border-[#24242B] rounded-xl p-6 transition hover:border-[#DC2626]/60">
                        <div class="matte-icon-chip w-10 h-10 rounded-xl inline-flex items-center justify-center mb-4">
                            <svg class="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.75">
                                <path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/>
                                <path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/>
                            </svg>
                        </div>
                        <h2 class="text-base font-bold text-[#F4F4F6] mb-1.5">Structured Curriculum</h2>
                        <p class="text-sm text-[#A1A1AA] leading-relaxed">Browse industry-aligned training modules, view assigned trainers, and enrol seamlessly online.</p>
                    </div>
                </section>
            </div>
        </main>

        <footer class="matte-footer bg-[#08080A] border-t border-[#1F1F26] mt-auto">
            <div class="saas-container max-w-[1280px] mx-auto px-4 sm:px-6 lg:px-8 py-4 flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-[#71717A]">
                <span>SkillHub Training Academy &bull; Enterprise Learning Management Portal</span>
                <span class="font-mono text-[#71717A]">Secure Academic Platform</span>
            </div>
        </footer>
    </body>
</html>
