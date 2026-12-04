package com.skillhub.service;

import com.skillhub.model.Course;
import com.skillhub.model.Enrolment;
import com.skillhub.model.Student;
import com.skillhub.store.CourseStore;
import com.skillhub.store.EnrolmentStore;
import com.skillhub.store.StudentStore;

import java.util.List;
import java.util.Optional;

/**
 * Business logic for Enrolment management.
 * <p>
 * Enforces capacity limits, prevents duplicate enrolments.
 */
public class EnrolmentService {

    private final EnrolmentStore enrolmentStore;
    private final CourseStore courseStore;
    private final StudentStore studentStore;

    public EnrolmentService(EnrolmentStore enrolmentStore,
                            CourseStore courseStore,
                            StudentStore studentStore) {
        this.enrolmentStore = enrolmentStore;
        this.courseStore = courseStore;
        this.studentStore = studentStore;
    }

    /** Enrol a student in a course. Checks capacity and active status. */
    public Enrolment enrol(String studentId, String courseId) {
        // Verify student exists
        Optional<Student> studentOpt = studentStore.findById(studentId);
        if (studentOpt.isEmpty()) {
            throw new IllegalArgumentException("Student not found: " + studentId);
        }

        // Verify course exists and is active
        Optional<Course> courseOpt = courseStore.findById(courseId);
        if (courseOpt.isEmpty()) {
            throw new IllegalArgumentException("Course not found: " + courseId);
        }
        Course course = courseOpt.get();
        if (!course.isActive()) {
            throw new IllegalArgumentException("Course is not active");
        }

        // Check for existing enrolment
        Optional<Enrolment> existing = enrolmentStore.findByStudentAndCourse(studentId, courseId);
        if (existing.isPresent()) {
            Enrolment e = existing.get();
            if (e.isActive()) {
                throw new IllegalArgumentException("Already enrolled in this course");
            }
            // If dropped, reactivate
            e.setStatus("ACTIVE");
            return enrolmentStore.update(e).orElseThrow(() ->
                    new IllegalStateException("Failed to reactivate enrolment"));
        }

        // Check capacity
        long activeCount = enrolmentStore.findActiveByCourseId(courseId).size();
        if (activeCount >= course.getCapacity()) {
            throw new IllegalArgumentException("Course is full (capacity: " + course.getCapacity() + ")");
        }

        // Create enrolment
        Enrolment enrolment = new Enrolment();
        enrolment.setStudentId(studentId);
        enrolment.setCourseId(courseId);
        enrolment.setStatus("ACTIVE");
        return enrolmentStore.create(enrolment);
    }

    /** Drop (withdraw) from a course. */
    public boolean drop(String enrolmentId) {
        return enrolmentStore.drop(enrolmentId);
    }

    public Optional<Enrolment> findById(String id) {
        return enrolmentStore.findById(id);
    }

    public Optional<Enrolment> findByStudentAndCourse(String studentId, String courseId) {
        return enrolmentStore.findByStudentAndCourse(studentId, courseId);
    }

    /** All enrolments for a student (including dropped). */
    public List<Enrolment> findByStudentId(String studentId) {
        return enrolmentStore.findByStudentId(studentId);
    }

    /** Active enrolments for a student. */
    public List<Enrolment> findActiveByStudentId(String studentId) {
        return enrolmentStore.findActiveByStudentId(studentId);
    }

    /** All enrolments for a course. */
    public List<Enrolment> findByCourseId(String courseId) {
        return enrolmentStore.findByCourseId(courseId);
    }

    /** Active enrolments for a course. */
    public List<Enrolment> findActiveByCourseId(String courseId) {
        return enrolmentStore.findActiveByCourseId(courseId);
    }

    public List<Enrolment> findAll() {
        return enrolmentStore.findAll();
    }

    public long count() {
        return enrolmentStore.count();
    }
}