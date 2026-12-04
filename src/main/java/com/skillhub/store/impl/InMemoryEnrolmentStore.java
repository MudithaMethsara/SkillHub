package com.skillhub.store.impl;

import com.skillhub.model.Enrolment;
import com.skillhub.store.EnrolmentStore;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Thread-safe in-memory implementation of {@link EnrolmentStore}.
 * <p>
 * Primary store: id -> Enrolment.
 * Composite index: studentId+courseId -> id (for unique active enrolment check).
 * Secondary indexes: studentId -> Set<enrolmentId>, courseId -> Set<enrolmentId>.
 */
public class InMemoryEnrolmentStore implements EnrolmentStore {

    private final Map<String, Enrolment> byId = new ConcurrentHashMap<>();
    private final Map<String, String> byStudentAndCourse = new ConcurrentHashMap<>(); // "studentId:courseId" -> id
    private final Map<String, Set<String>> byStudent = new ConcurrentHashMap<>();
    private final Map<String, Set<String>> byCourse = new ConcurrentHashMap<>();

    private static String compositeKey(String studentId, String courseId) {
        return studentId + ":" + courseId;
    }

    @Override
    public Enrolment create(Enrolment enrolment) {
        if (enrolment.getId() == null || enrolment.getId().isBlank()) {
            enrolment.setId(java.util.UUID.randomUUID().toString());
        }
        String id = enrolment.getId();

        // Check for existing active enrolment
        String key = compositeKey(enrolment.getStudentId(), enrolment.getCourseId());
        String existingId = byStudentAndCourse.putIfAbsent(key, id);
        if (existingId != null) {
            // Check if existing is active
            Enrolment existing = byId.get(existingId);
            if (existing != null && existing.isActive()) {
                throw new IllegalArgumentException("Student already enrolled in this course");
            }
            // If dropped, allow re-enrolment by replacing
            byStudentAndCourse.put(key, id);
        }

        byId.put(id, enrolment);
        byStudent.computeIfAbsent(enrolment.getStudentId(), k -> ConcurrentHashMap.newKeySet()).add(id);
        byCourse.computeIfAbsent(enrolment.getCourseId(), k -> ConcurrentHashMap.newKeySet()).add(id);
        return enrolment;
    }

    @Override
    public Optional<Enrolment> findById(String id) {
        return Optional.ofNullable(byId.get(id));
    }

    @Override
    public Optional<Enrolment> findByStudentAndCourse(String studentId, String courseId) {
        String id = byStudentAndCourse.get(compositeKey(studentId, courseId));
        return id != null ? Optional.ofNullable(byId.get(id)) : Optional.empty();
    }

    @Override
    public List<Enrolment> findByStudentId(String studentId) {
        Set<String> ids = byStudent.get(studentId);
        if (ids == null) return List.of();
        return ids.stream()
                .map(byId::get)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    @Override
    public List<Enrolment> findActiveByStudentId(String studentId) {
        return findByStudentId(studentId).stream()
                .filter(Enrolment::isActive)
                .collect(Collectors.toList());
    }

    @Override
    public List<Enrolment> findByCourseId(String courseId) {
        Set<String> ids = byCourse.get(courseId);
        if (ids == null) return List.of();
        return ids.stream()
                .map(byId::get)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    @Override
    public List<Enrolment> findActiveByCourseId(String courseId) {
        return findByCourseId(courseId).stream()
                .filter(Enrolment::isActive)
                .collect(Collectors.toList());
    }

    @Override
    public List<Enrolment> findAll() {
        return new ArrayList<>(byId.values());
    }

    @Override
    public Optional<Enrolment> update(Enrolment enrolment) {
        String id = enrolment.getId();
        return Optional.ofNullable(byId.computeIfPresent(id, (k, existing) -> {
            // Handle student/course change (should not normally happen)
            String oldKey = compositeKey(existing.getStudentId(), existing.getCourseId());
            String newKey = compositeKey(enrolment.getStudentId(), enrolment.getCourseId());
            if (!oldKey.equals(newKey)) {
                String conflict = byStudentAndCourse.putIfAbsent(newKey, id);
                if (conflict != null && !conflict.equals(id)) {
                    Enrolment conflictEnrolment = byId.get(conflict);
                    if (conflictEnrolment != null && conflictEnrolment.isActive()) {
                        throw new IllegalArgumentException("Student already enrolled in this course");
                    }
                }
                byStudentAndCourse.remove(oldKey, id);
                byStudentAndCourse.put(newKey, id);

                // Update secondary indexes
                byStudent.get(existing.getStudentId()).remove(id);
                byStudent.computeIfAbsent(enrolment.getStudentId(), k -> ConcurrentHashMap.newKeySet()).add(id);

                byCourse.get(existing.getCourseId()).remove(id);
                byCourse.computeIfAbsent(enrolment.getCourseId(), k -> ConcurrentHashMap.newKeySet()).add(id);
            }

            existing.setStudentId(enrolment.getStudentId());
            existing.setCourseId(enrolment.getCourseId());
            existing.setStatus(enrolment.getStatus());
            return existing;
        }));
    }

    @Override
    public boolean drop(String id) {
        return byId.computeIfPresent(id, (k, e) -> { e.setStatus("DROPPED"); return e; }) != null;
    }

    @Override
    public boolean delete(String id) {
        Enrolment removed = byId.remove(id);
        if (removed != null) {
            byStudentAndCourse.remove(compositeKey(removed.getStudentId(), removed.getCourseId()), id);
            byStudent.get(removed.getStudentId()).remove(id);
            byCourse.get(removed.getCourseId()).remove(id);
            return true;
        }
        return false;
    }

    @Override
    public long count() {
        return byId.size();
    }
}