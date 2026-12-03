package com.exam.examportal.service.auth;

import com.exam.examportal.dto.auth.PasswordResetRequest;
import com.exam.examportal.dto.auth.OtpVerifyRequest;
import com.exam.examportal.entity.AuthOtp;
import com.exam.examportal.entity.User;
import com.exam.examportal.repo.AuthOtpRepository;
import com.exam.examportal.repo.UserRepository;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.Locale;
import java.util.regex.Pattern;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class AuthFlowService {
    private static final String VERIFY = "EMAIL_VERIFY";
    private static final String RESET = "PASSWORD_RESET";
    private static final Pattern EMAIL = Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");
    private final AuthOtpRepository otpRepository;
    private final UserRepository userRepository;
    private final JavaMailSender mailSender;
    private final PasswordEncoder passwordEncoder;
    private final SecureRandom random = new SecureRandom();
    @Value("${spring.mail.username:}") private String fromAddress;

    public AuthFlowService(AuthOtpRepository otpRepository, UserRepository userRepository,
            JavaMailSender mailSender, PasswordEncoder passwordEncoder) {
        this.otpRepository = otpRepository; this.userRepository = userRepository;
        this.mailSender = mailSender; this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public void sendVerification(String rawEmail) {
        String email = normalize(rawEmail);
        User user = userRepository.findByEmail(email);
        if (user == null) throw new IllegalArgumentException("No account is registered with this email");
        if (user.isEmailVerified()) throw new IllegalArgumentException("Email is already verified");
        issue(email, VERIFY, "Verify your Exam Portal email", "Use this OTP to verify your email: ");
    }

    @Transactional(noRollbackFor = IllegalArgumentException.class)
    public void verifyEmail(OtpVerifyRequest request) {
        AuthOtp otp = validateOtp(request.getEmail(), request.getOtp(), VERIFY);
        User user = userRepository.findByEmail(otp.getEmail());
        if (user == null) throw new IllegalArgumentException("Account not found");
        user.setEmailVerified(true);
        userRepository.save(user);
        otp.setConsumedAt(LocalDateTime.now()); otpRepository.save(otp);
    }

    @Transactional
    public void requestPasswordReset(String rawEmail) {
        String email = normalize(rawEmail);
        // Avoid disclosing whether an account exists. Send only for a registered email.
        if (userRepository.findByEmail(email) != null) {
            issue(email, RESET, "Exam Portal password reset", "Use this OTP to reset your password: ");
        }
    }

    @Transactional(noRollbackFor = IllegalArgumentException.class)
    public void resetPassword(PasswordResetRequest request) {
        if (request.getNewPassword() == null || request.getNewPassword().length() < 10
                || request.getNewPassword().length() > 72) {
            throw new IllegalArgumentException("Password must contain 10 to 72 characters");
        }
        AuthOtp otp = validateOtp(request.getEmail(), request.getOtp(), RESET);
        User user = userRepository.findByEmail(otp.getEmail());
        if (user == null) throw new IllegalArgumentException("Invalid reset request");
        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
        otp.setConsumedAt(LocalDateTime.now()); otpRepository.save(otp);
    }

    private void issue(String email, String purpose, String subject, String body) {
        LocalDateTime now = LocalDateTime.now();
        AuthOtp previous = otpRepository.findTopByEmailAndPurposeAndConsumedAtIsNullOrderByCreatedAtDesc(email, purpose).orElse(null);
        if (previous != null && previous.getCreatedAt().isAfter(now.minusSeconds(60)))
            throw new IllegalArgumentException("Please wait 60 seconds before requesting another OTP");
        String code = String.format(Locale.ROOT, "%06d", random.nextInt(1000000));
        AuthOtp otp = new AuthOtp(); otp.setEmail(email); otp.setPurpose(purpose);
        otp.setCodeHash(passwordEncoder.encode(code)); otp.setExpiresAt(now.plusMinutes(10));
        otp.setCreatedAt(now); otp.setAttempts(0); otpRepository.save(otp);
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            if (fromAddress != null && !fromAddress.trim().isEmpty()) message.setFrom(fromAddress);
            message.setTo(email); message.setSubject(subject);
            message.setText(body + code + "\nThis code expires in 10 minutes. If you did not request it, ignore this email.");
            mailSender.send(message);
        } catch (RuntimeException ex) {
            otp.setConsumedAt(now); otpRepository.save(otp);
            throw new IllegalStateException("Email delivery failed. Check SMTP configuration and try again.");
        }
    }

    private AuthOtp validateOtp(String rawEmail, String code, String purpose) {
        String email = normalize(rawEmail);
        if (code == null || !code.matches("\\d{6}")) throw new IllegalArgumentException("Invalid or expired OTP");
        AuthOtp otp = otpRepository.findTopByEmailAndPurposeAndConsumedAtIsNullOrderByCreatedAtDesc(email, purpose)
                .orElseThrow(() -> new IllegalArgumentException("Invalid or expired OTP"));
        if (otp.getExpiresAt().isBefore(LocalDateTime.now()) || otp.getAttempts() >= 5) {
            otp.setConsumedAt(LocalDateTime.now()); otpRepository.save(otp);
            throw new IllegalArgumentException("Invalid or expired OTP");
        }
        otp.setAttempts(otp.getAttempts() + 1); otpRepository.save(otp);
        if (!passwordEncoder.matches(code, otp.getCodeHash())) throw new IllegalArgumentException("Invalid or expired OTP");
        return otp;
    }

    private String normalize(String raw) {
        if (raw == null) throw new IllegalArgumentException("Email is required");
        String email = raw.trim().toLowerCase(Locale.ROOT);
        if (!EMAIL.matcher(email).matches() || email.length() > 190) throw new IllegalArgumentException("Enter a valid email address");
        return email;
    }
}
