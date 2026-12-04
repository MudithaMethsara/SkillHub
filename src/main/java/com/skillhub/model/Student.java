package com.skillhub.model;

import java.time.LocalDateTime;

/**
 * Student profile linked to a User (role=STUDENT).
 * One User -> One Student (1:1).
 * Includes a human-readable student number (e.g., STU1000).
 */
public class Student {

    private String id;              // UUID
    private String userId;          // FK to User.id (unique)
    private String studentNumber;   // unique, e.g., "STU1000"
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public Student() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    // Getters & Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; touch(); }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; touch(); }

    public String getStudentNumber() { return studentNumber; }
    public void setStudentNumber(String studentNumber) { this.studentNumber = studentNumber; touch(); }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }

    private void touch() {
        this.updatedAt = LocalDateTime.now();
    }

    @Override
    public String toString() {
        return "Student{id='" + id + "', userId='" + userId + "', studentNumber='" + studentNumber + "'}";
    }
}