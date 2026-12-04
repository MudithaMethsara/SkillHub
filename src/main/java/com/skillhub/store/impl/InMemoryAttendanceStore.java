package com.skillhub.store.impl;

import com.skillhub.model.Attendance;
import com.skillhub.store.AttendanceStore;

import java.time.LocalDate;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Thread-safe in-memory implementation of {@link AttendanceStore}.
 * <p>
 * Primary store: id -> Attendance.
 * Composite index: enrolmentId+sessionDate -> id (unique per session).
 * Secondary indexes: enrolmentId -> Set<attendanceId>, courseId+date -> List, markedBy -> List.
 * <p>
 * Note: courseId+date index is populated by the service layer which knows the courseId from enrolment.
 */
public class InMemoryAttendanceStore implements AttendanceStore {

    private final Map<String, Attendance> byId = new ConcurrentHashMap<>();
    private final Map<String, String> byEnrolmentAndDate = new ConcurrentHashMap<>();
    private final Map<String, Set<String>> byEnrolment = new ConcurrentHashMap<>();
    private final Map<String, List<String>> byCourseAndDate = new ConcurrentHashMap<>(); // "courseId:date" -> List<attendanceId>
    private final Map<String, List<String>> byMarkedBy = new ConcurrentHashMap<>(); // trainerUserId -> List<attendanceId>

    private static String enrolmentDateKey(String enrolmentId, LocalDate date) {
        return enrolmentId + ":" + date.toString();
    }

    private static String courseDateKey(String courseId, LocalDate date) {
        return courseId + ":" + date.toString();
    }

    @Override
    public Attendance create(Attendance attendance) {
        if (attendance.getId() == null || attendance.getId().isBlank()) {
            attendance.setId(java.util.UUID.randomUUID().toString());
        }
        String id = attendance.getId();

        // Unique per enrolment+date
        String key = enrolmentDateKey(attendance.getEnrolmentId(), attendance.getSessionDate());
        String existingId = byEnrolmentAndDate.putIfAbsent(key, id);
        if (existingId != null) {
            throw new IllegalArgumentException("Attendance already recorded for this enrolment and date");
        }

        byId.put(id, attendance);
        byEnrolment.computeIfAbsent(attendance.getEnrolmentId(), k -> ConcurrentHashMap.newKeySet()).add(id);

        // Note: courseId and markedBy indexes are managed by service layer
        // because they require cross-referencing enrolment -> course
        if (attendance.getMarkedBy() != null) {
            byMarkedBy.computeIfAbsent(attendance.getMarkedBy(), k -> Collections.synchronizedList(new ArrayList<>())).add(id);
        }

        return attendance;
    }

    @Override
    public Optional<Attendance> findById(String id) {
        return Optional.ofNullable(byId.get(id));
    }

    @Override
    public Optional<Attendance> findByEnrolmentAndDate(String enrolmentId, LocalDate sessionDate) {
        String id = byEnrolmentAndDate.get(enrolmentDateKey(enrolmentId, sessionDate));
        return id != null ? Optional.ofNullable(byId.get(id)) : Optional.empty();
    }

    @Override
    public List<Attendance> findByEnrolmentId(String enrolmentId) {
        Set<String> ids = byEnrolment.get(enrolmentId);
        if (ids == null) return List.of();
        return ids.stream()
                .map(byId::get)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    @Override
    public List<Attendance> findByCourseAndDate(String courseId, LocalDate sessionDate) {
        List<String> ids = byCourseAndDate.get(courseDateKey(courseId, sessionDate));
        if (ids == null) return List.of();
        return ids.stream()
                .map(byId::get)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    @Override
    public List<Attendance> findByMarkedBy(String trainerUserId) {
        List<String> ids = byMarkedBy.get(trainerUserId);
        if (ids == null) return List.of();
        return ids.stream()
                .map(byId::get)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
    }

    @Override
    public List<Attendance> findAll() {
        return new ArrayList<>(byId.values());
    }

    @Override
    public Optional<Attendance> update(Attendance attendance) {
        String id = attendance.getId();
        return Optional.ofNullable(byId.computeIfPresent(id, (k, existing) -> {
            // Handle enrolment/date change (rare)
            String oldKey = enrolmentDateKey(existing.getEnrolmentId(), existing.getSessionDate());
            String newKey = enrolmentDateKey(attendance.getEnrolmentId(), attendance.getSessionDate());
            if (!oldKey.equals(newKey)) {
                String conflict = byEnrolmentAndDate.putIfAbsent(newKey, id);
                if (conflict != null && !conflict.equals(id)) {
                    throw new IllegalArgumentException("Attendance already recorded for this enrolment and date");
                }
                byEnrolmentAndDate.remove(oldKey, id);
                byEnrolmentAndDate.put(newKey, id);

                byEnrolment.get(existing.getEnrolmentId()).remove(id);
                byEnrolment.computeIfAbsent(attendance.getEnrolmentId(), k -> ConcurrentHashMap.newKeySet()).add(id);
            }

            existing.setEnrolmentId(attendance.getEnrolmentId());
            existing.setSessionDate(attendance.getSessionDate());
            existing.setStatus(attendance.getStatus());
            existing.setMarkedBy(attendance.getMarkedBy());
            // markedAt unchanged (when originally marked)
            return existing;
        }));
    }

    @Override
    public boolean delete(String id) {
        Attendance removed = byId.remove(id);
        if (removed != null) {
            byEnrolmentAndDate.remove(enrolmentDateKey(removed.getEnrolmentId(), removed.getSessionDate()), id);
            byEnrolment.get(removed.getEnrolmentId()).remove(id);
            if (removed.getMarkedBy() != null) {
                byMarkedBy.get(removed.getMarkedBy()).remove(id);
            }
            return true;
        }
        return false;
    }

    /** Called by service layer to add course+date index after resolving courseId from enrolment. */
    public void addCourseDateIndex(String attendanceId, String courseId, LocalDate date) {
        byCourseAndDate.computeIfAbsent(courseDateKey(courseId, date), k -> Collections.synchronizedList(new ArrayList<>())).add(attendanceId);
    }

    @Override
    public long count() {
        return byId.size();
    }
}