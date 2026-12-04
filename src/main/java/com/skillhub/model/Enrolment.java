package com.skillhub.model;

import java.time.LocalDateTime;

/**
 * Enrolment links a Student to a Course.
 * Status: ACTIVE (currently enrolled) or DROPPED (withdrawn).
 * One student can enrol in many courses; one course can have many students (M:N).
 */
public class Enrolment {

    private String id;              // UUID
    private String studentId;       // FK to Student.id
    private String courseId;        // FK to Course.id
    private LocalDateTime enrolledAt;
    private String status;          // ACTIVE, DROPPED (see Constants)
    private LocalDateTime updatedAt;

    public Enrolment() {
        this.enrolledAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
        this.status = "ACTIVE";
    }

    // Getters & Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; touch(); }

    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; touch(); }

    public String getCourseId() { return courseId; }
    public void setCourseId(String courseId) { this.courseId = courseId; touch(); }

    public LocalDateTime getEnrolledAt() { return enrolledAt; }
    public void setEnrolledAt(LocalDateTime enrolledAt) { this.enrolledAt = enrolledAt; touch(); }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; touch(); }

    public LocalDateTime getUpdatedAt() { return updatedAt; }

    private void touch() {
        this.updatedAt = LocalDateTime.now();
    }

    public boolean isActive() {
        return "ACTIVE".equals(status);
    }

    @Override
    public String toString() {
        return "Enrolment{id='" + id + "', studentId='" + studentId + "', courseId='" + courseId
                + "', status='" + status + "'}";
    }
}