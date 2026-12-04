package com.skillhub.store;

import com.skillhub.model.AttendanceRecord;
import com.skillhub.model.Role;
import com.skillhub.model.Student;

import java.time.LocalDate;

/** Seeds demo accounts, trainers, programmes, enrolments and attendance at start-up. */
public final class SeedData {

    private SeedData() { }

    public static void populate(DataStore s) {
        // Trainers (ids T001..T004)
        s.addTrainer("Dr. Amelia Hart", "Software Engineering", "amelia.hart@skillhub.example",
                "15 years building enterprise Java systems; author of several web-development courses.");
        s.addTrainer("Daniel Okoye", "Data & Analytics", "daniel.okoye@skillhub.example",
                "Data scientist who teaches practical analytics with Python and visualisation tools.");
        s.addTrainer("Priya Nair", "Business & Leadership", "priya.nair@skillhub.example",
                "PMP-certified programme manager and leadership coach.");
        s.addTrainer("Marcus Chen", "Cloud & Security", "marcus.chen@skillhub.example",
                "Cloud architect and security consultant with a DevOps focus.");

        // Programmes (ids C101..C106)
        s.addCourse("Java Web Development (Servlets & JSP)", "Technology",
                "Build secure, session-aware web applications with Servlets, JSP, JSTL, filters and listeners.",
                12, 450, 3, "T001");
        s.addCourse("Python for Data Analytics", "Technology",
                "Clean, analyse and visualise data using Python, pandas and notebooks.",
                10, 400, 25, "T002");
        s.addCourse("Cloud & DevOps Fundamentals", "Technology",
                "Containers, CI/CD pipelines and core cloud services explained hands-on.",
                8, 380, 20, "T004");
        s.addCourse("Cybersecurity Essentials", "Technology",
                "Threats, secure design, authentication and incident-response basics.",
                8, 420, 20, "T004");
        s.addCourse("Project Management Professional Prep", "Business",
                "Plan, run and close projects using recognised frameworks; exam preparation included.",
                6, 350, 30, "T003");
        s.addCourse("Business Communication & Leadership", "Professional Development",
                "Presentation, negotiation and team-leadership skills for emerging leaders.",
                4, 250, 30, "T003");

        // Accounts
        s.addUser("admin", "admin123", "Academy Administrator", Role.ADMIN, null);
        s.addUser("trainer1", "trainer123", "Dr. Amelia Hart", Role.TRAINER, "T001");
        s.addUser("trainer2", "trainer123", "Daniel Okoye", Role.TRAINER, "T002");
        s.addUser("trainer3", "trainer123", "Priya Nair", Role.TRAINER, "T003");
        s.addUser("trainer4", "trainer123", "Marcus Chen", Role.TRAINER, "T004");

        Student s1 = s.registerStudent("Liam Walker", "liam.walker@example.com", "+1 555 0101",
                "Technology", "student1", "student123");
        Student s2 = s.registerStudent("Sofia Mendes", "sofia.mendes@example.com", "+1 555 0102",
                "Business", "student2", "student123");
        Student s3 = s.registerStudent("Noah Fischer", "noah.fischer@example.com", "+1 555 0103",
                "Technology", "student3", "student123");

        // Enrolments (C101 is capacity 3 so "course full" can be demonstrated)
        s.enrol(s1.getId(), "C101");
        s.enrol(s1.getId(), "C102");
        s.enrol(s2.getId(), "C101");
        s.enrol(s2.getId(), "C105");
        s.enrol(s3.getId(), "C102");
        s.enrol(s3.getId(), "C106");

        // Attendance history
        LocalDate today = LocalDate.now();
        LocalDate yesterday = today.minusDays(1);
        s.markAttendance("C101", yesterday, s1.getId(), AttendanceRecord.PRESENT, "trainer1");
        s.markAttendance("C101", yesterday, s2.getId(), AttendanceRecord.LATE, "trainer1");
        s.markAttendance("C101", today, s1.getId(), AttendanceRecord.PRESENT, "trainer1");
        s.markAttendance("C101", today, s2.getId(), AttendanceRecord.ABSENT, "trainer1");
        s.markAttendance("C102", yesterday, s1.getId(), AttendanceRecord.PRESENT, "trainer2");
        s.markAttendance("C102", yesterday, s3.getId(), AttendanceRecord.PRESENT, "trainer2");
    }
}
