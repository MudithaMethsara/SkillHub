package com.skillhub.util;

/**
 * Centralised constants used across the application.
 * Avoids magic strings and ensures consistency between servlets, JSPs, filters, and stores.
 */
public final class Constants {

    private Constants() { /* utility class */ }

    // ---------- Scope Attribute Names ----------
    public static final String ATTR_CURRENT_USER = "currentUser";           // HttpSession
    public static final String ATTR_USER_ROLE = "userRole";                 // HttpSession
    public static final String ATTR_CSRF_TOKEN = "_csrf_token";             // HttpSession
    public static final String ATTR_FLASH_MESSAGE = "flashMessage";         // HttpSession (PRG)
    public static final String ATTR_FLASH_ERROR = "flashError";             // HttpSession (PRG)

    // Application scope (ServletContext) store keys
    public static final String APP_USER_STORE = "userStore";
    public static final String APP_COURSE_STORE = "courseStore";
    public static final String APP_TRAINER_STORE = "trainerStore";
    public static final String APP_STUDENT_STORE = "studentStore";
    public static final String APP_ENROLMENT_STORE = "enrolmentStore";
    public static final String APP_ATTENDANCE_STORE = "attendanceStore";

    // Active session counters (by role) in ServletContext
    public static final String APP_ACTIVE_ADMINS = "activeAdmins";
    public static final String APP_ACTIVE_TRAINERS = "activeTrainers";
    public static final String APP_ACTIVE_STUDENTS = "activeStudents";
    public static final String APP_ACTIVE_TOTAL = "activeTotal";

    // ---------- Request Parameter Names ----------
    public static final String PARAM_ACTION = "action";
    public static final String PARAM_ID = "id";
    public static final String PARAM_COURSE_ID = "courseId";
    public static final String PARAM_TRAINER_ID = "trainerId";
    public static final String PARAM_STUDENT_ID = "studentId";
    public static final String PARAM_ENROLMENT_ID = "enrolmentId";
    public static final String PARAM_SESSION_DATE = "sessionDate";
    public static final String PARAM_STATUS = "status";
    public static final String PARAM_CSRF = "_csrf";

    // ---------- URL Paths ----------
    public static final String PATH_LOGIN = "/auth/login";
    public static final String PATH_LOGOUT = "/auth/logout";
    public static final String PATH_REGISTER = "/auth/register";
    public static final String PATH_INDEX = "/index.jsp";

    // ---------- Role Names ----------
    public static final String ROLE_ADMIN = "ADMIN";
    public static final String ROLE_TRAINER = "TRAINER";
    public static final String ROLE_STUDENT = "STUDENT";

    // ---------- Enrolment Status ----------
    public static final String ENROLMENT_ACTIVE = "ACTIVE";
    public static final String ENROLMENT_DROPPED = "DROPPED";

    // ---------- Attendance Status ----------
    public static final String ATTENDANCE_PRESENT = "PRESENT";
    public static final String ATTENDANCE_ABSENT = "ABSENT";
    public static final String ATTENDANCE_LATE = "LATE";

    // ---------- Default Seed Data ----------
    public static final String DEFAULT_ADMIN_USERNAME = "admin";
    public static final String DEFAULT_ADMIN_PASSWORD = "Admin@123";
    public static final String DEFAULT_ADMIN_EMAIL = "admin@skillhub.academy";
    public static final String DEFAULT_ADMIN_FULLNAME = "System Administrator";

    // ---------- Pagination ----------
    public static final int DEFAULT_PAGE_SIZE = 10;
}