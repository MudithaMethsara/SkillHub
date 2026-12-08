/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

import java.io.Serializable;

/**
 *
 * @author RedWolf
 */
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

    public int getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public String getDescription() {
        return description;
    }

    public String getTrainerName() {
        return trainerName;
    }
}
