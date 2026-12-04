package com.skillhub.model;

import java.io.Serializable;
import java.time.LocalDate;

public final class AttendanceRecord implements Serializable {
    private static final long serialVersionUID = 1L;
    public static final String PRESENT = "PRESENT";
    public static final String LATE = "LATE";
    public static final String ABSENT = "ABSENT";

    private final String id;
    private final String courseId;
    private final String studentId;
    private final LocalDate date;
    private final String status;
    private final String markedBy;

    public AttendanceRecord(String id, String courseId, String studentId,
                            LocalDate date, String status, String markedBy) {
        this.id = id;
        this.courseId = courseId;
        this.studentId = studentId;
        this.date = date;
        this.status = status;
        this.markedBy = markedBy;
    }

    public static boolean isValidStatus(String s) {
        return PRESENT.equals(s) || LATE.equals(s) || ABSENT.equals(s);
    }

    public String getId() { return id; }
    public String getCourseId() { return courseId; }
    public String getStudentId() { return studentId; }
    public LocalDate getDate() { return date; }
    public String getStatus() { return status; }
    public String getMarkedBy() { return markedBy; }
}
