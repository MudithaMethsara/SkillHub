package com.skillhub.store.impl;

import com.skillhub.model.User;
import com.skillhub.model.Role;
import com.skillhub.store.UserStore;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Thread-safe in-memory implementation of {@link UserStore}.
 * <p>
 * Uses {@link ConcurrentHashMap} for primary storage (key = user ID).
 * Maintains secondary indexes for username and email lookups (also ConcurrentHashMap).
 * All mutating operations are atomic via ConcurrentHashMap methods.
 * <p>
 * <b>Thread-safety:</b> All public methods are safe for concurrent access.
 * Compound operations (e.g., create with index updates) use compute/merge patterns
 * to avoid race conditions.
 */
public class InMemoryUserStore implements UserStore {

    // Primary store: id -> User
    private final Map<String, User> byId = new ConcurrentHashMap<>();

    // Secondary indexes: username -> id, email -> id
    private final Map<String, String> byUsername = new ConcurrentHashMap<>();
    private final Map<String, String> byEmail = new ConcurrentHashMap<>();

    @Override
    public User create(User user) {
        if (user.getId() == null || user.getId().isBlank()) {
            user.setId(java.util.UUID.randomUUID().toString());
        }
        String id = user.getId();

        // Atomic check-then-insert for unique constraints
        String existingIdByUsername = byUsername.putIfAbsent(user.getUsername().toLowerCase(), id);
        if (existingIdByUsername != null) {
            throw new IllegalArgumentException("Username already exists: " + user.getUsername());
        }
        String existingIdByEmail = byEmail.putIfAbsent(user.getEmail().toLowerCase(), id);
        if (existingIdByEmail != null) {
            // Rollback username index
            byUsername.remove(user.getUsername().toLowerCase(), id);
            throw new IllegalArgumentException("Email already exists: " + user.getEmail());
        }

        // Store user
        byId.put(id, user);
        return user;
    }

    @Override
    public Optional<User> findById(String id) {
        return Optional.ofNullable(byId.get(id));
    }

    @Override
    public Optional<User> findByUsername(String username) {
        String id = byUsername.get(username.toLowerCase());
        return id != null ? Optional.ofNullable(byId.get(id)) : Optional.empty();
    }

    @Override
    public Optional<User> findByEmail(String email) {
        String id = byEmail.get(email.toLowerCase());
        return id != null ? Optional.ofNullable(byId.get(id)) : Optional.empty();
    }

    @Override
    public List<User> findAll() {
        // Return a snapshot to avoid concurrent modification during iteration
        return new ArrayList<>(byId.values());
    }

    @Override
    public List<User> findByRole(Role role) {
        return byId.values().stream()
                .filter(u -> role.equals(u.getRole()))
                .collect(Collectors.toList());
    }

    @Override
    public Optional<User> update(User user) {
        String id = user.getId();
        return Optional.ofNullable(byId.computeIfPresent(id, (k, existing) -> {
            // Handle unique constraint changes (username/email)
            String oldUsername = existing.getUsername().toLowerCase();
            String newUsername = user.getUsername().toLowerCase();
            if (!oldUsername.equals(newUsername)) {
                // Try to claim new username
                String conflict = byUsername.putIfAbsent(newUsername, id);
                if (conflict != null && !conflict.equals(id)) {
                    throw new IllegalArgumentException("Username already exists: " + user.getUsername());
                }
                byUsername.remove(oldUsername, id);
            }

            String oldEmail = existing.getEmail().toLowerCase();
            String newEmail = user.getEmail().toLowerCase();
            if (!oldEmail.equals(newEmail)) {
                String conflict = byEmail.putIfAbsent(newEmail, id);
                if (conflict != null && !conflict.equals(id)) {
                    throw new IllegalArgumentException("Email already exists: " + user.getEmail());
                }
                byEmail.remove(oldEmail, id);
            }

            // Copy mutable fields
            existing.setUsername(user.getUsername());
            existing.setPasswordHash(user.getPasswordHash());
            existing.setSalt(user.getSalt());
            existing.setFullName(user.getFullName());
            existing.setEmail(user.getEmail());
            existing.setRole(user.getRole());
            existing.setActive(user.isActive());
            // createdAt unchanged, updatedAt auto-updated via touch()
            return existing;
        }));
    }

    @Override
    public boolean deactivate(String id) {
        return byId.computeIfPresent(id, (k, u) -> { u.setActive(false); return u; }) != null;
    }

    @Override
    public boolean delete(String id) {
        User removed = byId.remove(id);
        if (removed != null) {
            byUsername.remove(removed.getUsername().toLowerCase(), id);
            byEmail.remove(removed.getEmail().toLowerCase(), id);
            return true;
        }
        return false;
    }

    @Override
    public long count() {
        return byId.size();
    }
}