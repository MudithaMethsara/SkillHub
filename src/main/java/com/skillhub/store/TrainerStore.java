package com.skillhub.store;

import com.skillhub.model.Trainer;
import java.util.List;
import java.util.Optional;

/**
 * DAO interface for Trainer persistence.
 */
public interface TrainerStore {

    Trainer create(Trainer trainer);

    Optional<Trainer> findById(String id);

    /** Find by userId (FK to User). */
    Optional<Trainer> findByUserId(String userId);

    List<Trainer> findAll();

    Optional<Trainer> update(Trainer trainer);

    boolean delete(String id);

    long count();
}