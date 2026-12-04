package com.skillhub.model;

/**
 * User roles in the SkillHub system.
 * Used for authorisation checks in filters, servlets, and JSPs.
 */
public enum Role {
    ADMIN,
    TRAINER,
    STUDENT;

    /**
     * Returns the role for a given string (case-insensitive).
     * @throws IllegalArgumentException if string is not a valid role
     */
    public static Role fromString(String s) {
        if (s == null) throw new IllegalArgumentException("Role string cannot be null");
        return valueOf(s.trim().toUpperCase());
    }
}