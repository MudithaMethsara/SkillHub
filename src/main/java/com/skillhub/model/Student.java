package com.skillhub.model;

import java.io.Serializable;
import java.time.LocalDate;

public final class Student implements Serializable {
    private static final long serialVersionUID = 1L;
    private final String id;
    private final String fullName;
    private final String username;
    private final String programmeInterest;
    private final LocalDate registeredOn;
    private volatile String email;
    private volatile String phone;

    public Student(String id, String fullName, String email, String phone,
                   String programmeInterest, String username, LocalDate registeredOn) {
        this.id = id;
        this.fullName = fullName;
        this.email = email;
        this.phone = phone;
        this.programmeInterest = programmeInterest;
        this.username = username;
        this.registeredOn = registeredOn;
    }

    public String getId() { return id; }
    public String getFullName() { return fullName; }
    public String getUsername() { return username; }
    public String getProgrammeInterest() { return programmeInterest; }
    public LocalDate getRegisteredOn() { return registeredOn; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
}
