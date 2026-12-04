package com.skillhub.model;

import java.io.Serializable;

public final class Course implements Serializable {
    private static final long serialVersionUID = 1L;
    private final String id;
    private final String title;
    private final String category;
    private final String description;
    private final int durationWeeks;
    private final double fee;
    private final int capacity;
    private volatile String trainerId;

    public Course(String id, String title, String category, String description,
                  int durationWeeks, double fee, int capacity, String trainerId) {
        this.id = id;
        this.title = title;
        this.category = category;
        this.description = description;
        this.durationWeeks = durationWeeks;
        this.fee = fee;
        this.capacity = capacity;
        this.trainerId = trainerId;
    }

    public String getId() { return id; }
    public String getTitle() { return title; }
    public String getCategory() { return category; }
    public String getDescription() { return description; }
    public int getDurationWeeks() { return durationWeeks; }
    public double getFee() { return fee; }
    public int getCapacity() { return capacity; }
    public String getTrainerId() { return trainerId; }
    public void setTrainerId(String trainerId) { this.trainerId = trainerId; }
}
