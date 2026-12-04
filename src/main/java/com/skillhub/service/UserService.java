package com.skillhub.service;

import com.skillhub.model.User;
import com.skillhub.model.Role;
import com.skillhub.store.UserStore;
import com.skillhub.util.PasswordUtil;
import com.skillhub.util.ValidationUtil;

import java.util.List;
import java.util.Optional;

/**
 * Business logic for User management.
 * <p>
 * Encapsulates validation, password hashing, and coordination with UserStore.
 * Servlets call this service, not the store directly.
 */
public class UserService {

    private final UserStore userStore;

    public UserService(UserStore userStore) {
        this.userStore = userStore;
    }

    /** Create a new user with hashed password. */
    public User create(User user) {
        validateForCreate(user);
        // Hash password
        String hashed = PasswordUtil.hash(user.getPasswordHash()); // passwordHash field temporarily holds plain text
        user.setPasswordHash(hashed);
        user.setSalt(PasswordUtil.extractSalt(hashed));
        return userStore.create(user);
    }

    /** Find by ID. */
    public Optional<User> findById(String id) {
        return userStore.findById(id);
    }

    /** Find by username. */
    public Optional<User> findByUsername(String username) {
        return userStore.findByUsername(username);
    }

    /** Find by email. */
    public Optional<User> findByEmail(String email) {
        return userStore.findByEmail(email);
    }

    /** All users. */
    public List<User> findAll() {
        return userStore.findAll();
    }

    /** Users by role. */
    public List<User> findByRole(Role role) {
        return userStore.findByRole(role);
    }

    /** Update user (partial). Password not changed here; use changePassword(). */
    public Optional<User> update(User user) {
        validateForUpdate(user);
        return userStore.update(user);
    }

    /** Change password for a user. */
    public boolean changePassword(String userId, String currentPlainPassword, String newPlainPassword) {
        Optional<User> opt = userStore.findById(userId);
        if (opt.isEmpty()) return false;
        User user = opt.get();
        if (!PasswordUtil.verify(currentPlainPassword, user.getPasswordHash())) {
            return false; // current password incorrect
        }
        if (!ValidationUtil.isValidPassword(newPlainPassword, 8)) {
            throw new IllegalArgumentException("New password must be at least 8 characters");
        }
        String newHash = PasswordUtil.hash(newPlainPassword);
        user.setPasswordHash(newHash);
        user.setSalt(PasswordUtil.extractSalt(newHash));
        return userStore.update(user).isPresent();
    }

    /** Admin reset password (no current password check). */
    public boolean resetPassword(String userId, String newPlainPassword) {
        Optional<User> opt = userStore.findById(userId);
        if (opt.isEmpty()) return false;
        if (!ValidationUtil.isValidPassword(newPlainPassword, 8)) {
            throw new IllegalArgumentException("New password must be at least 8 characters");
        }
        User user = opt.get();
        String newHash = PasswordUtil.hash(newPlainPassword);
        user.setPasswordHash(newHash);
        user.setSalt(PasswordUtil.extractSalt(newHash));
        return userStore.update(user).isPresent();
    }

    /** Verify credentials (login). Returns User if valid, empty otherwise. */
    public Optional<User> authenticate(String username, String plainPassword) {
        Optional<User> opt = userStore.findByUsername(username);
        if (opt.isEmpty()) return Optional.empty();
        User user = opt.get();
        if (!user.isActive()) return Optional.empty();
        if (PasswordUtil.verify(plainPassword, user.getPasswordHash())) {
            return Optional.of(user);
        }
        return Optional.empty();
    }

    /** Soft delete (deactivate). */
    public boolean deactivate(String id) {
        return userStore.deactivate(id);
    }

    /** Hard delete. */
    public boolean delete(String id) {
        return userStore.delete(id);
    }

    public long count() {
        return userStore.count();
    }

    // --- Validation helpers ---

    private void validateForCreate(User user) {
        if (!ValidationUtil.isValidUsername(user.getUsername())) {
            throw new IllegalArgumentException("Invalid username (3-30 chars, alphanumeric, underscore, hyphen)");
        }
        if (!ValidationUtil.isValidEmail(user.getEmail())) {
            throw new IllegalArgumentException("Invalid email format");
        }
        if (!ValidationUtil.isValidPassword(user.getPasswordHash(), 8)) { // plain text at this point
            throw new IllegalArgumentException("Password must be at least 8 characters");
        }
        if (!ValidationUtil.isValidFullName(user.getFullName())) {
            throw new IllegalArgumentException("Full name required (max 100 chars)");
        }
        if (user.getRole() == null) {
            throw new IllegalArgumentException("Role is required");
        }
        // Uniqueness checked in store
    }

    private void validateForUpdate(User user) {
        if (!ValidationUtil.isValidEmail(user.getEmail())) {
            throw new IllegalArgumentException("Invalid email format");
        }
        if (!ValidationUtil.isValidFullName(user.getFullName())) {
            throw new IllegalArgumentException("Full name required (max 100 chars)");
        }
        if (user.getRole() == null) {
            throw new IllegalArgumentException("Role is required");
        }
    }
}