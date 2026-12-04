# SkillHub Training Academy – Training Management Portal
HF2J Web Component Development I – Java EE (Servlet 4.0 / JSP 2.3 / JSTL 1.2) WAR project.
**No database is used.** All data lives in a thread-safe in-memory `DataStore`
(`ConcurrentHashMap`, `CopyOnWriteArrayList`, `AtomicInteger`) stored in the `ServletContext`.

## 1. Build & deploy
Requirements: JDK 8+, Apache Tomcat 9.x (or Payara 5 / GlassFish 5 / WildFly – any Servlet 4.0 container).

**Option A – Maven:** `mvn clean package` → `target/skillhub.war`
**Option B – no Maven:** `./build.sh` (uses `javac` + `jar`; edit the jar paths if not on Debian/Ubuntu) → `build/skillhub.war`
**Option C – prebuilt:** `dist/skillhub.war`

Copy the WAR to `<TOMCAT>/webapps/` (or deploy via the Tomcat Manager / Payara admin console) and open
`http://localhost:8080/skillhub/`.
> Tomcat 10+ / Jakarta EE 9+ uses the `jakarta.*` namespace and will NOT run this `javax.*` project – use Tomcat 9.

IDE (NetBeans / Eclipse / IntelliJ): import as an existing Maven project, add the server runtime, run on server.

## 2. Seeded demo accounts (reset on every restart)
| Role    | Username   | Password     | Notes |
|---------|-----------|--------------|-------|
| ADMIN   | `admin`    | `admin123`   | Everything: students, programmes, trainer assignment, attendance |
| TRAINER | `trainer1` | `trainer123` | Dr. Amelia Hart (T001) – Java Web Development (C101) |
| TRAINER | `trainer2` | `trainer123` | Daniel Okoye (T002) – Python for Data Analytics (C102) |
| TRAINER | `trainer3` | `trainer123` | Priya Nair (T003) – C105, C106 |
| TRAINER | `trainer4` | `trainer123` | Marcus Chen (T004) – C103, C104 |
| STUDENT | `student1` | `student123` | Liam Walker (S001) – enrolled C101, C102 |
| STUDENT | `student2` | `student123` | Sofia Mendes (S002) – enrolled C101, C105 |
| STUDENT | `student3` | `student123` | Noah Fischer (S003) – enrolled C102, C106 |

New students can self-register at `/register` (public). Passwords are stored as salted SHA-256 hashes.

## 3. URLs
| URL | Servlet | Access |
|-----|---------|--------|
| `/` | `index.jsp` | public |
| `/login` , `/logout` | LoginServlet, LogoutServlet | public |
| `/register` | StudentRegistrationServlet | public |
| `/dashboard` | DashboardServlet | any logged-in role |
| `/dashboard?fragment=stats` | DashboardServlet → **include** | any logged-in role |
| `/courses` | CourseServlet | read: all; POST enrol/withdraw: STUDENT; POST add: ADMIN |
| `/students` | StudentRegistrationServlet | ADMIN (all, create, edit) · TRAINER (own students, read) · STUDENT (own profile) |
| `/trainers` | TrainerServlet | read: all; POST: ADMIN |
| `/attendance` | AttendanceServlet | ADMIN/TRAINER mark & view (trainer: own programmes only) · STUDENT read own |
| `/error-handler` | ErrorServlet | target of `<error-page>` mappings |

## 4. Requirement → implementation map
| Requirement | Where |
|-------------|-------|
| **Servlets (8)** | `LoginServlet, LogoutServlet, DashboardServlet, CourseServlet, StudentRegistrationServlet, TrainerServlet, AttendanceServlet, ErrorServlet` (+ `BaseServlet` helper) – all declared/mapped in `web.xml` |
| **JSP pages (9 + 3 fragments)** | `index.jsp`, `login.jsp`, `dashboard.jsp`, `courses.jsp`, `register-student.jsp`, `trainers.jsp`, `attendance.jsp`, `access-denied.jsp`, `error.jsp`; fragments `header.jsp`, `footer.jsp`, `stats-banner.jsp`. JSTL/EL only – zero scriptlets. Views live under `WEB-INF/views` so they can only be reached through a servlet |
| **ServletContext (application scope)** | `AppContextListener` stores `store` (DataStore), `academyName`, `academyTagline`, `currency`, `startedAt`, `activeSessions`, `totalLogins` (read from `<context-param>`s). JSPs read them via `${applicationScope.*}` (e.g. `index.jsp` lists `applicationScope.store.courses`); servlets use `getServletContext().getAttribute("store")` |
| **RequestDispatcher.forward** | `BaseServlet.forward()` used by every servlet; `AuthorisationFilter.deny()` and `ErrorServlet` forward to `access-denied.jsp` / `error.jsp` |
| **RequestDispatcher.include** | `DashboardServlet` – `/dashboard?fragment=stats` includes `fragments/stats-banner.jsp` via `rd.include(req, resp)`; every JSP also pulls in `header.jsp` / `footer.jsp` with `<jsp:include>` (which is a RequestDispatcher include) |
| **Filters** | `EncodingFilter` (`/*`), `AuthenticationFilter` (login required on protected routes + no-cache headers), `AuthorisationFilter` (role rules per route for POST + CSRF token check) – mapped in `web.xml` in that order |
| **Listeners** | `AppContextListener` (`ServletContextListener`: builds & seeds the store, publishes application attributes) and `SessionCounterListener` (`HttpSessionListener`: live session counter) |
| **Session management** | `LoginServlet` invalidates any old session (anti session-fixation), creates a new one with `user`, `role`, `loginTime`, `csrfToken`; `LogoutServlet` invalidates it; timeout = 20 min in `web.xml` `<session-config>` (HttpOnly cookie, cookie-only tracking); one-shot "flash" messages use session → request hand-off |
| **Security** | Authentication filter, role-based authorisation filter, ownership checks in servlets (trainer → own programme, student → own profile), CSRF token on every POST, hashed passwords, input validation, `c:out` escaping against XSS, `no-store` cache headers |
| **web.xml** | servlets, mappings, filters + mappings, listeners, context-params, session-config, welcome-file-list, error-pages (400, 403, 404, 500, `Throwable`) |
| **WAR build** | `pom.xml` (packaging `war`), `build.sh`, prebuilt `dist/skillhub.war` |

## 5. Quick verification script (video demo / viva)
1. **Public**: open `/` → programme list comes from application scope. Footer shows *Active sessions* (HttpSessionListener).
2. **Filter – authentication**: while logged out open `/dashboard` → redirected to `/login?msg=login_required`.
3. **Login failure**: wrong password → 401 + error message (forward). **Login success** (`admin/admin123`) → redirect to dashboard, stats banner.
4. **Include**: open `/dashboard?fragment=stats` → only the stats fragment is returned (RequestDispatcher.include).
5. **Student** (`student3/student123`): *Programmes* → Enrol in *Java Web Development* (capacity 3 → it becomes full for others); try again → "already enrolled"; *Attendance* shows read-only records; `/trainers` is read-only.
6. **Authorisation filter**: as a student, submit a forged POST to `/trainers` or `/attendance` (or open `/attendance?courseId=C103` as `trainer1`) → **403 Access denied** page.
7. **Trainer** (`trainer1/trainer123`): *Attendance* → roster for C101 → mark Present/Late/Absent → saved, shown in history.
8. **Admin**: *Programmes* → add programme; *Trainers* → assign trainer / add trainer; *Students* → register a student.
9. **Self registration**: log out → *Register* → validation errors (400) then success → sign in with the new account.
10. **Logout**: Sign out → session invalidated; Back button / old cookie → redirected to login. Active-session counter drops.
11. **Error pages**: open `/skillhub/nothing` → custom 404 (`error.jsp` through `/error-handler`).
12. **Session timeout**: `web.xml` → `<session-timeout>20</session-timeout>` (set to 1 to demonstrate quickly).

Note: anonymous visitors to JSP pages also get a session (JSP default), so *Active sessions* counts visitors as well as logged-in users.
Data is in memory only: restarting or re-deploying the WAR resets everything to the seed data.
