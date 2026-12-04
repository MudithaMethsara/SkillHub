package com.skillhub.store.impl;

import com.skillhub.model.Student;
import com.skillhub.store.StudentStore;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Thread-safe in-memory implementation of {@link StudentStore}.
 * <p>
 * Primary store: id -> Student.
 * Secondary indexes: userId -> id (1:1), studentNumber -> id (unique).
 */
public class InMemoryStudentStore implements StudentStore {

    private final Map<String, Student> byId = new ConcurrentHashMap<>();
    private final Map<String, String> byUserId = new ConcurrentHashMap<>();
    private final Map<String, String> byStudentNumber = new ConcurrentHashMap<>();

    @Override
    public Student create(Student student) {
        if (student.getId() == null || student.getId().isBlank()) {
            student.setId(java.util.UUID.randomUUID().toString());
        }
        String id = student.getId();

        // Unique userId check
        String existingByUser = byUserId.putIfAbsent(student.getUserId(), id);
        if (existingByUser != null) {
            throw new IllegalArgumentException("Student for userId already exists: " + student.getUserId());
        }

        // Unique studentNumber check
        String existingByNumber = byStudentNumber.putIfAbsent(student.getStudentNumber(), id);
        if (existingByNumber != null) {
            byUserId.remove(student.getUserId(), id);
            throw new IllegalArgumentException("Student number already exists: " + student.getStudentNumber());
        }

        byId.put(id, student);
        return student;
    }

    @Override
    public Optional<Student> findById(String id) {
        return Optional.ofNullable(byId.get(id));
    }

    @Override
    public Optional<Student> findByUserId(String userId) {
        String id = byUserId.get(userId);
        return id != null ? Optional.ofNullable(byId.get(id)) : Optional.empty();
    }

    @Override
    public Optional<Student> findByStudentNumber(String studentNumber) {
        String id = byStudentNumber.get(studentNumber);
        return id != null ? Optional.ofNullable(byId.get(id)) : Optional.empty();
    }

    @Override
    public List<Student> findAll() {
        return new ArrayList<>(byId.values());
    }

    @Override
    public Optional<Student> update(Student student) {
        String id = student.getId();
        return Optional.ofNullable(byId.computeIfPresent(id, (k, existing) -> {
            // Handle userId change
            String oldUserId = existing.getUserId();
            String newUserId = student.getUserId();
            if (!Objects.equals(oldUserId, newUserId)) {
                String conflict = byUserId.putIfAbsent(newUserId, id);
                if (conflict != null && !conflict.equals(id)) {
                    throw new IllegalArgumentException("Student for userId already exists: " + newUserId);
                }
                byUserId.remove(oldUserId, id);
            }

            // Handle studentNumber change
            String oldNumber = existing.getStudentNumber();
            String newNumber = student.getStudentNumber();
            if (!Objects.equals(oldNumber, newNumber)) {
                String conflict = byStudentNumber.putIfAbsent(newNumber, id);
                if (conflict != null && !conflict.equals(id)) {
                    throw new IllegalArgumentException("Student number already exists: " + newNumber);
                }
                byStudentNumber.remove(oldNumber, id);
            }

            existing.setUserId(student.getUserId());
            existing.setStudentNumber(student.getStudentNumber());
            return existing;
        }));
    }

    @Override
    public boolean delete(String id) {
        Student removed = byId.remove(id);
        if (removed != null) {
            byUserId.remove(removed.getUserId(), id);
            byStudentNumber.remove(removed.getStudentNumber(), id);
            return true;
        }
        return false;
    }

    @Override
    public long count() {
        return byId.size();
    }
}