package com.skillhub.util;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.regex.Pattern;

/**
 * Input validation utilities for servlets and services.
 * <p>
 * All methods are null-safe (return false for null input unless noted).
 * Used to enforce constraints before persisting to in-memory stores.
 */
public final class ValidationUtil {

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
    );
    private static final Pattern USERNAME_PATTERN = Pattern.compile(
            "^[A-Za-z0-9_-]{3,30}$"
    );
    private static final Pattern STUDENT_NUMBER_PATTERN = Pattern.compile(
            "^STU\\d{4,}$"
    );
    private static final Pattern COURSE_CODE_PATTERN = Pattern.compile(
            "^[A-Z]{2,4}\\d{3,4}$"
    );
    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ISO_LOCAL_DATE;

    private ValidationUtil() { /* utility */ }

    // ---------- General ----------

    public static boolean isNotBlank(String s) {
        return s != null && !s.trim().isEmpty();
    }

    public static boolean isBlank(String s) {
        return !isNotBlank(s);
    }

    public static String trimOrNull(String s) {
        if (s == null) return null;
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }

    // ---------- User Validation ----------

    public static boolean isValidUsername(String username) {
        return username != null && USERNAME_PATTERN.matcher(username).matches();
    }

    public static boolean isValidEmail(String email) {
        return email != null && EMAIL_PATTERN.matcher(email).matches();
    }

    public static boolean isValidPassword(String password, int minLength) {
        return password != null && password.length() >= minLength;
    }

    public static boolean isValidFullName(String fullName) {
        return isNotBlank(fullName) && fullName.trim().length() <= 100;
    }

    // ---------- Student Validation ----------

    public static boolean isValidStudentNumber(String studentNumber) {
        return studentNumber != null && STUDENT_NUMBER_PATTERN.matcher(studentNumber).matches();
    }

    // ---------- Course Validation ----------

    public static boolean isValidCourseCode(String code) {
        return code != null && COURSE_CODE_PATTERN.matcher(code).matches();
    }

    public static boolean isValidCourseTitle(String title) {
        return isNotBlank(title) && title.trim().length() <= 150;
    }

    public static boolean isValidCapacity(int capacity) {
        return capacity > 0 && capacity <= 500; // reasonable upper bound
    }

    // ---------- Date Validation ----------

    public static boolean isValidDate(String dateStr) {
        if (isBlank(dateStr)) return false;
        try {
            LocalDate.parse(dateStr, DATE_FMT);
            return true;
        } catch (DateTimeParseException e) {
            return false;
        }
    }

    public static LocalDate parseDate(String dateStr) {
        if (isBlank(dateStr)) return null;
        try {
            return LocalDate.parse(dateStr, DATE_FMT);
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    public static String formatDate(LocalDate date) {
        return date != null ? date.format(DATE_FMT) : "";
    }

    // ---------- Attendance Validation ----------

    public static boolean isValidAttendanceStatus(String status) {
        if (status == null) return false;
        return Constants.ATTENDANCE_PRESENT.equals(status)
                || Constants.ATTENDANCE_ABSENT.equals(status)
                || Constants.ATTENDANCE_LATE.equals(status);
    }

    // ---------- Enrolment Validation ----------

    public static boolean isValidEnrolmentStatus(String status) {
        if (status == null) return false;
        return Constants.ENROLMENT_ACTIVE.equals(status)
                || Constants.ENROLMENT_DROPPED.equals(status);
    }
}