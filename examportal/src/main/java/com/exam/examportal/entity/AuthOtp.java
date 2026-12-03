package com.exam.examportal.entity;

import java.time.LocalDateTime;
import javax.persistence.*;

@Entity
@Table(name = "auth_otp", indexes = {
    @Index(name = "idx_auth_otp_email_purpose", columnList = "email,purpose")
})
public class AuthOtp {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(nullable = false, length = 190) private String email;
    @Column(nullable = false, length = 32) private String purpose;
    @Column(nullable = false, length = 100) private String codeHash;
    @Column(nullable = false) private LocalDateTime expiresAt;
    private LocalDateTime consumedAt;
    @Column(nullable = false) private int attempts;
    @Column(nullable = false) private LocalDateTime createdAt;

    public Long getId() { return id; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPurpose() { return purpose; }
    public void setPurpose(String purpose) { this.purpose = purpose; }
    public String getCodeHash() { return codeHash; }
    public void setCodeHash(String codeHash) { this.codeHash = codeHash; }
    public LocalDateTime getExpiresAt() { return expiresAt; }
    public void setExpiresAt(LocalDateTime expiresAt) { this.expiresAt = expiresAt; }
    public LocalDateTime getConsumedAt() { return consumedAt; }
    public void setConsumedAt(LocalDateTime consumedAt) { this.consumedAt = consumedAt; }
    public int getAttempts() { return attempts; }
    public void setAttempts(int attempts) { this.attempts = attempts; }
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}
