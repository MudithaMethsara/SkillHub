# SkillHub Training Academy Portal

[![Java](https://img.shields.io/badge/Java-11-orange.svg)](https://openjdk.java.net/projects/jdk/11/)
[![Servlet](https://img.shields.io/badge/Servlet-4.0-blue.svg)](https://javaee.github.io/servlet-spec/)
[![JSP](https://img.shields.io/badge/JSP-2.3-green.svg)](https://javaee.github.io/jsp-spec/)
[![JSTL](https://img.shields.io/badge/JSTL-1.2-red.svg)](https://javaee.github.io/jstl-spec/)
[![Tomcat](https://img.shields.io/badge/Tomcat-9.0-lightgrey.svg)](https://tomcat.apache.org/)
[![Maven](https://img.shields.io/badge/Maven-3.8+-brightgreen.svg)](https://maven.apache.org/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> **HF2J Web Component Development I — Assessment Project**  
> Java Institute for Advanced Technology

A complete Java EE web application for training management built with **pure Servlet/JSP/JSTL** — no frameworks, no databases, no external dependencies beyond the standard Java EE APIs.

---

## 🎯 Features

### Role-Based Access Control
| Role | Capabilities |
|------|--------------|
| **ADMIN** | Manage courses, trainers, students; view all enrolments; monitor active sessions |
| **TRAINER** | View assigned courses; mark & view attendance (Present/Absent/Late) |
| **STUDENT** | Self-register; browse/enrol/unenrol courses; view own attendance |

### Core Functionality
- ✅ **Student self-registration** with validation
- ✅ **Form-based authentication** with session fixation protection
- ✅ **Course management** (CRUD) with capacity enforcement
- ✅ **Enrolment system** with real-time capacity checks
- ✅ **Attendance marking** (bulk + individual) with trainer-course authorisation
- ✅ **Active session monitoring** via `HttpSessionListener`
- ✅ **Custom error pages** (403, 404, 500)
- ✅ **URL rewriting fallback** for cookie-less clients

### Security
- 🔒 CSRF protection (synchronizer token pattern)
- 🔒 Password hashing (SHA-256 + per-user salt)
- 🔒 HttpOnly + Secure-ready cookies
- 🔒 XSS prevention via `<c:out>` everywhere
- 🔒 Declarative + programmatic authorisation
- 🔒 Input validation & output escaping

---

## 🏗 Architecture

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Browser   │────▶│  Servlets   │────▶│  Services   │
│  (HTTP)     │     │ (Controller)│     │ (Business)  │
└─────────────┘     └──────┬──────┘     └──────┬──────┘
                           │                   │
                    ┌──────▼──────┐     ┌──────▼──────┐
                    │    JSPs     │     │   Stores    │
                    │   (View)    │     │  (DAO/Impl) │
                    └─────────────┘     └─────────────┘
                           │                   │
                    ┌──────▼───────────────────▼──────┐
                    │      ServletContext             │
                    │  (Application Scope: Stores,    │
                    │   Services, Session Counters)   │
                    └─────────────────────────────────┘
```

### Layered Package Structure
```
com.skillhub
├── model/          # POJOs (User, Course, Trainer, Student, Enrolment, Attendance)
├── store/          # DAO interfaces
├── store/impl/     # In-memory implementations (ConcurrentHashMap)
├── service/        # Business logic
├── servlet/        # 7 Controllers
├── filter/         # Logging, CSRF, Auth, Role auth
├── listener/       # ContextLoader, SessionCounter, SessionAttrAudit
└── util/           # PasswordUtil, CsrfUtil, ValidationUtil, Constants
```

---

## 🚀 Quick Start

### Prerequisites
| Tool | Version |
|------|---------|
| JDK | 11+ |
| Maven | 3.8+ |
| Tomcat | 9.0.x |

### Build & Deploy
```bash
# Clone
git clone https://github.com/MudithaMethsara/SkillHub.git
cd SkillHub

# Build WAR
mvn clean package

# Deploy to Tomcat (Option 1: Hot deploy)
cp target/skillhub.war $CATALINA_HOME/webapps/
$CATALINA_HOME/bin/startup.sh

# Option 2: Maven plugin (dev)
mvn tomcat9:run
```

### Access
| URL | Description |
|-----|-------------|
| `http://localhost:8080/skillhub/` | Landing page |
| `http://localhost:8080/skillhub/auth/login` | Login |

### Demo Credentials
| Role | Username | Password |
|------|----------|----------|
| Admin | `admin` | `Admin@123` |
| Trainer | `trainer1` | `Trainer@123` |
| Student | `student1` | `Student@123` |

---

## 📁 Project Structure

```
SkillHub/
├── pom.xml                          # Maven WAR config
├── .gitignore
├── README.md
├── STAGE1_REQUIREMENTS_ANALYSIS.md  # Requirements & architecture
├── STAGE6_DEPLOYMENT_TESTING.md     # Deploy steps + 40-test plan
├── STAGE7_REPORT.md                 # 13-section formal report
├── STAGE8_VIVA_PREPARATION.md       # 40 Q&A, 10 challenges, video script
└── src/
    ├── main/
    │   ├── java/com/skillhub/       # All Java source (39 classes)
    │   │   ├── model/               # 7 POJOs
    │   │   ├── store/               # 6 interfaces + 6 impls
    │   │   ├── service/             # 6 services
    │   │   ├── servlet/             # 7 servlets
    │   │   ├── filter/              # 4 filters
    │   │   ├── listener/            # 3 listeners
    │   │   └── util/                # 4 utilities
    │   └── webapp/
    │       ├── WEB-INF/
    │       │   ├── web.xml          # Full deployment descriptor
    │       │   └── jsp/             # 24 JSPs (protected)
    │       │       ├── common/      # header, footer, taglib
    │       │       ├── auth/        # login, register
    │       │       ├── admin/       # 8 JSPs
    │       │       ├── trainer/     # 4 JSPs
    │       │       ├── student/     # 5 JSPs
    │       │       └── error/       # 403, 404, 500
    │       ├── css/style.css        # Responsive design system
    │       ├── js/app.js            # Minimal vanilla JS
    │       ├── index.jsp            # Landing page
    │       └── favicon.ico
    └── test/                        # Unit tests (JUnit/Mockito)
```

---

## 🧪 Testing

### Test Plan (40 Cases)
| Category | Tests |
|----------|-------|
| Authentication | 8 (login, registration, session fixation) |
| Authorisation | 5 (role checks, CSRF, URL rewriting) |
| Course Management | 2 (CRUD, validation) |
| Enrolment | 3 (enrol/unenrol, capacity) |
| Attendance | 3 (mark/update/view) |
| Admin Functions | 5 (users, sessions, passwords) |
| Security & Session | 6 (timeout, cookies, audit) |
| Error Pages | 2 (404, 500) |
| Architecture | 4 (filters, forward/include, no scriptlets) |

### Run Tests
```bash
mvn test
```

---

## 📋 Assessment Compliance

| Requirement | Status |
|-------------|--------|
| Java 11, Servlet 4.0, JSP 2.3, JSTL 1.2 | ✅ |
| Maven WAR packaging | ✅ |
| Annotations + full web.xml | ✅ |
| ≥ 7 Servlets | ✅ (7) |
| ≥ 10 JSPs | ✅ (24) |
| Login/Logout | ✅ |
| Session management (cookies, URL rewriting, timeout, invalidation) | ✅ |
| RequestDispatcher forward() + include() | ✅ |
| ≥ 3 Listeners | ✅ (ContextLoader, SessionCounter, SessionAttrAudit) |
| ≥ 2 Filters | ✅ (4: Logging, CSRF, Auth, Role) |
| ServletContext usage (init params, stores, getRealPath) | ✅ |
| 3 Roles (ADMIN, TRAINER, STUDENT) | ✅ |
| Custom error pages (404, 500, 403) | ✅ |
| WAR deployable on Tomcat 9 | ✅ |
| In-memory stores (ConcurrentHashMap) | ✅ |
| DAO-style abstraction | ✅ |
| Seed data via ServletContextListener | ✅ |
| SHA-256 + salt passwords | ✅ |
| Session fixation protection | ✅ |
| HttpOnly/Secure cookies | ✅ |
| CSRF tokens | ✅ |
| Input validation + output escaping | ✅ |
| PRG pattern | ✅ |

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| `STAGE1_REQUIREMENTS_ANALYSIS.md` | Requirements, architecture, directory tree |
| `STAGE6_DEPLOYMENT_TESTING.md` | Deploy steps, 40-test plan, manual checklist |
| `STAGE7_REPORT.md` | 13-section formal report (10-15 pages) |
| `STAGE8_VIVA_PREPARATION.md` | 40 Q&A, 10 live-coding challenges, video script |

---

## 🔧 Configuration

### web.xml Highlights
- **Context params**: app name, CSRF token name, password min length
- **Filter chain**: Logging → CSRF → Authentication → Role Authorisation
- **Session config**: 30-min timeout, HttpOnly, Secure-ready, COOKIE+URL tracking
- **Security constraints**: Declarative for `/admin/*`, `/trainer/*`, `/student/*`
- **Error pages**: 403, 404, 500, `java.lang.Exception`
- **JSP config**: `scripting-invalid=true`, auto-includes taglibs

### Session Management
| Feature | Implementation |
|---------|----------------|
| Tracking | Cookies + URL rewriting (`encodeURL`) |
| Fixation protection | Invalidate + new session on login |
| Timeout | 30 min (configurable) |
| Monitoring | `HttpSessionListener` → `AtomicInteger` counters in `ServletContext` |
| Audit | `HttpSessionAttributeListener` logs security attribute changes |

---

## 🛡 Security Notes

> **Password Hashing**: Uses SHA-256 + 128-bit salt (format: `Base64(salt):Base64(hash)`).  
> **Production**: Replace with bcrypt/Argon2 via Spring Security.

> **HTTPS**: Set `<secure>true</secure>` in web.xml cookie-config for production.

> **Headers**: Add CSP, X-Frame-Options, Referrer-Policy via Filter for production.

---

## 📦 WAR Contents Verification

```bash
jar tf target/skillhub.war | head -20
# META-INF/MANIFEST.MF
# WEB-INF/web.xml
# WEB-INF/classes/com/skillhub/model/Role.class
# ...
# WEB-INF/jsp/admin/dashboard.jsp
# css/style.css
# js/app.js
# index.jsp
```

---

## 🤝 Contributing

This is an assessment project. For educational reference only.

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.

---

## 👨‍🎓 Author

**Muditha Methsara**  
Java Institute for Advanced Technology  
HF2J Web Component Development I — 2026

---

## 🙏 Acknowledgments

- Java EE / Jakarta EE specifications
- Apache Tomcat team
- JSTL / Taglibs project
- Log4j2 / SLF4J