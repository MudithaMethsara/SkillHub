package com.skillhub.store;

import com.skillhub.model.AttendanceRecord;
import com.skillhub.model.Course;
import com.skillhub.model.Enrolment;
import com.skillhub.model.Role;
import com.skillhub.model.Student;
import com.skillhub.model.Trainer;
import com.skillhub.model.User;
import com.skillhub.util.PasswordUtil;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Thread-safe, in-memory "repository" shared through the ServletContext (application scope).
 * No database is used: ConcurrentHashMap / CopyOnWriteArrayList hold the data and compound
 * operations (enrol, register, mark attendance) are guarded by a single lock.
 */
public class DataStore {

    private final Map<String, User> users = new ConcurrentHashMap<>();
    private final Map<String, Student> students = new ConcurrentHashMap<>();
    private final Map<String, Trainer> trainers = new ConcurrentHashMap<>();
    private final Map<String, Course> courses = new ConcurrentHashMap<>();
    private final List<Enrolment> enrolments = new CopyOnWriteArrayList<>();
    private final List<AttendanceRecord> attendance = new CopyOnWriteArrayList<>();

    private final AtomicInteger studentSeq = new AtomicInteger(0);
    private final AtomicInteger trainerSeq = new AtomicInteger(0);
    private final AtomicInteger courseSeq = new AtomicInteger(100);
    private final AtomicInteger attendanceSeq = new AtomicInteger(0);
    private final Object lock = new Object();

    // ---------------------------------------------------------------- users

    public void addUser(String username, String rawPassword, String fullName, Role role, String refId) {
        users.put(username.toLowerCase(), new User(username, PasswordUtil.hash(rawPassword), fullName, role, refId));
    }

    public User authenticate(String username, String rawPassword) {
        if (username == null || rawPassword == null) {
            return null;
        }
        User u = users.get(username.toLowerCase());
        if (u != null && PasswordUtil.matches(rawPassword, u.getPasswordHash())) {
            return u;
        }
        return null;
    }

    public boolean usernameTaken(String username) {
        return username != null && users.containsKey(username.toLowerCase());
    }

    // ------------------------------------------------------------- students

    public Student registerStudent(String fullName, String email, String phone, String interest,
                                   String username, String rawPassword) {
        synchronized (lock) {
            if (usernameTaken(username)) {
                throw new IllegalArgumentException("Username already taken.");
            }
            String id = String.format("S%03d", studentSeq.incrementAndGet());
            Student s = new Student(id, fullName, email, phone, interest, username, LocalDate.now());
            students.put(id, s);
            addUser(username, rawPassword, fullName, Role.STUDENT, id);
            return s;
        }
    }

    public Student getStudent(String id) { return id == null ? null : students.get(id); }

    public List<Student> getStudents() {
        List<Student> list = new ArrayList<>(students.values());
        list.sort(Comparator.comparing(Student::getId));
        return list;
    }

    public void updateStudentContact(String id, String email, String phone) {
        Student s = students.get(id);
        if (s != null) {
            s.setEmail(email);
            s.setPhone(phone);
        }
    }

    // ------------------------------------------------------------- trainers

    public Trainer addTrainer(String name, String speciality, String email, String bio) {
        String id = String.format("T%03d", trainerSeq.incrementAndGet());
        Trainer t = new Trainer(id, name, speciality, email, bio);
        trainers.put(id, t);
        return t;
    }

    public Trainer getTrainer(String id) { return id == null ? null : trainers.get(id); }

    public List<Trainer> getTrainers() {
        List<Trainer> list = new ArrayList<>(trainers.values());
        list.sort(Comparator.comparing(Trainer::getId));
        return list;
    }

    // -------------------------------------------------------------- courses

    public Course addCourse(String title, String category, String description,
                            int weeks, double fee, int capacity, String trainerId) {
        String id = "C" + courseSeq.incrementAndGet();
        Course c = new Course(id, title, category, description, weeks, fee, capacity,
                trainerId != null && trainers.containsKey(trainerId) ? trainerId : null);
        courses.put(id, c);
        return c;
    }

    public Course getCourse(String id) { return id == null ? null : courses.get(id); }

    public List<Course> getCourses() {
        List<Course> list = new ArrayList<>(courses.values());
        list.sort(Comparator.comparing(Course::getId));
        return list;
    }

    public boolean assignTrainer(String courseId, String trainerId) {
        Course c = getCourse(courseId);
        if (c == null || getTrainer(trainerId) == null) {
            return false;
        }
        c.setTrainerId(trainerId);
        return true;
    }

    public List<Course> coursesForTrainer(String trainerId) {
        List<Course> list = new ArrayList<>();
        for (Course c : getCourses()) {
            if (trainerId != null && trainerId.equals(c.getTrainerId())) {
                list.add(c);
            }
        }
        return list;
    }

    // ----------------------------------------------------------- enrolments

    /** @return null on success, otherwise a human readable error message. */
    public String enrol(String studentId, String courseId) {
        synchronized (lock) {
            Student s = getStudent(studentId);
            Course c = getCourse(courseId);
            if (s == null || c == null) {
                return "Student or course not found.";
            }
            if (isEnrolled(studentId, courseId)) {
                return "You are already enrolled in " + c.getTitle() + ".";
            }
            if (enrolledCount(courseId) >= c.getCapacity()) {
                return c.getTitle() + " is full.";
            }
            enrolments.add(new Enrolment(studentId, courseId, LocalDate.now()));
            return null;
        }
    }

    public boolean drop(String studentId, String courseId) {
        synchronized (lock) {
            return enrolments.removeIf(e -> e.getStudentId().equals(studentId) && e.getCourseId().equals(courseId));
        }
    }

    public boolean isEnrolled(String studentId, String courseId) {
        for (Enrolment e : enrolments) {
            if (e.getStudentId().equals(studentId) && e.getCourseId().equals(courseId)) {
                return true;
            }
        }
        return false;
    }

    public int enrolledCount(String courseId) {
        int n = 0;
        for (Enrolment e : enrolments) {
            if (e.getCourseId().equals(courseId)) {
                n++;
            }
        }
        return n;
    }

    public int getEnrolmentCount() { return enrolments.size(); }

    public Map<String, Integer> enrolmentCounts() {
        Map<String, Integer> map = new HashMap<>();
        for (Course c : courses.values()) {
            map.put(c.getId(), enrolledCount(c.getId()));
        }
        return map;
    }

    public List<Course> coursesForStudent(String studentId) {
        List<Course> list = new ArrayList<>();
        for (Course c : getCourses()) {
            if (isEnrolled(studentId, c.getId())) {
                list.add(c);
            }
        }
        return list;
    }

    public List<Student> studentsInCourse(String courseId) {
        List<Student> list = new ArrayList<>();
        for (Enrolment e : enrolments) {
            if (e.getCourseId().equals(courseId)) {
                Student s = students.get(e.getStudentId());
                if (s != null) {
                    list.add(s);
                }
            }
        }
        list.sort(Comparator.comparing(Student::getId));
        return list;
    }

    public List<Student> studentsForTrainer(String trainerId) {
        Set<String> ids = new HashSet<>();
        for (Course c : coursesForTrainer(trainerId)) {
            for (Student s : studentsInCourse(c.getId())) {
                ids.add(s.getId());
            }
        }
        List<Student> list = new ArrayList<>();
        for (String id : ids) {
            list.add(students.get(id));
        }
        list.sort(Comparator.comparing(Student::getId));
        return list;
    }

    // ----------------------------------------------------------- attendance

    public void markAttendance(String courseId, LocalDate date, String studentId, String status, String markedBy) {
        synchronized (lock) {
            attendance.removeIf(a -> a.getCourseId().equals(courseId)
                    && a.getStudentId().equals(studentId) && a.getDate().equals(date));
            attendance.add(new AttendanceRecord(String.format("A%04d", attendanceSeq.incrementAndGet()),
                    courseId, studentId, date, status, markedBy));
        }
    }

    /** Attendance of one course on one date, keyed by student id. */
    public Map<String, AttendanceRecord> attendanceOn(String courseId, LocalDate date) {
        Map<String, AttendanceRecord> map = new HashMap<>();
        for (AttendanceRecord a : attendance) {
            if (a.getCourseId().equals(courseId) && a.getDate().equals(date)) {
                map.put(a.getStudentId(), a);
            }
        }
        return map;
    }

    public List<AttendanceRecord> attendanceForCourse(String courseId) {
        List<AttendanceRecord> list = new ArrayList<>();
        for (AttendanceRecord a : attendance) {
            if (a.getCourseId().equals(courseId)) {
                list.add(a);
            }
        }
        list.sort(Comparator.comparing(AttendanceRecord::getDate).reversed()
                .thenComparing(AttendanceRecord::getStudentId));
        return list;
    }

    public List<AttendanceRecord> attendanceForStudent(String studentId) {
        List<AttendanceRecord> list = new ArrayList<>();
        for (AttendanceRecord a : attendance) {
            if (a.getStudentId().equals(studentId)) {
                list.add(a);
            }
        }
        list.sort(Comparator.comparing(AttendanceRecord::getDate).reversed());
        return list;
    }

    public int attendanceMarkedOn(LocalDate date) {
        int n = 0;
        for (AttendanceRecord a : attendance) {
            if (a.getDate().equals(date)) {
                n++;
            }
        }
        return n;
    }

    // -------------------------------------------------------------- summary

    public int getStudentCount() { return students.size(); }
    public int getTrainerCount() { return trainers.size(); }
    public int getCourseCount() { return courses.size(); }

    public List<Student> recentStudents(int limit) {
        List<Student> all = getStudents();
        Collections.reverse(all);
        return all.size() > limit ? new ArrayList<>(all.subList(0, limit)) : all;
    }
}
