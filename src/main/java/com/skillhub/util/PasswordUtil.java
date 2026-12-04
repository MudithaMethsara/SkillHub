package com.skillhub.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * Password hashing utilities using SHA-256 with per-user salt.
 * <p>
 * <b>Why not bcrypt?</b> This assessment prohibits external dependencies.
 * SHA-256 + salt demonstrates the <i>principle</i> of salted hashing:
 * <ul>
 *   <li>Salt prevents rainbow-table attacks</li>
 *   <li>Per-user salt prevents identical passwords having identical hashes</li>
 *   <li>In production, use bcrypt/Argon2/PBKDF2 via Spring Security or similar</li>
 * </ul>
 * <p>
 * Storage format: {@code salt:hash} (both Base64-encoded), separated by colon.
 * Example: {@code "dGhpcyBpcyBhIHNhbHQ=:5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8"}
 */
public final class PasswordUtil {

    private static final String ALGORITHM = "SHA-256";
    private static final int SALT_BYTES = 16; // 128-bit salt
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private PasswordUtil() { /* utility */ }

    /**
     * Hashes a plain-text password with a freshly generated random salt.
     * @return Base64(salt) + ":" + Base64(SHA-256(salt + password))
     */
    public static String hash(String plainPassword) {
        byte[] salt = new byte[SALT_BYTES];
        SECURE_RANDOM.nextBytes(salt);
        byte[] hash = hashWithSalt(plainPassword, salt);
        return Base64.getEncoder().encodeToString(salt) + ":" + Base64.getEncoder().encodeToString(hash);
    }

    /**
     * Verifies a plain-text password against a stored {@code salt:hash} string.
     */
    public static boolean verify(String plainPassword, String storedSaltHash) {
        if (storedSaltHash == null || !storedSaltHash.contains(":")) {
            return false;
        }
        String[] parts = storedSaltHash.split(":", 2);
        byte[] salt = Base64.getDecoder().decode(parts[0]);
        byte[] expectedHash = Base64.getDecoder().decode(parts[1]);
        byte[] actualHash = hashWithSalt(plainPassword, salt);
        return MessageDigest.isEqual(expectedHash, actualHash); // constant-time comparison
    }

    /**
     * Extracts the salt portion from a stored {@code salt:hash} string.
     * Used if you need to store salt separately in the User model.
     */
    public static String extractSalt(String storedSaltHash) {
        if (storedSaltHash == null || !storedSaltHash.contains(":")) {
            return null;
        }
        return storedSaltHash.split(":", 2)[0];
    }

    /**
     * Computes SHA-256(salt || password) where || is concatenation.
     */
    private static byte[] hashWithSalt(String password, byte[] salt) {
        try {
            MessageDigest md = MessageDigest.getInstance(ALGORITHM);
            md.update(salt);
            return md.digest(password.getBytes(StandardCharsets.UTF_8));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 not available", e);
        }
    }

    /**
     * Generates a secure random token (e.g., for CSRF, password reset).
     */
    public static String generateToken(int byteLength) {
        byte[] bytes = new byte[byteLength];
        SECURE_RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }
}