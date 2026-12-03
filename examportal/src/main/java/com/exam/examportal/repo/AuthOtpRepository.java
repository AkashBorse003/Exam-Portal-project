package com.exam.examportal.repo;

import com.exam.examportal.entity.AuthOtp;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AuthOtpRepository extends JpaRepository<AuthOtp, Long> {
    Optional<AuthOtp> findTopByEmailAndPurposeAndConsumedAtIsNullOrderByCreatedAtDesc(String email, String purpose);
}
