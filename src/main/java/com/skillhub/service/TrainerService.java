package com.skillhub.service;

import com.skillhub.model.Trainer;
import com.skillhub.model.User;
import com.skillhub.model.Role;
import com.skillhub.store.TrainerStore;
import com.skillhub.store.UserStore;
import com.skillhub.util.PasswordUtil;
import com.skillhub.util.ValidationUtil;

import java.util.List;
import java.util.Optional;

/**
 * Business logic for Trainer management.
 * <p>
 * Creates Trainer profile linked to a User (role=TRAINER).
 */
public class TrainerService {

    private final TrainerStore trainerStore;
    private final UserStore userStore;

    public TrainerService(TrainerStore trainerStore, UserStore userStore) {
        this.trainerStore = trainerStore;
        this.userStore = userStore;
    }

    /** Create a new trainer with associated user account. */
    public Trainer create(Trainer trainer) {
        // Trainer must have a userId linking to a User with role TRAINER
        if (trainer.getUserId() == null) {
            throw new IllegalArgumentException("Trainer must have a userId");
        }
        Optional<User> userOpt = userStore.findById(trainer.getUserId());
        if (userOpt.isEmpty()) {
            throw new IllegalArgumentException("User not found: " + trainer.getUserId());
        }
        User user = userOpt.get();
        if (user.getRole() != Role.TRAINER) {
            throw new IllegalArgumentException("User must have TRAINER role");
        }
        if (trainerStore.findByUserId(user.getId()).isPresent()) {
            throw new IllegalArgumentException("Trainer profile already exists for this user");
        }
        if (trainer.getId() == null || trainer.getId().isBlank()) {
            trainer.setId(java.util.UUID.randomUUID().toString());
        }
        return trainerStore.create(trainer);
    }

    /** Create trainer + user in one transaction (for admin UI). */
    public Trainer createWithUser(String username, String plainPassword, String fullName,
                                   String email, String specialisation) {
        // Create User
        User user = new User();
        user.setUsername(username);
        user.setPasswordHash(plainPassword); // will be hashed by UserService
        user.setFullName(fullName);
        user.setEmail(email);
        user.setRole(Role.TRAINER);

        // We need UserService to hash password; but to avoid circular deps,
        // we hash directly here.
        String hashed = PasswordUtil.hash(plainPassword);
        user.setPasswordHash(hashed);
        user.setSalt(PasswordUtil.extractSalt(hashed));

        User createdUser = userStore.create(user);

        // Create Trainer
        Trainer trainer = new Trainer();
        trainer.setUserId(createdUser.getId());
        trainer.setSpecialisation(specialisation);
        return trainerStore.create(trainer);
    }

    public Optional<Trainer> findById(String id) {
        return trainerStore.findById(id);
    }

    public Optional<Trainer> findByUserId(String userId) {
        return trainerStore.findByUserId(userId);
    }

    public List<Trainer> findAll() {
        return trainerStore.findAll();
    }

    public Optional<Trainer> update(Trainer trainer) {
        return trainerStore.update(trainer);
    }

    public boolean delete(String id) {
        return trainerStore.delete(id);
    }

    public long count() {
        return trainerStore.count();
    }
}