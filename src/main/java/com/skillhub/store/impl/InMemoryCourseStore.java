package com.skillhub.store.impl;

import com.skillhub.model.Course;
import com.skillhub.store.CourseStore;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Thread-safe in-memory implementation of {@link CourseStore}.
 * <p>
 * Primary store: id -> Course.
 * Secondary index: code -> id (unique course code).
 * Trainer index: trainerId -> List<Course> (for quick lookup of trainer's courses).
 */
public class InMemoryCourseStore implements CourseStore {

    private final Map<String, Course> byId = new ConcurrentHashMap<>();
    private final Map<String, String> byCode = new ConcurrentHashMap<>();
    private final Map<String, Set<String>> byTrainer = new ConcurrentHashMap<>();

    @Override
    public Course create(Course course) {
        if (course.getId() == null || course.getId().isBlank()) {
            course.setId(java.util.UUID.randomUUID().toString());
        }
        String id = course.getId();

        // Unique code check
        String existingId = byCode.putIfAbsent(course.getCode().toUpperCase(), id);
        if (existingId != null) {
            throw new IllegalArgumentException("Course code already exists: " + course.getCode());
        }

        byId.put(id, course);
        // Update trainer index
        if (course.getTrainerId() != null) {
            byTrainer.computeIfAbsent(course.getTrainerId(), k -> ConcurrentHashMap.newKeySet()).add(id);
        }
        return course;
    }

    @Override
    public Optional<Course> findById(String id) {
        return Optional.ofNullable(byId.get(id));
    }

    @Override
    public Optional<Course> findByCode(String code) {
        String id = byCode.get(code.toUpperCase());
        return id != null ? Optional.ofNullable(byId.get(id)) : Optional.empty();
    }

    @Override
    public List<Course> findAll() {
        return new ArrayList<>(byId.values());
    }

    @Override
    public List<Course> findActive() {
        return byId.values().stream()
                .filter(Course::isActive)
                .collect(Collectors.toList());
    }

    @Override
    public List<Course> findByTrainerId(String trainerId) {
        Set<String> ids = byTrainer.get(trainerId);
        if (ids == null) return List.of();
        return ids.stream()
                .map(byId::get)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    @Override
    public Optional<Course> update(Course course) {
        String id = course.getId();
        return Optional.ofNullable(byId.computeIfPresent(id, (k, existing) -> {
            // Handle code change
            String oldCode = existing.getCode().toUpperCase();
            String newCode = course.getCode().toUpperCase();
            if (!oldCode.equals(newCode)) {
                String conflict = byCode.putIfAbsent(newCode, id);
                if (conflict != null && !conflict.equals(id)) {
                    throw new IllegalArgumentException("Course code already exists: " + course.getCode());
                }
                byCode.remove(oldCode, id);
            }

            // Handle trainer change
            String oldTrainerId = existing.getTrainerId();
            String newTrainerId = course.getTrainerId();
            if (!Objects.equals(oldTrainerId, newTrainerId)) {
                if (oldTrainerId != null) {
                    Set<String> oldSet = byTrainer.get(oldTrainerId);
                    if (oldSet != null) oldSet.remove(id);
                }
                if (newTrainerId != null) {
                    byTrainer.computeIfAbsent(newTrainerId, k -> ConcurrentHashMap.newKeySet()).add(id);
                }
            }

            existing.setCode(course.getCode());
            existing.setTitle(course.getTitle());
            existing.setDescription(course.getDescription());
            existing.setCapacity(course.getCapacity());
            existing.setTrainerId(course.getTrainerId());
            existing.setActive(course.isActive());
            return existing;
        }));
    }

    @Override
    public boolean deactivate(String id) {
        return byId.computeIfPresent(id, (k, c) -> { c.setActive(false); return c; }) != null;
    }

    @Override
    public boolean delete(String id) {
        Course removed = byId.remove(id);
        if (removed != null) {
            byCode.remove(removed.getCode().toUpperCase(), id);
            if (removed.getTrainerId() != null) {
                Set<String> set = byTrainer.get(removed.getTrainerId());
                if (set != null) set.remove(id);
            }
            return true;
        }
        return false;
    }

    @Override
    public long count() {
        return byId.size();
    }
}