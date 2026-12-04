package com.skillhub.model;

import java.time.LocalDateTime;

/**
 * Course entity. Represents a training course offered by the academy.
 * <p>
 * Linked to a Trainer via trainerId (FK to Trainer.id).
 * Capacity limits enrolments.
 */
public class Course {

    private String id;              // UUID
    private String code;            // unique, e.g., "CS101"
    private String title;           // e.g., "Introduction to Java Programming"
    private String description;     // longer description
    private int capacity;           // max students
    private String trainerId;       // FK to Trainer.id (nullable if unassigned)
    private boolean active;         // course is currently offered
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public Course() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
        this.active = true;
    }

    // Getters & Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; touch(); }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; touch(); }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; touch(); }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; touch(); }

    public int getCapacity() { return capacity; }
    public void setCapacity(int capacity) { this.capacity = capacity; touch(); }

    public String getTrainerId() { return trainerId; }
    public void setTrainerId(String trainerId) { this.trainerId = trainerId; touch(); }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; touch(); }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }

    private void touch() {
        this.updatedAt = LocalDateTime.now();
    }

    @Override
    public String toString() {
        return "Course{id='" + id + "', code='" + code + "', title='" + title
                + "', capacity=" + capacity + ", trainerId='" + trainerId + "', active=" + active + '}';
    }
}