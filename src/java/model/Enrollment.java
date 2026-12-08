package model;

import java.io.Serializable;
import java.util.Date;

public class Enrollment implements Serializable {

    private int studentId;
    private int courseId;
    private Date enrolledOn;

    public Enrollment(int studentId, int courseId) {
        this.studentId = studentId;
        this.courseId = courseId;
        this.enrolledOn = new Date();
    }

    public int getStudentId() { return studentId; }
    public int getCourseId() { return courseId; }
    public Date getEnrolledOn() { return enrolledOn; }
}