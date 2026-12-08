package model;

import java.io.Serializable;

public class Course implements Serializable {

    private int id;
    private String name;
    private String description;
    private String trainerName;

    public Course(int id, String name, String description, String trainerName) {
        this.id = id;
        this.name = name;
        this.description = description;
        this.trainerName = trainerName;
    }

    public int getId() { return id; }
    public String getName() { return name; }
    public String getDescription() { return description; }
    public String getTrainerName() { return trainerName; }
}