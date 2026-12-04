# SkillHub Training Academy — Stage 1: Requirements Analysis & Architecture

> **Unit**: HF2J – Web Component Development I (Java Institute for Advanced Technology)  
> **Project**: SkillHub Training Management Portal  
> **Author**: [Student Name]  
> **Date**: 2026-12-04  
> **Status**: Stage 1 — Requirements Analysis & Architecture (Awaiting "next" to proceed to Stage 2)

---

## 1. Requirements Analysis

### 1.1 Stakeholders & User Roles

| Role | Description | Primary Actors |
|------|-------------|----------------|
| **ADMIN** | System administrator with full control over courses, trainers, students, enrolments, and system monitoring. | Academy staff, IT admin |
| **TRAINER** | Teaching staff assigned to courses; can view assigned courses, mark attendance, view attendance records. | Trainers, instructors |
| **STUDENT** | Learners who self-register, browse courses, enrol/unenrol, view own attendance. | Students, trainees |
| **ANONYMOUS** | Unauthenticated visitor; can view public landing page, login, and self-registration page. | Prospective students |

### 1.2 Functional Requirements

| ID | Requirement | Priority | Notes |
|----|-------------|----------|-------|
| FR-01 | **User Registration** — Students can self-register with username, email, password, full name. | Must | Password hashed (SHA-256 + salt) |
| FR-02 | **Login / Logout** — Form-based authentication with session fixation protection. | Must | PRG pattern, CSRF token |
| FR-03 | **Role-Based Access Control** — Three roles (ADMIN, TRAINER, STUDENT) enforced by filter + declarative security. | Must | URL-pattern and programmatic checks |
| FR-04 | **Course Management (Admin)** — CRUD for courses (code, title, description, capacity, assigned trainer). | Must | In-memory store |
| FR-05 | **Trainer Management (Admin)** — CRUD for trainers (ID, name, email, specialisation). | Must | |
| FR-06 | **Student Management (Admin)** — View all students, activate/deactivate, reset passwords. | Must | |
| FR-07 | **Enrolment (Student)** — Browse available courses, enrol if capacity allows, unenrol. | Must | Capacity check, wait-list not required |
| FR-08 | **Attendance Marking (Trainer)** — Mark attendance (Present/Absent/Late) for enrolled students per session. | Must | Date + course + student |
| FR-09 | **Attendance Viewing** — Students view own attendance; trainers view for their courses; admins view all. | Must | |
| FR-10 | **Active Session Monitoring (Admin)** — Real-time count of active HttpSessions per role. | Must | HttpSessionListener |
| FR-11 | **Seed Data Loading** — ServletContextListener populates sample courses, trainers, students on startup. | Must | |
| FR-12 | **Custom Error Pages** — 404, 500, 403 with friendly messages. | Must | |
| FR-13 | **Session Timeout & URL Rewriting** — Configurable timeout; demonstrate URL rewriting fallback. | Must | web.xml session-config + encodeURL |

### 1.3 Non-Functional Requirements

| ID | Requirement | Target / Measure |
|----|-------------|------------------|
| NFR-01 | **Thread Safety** — All shared in-memory stores use `ConcurrentHashMap` / `CopyOnWriteArrayList`; DAO methods are atomic. | Zero race conditions under concurrent load |
| NFR-02 | **Performance** — Page load < 500 ms on localhost; in-memory ops < 5 ms. | Measured via browser dev-tools |
| NFR-03 | **Security** — No SQL injection (no DB), XSS prevented via `c:out`, CSRF tokens on all POST forms, passwords hashed, HttpOnly/Secure cookies. | OWASP Top 10 mitigated |
| NFR-04 | **Maintainability** — Layered architecture (model/store/service/servlet/filter/listener/util); no scriptlets; Javadoc on every class. | Code review checklist |
| NFR-05 | **Portability** — WAR deploys on any Servlet 4.0 container (Tomcat 9, Jetty 9, WildFly 18+). | No container-specific APIs |
| NFR-06 | **Accessibility** — Semantic HTML5, WCAG 2.1 AA contrast, keyboard-navigable forms. | axe-core scan |
| NFR-07 | **Responsive UI** — Single CSS file, mobile-first, works at 320 px – 1920 px. | Chrome device toolbar |

### 1.4 Assumptions & Constraints

| # | Assumption / Constraint | Rationale / Impact |
|---|-------------------------|-------------------|
| A-01 | **No database** — All data in `ServletContext` attributes (in-memory). | Data lost on restart; seed data reloads. Acceptable for assessment. |
| A-02 | **No frameworks** — Pure Servlet/JSP/JSTL. | More boilerplate; demonstrates core competency. |
| A-03 | **SHA-256 + salt for passwords** — Not bcrypt/Argon2 (no external deps). | Explain in viva: "Real system uses bcrypt; here we show hashing concept with zero deps." |
| A-04 | **Single JVM** — No clustering, no session replication. | `HttpSessionListener` counts local sessions only. |
| A-05 | **Tomcat 9 / Servlet 4.0** — `javax.servlet` namespace, not `jakarta`. | Maven coordinates fixed accordingly. |
| A-06 | **Java 11** — Language level 11 (no records, no pattern matching). | POJOs with getters/setters. |
| A-07 | **No file uploads** — Profile pictures, documents out of scope. | Keeps WAR simple. |
| A-08 | **No email/notification** — Password reset via admin only. | Scope containment. |
| A-09 | **CSRF token stored in session** — One token per session, validated on POST. | Simpler than per-form tokens; acceptable for demo. |
| A-10 | **Admin user seeded** — Default `admin` / `Admin@123` (hashed). | Allows first login. |

---

## 2. Application Architecture

### 2.1 High-Level Layered Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                       │
│  JSP Views (10+)  ◄── RequestDispatcher.forward() ──► Servlets  │
│         │                              │                        │
│         │         RequestDispatcher.include()                   │
│         └──────► Shared Fragments (header.jsp, footer.jsp)     │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        CONTROLLER LAYER                         │
│  Servlets (7+)  ──►  Service Layer  ──►  Store/DAO Layer       │
│  • AuthServlet         • CourseService        • CourseStore     │
│  • CourseServlet       • TrainerService       • TrainerStore    │
│  • EnrolmentServlet    • StudentService       • StudentStore    │
│  • AttendanceServlet   • AttendanceService    • AttendanceStore │
│  • AdminServlet        • UserService          • UserStore       │
│  • TrainerServlet                                              │
│  • StudentServlet                                              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                         MODEL LAYER                             │
│  POJOs: User, Course, Trainer, Student, Enrolment, Attendance  │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     CROSS-CUTTING CONCERNS                      │
│  Filters: AuthenticationFilter, RoleAuthorisationFilter,       │
│           LoggingFilter, CsrfFilter                            │
│  Listeners: ContextLoaderListener, SessionCounterListener,     │
│             SessionAttributeAuditListener                      │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    SERVLET CONTEXT (APPLICATION SCOPE)          │
│  • In-memory stores (ConcurrentHashMap)                        │
│  • Seed data                                                   │
│  • Init parameters (web.xml)                                   │
│  • Active session counts (by role)                             │
└─────────────────────────────────────────────────────────────────┘
```

### 2.2 Package Structure

```
com.skillhub
├── model           # POJOs (User, Course, Trainer, Student, Enrolment, Attendance, Role)
├── store           # In-memory DAO abstractions (XxxStore interfaces + InMemoryXxxStore impls)
├── service         # Business logic (XxxService classes)
├── servlet         # Controller servlets (Auth, Course, Enrolment, Attendance, Admin, Trainer, Student)
├── filter          # AuthenticationFilter, RoleAuthorisationFilter, LoggingFilter, CsrfFilter
├── listener        # ContextLoaderListener, SessionCounterListener, SessionAttributeAuditListener
├── util            # PasswordUtil, CsrfUtil, ValidationUtil, Constants
└── tag             # (Optional) Custom tag for active-session badge
```

### 2.3 Data Model (ER Overview)

```
User (abstract)
  │
  ├─ Student (extends User)           1 ─────* Enrolment *───── 1 Course
  │       │                                       │
  │       │                                       │
  │       └───────────────────────────────────────┘
  │                     1
  │
  ├─ Trainer (extends User)           1 ─────* Course (assignedTrainerId)
  │
  └─ Admin (extends User)             (no extra relations)

Enrolment
  │
  └─ * Attendance (enrolmentId + sessionDate)  *───── 1 Course
```

**Key Fields**:
- `User`: id (UUID), username (unique), passwordHash, salt, fullName, email, role, active, createdAt
- `Course`: code (unique), title, description, capacity, trainerId (FK), active
- `Trainer`: id, userId (FK), specialisation
- `Student`: id, userId (FK), studentNumber (unique)
- `Enrolment`: id, studentId, courseId, enrolledAt, status (ACTIVE/DROPPED)
- `Attendance`: id, enrolmentId, sessionDate, status (PRESENT/ABSENT/LATE), markedBy, markedAt

---

## 3. Complete WAR Directory Tree

```
SkillHub/
├── pom.xml
├── src/
│   └── main/
│       ├── java/
│       │   └── com/
│       │       └── skillhub/
│       │           ├── model/
│       │           │   ├── Role.java
│       │           │   ├── User.java
│       │           │   ├── Course.java
│       │           │   ├── Trainer.java
│       │           │   ├── Student.java
│       │           │   ├── Enrolment.java
│       │           │   └── Attendance.java
│       │           ├── store/
│       │           │   ├── CourseStore.java
│       │           │   ├── TrainerStore.java
│       │           │   ├── StudentStore.java
│       │           │   ├── UserStore.java
│       │           │   ├── EnrolmentStore.java
│       │           │   ├── AttendanceStore.java
│       │           │   └── impl/
│       │           │       ├── InMemoryCourseStore.java
│       │           │       ├── InMemoryTrainerStore.java
│       │           │       ├── InMemoryStudentStore.java
│       │           │       ├── InMemoryUserStore.java
│       │           │       ├── InMemoryEnrolmentStore.java
│       │           │       └── InMemoryAttendanceStore.java
│       │           ├── service/
│       │           │   ├── CourseService.java
│       │           │   ├── TrainerService.java
│       │           │   ├── StudentService.java
│       │           │   ├── UserService.java
│       │           │   ├── EnrolmentService.java
│       │           │   └── AttendanceService.java
│       │           ├── servlet/
│       │           │   ├── AuthServlet.java
│       │           │   ├── CourseServlet.java
│       │           │   ├── EnrolmentServlet.java
│       │           │   ├── AttendanceServlet.java
│       │           │   ├── AdminServlet.java
│       │           │   ├── TrainerServlet.java
│       │           │   └── StudentServlet.java
│       │           ├── filter/
│       │           │   ├── AuthenticationFilter.java
│       │           │   ├── RoleAuthorisationFilter.java
│       │           │   ├── LoggingFilter.java
│       │           │   └── CsrfFilter.java
│       │           ├── listener/
│       │           │   ├── ContextLoaderListener.java
│       │           │   ├── SessionCounterListener.java
│       │           │   └── SessionAttributeAuditListener.java
│       │           └── util/
│       │               ├── PasswordUtil.java
│       │               ├── CsrfUtil.java
│       │               ├── ValidationUtil.java
│       │               └── Constants.java
│       ├── webapp/
│       │   ├── WEB-INF/
│       │   │   ├── web.xml
│       │   │   ├── jsp/
│       │   │   │   ├── common/
│       │   │   │   │   ├── header.jsp
│       │   │   │   │   ├── footer.jsp
│       │   │   │   │   └── navigation.jsp
│       │   │   │   ├── auth/
│       │   │   │   │   ├── login.jsp
│       │   │   │   │   └── register.jsp
│       │   │   │   ├── admin/
│       │   │   │   │   ├── dashboard.jsp
│       │   │   │   │   ├── course-list.jsp
│       │   │   │   │   ├── course-form.jsp
│       │   │   │   │   ├── trainer-list.jsp
│       │   │   │   │   ├── trainer-form.jsp
│       │   │   │   │   ├── student-list.jsp
│       │   │   │   │   ├── enrolment-list.jsp
│       │   │   │   │   └── session-monitor.jsp
│       │   │   │   ├── trainer/
│       │   │   │   │   ├── dashboard.jsp
│       │   │   │   │   ├── course-list.jsp
│       │   │   │   │   ├── attendance-mark.jsp
│       │   │   │   │   └── attendance-view.jsp
│       │   │   │   ├── student/
│       │   │   │   │   ├── dashboard.jsp
│       │   │   │   │   ├── course-catalog.jsp
│       │   │   │   │   ├── my-enrolments.jsp
│       │   │   │   │   └── my-attendance.jsp
│       │   │   │   └── error/
│       │   │   │       ├── 403.jsp
│       │   │   │       ├── 404.jsp
│       │   │   │       └── 500.jsp
│       │   │   └── tags/              # (optional custom tag files)
│       │   ├── css/
│       │   │   └── style.css
│       │   ├── js/
│       │   │   └── app.js            # Minimal: confirm delete, CSRF auto-append
│       │   ├── index.jsp             # Landing page (public)
│       │   └── favicon.ico
│       └── resources/
│           └── log4j2.xml            # (optional, for logging)
└── target/                           # Build output (WAR)
```

### 3.1 Servlet Mapping Summary (for web.xml)

| Servlet | URL Pattern(s) | Purpose |
|---------|----------------|---------|
| `AuthServlet` | `/auth/*` | Login, logout, register |
| `CourseServlet` | `/courses/*` | Course CRUD (admin), list (all roles) |
| `EnrolmentServlet` | `/enrolments/*` | Enrol/unenrol (student), view (admin/trainer) |
| `AttendanceServlet` | `/attendance/*` | Mark/view attendance |
| `AdminServlet` | `/admin/*` | Admin dashboard, user management, session monitor |
| `TrainerServlet` | `/trainer/*` | Trainer dashboard, assigned courses |
| `StudentServlet` | `/student/*` | Student dashboard, catalog, profile |

### 3.2 Filter Mapping Order (critical)

1. `LoggingFilter` → `/*` (first, logs every request)
2. `CsrfFilter` → `/*` (validates POST CSRF tokens)
3. `AuthenticationFilter` → `/*` (redirects unauthenticated to login)
4. `RoleAuthorisationFilter` → `/admin/*, /trainer/*, /student/*` (role checks)

### 3.3 Listener Registration Order

1. `ContextLoaderListener` (ServletContextListener) — loads seed data first
2. `SessionCounterListener` (HttpSessionListener) — tracks active sessions
3. `SessionAttributeAuditListener` (HttpSessionAttributeListener) — audits sensitive attr changes

---

## 4. Viva Notes — Stage 1

| # | Concept / Design Choice | Plain-Language Explanation |
|---|-------------------------|----------------------------|
| 1 | **Why layered packages (model/store/service/servlet)?** | Separation of concerns: POJOs know nothing about HTTP; stores know nothing about business rules; servlets only translate HTTP → service calls → JSP. Makes code testable and maintainable. |
| 2 | **Why `ConcurrentHashMap` + `CopyOnWriteArrayList` for stores?** | Servlets are multi-threaded; multiple requests hit the same store concurrently. These collections guarantee thread-safe reads/writes without manual `synchronized` blocks. |
| 3 | **Why seed data in `ServletContextListener.contextInitialized()`?** | Runs once at deployment, before any request. Guarantees stores are populated and available in application scope (`ServletContext`) for all servlets. |
| 4 | **Why three roles (ADMIN, TRAINER, STUDENT) instead of two?** | Real training academies have distinct permissions: admins manage system, trainers teach, students learn. Demonstrates declarative + programmatic RBAC. |
| 5 | **Why SHA-256 + salt instead of bcrypt?** | Assessment constraint: zero external dependencies. SHA-256 shows understanding of hashing + salt (prevents rainbow tables). In viva: "Production would use bcrypt/Argon2 via Spring Security or similar." |

---

> **Next Step**: Say **"next"** to proceed to **Stage 2** — `pom.xml`, complete `web.xml` with explanations, and all listeners & filters.