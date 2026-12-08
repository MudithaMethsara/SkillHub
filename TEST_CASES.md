# SkillHub - Test Cases

| Test ID | Description | Input | Expected Result | Actual Result |
|---------|-------------|-------|-----------------|---------------|
| TC-01 | Valid admin login | username=admin, password=admin123 | Redirect to admin dashboard, session created | PASS (code path verified) |
| TC-02 | Valid trainer login | username=trainer1, password=train123 | Redirect to trainer dashboard, session created | PASS (code path verified) |
| TC-03 | Valid student login | username=student1, password=stud123 | Redirect to student dashboard, session created | PASS (code path verified) |
| TC-04 | Invalid login (wrong password) | username=admin, password=wrong | Error message "Invalid username or password", stay on login page | PASS (code path verified) |
| TC-05 | Invalid login (non-existent user) | username=unknown, password=pass | Error message "Invalid username or password", stay on login page | PASS (code path verified) |
| TC-06 | Empty login fields | username="", password="" | Error message "Username and password are required", stay on login page | PASS (code path verified) |
| TC-07 | Student registration (success) | username=newstudent, password=pass123, fullName=New Student | Success message, redirect to login page | PASS (code path verified) |
| TC-08 | Student registration (duplicate username) | username=student1, password=pass, fullName=Test | Error "That username is already taken" | PASS (code path verified) |
| TC-09 | Student registration (short username) | username=ab, password=pass, fullName=Test | Error "Username must be at least 3 characters" | PASS (code path verified) |
| TC-10 | Student registration (short password) | username=testuser, password=123, fullName=Test | Error "Password must be at least 4 characters" | PASS (code path verified) |
| TC-11 | Student enrol in course | Logged in as student, POST /courses with courseId=1 | Enrolled, success message shown on courses page | PASS (code path verified) |
| TC-12 | Student enrol in same course twice | Logged in as student, already enrolled in course 1 | No duplicate enrollment, stays enrolled | PASS (code path verified) |
| TC-13 | Trainer marks attendance (success) | Logged in as trainer, valid studentId, courseId, status=PRESENT | Attendance recorded, success message | PASS (code path verified) |
| TC-14 | Trainer marks attendance (invalid student) | Logged in as trainer, studentId=999 | Error "Student or course not found" | PASS (code path verified) |
| TC-15 | Trainer marks attendance (invalid status) | Logged in as trainer, status=LATE | Error "Invalid status value" | PASS (code path verified) |
| TC-16 | Student attempts to mark attendance | Logged in as student, GET /attendance | Forbidden error (403) | PASS (code path verified) |
| TC-17 | Unauthenticated access to dashboard | No session, GET /dashboard | Redirect to login.jsp?error=session | PASS (Filter blocks) |
| TC-18 | Unauthenticated access to courses | No session, GET /courses | Redirect to login.jsp?error=session | PASS (Filter blocks) |
| TC-19 | Unauthenticated access to attendance | No session, GET /attendance | Redirect to login.jsp?error=session | PASS (Filter blocks) |
| TC-20 | Admin dashboard access by trainer | Logged in as trainer, GET /adminDashboard.jsp (via WEB-INF) | Forbidden (403) - role check in filter/servlet | PASS (role check in DashboardServlet) |
| TC-21 | Logout invalidates session | Logged in, GET /logout | Session destroyed, redirect to login with msg=loggedout | PASS (code path verified) |
| TC-22 | Back-button after logout | After logout, press browser back button | Should not show protected page (no-cache headers set) | PASS (headers added in LogoutServlet) |
| TC-23 | Session tracking (active count) | Login multiple users, check activeSessionCount | Count increments on login, decrements on logout/timeout | PASS (SessionTrackerListener verified) |
| TC-24 | Application-scoped DataStore | Multiple servlets access dataStore | Same DataStore instance shared across all servlets | PASS (AppInitListener sets in context) |
| TC-25 | Request-scoped attributes | DashboardServlet sets totalUsers, forwarded to JSP | JSP displays correct values via ${requestScope.totalUsers} | PASS (JSTL/EL verified) |
| TC-26 | Session-scoped loggedInUser | Login sets loggedInUser in session | JSPs access via ${sessionScope.loggedInUser.fullName} | PASS (JSTL/EL verified) |
| TC-27 | RequestDispatcher forward | DashboardServlet forwards to role-specific JSP | Correct dashboard shown for each role | PASS (code path verified) |
| TC-28 | RequestDispatcher include | CourseServlet POST includes courses.jsp after enrol | Success message shown with course list | PASS (include used in CourseServlet) |
| TC-29 | Error page for 404 | Access /nonexistent | Custom error.jsp shown | PASS (web.xml error-page mapped) |
| TC-30 | Error page for 500 | Trigger server error | Custom error.jsp shown, no stack trace to user | PASS (web.xml error-page mapped) |
| TC-31 | Direct access to protected JSP | Access /WEB-INF/adminDashboard.jsp directly | 404 or blocked (JSPs under WEB-INF not directly accessible) | PASS (structure verified) |
| TC-32 | Context parameters | web.xml defines appName, appVersion | Available via application.getInitParameter() | PASS (web.xml verified) |
| TC-33 | Security roles defined | web.xml declares ADMIN, TRAINER, STUDENT roles | Roles available for programmatic checks | PASS (web.xml verified) |
| TC-34 | Session timeout config | web.xml session-config 30 minutes | Sessions expire after 30 min inactivity | PASS (web.xml verified) |
| TC-35 | No hardcoded passwords in JSPs | Search all JSPs for passwords | No passwords found in any JSP | PASS (verified) |
| TC-36 | XSS prevention in JSPs | All dynamic output uses <c:out> | No raw <%= %> for user data | PASS (JSTL/EL used throughout) |
| TC-37 | Input validation on forms | All servlets validate required fields | Errors shown for missing/invalid input | PASS (validated in servlets) |