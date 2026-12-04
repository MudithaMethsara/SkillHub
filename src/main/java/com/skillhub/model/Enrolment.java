package com.skillhub.model;

import java.io.Serializable;
import java.time.LocalDate;

public final class Enrolment implements Serializable {
    private static final long serialVersionUID = 1L;
    private final String studentId;
    private final String courseId;
    private final LocalDate enrolledOn;

    public Enrolment(String studentId, String courseId, LocalDate enrolledOn) {
        this.studentId = studentId;
        this.courseId = courseId;
        this.enrolledOn = enrolledOn;
    }

    public String getStudentId() { return studentId; }
    public String getCourseId() { return courseId; }
    public LocalDate getEnrolledOn() { return enrolledOn; }
}
