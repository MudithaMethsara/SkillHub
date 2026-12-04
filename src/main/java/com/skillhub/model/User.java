package com.skillhub.model;

import java.time.LocalDateTime;

/**
 * Base user entity. Extended by {@link Student}, {@link Trainer}, {@link Admin} (conceptually).
 * In this assessment, we use a single User table with a role discriminator.
 * <p>
 * All fields are private with getters/setters (JavaBean convention) for JSTL EL access in JSPs.
 * No-arg constructor required for reflection-based frameworks.
 */
public class User {

    private String id;              // UUID
    private String username;        // unique, 3-30 chars, alphanumeric + _ -
    private String passwordHash;    // SHA-256(salt + password) stored as "salt:hash" (Base64)
    private String salt;            // extracted salt for convenience (optional)
    private String fullName;        // display name
    private String email;           // unique, valid email format
    private Role role;              // ADMIN, TRAINER, STUDENT
    private boolean active;         // soft delete / account lock
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // No-arg constructor
    public User() {
        this.createdAt = LocalDateTime.now();
        this.updatedAt = LocalDateTime.now();
        this.active = true;
    }

    // Getters & Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; touch(); }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; touch(); }

    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; touch(); }

    public String getSalt() { return salt; }
    public void setSalt(String salt) { this.salt = salt; touch(); }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; touch(); }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; touch(); }

    public Role getRole() { return role; }
    public void setRole(Role role) { this.role = role; touch(); }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; touch(); }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }

    /**
     * Updates the updatedAt timestamp.
     */
    private void touch() {
        this.updatedAt = LocalDateTime.now();
    }

    @Override
    public String toString() {
        return "User{id='" + id + "', username='" + username + "', fullName='" + fullName
                + "', email='" + email + "', role=" + role + ", active=" + active + '}';
    }
}