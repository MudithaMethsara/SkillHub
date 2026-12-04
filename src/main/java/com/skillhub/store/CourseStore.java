package com.skillhub.store;

import com.skillhub.model.Course;
import java.util.List;
import java.util.Optional;

/**
 * DAO interface for Course persistence.
 */
public interface CourseStore {

    Course create(Course course);

    Optional<Course> findById(String id);

    /** Find by unique course code (e.g., "CS101"). */
    Optional<Course> findByCode(String code);

    List<Course> findAll();

    /** Find only active courses. */
    List<Course> findActive();

    /** Find courses assigned to a specific trainer. */
    List<Course> findByTrainerId(String trainerId);

    Optional<Course> update(Course course);

    /** Soft delete (set active=false). */
    boolean deactivate(String id);

    boolean delete(String id);

    long count();
}