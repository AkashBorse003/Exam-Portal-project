package com.exam.examportal.config;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class LegacyAwarePasswordEncoderTest {

    private final LegacyAwarePasswordEncoder encoder = new LegacyAwarePasswordEncoder();

    @Test
    void newPasswordsAreStoredAsBcryptAndCanBeVerified() {
        String encoded = encoder.encode("ExamPortal@123");

        assertTrue(encoded.startsWith("$2"));
        assertTrue(encoder.matches("ExamPortal@123", encoded));
        assertFalse(encoder.matches("WrongPassword", encoded));
        assertFalse(encoder.upgradeEncoding(encoded));
    }

    @Test
    void legacyPlaintextPasswordsCanBeVerifiedAndAreMarkedForUpgrade() {
        assertTrue(encoder.matches("old-password", "old-password"));
        assertFalse(encoder.matches("wrong-password", "old-password"));
        assertTrue(encoder.upgradeEncoding("old-password"));
    }
}
