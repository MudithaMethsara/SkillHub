# SkillHub Project - Checklist Report

## Minimum Requirements Verification

| # | Requirement | Status | Notes |
|---|-------------|--------|-------|
| 1 | **At least 5 Servlets** with real request-processing logic | **PASS** | 6 servlets: Login, Logout, Dashboard, Course, Attendance, Register |
| 2 | **At least 6 JSP pages** with clean presentation, JSTL/EL, no scriptlets | **FAIL** | 9 JSPs exist but use scriptlets heavily, no JSTL/EL |
| 3 | **Login functionality** with credential validation (in-memory users) | **PASS** | LoginServlet validates against DataStore |
| 4 | **Session management**: HttpSession on login, attributes, timeout in web.xml, invalidation on logout, session tracking | **PASS** | SessionTrackerListener tracks active sessions, 30-min timeout configured |
| 5 | **RequestDispatcher**: both `forward()` and `include()` | **FAIL** | Only `forward()` used, no `include()` anywhere |
| 6 | **At least 1 Listener**: ServletContextListener + HttpSessionListener | **FAIL** | AppInitListener ✓, SessionTrackerListener missing @WebListener |
| 7 | **ServletContext usage**: context-param in web.xml, app-scope attributes | **FAIL** | App-scope attrs ✓, but no context-param in web.xml |
| 8 | **At least 1 Filter**: authentication filter blocking unauthenticated access | **FAIL** | AuthFilter exists but only checks auth, not roles; no filter mapping in web.xml |
| 9 | **web.xml properly configured**: servlets, filters, listeners, welcome-file, session-config, error-pages, context-params | **FAIL** | Only session-config and welcome-file present; missing everything else |
| 10 | **Authentication & Authorization**: 2+ roles (ADMIN, STUDENT/TRAINER), RBAC, restrict admin pages | **FAIL** | Roles exist, basic checks in servlets, but no security-constraint in web.xml, no authz filter |
| 11 | **Logout**: invalidates session, prevents back-button access (no-cache headers) | **FAIL** | Invalidates session ✓, but no no-cache headers |
| 12 | **Attribute scopes** (request, session, application) used correctly | **PASS** | All three scopes demonstrated |
| 13 | **Proper directory structure**: WEB-INF/classes or src/main/java, JSPs organized, WEB-INF/web.xml, static resources separate, protected JSPs under WEB-INF | **FAIL** | Dashboards accessible directly (not under WEB-INF), JSPs use scriptlets |
| 14 | **WAR deploys on Tomcat** with no errors (javax.servlet vs jakarta.servlet match) | **FAIL** | Uses javax.servlet (Java EE), but web.xml version 2.5; build uses Java 1.6 |

---

## Security Checks

| Check | Status | Notes |
|-------|--------|-------|
| Input validation on all forms | **FAIL** | Minimal validation (null checks only) |
| Escape output in JSP (c:out / fn:escapeXml) | **FAIL** | Uses `<%= %>` unescaped throughout |
| No hard-coded passwords in JSP | **PASS** | Passwords only in DataStore.seedDemoData() |
| No stack traces to users; custom error page | **PASS** | error.jsp exists, but not mapped in web.xml |
| Prevent direct URL access to protected resources | **FAIL** | AuthFilter only on 3 paths; dashboards accessible directly |

---

## Functional Testing - User Flows

| Test ID | Flow | Status |
|---------|------|--------|
| TF-01 | Valid login (admin/trainer/student) | PASS (code path exists) |
| TF-02 | Invalid login (wrong credentials) | PASS (code path exists) |
| TF-03 | Student registration | PASS (code path exists) |
| TF-04 | Student enrol in course | PASS (code path exists) |
| TF-05 | Trainer mark attendance | PASS (code path exists) |
| TF-06 | Admin dashboard access | PASS (code path exists) |
| TF-07 | Unauthorized access (student to attendance) | PASS (servlet blocks) |
| TF-08 | Logout + back-button test | FAIL (no no-cache headers) |
| TF-09 | Session timeout handling | UNTESTED (no test) |
| TF-10 | Direct URL to protected JSP | FAIL (JSPs not under WEB-INF) |

---

## Humanization Issues (AI-generated feel)

| Issue | Status |
|-------|--------|
| Overly formal/robotic comments (NetBeans templates) | FAIL - All files have template headers |
| AI-style phrases, emojis, decorative banners | FAIL - "Enterprise Learning Management Portal" marketing speak |
| Overly long/enterprise variable names | PARTIAL - Some verbose names |
| Unused imports, dead code, leftover TODOs | PARTIAL - Unused imports in several files |
| Inconsistent formatting/style | PARTIAL - Mix of scriptlet styles |
| JSP text/labels too marketing-style | FAIL - "Empower Your Career", "Elite technology" |
| Mentions of AI/OpenCode/generated | PASS - None found |