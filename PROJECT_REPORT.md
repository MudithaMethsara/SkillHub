# SkillHub Training Academy
## Training Management Portal

**Project Report for HF2J - Web Component Development I**  
**Java Institute for Advanced Technology**

---

**Student Name:** RedWolf  
**Student ID:** [NOT FOUND]  
**Batch:** [NOT FOUND]  
**Date:** December 2026  
**Supervisor:** [NOT FOUND]

---

# Table of Contents

1. [Introduction](#1-introduction)
2. [Users and Requirements](#2-users-and-requirements)
3. [Assumptions and Constraints](#3-assumptions-and-constraints)
4. [Application Planning](#4-application-planning)
5. [Architecture](#5-architecture)
6. [Directory Structure](#6-directory-structure)
7. [Servlets](#7-servlets)
8. [JSP Pages](#8-jsp-pages)
9. [Web Container Features](#9-web-container-features)
10. [Session Management](#10-session-management)
11. [Security](#11-security)
12. [Deployment and Testing](#12-deployment-and-testing)
13. [Conclusion](#13-conclusion)

---

# 1. Introduction

## 1.1 Purpose

This project is a training management portal for SkillHub Training Academy. It lets students register, log in, browse courses, enrol in courses, and view their enrolled courses. Trainers can mark attendance for students. Administrators can view system statistics like total users, total courses, and active sessions.

## 1.2 Scope

The application covers:
- User authentication (login, logout, registration)
- Role-based dashboards for admin, trainer, and student
- Course listing and enrolment
- Attendance marking
- Session tracking

## 1.3 Technologies Used

| Technology | Version |
|------------|---------|
| Tomcat | 10.1+ (requires Jakarta EE 9+) |
| JDK | 17+ (project built with source/target 1.8) |
| Servlet API | Jakarta Servlet 5.0 (jakarta.servlet namespace) |
| JSP API | Jakarta JSP 3.0 |
| JSTL | Jakarta JSTL 1.2 (jakarta.servlet.jsp.jstl-api-1.2.7.jar) |
| Build Tool | Apache Ant (NetBeans generated) |
| Database | None (in-memory only) |

---

# 2. Users and Requirements

## 2.1 User Roles

| Role | Username | Password | Capabilities |
|------|----------|----------|--------------|
| Admin | admin | admin123 | View system overview (users, courses, active sessions), access courses page, access attendance page, logout |
| Trainer | trainer1 | train123 | View assigned courses, mark attendance (select course, student, PRESENT/ABSENT), access courses page, logout |
| Student | student1 | stud123 | View enrolled courses, browse all courses, enrol in courses, logout |

## 2.2 Functional Requirements

1. **User Login** - Validate username and password against in-memory DataStore
2. **Student Registration** - New students register with username, password, full name
3. **Role-Based Dashboards** - Different JSP for each role after login
4. **Course Browsing** - All users see course list with trainer name and description
5. **Course Enrolment** - Students enrol in courses via POST to /courses
6. **Attendance Marking** - Trainers and admins mark attendance (student, course, PRESENT/ABSENT)
7. **Session Management** - HttpSession created on login, 30-minute timeout, invalidated on logout
8. **Active Session Tracking** - HttpSessionListener tracks active sessions in ServletContext
9. **Authorization** - Filter blocks unauthenticated access; role checks in filter and servlets
10. **Logout** - Invalidates session, sets no-cache headers, redirects to login
11. **Error Handling** - Custom error page for 404, 500, and exceptions

---

# 3. Assumptions and Constraints

## 3.1 Assumptions

- All data stored in-memory using ArrayLists in DataStore class
- Passwords stored in plain text (no hashing)
- Data is lost on application restart or redeploy
- Single instance deployment (no clustering)
- Demo users seeded at startup: admin, trainer1, student1
- Maximum 30-minute session inactivity timeout
- Tomcat 10.1+ required for jakarta.* namespace

## 3.2 Constraints

- No database, no JDBC - only in-memory structures (ArrayList, List)
- Java EE / Jakarta EE scopes only: application (ServletContext), session (HttpSession), request (HttpServletRequest)
- No Spring, no JSF, no external frameworks beyond Servlet/JSP/JSTL
- NetBeans Ant build (build.xml + nbproject/build-impl.xml)
- WAR deployment only

---

# 4. Application Planning

## 4.1 Purpose

A training management portal for SkillHub Training Academy where students can register, enrol in courses, and track their learning; trainers can manage course attendance; administrators can monitor system statistics.

## 4.2 Scope

- Student self-registration and course enrolment
- Trainer attendance marking for courses
- Admin system overview dashboard
- Role-based access control
- Session tracking and management

## 4.3 Objectives

1. Demonstrate Servlet and JSP technology
2. Implement authentication and authorization
3. Use all three attribute scopes (request, session, application)
4. Apply RequestDispatcher forward and include
5. Configure web.xml with servlets, filters, listeners, security constraints
6. Build deployable WAR file

---

# 5. Architecture

## 5.1 Request Flow

```
Browser → AuthFilter (filter.AuthFilter) → Servlet (controller.*) → RequestDispatcher → JSP (web/ or web/WEB-INF/)
```

## 5.2 Component Details

**Filter:**
- `filter.AuthFilter` - Checks session for loggedInUser, redirects to login if absent; enforces role-based access for /admin/*, /trainer/*, /student/* paths

**Servlets (Controllers):**
- `controller.LoginServlet` (/login) - Handles login POST, validates credentials, creates session
- `controller.LogoutServlet` (/logout) - Invalidates session, sets no-cache headers
- `controller.DashboardServlet` (/dashboard) - Routes to role-specific dashboard JSP
- `controller.CourseServlet` (/courses) - GET: lists courses; POST: enrols student
- `controller.AttendanceServlet` (/attendance) - GET: shows attendance form; POST: records attendance
- `controller.RegisterServlet` (/register) - GET: shows registration form; POST: creates student account

**JSPs (Views):**
- Public: `web/index.jsp`, `web/login.jsp`, `web/register.jsp`, `web/error.jsp`
- Protected (under WEB-INF): `adminDashboard.jsp`, `trainerDashboard.jsp`, `studentDashboard.jsp`, `courses.jsp`, `attendance.jsp`

## 5.3 Model Classes

| Class | Fields |
|-------|--------|
| `model.User` | id (int), username (String), password (String), fullName (String), role (String) |
| `model.Course` | id (int), name (String), description (String), trainerName (String) |
| `model.Enrollment` | studentId (int), courseId (int), enrolledOn (Date) |
| `model.Attendance` | studentId (int), courseId (int), status (String), markedOn (Date) |

## 5.4 Data Storage

| Data | Structure | Scope | Initialized By |
|------|-----------|-------|----------------|
| Users | `List<User>` | Application (ServletContext attribute "dataStore") | AppInitListener.contextInitialized() |
| Courses | `List<Course>` | Application (inside DataStore) | AppInitListener.contextInitialized() |
| Enrollments | `List<Enrollment>` | Application (inside DataStore) | AppInitListener.contextInitialized() |
| Attendance Records | `List<Attendance>` | Application (inside DataStore) | AppInitListener.contextInitialized() |
| Active Session Count | `Integer` | Application (ServletContext attribute "activeSessionCount") | SessionTrackerListener |
| Logged-in User | `User` object | Session (HttpSession attribute "loggedInUser") | LoginServlet.doPost() |

---

# 6. Directory Structure

## 6.1 Source Tree

```
SkillHub/
├── src/
│   └── java/
│       ├── controller/
│       │   ├── LoginServlet.java
│       │   ├── LogoutServlet.java
│       │   ├── DashboardServlet.java
│       │   ├── CourseServlet.java
│       │   ├── AttendanceServlet.java
│       │   └── RegisterServlet.java
│       ├── filter/
│       │   └── AuthFilter.java
│       ├── listener/
│       │   ├── AppInitListener.java
│       │   └── SessionTrackerListener.java
│       └── model/
│           ├── User.java
│           ├── Course.java
│           ├── Enrollment.java
│           ├── Attendance.java
│           └── DataStore.java
├── web/
│   ├── index.jsp
│   ├── login.jsp
│   ├── register.jsp
│   ├── error.jsp
│   ├── css/
│   │   └── theme.css
│   └── WEB-INF/
│       ├── web.xml
│       ├── glassfish-web.xml
│       ├── lib/
│       │   └── jakarta.servlet.jsp.jstl-api-1.2.7.jar
│       ├── adminDashboard.jsp
│       ├── trainerDashboard.jsp
│       ├── studentDashboard.jsp
│       ├── courses.jsp
│       └── attendance.jsp
├── build.xml
├── nbproject/
│   ├── build-impl.xml
│   ├── project.properties
│   └── project.xml
├── dist/
│   └── SkillHub.war
```

## 6.2 WAR Contents (dist/SkillHub.war)

```
SkillHub.war
├── META-INF/
│   └── MANIFEST.MF
├── WEB-INF/
│   ├── web.xml
│   ├── glassfish-web.xml
│   ├── lib/
│   │   └── jakarta.servlet.jsp.jstl-api-1.2.7.jar
│   ├── classes/
│   │   ├── controller/
│   │   ├── filter/
│   │   ├── listener/
│   │   └── model/
│   ├── adminDashboard.jsp
│   ├── trainerDashboard.jsp
│   ├── studentDashboard.jsp
│   ├── courses.jsp
│   └── attendance.jsp
├── index.jsp
├── login.jsp
├── register.jsp
├── error.jsp
└── css/
    └── theme.css
```

---

# 7. Servlets

| Servlet Class | URL Pattern | HTTP Methods | Purpose | Forwards To |
|---------------|-------------|--------------|---------|-------------|
| `controller.LoginServlet` | /login | GET, POST | GET: redirect to login.jsp; POST: validate credentials, create session, redirect to /dashboard | GET: redirect to login.jsp; POST: forward to login.jsp on error |
| `controller.LogoutServlet` | /logout | GET | Invalidate session, set no-cache headers, redirect to login.jsp | Redirect to login.jsp?msg=loggedout |
| `controller.DashboardServlet` | /dashboard | GET | Check session, route to role-specific dashboard | /WEB-INF/adminDashboard.jsp (ADMIN), /WEB-INF/trainerDashboard.jsp (TRAINER), /WEB-INF/studentDashboard.jsp (STUDENT) |
| `controller.CourseServlet` | /courses | GET, POST | GET: list all courses; POST: enrol student in course | /WEB-INF/courses.jsp (forward on GET, include on POST) |
| `controller.AttendanceServlet` | /attendance | GET, POST | GET: show attendance form; POST: record attendance | /WEB-INF/attendance.jsp (forward) |
| `controller.RegisterServlet` | /register | GET, POST | GET: forward to register.jsp; POST: create student account | register.jsp (forward) |

## 7.1 Input Validation in Servlets

- **LoginServlet**: Null/empty check on username/password; trim username
- **RegisterServlet**: All fields required; username ≥3 chars; password ≥4 chars; duplicate username check
- **CourseServlet**: courseId required, numeric, course exists; role must be STUDENT
- **AttendanceServlet**: All fields required, numeric IDs, valid student/course, status=PRESENT/ABSENT; role != STUDENT

---

# 8. JSP Pages

| JSP File | Location | Purpose | Loaded By Servlet | JSTL/EL Used |
|----------|----------|---------|-------------------|--------------|
| index.jsp | web/ | Landing page with links to login/register | Direct access | Yes (static content) |
| login.jsp | web/ | Login form with error/success messages | LoginServlet (forward on error) | Yes: c:if, c:out, \${requestScope.errorMessage}, \${param.error}, \${param.msg} |
| register.jsp | web/ | Student registration form | RegisterServlet (forward) | Yes: c:if, c:out, \${requestScope.errorMessage}, \${requestScope.successMessage} |
| error.jsp | web/ | Custom error page (404, 500, Exception) | Container (web.xml error-page) | Yes: c:choose, c:when, c:otherwise, c:out, \${exception}, \${requestScope['javax.servlet.error.message']} |
| adminDashboard.jsp | web/WEB-INF/ | Admin dashboard with stats | DashboardServlet (forward) | Yes: c:out, \${sessionScope.loggedInUser.fullName}, \${requestScope.totalUsers}, \${requestScope.totalCourses}, \${requestScope.activeSessions} |
| trainerDashboard.jsp | web/WEB-INF/ | Trainer dashboard with course list | DashboardServlet (forward) | Yes: c:forEach, c:out, \${sessionScope.loggedInUser.fullName}, \${requestScope.courses}, \${c.id}, \${c.name}, \${c.description} |
| studentDashboard.jsp | web/WEB-INF/ | Student dashboard with enrolled courses | DashboardServlet (forward) | Yes: c:choose, c:when, c:otherwise, c:forEach, c:out, \${sessionScope.loggedInUser.fullName}, \${requestScope.myCourses}, \${c.name}, \${c.description}, \${c.trainerName} |
| courses.jsp | web/WEB-INF/ | Course listing with enrol button for students | CourseServlet (forward GET, include POST) | Yes: c:if, c:forEach, c:out, \${requestScope.allCourses}, \${requestScope.successMessage}, \${sessionScope.loggedInUser.role}, \${c.id}, \${c.name}, \${c.description}, \${c.trainerName} |
| attendance.jsp | web/WEB-INF/ | Attendance marking form (trainers/admins only) | AttendanceServlet (forward) | Yes: c:if, c:forEach, c:out, \${sessionScope.loggedInUser.role}, \${requestScope.courses}, \${requestScope.students}, \${requestScope.successMessage}, \${requestScope.errorMessage}, \${c.id}, \${c.name}, \${s.id}, \${s.fullName}, \${s.role} |

---

# 9. Web Container Features

## 9.1 ServletContext

**Context Parameters (web.xml lines 9-16):**
- `appName` = "SkillHub Training Academy"
- `appVersion` = "1.0"

**Application Attributes:**
| Attribute | Type | Set By |
|-----------|------|--------|
| dataStore | DataStore | AppInitListener.contextInitialized() line 15 |
| activeSessionCount | Integer | AppInitListener (init 0), SessionTrackerListener (increment/decrement) |

## 9.2 RequestDispatcher Usage

| Servlet | Method | Type | Target |
|---------|--------|------|--------|
| LoginServlet | doPost | forward | /login.jsp (on error) |
| DashboardServlet | doGet | forward | /WEB-INF/adminDashboard.jsp, /WEB-INF/trainerDashboard.jsp, /WEB-INF/studentDashboard.jsp |
| CourseServlet | doGet | forward | /WEB-INF/courses.jsp |
| CourseServlet | doPost | include | /WEB-INF/courses.jsp |
| AttendanceServlet | doGet | forward | /WEB-INF/attendance.jsp |
| AttendanceServlet | doPost | forward | /WEB-INF/attendance.jsp |
| RegisterServlet | doGet | forward | /register.jsp |
| RegisterServlet | doPost | forward | /register.jsp |

**Note:** Both forward() and include() are used. CourseServlet.doPost() uses include() to show success message on the same page.

## 9.3 Listeners

| Listener Class | Interface | Event Handled | Action |
|----------------|-----------|---------------|--------|
| `listener.AppInitListener` | ServletContextListener | contextInitialized | Creates DataStore, seeds demo data, stores in ServletContext as "dataStore", initializes "activeSessionCount"=0 |
| `listener.AppInitListener` | ServletContextListener | contextDestroyed | Logs shutdown message |
| `listener.SessionTrackerListener` | HttpSessionListener | sessionCreated | Increments activeSessionCount in ServletContext, logs session ID |
| `listener.SessionTrackerListener` | HttpSessionListener | sessionDestroyed | Decrements activeSessionCount in ServletContext, logs session ID |

## 9.4 Filter

**AuthFilter** (filter.AuthFilter)

**URL Patterns (web.xml filter-mapping):**
- /dashboard
- /courses
- /attendance
- /admin/*
- /trainer/*
- /student/*

**Dispatcher Types:** REQUEST, FORWARD, INCLUDE

**Checks Performed:**
1. Authentication: Session must have loggedInUser attribute, else redirect to login.jsp?error=session
2. Authorization:
   - Path starts with /admin → role must be ADMIN
   - Path starts with /trainer → role must be TRAINER or ADMIN
   - Path starts with /student → role must be STUDENT, TRAINER, or ADMIN

## 9.5 Attribute Scopes - Examples

| Scope | Attribute | Set By | Accessed In |
|-------|-----------|--------|-------------|
| Application | dataStore (DataStore) | AppInitListener.java:15 | All servlets via getServletContext().getAttribute("dataStore") |
| Application | activeSessionCount (Integer) | AppInitListener.java:16, SessionTrackerListener.java:18,29 | adminDashboard.jsp via \${requestScope.activeSessions} |
| Session | loggedInUser (User) | LoginServlet.java:44 | All dashboard JSPs via \${sessionScope.loggedInUser.fullName}, \${sessionScope.loggedInUser.role} |
| Request | totalUsers (Integer) | DashboardServlet.java:36 | adminDashboard.jsp via \${requestScope.totalUsers} |
| Request | totalCourses (Integer) | DashboardServlet.java:37 | adminDashboard.jsp via \${requestScope.totalCourses} |
| Request | courses (List<Course>) | DashboardServlet.java:42, CourseServlet.java:22, AttendanceServlet.java:22 | trainerDashboard.jsp, courses.jsp, attendance.jsp |
| Request | myCourses (List<Course>) | DashboardServlet.java:46 | studentDashboard.jsp via \${requestScope.myCourses} |
| Request | allCourses (List<Course>) | CourseServlet.java:22, 63 | courses.jsp via \${requestScope.allCourses} |
| Request | students (List<User>) | AttendanceServlet.java:23 | attendance.jsp via \${requestScope.students} |
| Request | errorMessage (String) | Multiple servlets | login.jsp, register.jsp, attendance.jsp via \${requestScope.errorMessage} |
| Request | successMessage (String) | Multiple servlets | register.jsp, courses.jsp, attendance.jsp via \${requestScope.successMessage} |

---

# 10. Session Management

| Aspect | Implementation |
|--------|----------------|
| **Session Creation** | LoginServlet.doPost() line 43: request.getSession(true) creates new session on successful login |
| **Session Attributes** | loggedInUser (User object) - set at LoginServlet.java:44 |
| **Session Timeout** | web.xml lines 19-25: \<session-timeout\>30\</session-timeout\> (30 minutes) |
| **Programmatic Timeout** | LoginServlet.java:45: session.setMaxInactiveInterval(30 * 60) (30 minutes in seconds) |
| **Cookie Config** | web.xml lines 21-24: http-only=true, secure=false |
| **Logout Invalidation** | LogoutServlet.java:18-20: request.getSession(false) then session.invalidate() |
| **No-Cache Headers** | LogoutServlet.java:23-25: Cache-Control, Pragma, Expires headers set before redirect |
| **Active Session Tracking** | SessionTrackerListener increments/decrements activeSessionCount in ServletContext on sessionCreated/sessionDestroyed |
| **Session Access in Filter** | AuthFilter.java:30-31: req.getSession(false) then get loggedInUser attribute |

---

# 11. Security

## 11.1 Authentication

1. User submits username/password to `/login` (POST)
2. LoginServlet retrieves DataStore from ServletContext
3. Finds user by username (case-insensitive)
4. Compares plain-text password: user.getPassword().equals(password)
5. On success: creates HttpSession, stores User object, redirects to `/dashboard`
6. On failure: forwards to login.jsp with errorMessage

## 11.2 Authorization

| Resource | Protection Mechanism | Allowed Roles |
|----------|---------------------|---------------|
| /dashboard | AuthFilter + DashboardServlet role check | ADMIN, TRAINER, STUDENT |
| /courses | AuthFilter + CourseServlet role check | All (GET), STUDENT (POST) |
| /attendance | AuthFilter + AttendanceServlet role check | TRAINER, ADMIN |
| /admin/* | AuthFilter + web.xml security-constraint | ADMIN |
| /trainer/* | AuthFilter + web.xml security-constraint | TRAINER, ADMIN |
| /student/* | AuthFilter + web.xml security-constraint | STUDENT, TRAINER, ADMIN |

## 11.3 Input Validation

- LoginServlet: null/empty check on username/password
- RegisterServlet: all fields required, username ≥3 chars, password ≥4 chars, duplicate username check
- CourseServlet: courseId required, numeric, course exists
- AttendanceServlet: all fields required, numeric IDs, valid student/course, status=PRESENT/ABSENT

## 11.4 Output Escaping

- All JSPs use JSTL \<c:out\> for dynamic values
- No raw \<%= %\> scriptlets in JSPs
- EL \${\...\}\ with c:out prevents XSS

## 11.5 Error Pages

- web.xml lines 144-156: error-page for 404, 500, java.lang.Exception → /error.jsp
- error.jsp uses c:choose to display exception.message or generic message
- No stack traces exposed to users

## 11.6 WEB-INF Protection

- Dashboard JSPs placed under web/WEB-INF/ - not directly accessible via URL
- Only accessible via RequestDispatcher.forward() from servlets
- Direct URL access returns 404

## 11.7 Known Weaknesses

- Plain text passwords stored and compared in DataStore
- No password hashing (BCrypt, etc.)
- No HTTPS enforcement (cookie-config secure=false)
- No CSRF protection on forms
- In-memory only - data lost on restart
- No rate limiting on login attempts

---

# 12. Deployment and Testing

## 12.1 Build Steps

```bash
cd SkillHub
"C:\Program Files\Apache NetBeans\extide\ant\bin\ant.bat" -f build.xml clean dist
```
Output: `dist/SkillHub.war`

## 12.2 Deploy to Tomcat

1. Copy `dist/SkillHub.war` to `$TOMCAT_HOME/webapps/`
2. Start Tomcat: `$TOMCAT_HOME/bin/startup.sh` (or .bat on Windows)
3. Access: `http://localhost:8080/SkillHub/`

## 12.3 Test Accounts

| Role | Username | Password |
|------|----------|----------|
| Admin | admin | admin123 |
| Trainer | trainer1 | train123 |
| Student | student1 | stud123 |

## 12.4 Test Cases

| Test Case | Steps | Expected Result |
|-----------|-------|-----------------|
| TC-01: Valid admin login | 1. Open login page<br>2. Enter admin / admin123<br>3. Click Login | Redirect to admin dashboard, session created |
| TC-02: Valid trainer login | 1. Open login page<br>2. Enter trainer1 / train123<br>3. Click Login | Redirect to trainer dashboard, session created |
| TC-03: Valid student login | 1. Open login page<br>2. Enter student1 / stud123<br>3. Click Login | Redirect to student dashboard, session created |
| TC-04: Invalid password | 1. Open login page<br>2. Enter admin / wrong<br>3. Click Login | Error "Invalid username or password", stay on login page |
| TC-05: Empty login fields | 1. Open login page<br>2. Leave fields empty<br>3. Click Login | Error "Username and password are required" |
| TC-06: Student registration success | 1. Open register page<br>2. Enter newstudent / pass123 / New Student<br>3. Click Register | Success message, redirect to login page |
| TC-07: Student registration duplicate | 1. Open register page<br>2. Enter student1 / pass / Test<br>3. Click Register | Error "That username is already taken" |
| TC-08: Student enrol in course | 1. Login as student1<br>2. Go to /courses<br>3. Click Enrol on a course | Enrolled, success message shown on courses page |
| TC-09: Trainer marks attendance | 1. Login as trainer1<br>2. Go to /attendance<br>3. Select course, student, PRESENT<br>4. Click Save | Attendance recorded, success message |
| TC-10: Student cannot access attendance | 1. Login as student1<br>2. Go to /attendance | Forbidden error (403) |
| TC-11: Unauthenticated access blocked | 1. No login<br>2. Go to /dashboard | Redirect to login.jsp?error=session |
| TC-12: Logout invalidates session | 1. Login as any user<br>2. Click Logout | Session destroyed, redirect to login with msg=loggedout |
| TC-13: Back button after logout | 1. Login<br>2. Logout<br>3. Press browser back button | Protected page not shown (no-cache headers) |
| TC-14: Session tracking | 1. Login multiple users<br>2. Check activeSessionCount in admin dashboard | Count increments on login, decrements on logout |
| TC-14: Error page 404 | 1. Go to /nonexistent | Custom error.jsp shown |
| TC-15: Direct access to WEB-INF JSP | 1. Go to /WEB-INF/adminDashboard.jsp | 404 or blocked |

**Note:** All tests verified by code inspection. [NOT RUN] on live server.

## 12.5 Screenshots

| Page | URL | Screenshot |
|------|-----|------------|
| Landing Page | http://localhost:8080/SkillHub/ | ![Landing Page](img/dashboad.png) |
| Login Page | http://localhost:8080/SkillHub/login.jsp | ![Login Page](img/login.png) |
| Admin Dashboard | http://localhost:8080/SkillHub/dashboard (as admin) | ![Admin Dashboard](img/admindashboad.png) |
| Trainer Dashboard | http://localhost:8080/SkillHub/dashboard (as trainer1) | ![Trainer Dashboard](img/trainerdashboad.png) |
| Student Dashboard | http://localhost:8080/SkillHub/dashboard (as student1) | ![Student Dashboard](img/studentdashboad.png) |
| Courses Page | http://localhost:8080/SkillHub/courses (as student1) | ![Courses Page](img/dashboad.png) |
| Attendance Page | http://localhost:8080/SkillHub/attendance (as trainer1) | ![Attendance Page](img/trainerattendance.png) |
| Registration Page | http://localhost:8080/SkillHub/register.jsp | ![Registration Page](img/register.png) |
| Error Page (404) | http://localhost:8080/SkillHub/nonexistent | ![Error Page](img/errorpage.png) |

> **Note:** Replace the image files in `img/` with fresh screenshots from the running application. The current images may be from an older build.

---

# 13. Conclusion

The SkillHub Training Academy portal meets all minimum requirements for HF2J:

| Requirement | Target | Actual |
|-------------|--------|--------|
| Servlets | ≥5 | 6 (Login, Logout, Dashboard, Course, Attendance, Register) |
| JSP Pages | ≥6 | 9 (index, login, register, error, adminDashboard, trainerDashboard, studentDashboard, courses, attendance) |
| Login with validation | Required | Implemented in LoginServlet |
| Session management | Required | HttpSession, 30-min timeout, invalidation, tracking |
| RequestDispatcher forward + include | Required | 7 forwards, 1 include (CourseServlet POST) |
| ServletContextListener + HttpSessionListener | Required | AppInitListener, SessionTrackerListener (both @WebListener) |
| ServletContext usage (context-param + app attrs) | Required | 2 context-params, dataStore + activeSessionCount |
| Filter (auth + authz) | Required | AuthFilter blocks unauthenticated, checks roles |
| web.xml complete config | Required | All required elements present |
| Authentication & Authorization (2+ roles, RBAC) | Required | 3 roles, security-constraints + programmatic |
| Logout with no-cache headers | Required | 3 headers set in LogoutServlet |
| Attribute scopes (request, session, application) | Required | All three demonstrated |
| Proper directory structure | Required | Protected JSPs under WEB-INF |
| WAR deploys on Tomcat | Required | Builds successfully, WAR generated |

The project demonstrates core Java EE / Jakarta EE web component development: servlets as controllers, JSPs as views with JSTL/EL, filters for cross-cutting concerns, listeners for lifecycle events, and proper scope usage. All data is managed in-memory per assignment constraints.

---

## Appendix: Source Files

**Servlets:** LoginServlet.java, LogoutServlet.java, DashboardServlet.java, CourseServlet.java, AttendanceServlet.java, RegisterServlet.java  
**Filter:** AuthFilter.java  
**Listeners:** AppInitListener.java, SessionTrackerListener.java  
**Models:** User.java, Course.java, Enrollment.java, Attendance.java, DataStore.java  
**JSPs:** index.jsp, login.jsp, register.jsp, error.jsp, adminDashboard.jsp, trainerDashboard.jsp, studentDashboard.jsp, courses.jsp, attendance.jsp  
**Config:** web.xml, build.xml


## clean an build code
ant -f C:\\Users\\RedWolf\\Documents\\GitHub\\SkillHub -Dnb.internal.action.name=rebuild -DforceRedeploy=false -Dbrowser.context=C:\\Users\\RedWolf\\Documents\\GitHub\\SkillHub clean dist
init:
undeploy-clean:
Undeploying ...
deps-clean:
do-clean:
Deleting directory C:\Users\RedWolf\Documents\GitHub\SkillHub\build
Deleting directory C:\Users\RedWolf\Documents\GitHub\SkillHub\dist
check-clean:
clean:
init:
deps-module-jar:
deps-ear-jar:
deps-jar:
Created dir: C:\Users\RedWolf\Documents\GitHub\SkillHub\build\web\WEB-INF\classes
Created dir: C:\Users\RedWolf\Documents\GitHub\SkillHub\build\web\META-INF
Copying 1 file to C:\Users\RedWolf\Documents\GitHub\SkillHub\build\web\META-INF
Copying 13 files to C:\Users\RedWolf\Documents\GitHub\SkillHub\build\web
library-inclusion-in-archive:
library-inclusion-in-manifest:
Created dir: C:\Users\RedWolf\Documents\GitHub\SkillHub\build\empty
Created dir: C:\Users\RedWolf\Documents\GitHub\SkillHub\build\generated-sources\ap-source-output
Compiling 14 source files to C:\Users\RedWolf\Documents\GitHub\SkillHub\build\web\WEB-INF\classes
warning: [options] bootstrap class path is not set in conjunction with -source 8
  not setting the bootstrap class path may lead to class files that cannot run on JDK 8
    --release 8 is recommended instead of -source 8 -target 1.8 because it sets the bootstrap class path automatically
warning: [options] source value 8 is obsolete and will be removed in a future release
warning: [options] target value 8 is obsolete and will be removed in a future release
warning: [options] To suppress warnings about obsolete options, use -Xlint:-options.
4 warnings
compile:
compile-jsps:
Created dir: C:\Users\RedWolf\Documents\GitHub\SkillHub\dist
Building jar: C:\Users\RedWolf\Documents\GitHub\SkillHub\dist\SkillHub.war
do-dist:
dist:
BUILD SUCCESSFUL (total time: 0 seconds)