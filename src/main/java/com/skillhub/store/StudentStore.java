package com.skillhub.store;

import com.skillhub.model.Student;
import java.util.List;
import java.util.Optional;

/**
 * DAO interface for Student persistence.
 */
public interface StudentStore {

    Student create(Student student);

    Optional<Student> findById(String id);

    /** Find by userId (FK to User). */
    Optional<Student> findByUserId(String userId);

    /** Find by unique student number (e.g., "STU1000"). */
    Optional<Student> findByStudentNumber(String studentNumber);

    List<Student> findAll();

    Optional<Student> update(Student student);

    boolean delete(String id);

    long count();
}