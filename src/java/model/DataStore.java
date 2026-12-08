/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author RedWolf
 */
public class DataStore {

    private List<User> users = new ArrayList<>();
    private List<Course> courses = new ArrayList<>();
    private List<Enrollment> enrollments = new ArrayList<>();
    private List<Attendance> attendanceRecords = new ArrayList<>();

    private int nextUserId = 1;
    private int nextCourseId = 1;

    public void seedDemoData() {
        users.add(new User(nextUserId++, "admin", "admin123", "System Administrator", "ADMIN"));
        users.add(new User(nextUserId++, "trainer1", "train123", "Nadeesha Perera", "TRAINER"));
        users.add(new User(nextUserId++, "student1", "stud123", "Kasun Silva", "STUDENT"));

        courses.add(new Course(nextCourseId++, "Java EE Web Development",
                "Servlets, JSP, session management and deployment.", "Nadeesha Perera"));
        courses.add(new Course(nextCourseId++, "Business Communication",
                "Professional writing and workplace communication skills.", "Nadeesha Perera"));
        courses.add(new Course(nextCourseId++, "Data Analytics Fundamentals",
                "Introduction to data analysis using spreadsheets and BI tools.", "Nadeesha Perera"));
    }

    public User findUserByUsername(String username) {
        for (User u : users) {
            if (u.getUsername().equalsIgnoreCase(username)) {
                return u;
            }
        }
        return null;
    }

    public User findUserById(int id) {
        for (User u : users) {
            if (u.getId() == id) {
                return u;
            }
        }
        return null;
    }

    public boolean registerStudent(String username, String password, String fullName) {
        if (findUserByUsername(username) != null) {
            return false;
        }
        users.add(new User(nextUserId++, username, password, fullName, "STUDENT"));
        return true;
    }

    public Course findCourseById(int id) {
        for (Course c : courses) {
            if (c.getId() == id) {
                return c;
            }
        }
        return null;
    }

    public void enrollStudent(int studentId, int courseId) {
        for (Enrollment e : enrollments) {
            if (e.getStudentId() == studentId && e.getCourseId() == courseId) {
                return;
            }
        }
        enrollments.add(new Enrollment(studentId, courseId));
    }

    public List<Course> getCoursesForStudent(int studentId) {
        List<Course> result = new ArrayList<>();
        for (Enrollment e : enrollments) {
            if (e.getStudentId() == studentId) {
                result.add(findCourseById(e.getCourseId()));
            }
        }
        return result;
    }

    public void markAttendance(int studentId, int courseId, String status) {
        attendanceRecords.add(new Attendance(studentId, courseId, status));
    }

    public List<Attendance> getAttendanceForCourse(int courseId) {
        List<Attendance> result = new ArrayList<>();
        for (Attendance a : attendanceRecords) {
            if (a.getCourseId() == courseId) {
                result.add(a);
            }
        }
        return result;
    }

    public List<User> getUsers() {
        return users;
    }

    public List<Course> getCourses() {
        return courses;
    }

    public List<Enrollment> getEnrollments() {
        return enrollments;
    }

    public List<Attendance> getAttendanceRecords() {
        return attendanceRecords;
    }
}
