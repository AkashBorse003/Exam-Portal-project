package com.exam.examportal.controller;

import com.exam.examportal.dto.auth.OtpRequest;
import com.exam.examportal.dto.auth.OtpVerifyRequest;
import com.exam.examportal.dto.auth.PasswordResetRequest;
import com.exam.examportal.service.auth.AuthFlowService;
import java.util.Collections;
import java.util.Map;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/auth")
@CrossOrigin("*")
public class AuthFlowController {
    private final AuthFlowService service;
    public AuthFlowController(AuthFlowService service) { this.service = service; }

    @PostMapping("/email/otp")
    public ResponseEntity<?> sendVerification(@RequestBody OtpRequest request) {
        service.sendVerification(request.getEmail());
        return ResponseEntity.ok(message("If the account requires verification, an OTP has been sent."));
    }
    @PostMapping("/email/verify")
    public ResponseEntity<?> verifyEmail(@RequestBody OtpVerifyRequest request) {
        service.verifyEmail(request); return ResponseEntity.ok(message("Email verified successfully."));
    }
    @PostMapping("/password/forgot")
    public ResponseEntity<?> forgotPassword(@RequestBody OtpRequest request) {
        service.requestPasswordReset(request.getEmail());
        return ResponseEntity.ok(message("If the email is registered, password reset instructions have been sent."));
    }
    @PostMapping("/password/reset")
    public ResponseEntity<?> resetPassword(@RequestBody PasswordResetRequest request) {
        service.resetPassword(request); return ResponseEntity.ok(message("Password reset successfully."));
    }
    private Map<String,String> message(String value) { return Collections.singletonMap("message", value); }
}
