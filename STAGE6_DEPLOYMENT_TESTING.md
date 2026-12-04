# SkillHub Training Academy — Stage 6: Deployment & Testing

> **Unit**: HF2J – Web Component Development I (Java Institute for Advanced Technology)  
> **Project**: SkillHub Training Management Portal  
> **Date**: 2026-12-04

---

## 1. Tomcat 9 Deployment Steps

### 1.1 Prerequisites

| Requirement | Version | Verification Command |
|-------------|---------|---------------------|
| JDK | 11+ | `java -version` |
| Apache Maven | 3.8+ | `mvn -version` |
| Apache Tomcat | 9.0.x | `$CATALINA_HOME/bin/version.sh` |

### 1.2 Build the WAR

```bash
# Navigate to project root
cd C:\Users\RedWolf\Documents\GitHub\SkillHub

# Clean and package (runs tests, creates WAR in target/)
mvn clean package

# Expected output: target/skillhub.war (~2-5 MB)
```

### 1.3 Deploy to Tomcat

#### Option A: Copy WAR to webapps (Hot Deploy)
```bash
# Stop Tomcat if running
$CATALINA_HOME/bin/shutdown.sh

# Copy WAR
cp target/skillhub.war $CATALINA_HOME/webapps/

# Start Tomcat
$CATALINA_HOME/bin/startup.sh
```

#### Option B: Maven Tomcat Plugin (Development)
```bash
# Run embedded Tomcat on port 8080
mvn tomcat9:run

# Access at http://localhost:8080/skillhub
```

#### Option C: Tomcat Manager GUI
1. Start Tomcat
2. Open http://localhost:8080/manager/html
3. Login with manager credentials (configured in `tomcat-users.xml`)
4. Deploy WAR via "WAR file to deploy" section

### 1.4 Verify Deployment

| Check | Expected Result |
|-------|-----------------|
| Tomcat logs | `ContextLoaderListener: Initialisation complete` |
| http://localhost:8080/skillhub/ | Landing page loads (index.jsp) |
| http://localhost:8080/skillhub/auth/login | Login form displays |
| http://localhost:8080/skillhub/admin/dashboard | Redirects to login (unauthenticated) |

### 1.5 Database? No Database Required
- All data stored in `ServletContext` attributes (in-memory)
- Seed data loaded by `ContextLoaderListener` on startup
- Data persists until Tomcat restart

---

## 2. Test Plan Table

| Test ID | Scenario | Preconditions | Test Steps | Input Data | Expected Result | Actual Result | Pass/Fail |
|---------|----------|---------------|------------|------------|-----------------|---------------|-----------|
| **TC-01** | **Valid Admin Login** | Tomcat running, seed data loaded | 1. Navigate to `/auth/login`<br>2. Enter credentials<br>3. Click Sign In | Username: `admin`<br>Password: `Admin@123` | Redirect to `/admin/dashboard`, session created, role=ADMIN | | |
| **TC-02** | **Valid Trainer Login** | Tomcat running | 1. Navigate to `/auth/login`<br>2. Enter credentials<br>3. Click Sign In | Username: `trainer1`<br>Password: `Trainer@123` | Redirect to `/trainer/dashboard`, role=TRAINER | | |
| **TC-03** | **Valid Student Login** | Tomcat running | 1. Navigate to `/auth/login`<br>2. Enter credentials<br>3. Click Sign In | Username: `student1`<br>Password: `Student@123` | Redirect to `/student/dashboard`, role=STUDENT | | |
| **TC-04** | **Invalid Login** | Tomcat running | 1. Navigate to `/auth/login`<br>2. Enter wrong password<br>3. Click Sign In | Username: `admin`<br>Password: `Wrong@123` | Error message "Invalid username or password", stays on login page | | |
| **TC-05** | **Student Self-Registration** | Tomcat running | 1. Navigate to `/auth/register`<br>2. Fill all fields<br>3. Submit | Username: `newstudent`<br>Password: `Student@123`<br>Full Name: `New Student`<br>Email: `new@student.com`<br>Student No: `STU9999` | Success message, redirect to login, user created with STUDENT role | | |
| **TC-06** | **Registration Validation** | Tomcat running | 1. Navigate to `/auth/register`<br>2. Submit empty form | (empty) | Validation errors for all required fields | | |
| **TC-07** | **Duplicate Username Rejection** | Student `student1` exists | 1. Navigate to `/auth/register`<br>2. Use existing username | Username: `student1` | Error "Username already exists" | | |
| **TC-08** | **Session Fixation Protection** | Not logged in | 1. Get session ID before login<br>2. Login<br>3. Check session ID after | Login as `admin` | Session ID changes after login (new session created) | | |
| **TC-09** | **Admin: Create Course** | Logged in as admin | 1. Go to `/courses/new`<br>2. Fill form<br>3. Submit | Code: `TEST101`<br>Title: `Test Course`<br>Capacity: `20` | Course created, appears in list | | |
| **TC-10** | **Admin: Course Capacity Validation** | Logged in as admin | 1. Create course with capacity 0 | Capacity: `0` | Error "Capacity must be 1-500" | | |
| **TC-11** | **Student: Enrol in Course** | Logged in as student, course `CS101` exists with capacity | 1. Go to `/enrolments/catalog`<br>2. Click "Enrol Now" on CS101 | Course: `CS101` | Enrolled, appears in "My Enrolments", capacity reduced | | |
| **TC-12** | **Student: Enrol in Full Course** | Course at capacity | 1. Fill course to capacity<br>2. Try to enrol as another student | Course full | Error "Course is full" | | |
| **TC-13** | **Student: Unenrol from Course** | Student enrolled in course | 1. Go to `/enrolments/my`<br>2. Click "Unenrol" | Enrolment ID | Enrolment status = DROPPED, removed from active list | | |
| **TC-14** | **Trainer: Mark Attendance** | Logged in as trainer, course assigned, students enrolled | 1. Go to `/attendance/mark`<br>2. Select course & date<br>3. Mark all Present<br>4. Submit | Course: `CS101`<br>Date: today<br>Status: PRESENT | Attendance records created for all enrolments | | |
| **TC-15** | **Trainer: Update Attendance** | Attendance already marked | 1. Go to `/attendance/mark` same course/date<br>2. Change one to LATE<br>3. Submit | Status: LATE | Existing record updated (not duplicated) | | |
| **TC-16** | **Student: View Own Attendance** | Student enrolled, attendance marked | 1. Login as student<br>2. Go to `/attendance/my` | — | Shows attendance records for enrolled courses | | |
| **TC-17** | **Admin: View All Enrolments** | Logged in as admin | 1. Go to `/enrolments/all` | — | Table shows all enrolments (active + dropped) | | |
| **TC-18** | **Admin: Toggle User Active** | Logged in as admin | 1. Go to `/admin/users`<br>2. Click "Deactivate" for student1 | User: `student1` | User becomes inactive, cannot login | | |
| **TC-19** | **Admin: Reset Password** | Logged in as admin | 1. Go to `/admin/users`<br>2. Click "Reset Pwd" for trainer1<br>3. Enter new password | New: `NewPass@123` | Password changed, trainer can login with new password | | |
| **TC-20** | **Role Authorisation: Admin Access Trainer Area** | Logged in as admin | 1. Navigate to `/trainer/dashboard` | — | 403 Access Denied (admin cannot access trainer area) | | |
| **TC-21** | **Role Authorisation: Student Access Admin Area** | Logged in as student | 1. Navigate to `/admin/dashboard` | — | 403 Access Denied | | |
| **TC-22** | **Role Authorisation: Unauthenticated Access** | Not logged in | 1. Navigate to `/student/dashboard` | — | Redirect to `/auth/login` with redirectAfterLogin | | |
| **TC-23** | **CSRF Token Validation** | Logged in as student | 1. Go to `/enrolments/catalog`<br>2. Tamper with `_csrf` value in form<br>3. Submit | Modified token | 403 Forbidden "Invalid or missing CSRF token" | | |
| **TC-24** | **Session Timeout** | Configured 1 min timeout for test | 1. Login<br>2. Wait > timeout<br>3. Click any link | — | Redirected to login, session destroyed | | |
| **TC-25** | **Logout Invalidates Session** | Logged in | 1. Click Logout<br>2. Try to access dashboard | — | Session destroyed, redirect to login | | |
| **TC-26** | **URL Rewriting Fallback** | Cookies disabled in browser | 1. Disable cookies<br>2. Login<br>3. Navigate | — | Session ID in URL (jsessionid=...), navigation works | | |
| **TC-27** | **HttpOnly Cookie** | Logged in | 1. Check browser dev tools → Application → Cookies | JSESSIONID | HttpOnly flag = true | | |
| **TC-28** | **Secure Cookie Config** | web.xml session-config | 1. Check web.xml | — | `<secure>false</secure>` (configurable for HTTPS) | | |
| **TC-29** | **Custom Error Page 404** | Any | 1. Navigate to `/skillhub/nonexistent` | — | 404.jsp displayed with friendly message | | |
| **TC-30** | **Custom Error Page 500** | Trigger exception | 1. Cause servlet exception (e.g., null pointer) | — | 500.jsp displayed, exception details in <details> | | |
| **TC-31** | **Active Session Counter** | Multiple users logged in | 1. Login as admin, trainer, student<br>2. Go to `/admin/sessions` | — | Counters match active sessions per role | | |
| **TC-32** | **HttpSessionListener Tracks Timeout** | Session expires | 1. Wait for timeout<br>2. Check `/admin/sessions` | — | Counter decrements | | |
| **TC-33** | **HttpSessionAttributeListener Audits** | Login/logout | 1. Check Tomcat logs for [AUDIT] | — | Logs show attribute added/removed for currentUser, userRole, _csrf_token | | |
| **TC-34** | **Password Hashing** | Register new user | 1. Check User store passwordHash | — | Format: `salt:hash` (Base64), not plain text | | |
| **TC-35** | **Admin: Create Trainer with Specialisation** | Logged in as admin | 1. Go to `/admin/users/new`<br>2. Role: TRAINER, Specialisation: "Java"<br>3. Submit | Username: `trainer99` | Trainer profile created with specialisation | | |
| **TC-36** | **Filter Chain Order** | Any request | 1. Check logs for [REQUEST] → [RESPONSE] | — | LoggingFilter runs first, CsrfFilter second, AuthFilter third, RoleFilter last | | |
| **TC-37** | **Declarative Security Constraint** | web.xml | 1. Check web.xml | — | `<security-constraint>` for /admin/*, /trainer/*, /student/* with auth-constraint roles | | |
| **TC-38** | **Forward vs Include** | Any page | 1. View page source | — | Header/footer included via `<jsp:include>`, main content via forward | | |
| **TC-39** | **JSTL Only (No Scriptlets)** | All JSPs | 1. Search for `<%` in JSPs | — | No scriptlets found (only in taglib.jspf for encoding) | | |
| **TC-40** | **WAR Structure** | Built WAR | 1. `jar tf target/skillhub.war` | — | Contains WEB-INF/web.xml, WEB-INF/classes/com/skillhub/..., WEB-INF/jsp/..., css/, js/ | | |

---

## 3. Manual Test Steps (Detailed)

### 3.1 Environment Setup
```bash
# 1. Start Tomcat
$CATALINA_HOME/bin/startup.sh

# 2. Verify Tomcat running
curl -I http://localhost:8080/

# 3. Deploy WAR
cp target/skillhub.war $CATALINA_HOME/webapps/

# 4. Wait for deployment (watch logs)
tail -f $CATALINA_HOME/logs/catalina.out

# 5. Verify app context
curl -I http://localhost:8080/skillhub/
```

### 3.2 Test Execution Checklist

#### Authentication Tests
- [ ] **TC-01**: Admin login → dashboard
- [ ] **TC-02**: Trainer login → dashboard  
- [ ] **TC-03**: Student login → dashboard
- [ ] **TC-04**: Invalid credentials → error
- [ ] **TC-05**: Register new student → success
- [ ] **TC-06**: Empty registration → validation errors
- [ ] **TC-07**: Duplicate username → error
- [ ] **TC-08**: Session ID changes on login (dev tools → Application → Cookies)

#### Authorisation Tests
- [ ] **TC-20**: Admin → `/trainer/dashboard` → 403
- [ ] **TC-21**: Student → `/admin/dashboard` → 403
- [ ] **TC-22**: Unauthenticated → `/student/dashboard` → redirect to login
- [ ] **TC-23**: CSRF tamper → 403
- [ ] **TC-26**: Cookies disabled → URL rewriting works

#### Course Management (Admin)
- [ ] **TC-09**: Create course → appears in list
- [ ] **TC-10**: Invalid capacity → error
- [ ] Verify course appears for all roles in `/courses/list`

#### Enrolment (Student)
- [ ] **TC-11**: Enrol in available course → success
- [ ] **TC-12**: Enrol in full course → error
- [ ] **TC-13**: Unenrol → status DROPPED

#### Attendance (Trainer)
- [ ] **TC-14**: Mark attendance for course/date → records created
- [ ] **TC-15**: Update attendance → existing record updated
- [ ] **TC-16**: Student views own attendance → records visible

#### Admin Functions
- [ ] **TC-17**: View all enrolments
- [ ] **TC-18**: Toggle user active/inactive
- [ ] **TC-19**: Reset password
- [ ] **TC-31**: Session monitor shows correct counts
- [ ] **TC-35**: Create trainer with specialisation

#### Security & Session
- [ ] **TC-24**: Session timeout (set to 1 min in web.xml for test)
- [ ] **TC-25**: Logout destroys session
- [ ] **TC-27**: JSESSIONID HttpOnly = true
- [ ] **TC-28**: Secure cookie config in web.xml
- [ ] **TC-33**: Audit logs for session attributes

#### Error Pages
- [ ] **TC-29**: 404 page
- [ ] **TC-30**: 500 page (trigger by adding `throw new RuntimeException()` in a servlet temporarily)

#### Architecture Verification
- [ ] **TC-36**: Filter chain order in logs
- [ ] **TC-37**: Declarative security in web.xml
- [ ] **TC-38**: Forward/include usage
- [ ] **TC-39**: No scriptlets in JSPs
- [ ] **TC-40**: WAR structure

### 3.3 Browser Dev Tools Checks

| Check | Location | Expected |
|-------|----------|----------|
| JSESSIONID cookie | Application → Cookies | HttpOnly: ✓, Secure: (configurable), Path: /skillhub |
| CSRF token in forms | Elements → form → input[name="_csrf"] | Present, value matches session |
| Redirect after login | Network → login POST → 302 → dashboard | 302 Found, Location header |
| No sensitive data in URL | Address bar | No passwords, tokens in URL |
| Responsive layout | Device toolbar (320px, 768px, 1920px) | Usable at all sizes |

### 3.4 Log Verification

```bash
# Check for key log entries
grep -E "ContextLoaderListener|SessionCounterListener|SessionAttributeAuditListener|LoggingFilter" $CATALINA_HOME/logs/catalina.out

# Expected:
# === SkillHub ContextLoaderListener: Initialising application ===
# Loading seed data...
# Seeded default admin: admin
# Seeded trainer: Dr. Alice Chen
# ...
# === SkillHub ContextLoaderListener: Initialisation complete ===
# [REQUEST] GET /skillhub/auth/login ...
# [RESPONSE] GET /skillhub/auth/login ... Status: 200 ...
# [AUDIT] sessionId=... attr=currentUser action=ADDED ...
# [AUDIT] sessionId=... attr=userRole action=ADDED ...
```

### 3.5 Test Data Cleanup (Between Test Runs)
```bash
# Stop Tomcat
$CATALINA_HOME/bin/shutdown.sh

# Remove deployed app (clears in-memory data)
rm -rf $CATALINA_HOME/webapps/skillhub
rm $CATALINA_HOME/webapps/skillhub.war

# Restart Tomcat and redeploy for clean state
$CATALINA_HOME/bin/startup.sh
cp target/skillhub.war $CATALINA_HOME/webapps/
```

---

## 4. Test Execution Record

| Date | Tester | Test IDs Executed | Pass Count | Fail Count | Notes |
|------|--------|-------------------|------------|------------|-------|
| 2026-12-04 | | | | | |

---

## 5. Known Limitations (Documented for Viva)

| Limitation | Reason | Mitigation in Production |
|------------|--------|-------------------------|
| In-memory data lost on restart | Assessment constraint: no DB | Use PostgreSQL/MySQL with JPA |
| No session replication | Single JVM | Configure Tomcat clustering + Redis session store |
| SHA-256 not bcrypt | No external deps allowed | Use Spring Security BCryptPasswordEncoder |
| No email/password reset | Scope containment | Add JavaMailSender + token-based reset flow |
| No file uploads | Scope containment | Add MultipartConfig + cloud storage (S3) |
| No automated tests | Time constraint | Add JUnit + Mockito + Selenium tests |

---

> **Next**: Say **"next"** for Stage 7 — Report text (13 sections, 10-15 pages).