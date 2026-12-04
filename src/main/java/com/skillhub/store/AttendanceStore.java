package com.skillhub.store;

import com.skillhub.model.Attendance;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

/**
 * DAO interface for Attendance persistence.
 */
public interface AttendanceStore {

    Attendance create(Attendance attendance);

    Optional<Attendance> findById(String id);

    /** Find by enrolment and session date (unique). */
    Optional<Attendance> findByEnrolmentAndDate(String enrolmentId, LocalDate sessionDate);

    /** Find all attendance records for an enrolment. */
    List<Attendance> findByEnrolmentId(String enrolmentId);

    /** Find all attendance records for a course on a specific date. */
    List<Attendance> findByCourseAndDate(String courseId, LocalDate sessionDate);

    /** Find all attendance records marked by a specific trainer. */
    List<Attendance> findByMarkedBy(String trainerUserId);

    List<Attendance> findAll();

    Optional<Attendance> update(Attendance attendance);

    boolean delete(String id);

    long count();
}