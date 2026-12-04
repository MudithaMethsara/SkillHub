package com.skillhub.store;

import com.skillhub.model.User;
import java.util.List;
import java.util.Optional;

/**
 * DAO interface for User persistence.
 * Implementations must be thread-safe (multiple servlets access concurrently).
 */
public interface UserStore {

    /** Save a new user. Returns the saved user (with generated ID if not set). */
    User create(User user);

    /** Find by primary key (UUID). */
    Optional<User> findById(String id);

    /** Find by username (unique). */
    Optional<User> findByUsername(String username);

    /** Find by email (unique). */
    Optional<User> findByEmail(String email);

    /** Find all users (optionally filtered by role). */
    List<User> findAll();

    /** Find all users with a specific role. */
    List<User> findByRole(com.skillhub.model.Role role);

    /** Update an existing user. Returns updated user, or empty if not found. */
    Optional<User> update(User user);

    /** Soft delete (set active=false). Returns true if found and deactivated. */
    boolean deactivate(String id);

    /** Hard delete (remove from store). Returns true if removed. */
    boolean delete(String id);

    /** Count total users. */
    long count();
}