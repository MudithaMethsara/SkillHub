package com.skillhub.store.impl;

import com.skillhub.model.Trainer;
import com.skillhub.store.TrainerStore;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Thread-safe in-memory implementation of {@link TrainerStore}.
 * <p>
 * Primary store: id -> Trainer.
 * Secondary index: userId -> id (1:1 with User).
 */
public class InMemoryTrainerStore implements TrainerStore {

    private final Map<String, Trainer> byId = new ConcurrentHashMap<>();
    private final Map<String, String> byUserId = new ConcurrentHashMap<>();

    @Override
    public Trainer create(Trainer trainer) {
        if (trainer.getId() == null || trainer.getId().isBlank()) {
            trainer.setId(java.util.UUID.randomUUID().toString());
        }
        String id = trainer.getId();

        // Unique userId check
        String existingId = byUserId.putIfAbsent(trainer.getUserId(), id);
        if (existingId != null) {
            throw new IllegalArgumentException("Trainer for userId already exists: " + trainer.getUserId());
        }

        byId.put(id, trainer);
        return trainer;
    }

    @Override
    public Optional<Trainer> findById(String id) {
        return Optional.ofNullable(byId.get(id));
    }

    @Override
    public Optional<Trainer> findByUserId(String userId) {
        String id = byUserId.get(userId);
        return id != null ? Optional.ofNullable(byId.get(id)) : Optional.empty();
    }

    @Override
    public List<Trainer> findAll() {
        return new ArrayList<>(byId.values());
    }

    @Override
    public Optional<Trainer> update(Trainer trainer) {
        String id = trainer.getId();
        return Optional.ofNullable(byId.computeIfPresent(id, (k, existing) -> {
            // Handle userId change (should be rare)
            String oldUserId = existing.getUserId();
            String newUserId = trainer.getUserId();
            if (!Objects.equals(oldUserId, newUserId)) {
                String conflict = byUserId.putIfAbsent(newUserId, id);
                if (conflict != null && !conflict.equals(id)) {
                    throw new IllegalArgumentException("Trainer for userId already exists: " + newUserId);
                }
                byUserId.remove(oldUserId, id);
            }
            existing.setUserId(trainer.getUserId());
            existing.setSpecialisation(trainer.getSpecialisation());
            return existing;
        }));
    }

    @Override
    public boolean delete(String id) {
        Trainer removed = byId.remove(id);
        if (removed != null) {
            byUserId.remove(removed.getUserId(), id);
            return true;
        }
        return false;
    }

    @Override
    public long count() {
        return byId.size();
    }
}