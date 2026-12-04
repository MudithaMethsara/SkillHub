package com.skillhub.service;

import com.skillhub.model.Student;
import com.skillhub.model.User;
import com.skillhub.model.Role;
import com.skillhub.store.StudentStore;
import com.skillhub.store.UserStore;
import com.skillhub.util.PasswordUtil;
import com.skillhub.util.ValidationUtil;

import java.util.List;
import java.util.Optional;

/**
 * Business logic for Student management.
 * <p>
 * Creates Student profile linked to a User (role=STUDENT).
 * Supports self-registration.
 */
public class StudentService {

    private final StudentStore studentStore;
    private final UserStore userStore;

    public StudentService(StudentStore studentStore, UserStore userStore) {
        this.studentStore = studentStore;
        this.userStore = userStore;
    }

    /** Create a new student with associated user account (self-registration). */
    public Student createWithUser(String username, String plainPassword, String fullName,
                                   String email, String studentNumber) {
        validateRegistration(username, plainPassword, fullName, email, studentNumber);

        // Create User
        User user = new User();
        user.setUsername(username);
        String hashed = PasswordUtil.hash(plainPassword);
        user.setPasswordHash(hashed);
        user.setSalt(PasswordUtil.extractSalt(hashed));
        user.setFullName(fullName);
        user.setEmail(email);
        user.setRole(Role.STUDENT);

        User createdUser = userStore.create(user);

        // Create Student
        Student student = new Student();
        student.setUserId(createdUser.getId());
        student.setStudentNumber(studentNumber);
        return studentStore.create(student);
    }

    /** Create student profile for existing user (admin use). */
    public Student create(Student student) {
        if (student.getUserId() == null) {
            throw new IllegalArgumentException("Student must have a userId");
        }
        Optional<User> userOpt = userStore.findById(student.getUserId());
        if (userOpt.isEmpty()) {
            throw new IllegalArgumentException("User not found: " + student.getUserId());
        }
        User user = userOpt.get();
        if (user.getRole() != Role.STUDENT) {
            throw new IllegalArgumentException("User must have STUDENT role");
        }
        if (studentStore.findByUserId(user.getId()).isPresent()) {
            throw new IllegalArgumentException("Student profile already exists for this user");
        }
        if (student.getId() == null || student.getId().isBlank()) {
            student.setId(java.util.UUID.randomUUID().toString());
        }
        validateStudentNumber(student.getStudentNumber());
        return studentStore.create(student);
    }

    public Optional<Student> findById(String id) {
        return studentStore.findById(id);
    }

    public Optional<Student> findByUserId(String userId) {
        return studentStore.findByUserId(userId);
    }

    public Optional<Student> findByStudentNumber(String studentNumber) {
        return studentStore.findByStudentNumber(studentNumber);
    }

    public List<Student> findAll() {
        return studentStore.findAll();
    }

    public Optional<Student> update(Student student) {
        validateStudentNumber(student.getStudentNumber());
        return studentStore.update(student);
    }

    public boolean delete(String id) {
        return studentStore.delete(id);
    }

    public long count() {
        return studentStore.count();
    }

    private void validateRegistration(String username, String password, String fullName,
                                      String email, String studentNumber) {
        if (!ValidationUtil.isValidUsername(username)) {
            throw new IllegalArgumentException("Invalid username (3-30 chars, alphanumeric, underscore, hyphen)");
        }
        if (!ValidationUtil.isValidPassword(password, 8)) {
            throw new IllegalArgumentException("Password must be at least 8 characters");
        }
        if (!ValidationUtil.isValidFullName(fullName)) {
            throw new IllegalArgumentException("Full name required (max 100 chars)");
        }
        if (!ValidationUtil.isValidEmail(email)) {
            throw new IllegalArgumentException("Invalid email format");
        }
        validateStudentNumber(studentNumber);
    }

    private void validateStudentNumber(String studentNumber) {
        if (!ValidationUtil.isValidStudentNumber(studentNumber)) {
            throw new IllegalArgumentException("Invalid student number (format: STU followed by digits, e.g., STU1000)");
        }
    }
}