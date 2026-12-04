package com.skillhub.model;

import java.io.Serializable;

public final class Trainer implements Serializable {
    private static final long serialVersionUID = 1L;
    private final String id;
    private final String name;
    private final String speciality;
    private final String email;
    private final String bio;

    public Trainer(String id, String name, String speciality, String email, String bio) {
        this.id = id;
        this.name = name;
        this.speciality = speciality;
        this.email = email;
        this.bio = bio;
    }

    public String getId() { return id; }
    public String getName() { return name; }
    public String getSpeciality() { return speciality; }
    public String getEmail() { return email; }
    public String getBio() { return bio; }
}
