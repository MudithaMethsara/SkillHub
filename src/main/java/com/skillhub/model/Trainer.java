package com.skillhub.model;

import java.time.LocalDateTime;

/**
 * Trainer profile linked to a User (role=TRAINER).
 * One User -> One Trainer (1:1).
 */
public class Trainer {

    private String id;              // UUID
    private String userId;          // FK to User.id (unique)
    private String specialisation;  // e.g., "Java EE & Servlets"
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public Trainer() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
    }

    // Getters & Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; touch(); }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; touch(); }

    public String getSpecialisation() { return specialisation; }
    public void setSpecialisation(String specialisation) { this.specialisation = specialisation; touch(); }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }

    private void touch() {
        this.updatedAt = LocalDateTime.now();
    }

    @Override
    public String toString() {
        return "Trainer{id='" + id + "', userId='" + userId + "', specialisation='" + specialisation + "'}";
    }
}