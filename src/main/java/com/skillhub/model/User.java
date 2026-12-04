package com.skillhub.model;

import java.io.Serializable;

/** A login account. {@code refId} links to a Student or Trainer id (null for ADMIN). */
public final class User implements Serializable {
    private static final long serialVersionUID = 1L;
    private final String username;
    private final String passwordHash;
    private final String fullName;
    private final Role role;
    private final String refId;

    public User(String username, String passwordHash, String fullName, Role role, String refId) {
        this.username = username;
        this.passwordHash = passwordHash;
        this.fullName = fullName;
        this.role = role;
        this.refId = refId;
    }

    public String getUsername() { return username; }
    public String getPasswordHash() { return passwordHash; }
    public String getFullName() { return fullName; }
    public Role getRole() { return role; }
    public String getRefId() { return refId; }
}
