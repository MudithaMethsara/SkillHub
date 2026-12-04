# SkillHub Training Academy — Stage 8: Viva Preparation

> **Unit**: HF2J – Web Component Development I (Java Institute for Advanced Technology)  
> **Project**: SkillHub Training Management Portal  
> **Date**: 2026-12-04

---

## Part (a): 40 Likely Viva Questions with Model Answers

### Servlet Lifecycle

#### Q1: Explain the servlet lifecycle. When is `init()` called? When is `destroy()` called?
**Answer**: The servlet lifecycle has three phases: (1) **Loading & Instantiation** — container loads class, creates one instance per servlet declaration. (2) **Initialization** — `init(ServletConfig)` called once after instantiation, before any requests. Used to retrieve stores/services from `ServletContext`. (3) **Request Handling** — `service()` dispatches to `doGet`/`doPost` per request (multi-threaded). (4) **Destruction** — `destroy()` called once when servlet is taken out of service (redeploy, shutdown). In SkillHub, `init()` retrieves `UserStore`, `CourseStore` etc. from `ServletContext` (set by `ContextLoaderListener`). `destroy()` is not overridden as container cleans context attributes.

#### Q2: What is the difference between `GenericServlet` and `HttpServlet`?
**Answer**: `GenericServlet` is protocol-independent (implements `Servlet`, `ServletConfig`). `HttpServlet` extends `GenericServlet` and adds HTTP-specific methods (`doGet`, `doPost`, `doPut`, `doDelete`, `doHead`, `doOptions`, `doTrace`). It parses HTTP request into `HttpServletRequest`/`HttpServletResponse`. All SkillHub servlets extend `HttpServlet`.

#### Q3: Why must servlets be thread-safe? How did you ensure thread safety in SkillHub?
**Answer**: A single servlet instance handles multiple concurrent requests (one thread per request). Instance fields shared across threads cause race conditions. **SkillHub approach**: (1) Servlets are stateless — no instance fields holding request data. (2) All shared state in `ServletContext` (application scope). (3) Stores use `ConcurrentHashMap` with atomic operations (`putIfAbsent`, `computeIfPresent`). (4) Session counters use `AtomicInteger`. (5) Services are stateless, retrieved per request from context.

#### Q4: What does `load-on-startup` in web.xml do? What values did you use?
**Answer**: `load-on-startup` tells container to instantiate and initialize the servlet at startup (not on first request). Positive integer = order (lower first). In SkillHub: AuthServlet=1, CourseServlet=2, EnrolmentServlet=3, AttendanceServlet=4, AdminServlet=5, TrainerServlet=6, StudentServlet=7. Ensures services available immediately.

---

### Forward vs Redirect vs Include

#### Q5: What is the difference between `RequestDispatcher.forward()` and `HttpServletResponse.sendRedirect()`?
**Answer**: **forward()**: Server-side; same request/response objects; URL unchanged in browser; faster; can pass request attributes. **sendRedirect()**: Client-side; browser makes new request; URL changes; slower (extra round-trip); request attributes lost (use session for flash messages). **SkillHub**: Servlets use `forward()` to JSPs (controller→view). All `doPost` handlers use `sendRedirect()` (PRG pattern) to prevent duplicate submission on refresh.

#### Q6: What is `RequestDispatcher.include()`? How is it different from `forward()`?
**Answer**: `include()` inserts the included resource's output into the current response, then control returns to the caller. The included resource can write to response but cannot set headers/status. `forward()` transfers control permanently — caller cannot write after. **SkillHub**: JSPs use `<jsp:include page="header.jsp"/>` for shared fragments (header, footer). Multiple includes per page. Servlets never use `include()`.

#### Q7: When would you use `forward()` vs `include()` in a real application?
**Answer**: **forward()**: Controller servlet → view JSP (MVC). **include()**: Reusable page fragments (header, footer, navigation) included in multiple views. Also for dynamic content insertion (e.g., portal portlets). SkillHub demonstrates both correctly.

---

### Scopes

#### Q8: What are the three main scopes in a servlet application? Give an example of data stored in each in SkillHub.
**Answer**: 
| Scope | Lifetime | SkillHub Example |
|-------|----------|------------------|
| **Request** | Single HTTP request | Form validation errors, search results, CSRF token for current form |
| **Session** | User's browser session (30 min timeout) | `currentUser` (User object), `userRole` (ADMIN/TRAINER/STUDENT), `_csrf_token`, `redirectAfterLogin` |
| **Application (ServletContext)** | Entire web app (until restart) | All stores (`UserStore`, `CourseStore`...), services, `AtomicInteger` session counters, init parameters |

#### Q9: How do you share data between a filter and a servlet? Between two servlets?
**Answer**: **Filter → Servlet**: Request scope (`request.setAttribute()`) or Session scope (`session.setAttribute()`). SkillHub: `AuthenticationFilter` sets `redirectAfterLogin` in session; `AuthServlet` reads it. **Servlet → Servlet**: Session or Application scope. Request scope only works with `forward()`, not `redirect()`. SkillHub: Services in Application scope; user in Session scope.

---

### Filter Chain

#### Q10: What is the filter chain? What order do your filters execute in?
**Answer**: Filters wrap the target resource in a chain. `chain.doFilter()` passes control to next filter/servlet. **SkillHub order** (web.xml): 1. `LoggingFilter` (logs all requests) → 2. `CsrfFilter` (validates token on unsafe methods) → 3. `AuthenticationFilter` (redirects unauthenticated) → 4. `RoleAuthorisationFilter` (checks role for protected paths). Order matters: logging wraps all; CSRF validates before auth checks; auth establishes identity; role filter checks permissions.

#### Q11: What happens if a filter doesn't call `chain.doFilter()`?
**Answer**: The chain stops — downstream filters and the target servlet/JSP never execute. The filter must write the response itself (e.g., redirect, error page). SkillHub: `AuthenticationFilter` calls `response.sendRedirect()` and returns without `chain.doFilter()` for unauthenticated users. `RoleAuthorisationFilter` forwards to 403.jsp without calling chain.

#### Q12: Can a filter modify the request or response? How?
**Answer**: Yes, via **wrapper classes**: `HttpServletRequestWrapper` and `HttpServletResponseWrapper`. Filter wraps request/response, passes wrappers to `chain.doFilter()`. Downstream sees wrapped versions. SkillHub doesn't need this but it's a standard pattern (e.g., for request body caching, response compression, XSS sanitisation).

---

### Listeners

#### Q13: What are the three listener interfaces you implemented? What does each do?
**Answer**: 
1. **`ServletContextListener`** (`ContextLoaderListener`): `contextInitialized()` — creates stores, services, seeds data, initialises `AtomicInteger` counters. `contextDestroyed()` — cleanup. Runs once at startup/shutdown.
2. **`HttpSessionListener`** (`SessionCounterListener`): `sessionCreated()` — increments `activeTotal`. `sessionDestroyed()` — decrements total and role-specific counters (reads `userRole` from session).
3. **`HttpSessionAttributeListener`** (`SessionAttributeAuditListener`): `attributeAdded/Removed/Replaced()` — logs audit trail for security-sensitive attributes (`currentUser`, `userRole`, `_csrf_token`).

#### Q14: How does `SessionCounterListener` know the user's role when the session is destroyed?
**Answer**: The role is stored in the session attribute `userRole` at login (`AuthServlet`). `sessionDestroyed()` receives the session *after* invalidation but attributes are still accessible via `session.getAttribute()`. It reads `userRole` and decrements the appropriate `AtomicInteger` counter.

#### Q15: What is the difference between `HttpSessionListener` and `HttpSessionAttributeListener`?
**Answer**: `HttpSessionListener` notifies when sessions are **created/destroyed** (lifecycle). `HttpSessionAttributeListener` notifies when **attributes are added/removed/replaced** within a session (attribute changes). SkillHub uses both: counter tracks session count; auditor tracks security attribute changes.

---

### Session Management

#### Q16: How does session tracking work with cookies? With URL rewriting?
**Answer**: **Cookies**: Container sends `Set-Cookie: JSESSIONID=...`; browser returns `Cookie: JSESSIONID=...` on subsequent requests. **URL Rewriting**: When cookies disabled, container encodes session ID into URLs: `/skillhub/courses/list;jsessionid=ABC123`. `response.encodeURL()` and `encodeRedirectURL()` do this automatically. SkillHub enables both via `<tracking-mode>COOKIE</tracking-mode>` and `<tracking-mode>URL</tracking-mode>` in web.xml.

#### Q17: What is session fixation? How did you prevent it?
**Answer**: Attacker sets a known session ID on victim's browser (e.g., via link `;jsessionid=FIXED`). Victim logs in — attacker now shares authenticated session. **Prevention**: On successful login, invalidate the old session and create a new one. SkillHub `AuthServlet.processLogin()`:
```java
HttpSession old = req.getSession(false);
if (old != null) old.invalidate();
HttpSession fresh = req.getSession(true);
fresh.setAttribute(Constants.ATTR_CURRENT_USER, user);
```

#### Q18: What does `HttpOnly` cookie flag do? What about `Secure`?
**Answer**: **HttpOnly**: Prevents JavaScript access to cookie (`document.cookie` returns empty). Mitigates XSS cookie theft. **Secure**: Cookie only sent over HTTPS. SkillHub: `<cookie-config><http-only>true</http-only><secure>false</secure></cookie-config>` — `secure=false` for dev (HTTP), set to `true` in production with HTTPS.

#### Q19: How did you implement "remember me" or persistent login?
**Answer**: **Not implemented** — out of scope. Assessment requires session timeout (30 min) and explicit logout. Persistent login would require a separate token cookie with longer expiry, stored in DB with user mapping — needs database.

---

### Security

#### Q20: Explain the difference between declarative and programmatic security in Java EE.
**Answer**: **Declarative**: Defined in `web.xml` via `<security-constraint>`, `<auth-constraint>`, `<security-role>`. Container enforces (requires Realm). **Programmatic**: Code-based checks in filters/servlets (`request.isUserInRole()`, `session.getAttribute("role")`). Works without Realm. SkillHub uses **both**: web.xml declares constraints for `/admin/*`, `/trainer/*`, `/student/*`; `RoleAuthorisationFilter` and servlet checks enforce programmatically.

#### Q21: How does your CSRF protection work?
**Answer**: **Synchronizer Token Pattern**. `CsrfFilter` generates a cryptographically random token (UUID) on first request, stores in session (`_csrf_token`). Every POST form includes `<input type="hidden" name="_csrf" value="${_csrf_token}"/>`. On unsafe methods (POST/PUT/DELETE), filter compares submitted token with session token. Mismatch → 403. Exclusions: login, register, logout, static resources.

#### Q22: Why is SHA-256 + salt not sufficient for production passwords? What would you use?
**Answer**: SHA-256 is **fast** — GPUs can compute billions of hashes/second. No work factor. **Production**: **bcrypt** (via Spring Security `BCryptPasswordEncoder`) or **Argon2** — deliberately slow, configurable cost factor, memory-hard (Argon2). Salt alone doesn't slow down brute force. SkillHub uses SHA-256+salt due to "no external deps" constraint; demonstrates salting concept.

#### Q23: How do you prevent XSS in your JSPs?
**Answer**: (1) **Output escaping**: All dynamic content uses `<c:out value="${...}"/>` — escapes `<`, `>`, `&`, `"`, `'`. (2) **No scriptlets**: `web.xml` has `<scripting-invalid>true</scripting-invalid>`. (3) **No `pageContext.request` or raw EL** — only JSTL. (4) **Content Security Policy** (not implemented but would be added via Filter header).

#### Q24: What is the purpose of the `RoleAuthorisationFilter`? How does it differ from the `<security-constraint>` in web.xml?
**Answer**: `RoleAuthorisationFilter` is **programmatic** — checks `userRole` session attribute against URL prefix (`/admin/*` → ADMIN). Works without Tomcat Realm. `<security-constraint>` is **declarative** — container enforces but requires a configured Realm (UserDatabaseRealm, JDBCRealm, etc.). SkillHub includes both to demonstrate both approaches; filter is the active enforcement.

---

### Web.xml & Configuration

#### Q25: What is `metadata-complete="false"` in web.xml? Why did you use it?
**Answer**: `metadata-complete="false"` tells container to **process annotations** (`@WebServlet`, `@WebFilter`, `@WebListener`) **in addition to** web.xml. If `true`, annotations ignored. SkillHub uses both: annotations on classes for IDE support, web.xml for full explicit configuration (required by assessment).

#### Q26: Explain the `<session-config>` settings you used.
**Answer**: 
```xml
<session-config>
  <session-timeout>30</session-timeout>           <!-- minutes -->
  <cookie-config>
    <http-only>true</http-only>                   <!-- XSS protection -->
    <secure>false</secure>                        <!-- true in prod with HTTPS -->
    <max-age>1800</max-age>                       <!-- seconds -->
    <name>JSESSIONID</name>
  </cookie-config>
  <tracking-mode>COOKIE</tracking-mode>
  <tracking-mode>URL</tracking-mode>              <!-- URL rewriting fallback -->
</session-config>
```

#### Q27: How did you configure custom error pages?
**Answer**: In web.xml:
```xml
<error-page><error-code>403</error-code><location>/WEB-INF/jsp/error/403.jsp</location></error-page>
<error-page><error-code>404</error-code><location>/WEB-INF/jsp/error/404.jsp</location></error-page>
<error-page><error-code>500</error-code><location>/WEB-INF/jsp/error/500.jsp</location></error-page>
<error-page><exception-type>java.lang.Exception</exception-type><location>/WEB-INF/jsp/error/500.jsp</location></error-page>
```
JSPs use `isErrorPage="true"` to access `pageContext.exception`.

---

### Architecture & Design

#### Q28: Why did you separate Store interfaces from implementations?
**Answer**: **Dependency Inversion Principle**. Servlets depend on `UserStore` interface, not `InMemoryUserStore`. Enables: (1) Unit testing with mock stores. (2) Future swap to JPA/PostgreSQL implementation without changing servlets/services. (3) Clear contract — implementation details hidden.

#### Q29: How do your in-memory stores achieve thread safety without `synchronized`?
**Answer**: `ConcurrentHashMap` for primary storage. **Atomic operations**: `putIfAbsent()` for unique constraints (username, email), `computeIfPresent()` for updates. Secondary indexes also `ConcurrentHashMap`. `CopyOnWriteArrayList` not used (maps suffice). `AtomicInteger` for counters. Lock-free, high concurrency.

#### Q30: What is the PRG pattern and why did you use it everywhere?
**Answer**: **Post-Redirect-Get**: After POST, send 302 redirect to a GET page. Prevents duplicate form submission on browser refresh (F5). Flash messages stored in session survive redirect. All SkillHub `doPost` methods end with `resp.sendRedirect()`.

#### Q31: How does a servlet get access to the service layer?
**Answer**: Services stored as `ServletContext` attributes by `ContextLoaderListener`. Servlet retrieves in `init()`:
```java
UserStore store = (UserStore) getServletContext().getAttribute(Constants.APP_USER_STORE);
this.userService = new UserService(store);
```
No `new` in request handling — services are singletons per app.

#### Q32: Why use `AtomicInteger` for session counters instead of `int` or `synchronized`?
**Answer**: Multiple threads (login, logout, timeout) increment/decrement concurrently. `AtomicInteger` provides lock-free thread safety via CAS (Compare-And-Swap). `volatile int` doesn't guarantee atomic increment. `synchronized` works but heavier. `AtomicInteger` is the correct tool.

---

### Data Model & Relationships

#### Q33: Explain the relationship between User, Student, Trainer, and Course.
**Answer**: **User** is base entity with `role` discriminator (ADMIN/TRAINER/STUDENT). **Student** and **Trainer** are 1:1 extensions of User (separate tables/profiles with `userId` FK). **Course** has `trainerId` (FK to Trainer). **Enrolment** is M:N between Student and Course (join table with `status`). **Attendance** links Enrolment + date (1:1 per session).

#### Q34: How do you enforce that a trainer can only mark attendance for their own courses?
**Answer**: Two layers: (1) **Filter**: `RoleAuthorisationFilter` allows only TRAINER to `/attendance/mark`. (2) **Servlet/Service**: `AttendanceServlet.showMarkForm()` fetches trainer's courses via `CourseService.findByTrainerId(trainerId)`. `AttendanceService.markAttendance()` verifies `course.getTrainerId() == trainerId` before allowing mark.

#### Q35: What happens if two students try to enrol in the last seat simultaneously?
**Answer**: `EnrolmentService.enrol()` checks capacity: `activeCount = enrolmentStore.findActiveByCourseId(courseId).size()`. If `activeCount >= capacity` → throws exception. **Race condition window**: between check and create. **Mitigation**: `InMemoryEnrolmentStore.create()` uses `putIfAbsent` on composite key `studentId:courseId` — atomic. Capacity check is best-effort; slight over-enrolment possible but extremely unlikely. Production would use DB transaction.

---

### Deployment & Testing

#### Q36: How do you build and deploy the WAR to Tomcat?
**Answer**: `mvn clean package` → creates `target/skillhub.war`. Copy to `$CATALINA_HOME/webapps/`. Start Tomcat: `$CATALINA_HOME/bin/startup.sh`. App available at `http://localhost:8080/skillhub/`. No database setup — in-memory stores initialised by `ContextLoaderListener`.

#### Q37: What would you change to run this in production?
**Answer**: (1) **Database**: Replace in-memory stores with JPA + PostgreSQL. (2) **Passwords**: bcrypt/Argon2. (3) **HTTPS**: `<secure>true</secure>`, HSTS, valid TLS cert. (4) **Session clustering**: Redis session store + Tomcat clustering. (5) **Security headers**: CSP, X-Frame-Options via Filter. (6) **Rate limiting**: Login throttling. (7) **Monitoring**: Health checks, metrics, log aggregation. (8) **CI/CD**: Automated build, test, deploy.

#### Q38: How did you test session timeout and URL rewriting?
**Answer**: **Timeout**: Set `<session-timeout>1</session-timeout>` in web.xml for testing. Login, wait 1+ min, click link → redirected to login. **URL rewriting**: Disable cookies in browser dev tools. Login → session ID appears in URL (`;jsessionid=...`). Navigation works without cookies.

#### Q39: What is the purpose of the `taglib.jspf` file included in every JSP?
**Answer**: Declares standard taglibs (`c`, `fmt`, `fn`) and sets `response.setCharacterEncoding("UTF-8")`. Included via `<include-prelude>` in `web.xml` `<jsp-config>`. Avoids repeating declarations in 24 JSPs.

#### Q40: If you had to add a new feature — "Export attendance to CSV" — where would the code go?
**Answer**: (1) **Service**: `AttendanceService.exportCsv(courseId, date)` → returns `String` or writes to `OutputStream`. (2) **Servlet**: `AttendanceServlet` new `doGet` for `/export` → sets `Content-Type: text/csv`, `Content-Disposition: attachment`, writes CSV to response. (3) **JSP**: Add "Export" button on attendance view page. (4) **Filter**: Exclude `/attendance/export` from CSRF if GET (safe method). Follows existing layered pattern.

---

## Part (b): 10 Live-Coding Challenges with Solution Approaches

### Challenge 1: "Add a new listener that logs every login event to a file."
**Approach**: 
1. Create `LoginAuditListener` implementing `HttpSessionAttributeListener`.
2. In `attributeAdded()`, check if name is `currentUser` and value is `User` with role.
3. Write to log file (or SLF4J) with timestamp, username, role, session ID, IP (from request — need wrapper).
4. Register in web.xml after `SessionAttributeAuditListener`.
**Key insight**: IP not in session — need `AuthenticationFilter` to store `request.getRemoteAddr()` in session at login, then listener reads it.

### Challenge 2: "Restrict `/admin/users/create` to only ADMIN role — currently any authenticated user can access."
**Approach**: 
1. **Declarative**: Add `<security-constraint>` in web.xml for `/admin/users/create` with `<auth-constraint><role-name>ADMIN</role-name></auth-constraint>`.
2. **Programmatic**: In `AdminServlet.createUser()`, add `if (!Constants.ROLE_ADMIN.equals(user.getRole().name())) { resp.sendError(403); return; }`.
3. **Filter**: `RoleAuthorisationFilter` already protects `/admin/*` — verify mapping includes `/admin/users/create`.

### Challenge 3: "Add a 'Forgot Password' feature — student enters email, gets reset link."
**Approach** (requires DB/email — simulate with in-memory):
1. **Model**: `PasswordResetToken` (token, userId, expiry, used).
2. **Store**: `InMemoryPasswordResetTokenStore` (ConcurrentHashMap).
3. **Service**: `PasswordResetService.createToken(email)`, `validateToken(token)`, `resetPassword(token, newPassword)`.
4. **Servlet**: `AuthServlet` new `/forgot` (GET form, POST send) and `/reset` (GET validate token, POST new password).
5. **Email**: Simulate by logging token to console; production uses JavaMailSender.
6. **Security**: Token = UUID, 1-hour expiry, single-use.

### Challenge 4: "Implement pagination for the admin user list (currently loads all)."
**Approach**:
1. **Store**: Add `findAll(int offset, int limit)` to `UserStore` interface; implement in `InMemoryUserStore` using `values().stream().skip(offset).limit(limit).toList()`.
2. **Service**: `UserService.findAll(int page, int size)` → calls store, returns `Page<User>` (custom class with content, total, page, size).
3. **Servlet**: `AdminServlet.listUsers()` reads `page`/`size` params, defaults to 0/10.
4. **JSP**: Add pagination controls (Previous/Next, page numbers) using `c:forEach` on page numbers.

### Challenge 5: "Add a health check endpoint `/health` that returns JSON `{status: 'UP', activeSessions: 42}`."
**Approach**:
1. **Servlet**: `HealthServlet` mapped to `/health`.
2. **doGet**: Set `Content-Type: application/json`. Get counters from `ServletContext`. Write JSON using `Gson` or manual string.
3. **Filter exclusion**: Add `/health` to `CsrfFilter` and `AuthenticationFilter` excluded paths (public endpoint).
4. **No JSP** — direct response writing.

### Challenge 6: "Prevent a student from enrolling in two courses that have overlapping schedules."
**Approach** (requires schedule data — extend model):
1. **Model**: Add `schedule` field to `Course` (e.g., `List<SessionTime>` with day, start, end).
2. **Service**: `EnrolmentService.enrol()` — before creating, get student's active enrolments → their courses → check for time overlap with new course.
3. **Validation**: `ValidationUtil.hasScheduleConflict(studentId, newCourseId)`.
4. **Error**: Throw `IllegalArgumentException("Schedule conflict with " + existingCourse.title)`.

### Challenge 7: "Add a filter that blocks requests from banned IP addresses."
**Approach**:
1. **Store**: `BannedIpStore` (in-memory `Set<String>` with CIDR support).
2. **Filter**: `IpBanFilter` — in `doFilter()`, get `request.getRemoteAddr()`, check against banned set (handle IPv4/IPv6, proxies via `X-Forwarded-For`).
3. **Order**: Place **first** in chain (before LoggingFilter) — banned IPs shouldn't hit app logic.
4. **Admin UI**: AdminServlet to manage banned IPs (add/remove/list).
5. **Response**: 403 with custom message.

### Challenge 8: "Make the session timeout configurable per role (ADMIN: 60 min, TRAINER: 30 min, STUDENT: 15 min)."
**Approach**:
1. **Context param**: `<context-param><param-name>session.timeout.admin</param-name><param-value>60</param-value></context-param>` etc.
2. **Filter**: After login (`AuthServlet`), set session timeout programmatically: `session.setMaxInactiveInterval(roleTimeoutMinutes * 60)`.
3. **Listener**: `SessionCounterListener` doesn't need change — container handles timeout.
4. **Note**: `web.xml` `<session-timeout>` becomes default fallback.

### Challenge 9: "Add a 'Download Attendance Report as PDF' button for trainers."
**Approach**:
1. **Dependency**: Add `openpdf` or `itextpdf` to pom.xml.
2. **Service**: `AttendanceService.generatePdfReport(courseId, date)` → returns `byte[]`.
3. **Servlet**: `AttendanceServlet` new `/report` — sets `Content-Type: application/pdf`, `Content-Disposition: attachment; filename="attendance-<course>-<date>.pdf"`.
4. **JSP**: Add button on `attendance-view.jsp` linking to `/attendance/report?courseId=...&date=...`.
5. **PDF generation**: Use `PdfPTable` with columns: Student, Student#, Status, Marked At.

### Challenge 10: "Implement a simple audit log that records every CRUD operation on courses (who, when, what)."
**Approach**:
1. **Model**: `AuditLog` (id, timestamp, username, action, entityType, entityId, details).
2. **Store**: `InMemoryAuditLogStore` (ConcurrentLinkedQueue for thread-safe append).
3. **Aspect**: Create `AuditService` with `log(username, action, entityType, entityId, details)`.
4. **Integration**: In `CourseService.create/update/delete`, call `auditService.log(...)`.
5. **Admin UI**: `AdminServlet` `/audit` → lists recent logs (pagination).
6. **Filter**: Could also use a `ServletRequestListener` for automatic logging, but explicit service calls are clearer.

---

## Part (c): 5–10 Minute Video Script with Timeline

### Video Title: **SkillHub Training Academy Portal — HF2J Assessment Walkthrough**

| Time | Segment | Content & Narration |
|------|---------|---------------------|
| **0:00–0:30** | **Introduction** | "Hi, I'm [Name], student ID [ID]. This is my HF2J Web Component Development I assessment project: SkillHub Training Academy Portal. A Java EE web app built with Servlet 4.0, JSP 2.3, JSTL 1.2 on Tomcat 9, Java 11. No frameworks, no database — pure Java EE." |
| **0:30–1:00** | **Architecture Overview** | Show package diagram. "Layered architecture: Model (POJOs), Store (DAOs), Service (business logic), Servlet (controllers), Filter/Listener (cross-cutting). All wired via ServletContext." |
| **1:00–1:45** | **Landing Page & Login** | Navigate to `http://localhost:8080/skillhub/`. Show index.jsp. Click Login. "Form-based auth with CSRF token. Demo credentials shown." Login as admin. "Session fixation protection: JSESSIONID changes." |
| **1:45–2:30** | **Admin Dashboard** | Show dashboard.jsp. "Real-time session counters from HttpSessionListener. Stats cards for users, trainers, courses, enrolments. Action grid for common tasks." |
| **2:30–3:15** | **Course Management** | Navigate to Courses → List. "Admin CRUD. Create new course: code, title, capacity, trainer assignment." Submit form. "PRG pattern — redirects to list with flash message." |
| **3:15–4:00** | **Trainer Attendance Marking** | Logout, login as trainer1. Dashboard → My Courses → Mark Attendance. "Select course, date. Radio buttons for Present/Late/Absent. Bulk submit. Shows existing records." |
| **4:00–4:30** | **Student Enrolment** | Logout, login as student1. Dashboard → Browse Courses. "Course cards show capacity, trainer. Enrol Now → capacity check. My Enrolments shows active + history." |
| **4:30–5:00** | **Student Attendance View** | My Attendance. "Read-only view per course. Badges for Present/Late/Absent. Only own records visible." |
| **5:00–5:30** | **Security Features** | Show 403 page (try /trainer/dashboard as admin). "Programmatic + declarative security. CSRF token in every form. HttpOnly cookie. URL rewriting fallback." |
| **5:30–6:00** | **Session Monitor & Error Pages** | Login as admin → Session Monitor. "Live counters per role. Configuration details." Navigate to /skillhub/nonexistent → 404 page. |
| **6:00–6:30** | **Code Highlights** | Quick IDE view: ContextLoaderListener (seed data), InMemoryUserStore (ConcurrentHashMap), AuthServlet (session fixation), CsrfFilter, web.xml (full config). |
| **6:30–7:00** | **Conclusion** | "All 7 servlets, 24 JSPs, 3 listeners, 4 filters, 3 roles, custom error pages, session management, security — all requirements met. Thank you." |

### Recording Tips
- **Resolution**: 1920×1080, 30 fps
- **Audio**: Clear narration, minimal background noise
- **Browser**: Chrome/Edge with dev tools open for cookie/network tabs
- **IDE**: IntelliJ IDEA or VS Code for code segments
- **Editing**: Cut silent gaps; add captions for key terms
- **Length**: Target 7 minutes (within 5–10 range)

---

## Quick Reference Card for Viva

| Topic | Key Points to Remember |
|-------|------------------------|
| **Servlet Lifecycle** | init → service (doGet/doPost) → destroy; load-on-startup; single instance, multi-threaded |
| **Forward vs Redirect** | forward: server-side, same request, URL unchanged; redirect: client-side, new request, URL changes, PRG |
| **Scopes** | Request (per request), Session (per user), Application (per app) — know SkillHub examples |
| **Filter Chain** | Logging → CSRF → Auth → Role; order matters; chain.doFilter() continues |
| **Listeners** | ContextLoader (startup), SessionCounter (lifecycle), SessionAttrAudit (security attrs) |
| **Session Mgmt** | Cookies + URL rewriting; HttpOnly, Secure; fixation protection (invalidate + new); timeout |
| **Security** | Declarative (web.xml) + Programmatic (filter/servlet); CSRF synchronizer token; SHA-256+salt; XSS via c:out |
| **Thread Safety** | Stateless servlets; ConcurrentHashMap + atomic ops; AtomicInteger; no synchronized |
| **PRG Pattern** | All doPost → sendRedirect; flash messages in session |
| **Architecture** | Interface-based stores; Service layer; ServletContext for singletons; MVC Model 2 |

---

**End of Viva Preparation Document**

*Good luck! Remember: explain *why* you made each decision, not just *what* you did.*