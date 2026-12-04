package com.skillhub.listener;

import com.skillhub.model.*;
import com.skillhub.service.*;
import com.skillhub.store.*;
import com.skillhub.store.impl.*;
import com.skillhub.util.Constants;
import com.skillhub.util.PasswordUtil;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebListener;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * ServletContextListener implementation that initialises the application on startup.
 * <p>
 * Responsibilities:
 * <ul>
 *   <li>Creates all in-memory stores (DAOs) and binds them to {@link ServletContext} attributes.</li>
 *   <li>Creates service-layer beans and binds them to {@link ServletContext}.</li>
 *   <li>Loads seed data (admin user, sample trainers, courses, students) via services.</li>
 *   <li>Initialises active-session counters (AtomicInteger) in application scope.</li>
 * </ul>
 * <p>
 * Runs once at deployment before any request is processed. Guarantees that all
 * servlets, filters, and JSPs can safely retrieve stores/services from
 * {@code getServletContext().getAttribute(...)}.
 */
@WebListener
public class ContextLoaderListener implements ServletContextListener {

    private static final java.util.logging.Logger LOG =
            java.util.logging.Logger.getLogger(ContextLoaderListener.class.getName());

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        LOG.info("=== SkillHub ContextLoaderListener: Initialising application ===");

        // 1. Create in-memory store implementations (thread-safe)
        UserStore userStore = new InMemoryUserStore();
        CourseStore courseStore = new InMemoryCourseStore();
        TrainerStore trainerStore = new InMemoryTrainerStore();
        StudentStore studentStore = new InMemoryStudentStore();
        EnrolmentStore enrolmentStore = new InMemoryEnrolmentStore();
        AttendanceStore attendanceStore = new InMemoryAttendanceStore();

        // 2. Create service layer (inject stores)
        UserService userService = new UserService(userStore);
        CourseService courseService = new CourseService(courseStore, trainerStore);
        TrainerService trainerService = new TrainerService(trainerStore, userStore);
        StudentService studentService = new StudentService(studentStore, userStore);
        EnrolmentService enrolmentService = new EnrolmentService(enrolmentStore, courseStore, studentStore);
        AttendanceService attendanceService = new AttendanceService(attendanceStore, enrolmentStore);

        // 3. Bind stores to ServletContext (application scope)
        ctx.setAttribute(Constants.APP_USER_STORE, userStore);
        ctx.setAttribute(Constants.APP_COURSE_STORE, courseStore);
        ctx.setAttribute(Constants.APP_TRAINER_STORE, trainerStore);
        ctx.setAttribute(Constants.APP_STUDENT_STORE, studentStore);
        ctx.setAttribute(Constants.APP_ENROLMENT_STORE, enrolmentStore);
        ctx.setAttribute(Constants.APP_ATTENDANCE_STORE, attendanceStore);

        // 4. Bind services to ServletContext (optional, for direct JSP access if needed)
        ctx.setAttribute("userService", userService);
        ctx.setAttribute("courseService", courseService);
        ctx.setAttribute("trainerService", trainerService);
        ctx.setAttribute("studentService", studentService);
        ctx.setAttribute("enrolmentService", enrolmentService);
        ctx.setAttribute("attendanceService", attendanceService);

        // 5. Initialise active-session counters (AtomicInteger for thread-safe increments)
        ctx.setAttribute(Constants.APP_ACTIVE_ADMINS, new AtomicInteger(0));
        ctx.setAttribute(Constants.APP_ACTIVE_TRAINERS, new AtomicInteger(0));
        ctx.setAttribute(Constants.APP_ACTIVE_STUDENTS, new AtomicInteger(0));
        ctx.setAttribute(Constants.APP_ACTIVE_TOTAL, new AtomicInteger(0));

        // 6. Load seed data (idempotent: checks existence before inserting)
        loadSeedData(userService, trainerService, studentService, courseService, ctx);

        LOG.info("=== SkillHub ContextLoaderListener: Initialisation complete ===");
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        ServletContext ctx = sce.getServletContext();
        LOG.info("=== SkillHub ContextLoaderListener: Shutting down application ===");
        // Clear attributes to help GC (optional, container will destroy context anyway)
        ctx.removeAttribute(Constants.APP_USER_STORE);
        ctx.removeAttribute(Constants.APP_COURSE_STORE);
        ctx.removeAttribute(Constants.APP_TRAINER_STORE);
        ctx.removeAttribute(Constants.APP_STUDENT_STORE);
        ctx.removeAttribute(Constants.APP_ENROLMENT_STORE);
        ctx.removeAttribute(Constants.APP_ATTENDANCE_STORE);
        ctx.removeAttribute(Constants.APP_ACTIVE_ADMINS);
        ctx.removeAttribute(Constants.APP_ACTIVE_TRAINERS);
        ctx.removeAttribute(Constants.APP_ACTIVE_STUDENTS);
        ctx.removeAttribute(Constants.APP_ACTIVE_TOTAL);
    }

    /**
     * Populates the system with default data so the app is immediately usable.
     * Uses service layer to enforce business rules (e.g., unique constraints).
     */
    private void loadSeedData(UserService userService,
                              TrainerService trainerService,
                              StudentService studentService,
                              CourseService courseService,
                              ServletContext ctx) {

        LOG.info("Loading seed data...");

        // --- Admin User ---
        if (userService.findByUsername(Constants.DEFAULT_ADMIN_USERNAME) == null) {
            User admin = new User();
            admin.setId(UUID.randomUUID().toString());
            admin.setUsername(Constants.DEFAULT_ADMIN_USERNAME);
            admin.setPasswordHash(PasswordUtil.hash(Constants.DEFAULT_ADMIN_PASSWORD)); // salt generated inside
            admin.setSalt(PasswordUtil.extractSalt(admin.getPasswordHash())); // store salt separately if needed
            admin.setFullName(Constants.DEFAULT_ADMIN_FULLNAME);
            admin.setEmail(Constants.DEFAULT_ADMIN_EMAIL);
            admin.setRole(Role.ADMIN);
            admin.setActive(true);
            admin.setCreatedAt(LocalDateTime.now());
            userService.create(admin);
            LOG.info("Seeded default admin: " + Constants.DEFAULT_ADMIN_USERNAME);
        }

        // --- Sample Trainers ---
        String[] trainerNames = {"Dr. Alice Chen", "Prof. Bob Miller", "Ms. Carol Davis"};
        String[] trainerEmails = {"alice.chen@skillhub.academy", "bob.miller@skillhub.academy", "carol.davis@skillhub.academy"};
        String[] specialisations = {"Java EE & Servlets", "Database Systems", "Web Security"};

        for (int i = 0; i < trainerNames.length; i++) {
            String username = "trainer" + (i + 1);
            if (userService.findByUsername(username) == null) {
                User u = new User();
                u.setId(UUID.randomUUID().toString());
                u.setUsername(username);
                u.setPasswordHash(PasswordUtil.hash("Trainer@123"));
                u.setFullName(trainerNames[i]);
                u.setEmail(trainerEmails[i]);
                u.setRole(Role.TRAINER);
                u.setActive(true);
                u.setCreatedAt(LocalDateTime.now());
                userService.create(u);

                Trainer t = new Trainer();
                t.setId(UUID.randomUUID().toString());
                t.setUserId(u.getId());
                t.setSpecialisation(specialisations[i]);
                trainerService.create(t);
                LOG.info("Seeded trainer: " + trainerNames[i]);
            }
        }

        // --- Sample Students ---
        String[] studentNames = {"Emma Wilson", "James Taylor", "Olivia Brown", "William Jones", "Sophia Garcia"};
        String[] studentEmails = {"emma.w@student.skillhub.academy", "james.t@student.skillhub.academy",
                "olivia.b@student.skillhub.academy", "william.j@student.skillhub.academy", "sophia.g@student.skillhub.academy"};

        for (int i = 0; i < studentNames.length; i++) {
            String username = "student" + (i + 1);
            if (userService.findByUsername(username) == null) {
                User u = new User();
                u.setId(UUID.randomUUID().toString());
                u.setUsername(username);
                u.setPasswordHash(PasswordUtil.hash("Student@123"));
                u.setFullName(studentNames[i]);
                u.setEmail(studentEmails[i]);
                u.setRole(Role.STUDENT);
                u.setActive(true);
                u.setCreatedAt(LocalDateTime.now());
                userService.create(u);

                Student s = new Student();
                s.setId(UUID.randomUUID().toString());
                s.setUserId(u.getId());
                s.setStudentNumber("STU" + String.format("%04d", 1000 + i));
                studentService.create(s);
                LOG.info("Seeded student: " + studentNames[i]);
            }
        }

        // --- Sample Courses ---
        // Assumes trainers exist; fetch their IDs
        var trainers = trainerService.findAll();
        if (trainers.size() >= 3) {
            String[] courseCodes = {"CS101", "CS201", "CS301", "WEB101", "SEC201"};
            String[] courseTitles = {
                    "Introduction to Java Programming",
                    "Advanced Servlet & JSP Development",
                    "Enterprise Java Beans (EJB) Fundamentals",
                    "Web Application Security",
                    "Database Design & SQL"
            };
            String[] courseDescs = {
                    "Core Java syntax, OOP, collections, streams.",
                    "Servlet lifecycle, filters, listeners, JSP, JSTL, MVC pattern.",
                    "Session beans, message-driven beans, transactions, JPA.",
                    "OWASP Top 10, authentication, authorisation, HTTPS, CSP.",
                    "Relational modelling, normalization, joins, indexes, transactions."
            };
            int[] capacities = {30, 25, 20, 30, 25};

            for (int i = 0; i < courseCodes.length; i++) {
                if (courseService.findByCode(courseCodes[i]) == null) {
                    Course c = new Course();
                    c.setCode(courseCodes[i]);
                    c.setTitle(courseTitles[i]);
                    c.setDescription(courseDescs[i]);
                    c.setCapacity(capacities[i]);
                    c.setTrainerId(trainers.get(i % trainers.size()).getId()); // round-robin assignment
                    c.setActive(true);
                    courseService.create(c);
                    LOG.info("Seeded course: " + courseCodes[i] + " - " + courseTitles[i]);
                }
            }
        }

        LOG.info("Seed data loading complete.");
    }
}