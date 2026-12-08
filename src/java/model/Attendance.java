package model;

import java.io.Serializable;
import java.util.Date;

public class Attendance implements Serializable {

    private int studentId;
    private int courseId;
    private String status;
    private Date markedOn;

    public Attendance(int studentId, int courseId, String status) {
        this.studentId = studentId;
        this.courseId = courseId;
        this.status = status;
        this.markedOn = new Date();
    }

    public int getStudentId() { return studentId; }
    public int getCourseId() { return courseId; }
    public String getStatus() { return status; }
    public Date getMarkedOn() { return markedOn; }
}