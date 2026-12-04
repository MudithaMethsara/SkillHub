package com.skillhub.model;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * Attendance record for a specific enrolment on a specific session date.
 * Status: PRESENT, ABSENT, LATE (see Constants).
 * Marked by a trainer (FK to Trainer.id or User.id).
 * <p>
 * Composite uniqueness: one attendance per (enrolmentId, sessionDate).
 */
public class Attendance {

    private String id;              // UUID
    private String enrolmentId;     // FK to Enrolment.id
    private LocalDate sessionDate;  // date of the class session
    private String status;          // PRESENT, ABSENT, LATE
    private String markedBy;        // trainer User.id who marked it
    private LocalDateTime markedAt; // timestamp when marked
    private LocalDateTime updatedAt;

    public Attendance() {
        this.markedAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    // Getters & Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; touch(); }

    public String getEnrolmentId() { return enrolmentId; }
    public void setEnrolmentId(String enrolmentId) { this.enrolmentId = enrolmentId; touch(); }

    public LocalDate getSessionDate() { return sessionDate; }
    public void setSessionDate(LocalDate sessionDate) { this.sessionDate = sessionDate; touch(); }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; touch(); }

    public String getMarkedBy() { return markedBy; }
    public void setMarkedBy(String markedBy) { this.markedBy = markedBy; touch(); }

    public LocalDateTime getMarkedAt() { return markedAt; }
    public void setMarkedAt(LocalDateTime markedAt) { this.markedAt = markedAt; touch(); }

    public LocalDateTime getUpdatedAt() { return updatedAt; }

    private void touch() {
        this.updatedAt = LocalDateTime.now();
    }

    @Override
    public String toString() {
        return "Attendance{id='" + id + "', enrolmentId='" + enrolmentId + "', sessionDate=" + sessionDate
                + ", status='" + status + "', markedBy='" + markedBy + "'}";
    }
}