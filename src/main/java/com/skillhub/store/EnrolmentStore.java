package com.skillhub.store;

import com.skillhub.model.Enrolment;
import java.util.List;
import java.util.Optional;

/**
 * DAO interface for Enrolment persistence.
 */
public interface EnrolmentStore {

    Enrolment create(Enrolment enrolment);

    Optional<Enrolment> findById(String id);

    /** Find by student and course (unique active enrolment). */
    Optional<Enrolment> findByStudentAndCourse(String studentId, String courseId);

    /** Find all enrolments for a student. */
    List<Enrolment> findByStudentId(String studentId);

    /** Find all active enrolments for a student. */
    List<Enrolment> findActiveByStudentId(String studentId);

    /** Find all enrolments for a course. */
    List<Enrolment> findByCourseId(String courseId);

    /** Find all active enrolments for a course. */
    List<Enrolment> findActiveByCourseId(String courseId);

    List<Enrolment> findAll();

    Optional<Enrolment> update(Enrolment enrolment);

    /** Mark enrolment as DROPPED. */
    boolean drop(String id);

    boolean delete(String id);

    long count();
}