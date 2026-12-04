package com.skillhub.service;

import com.skillhub.model.Course;
import com.skillhub.store.CourseStore;
import com.skillhub.store.TrainerStore;
import com.skillhub.util.ValidationUtil;

import java.util.List;
import java.util.Optional;

/**
 * Business logic for Course management.
 */
public class CourseService {

    private final CourseStore courseStore;
    private final TrainerStore trainerStore;

    public CourseService(CourseStore courseStore, TrainerStore trainerStore) {
        this.courseStore = courseStore;
        this.trainerStore = trainerStore;
    }

    public Course create(Course course) {
        validate(course);
        // Verify trainer exists if provided
        if (course.getTrainerId() != null && trainerStore.findById(course.getTrainerId()).isEmpty()) {
            throw new IllegalArgumentException("Trainer not found: " + course.getTrainerId());
        }
        return courseStore.create(course);
    }

    public Optional<Course> findById(String id) {
        return courseStore.findById(id);
    }

    public Optional<Course> findByCode(String code) {
        return courseStore.findByCode(code);
    }

    public List<Course> findAll() {
        return courseStore.findAll();
    }

    public List<Course> findActive() {
        return courseStore.findActive();
    }

    public List<Course> findByTrainerId(String trainerId) {
        return courseStore.findByTrainerId(trainerId);
    }

    public Optional<Course> update(Course course) {
        validate(course);
        if (course.getTrainerId() != null && trainerStore.findById(course.getTrainerId()).isEmpty()) {
            throw new IllegalArgumentException("Trainer not found: " + course.getTrainerId());
        }
        return courseStore.update(course);
    }

    public boolean deactivate(String id) {
        return courseStore.deactivate(id);
    }

    public boolean delete(String id) {
        return courseStore.delete(id);
    }

    public long count() {
        return courseStore.count();
    }

    private void validate(Course course) {
        if (!ValidationUtil.isValidCourseCode(course.getCode())) {
            throw new IllegalArgumentException("Invalid course code (format: 2-4 letters + 3-4 digits, e.g., CS101)");
        }
        if (!ValidationUtil.isValidCourseTitle(course.getTitle())) {
            throw new IllegalArgumentException("Title required (max 150 chars)");
        }
        if (!ValidationUtil.isValidCapacity(course.getCapacity())) {
            throw new IllegalArgumentException("Capacity must be 1-500");
        }
    }
}