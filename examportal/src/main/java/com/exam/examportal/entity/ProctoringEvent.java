package com.exam.examportal.entity;

import com.exam.examportal.entity.exam.ExamAttempt;
import java.time.LocalDateTime;
import javax.persistence.*;
import com.fasterxml.jackson.annotation.JsonIgnore;

@Entity
@Table(name = "proctoring_events", indexes = {
    @Index(name = "idx_proctor_attempt_time", columnList = "attempt_id, occurred_at")
})
public class ProctoringEvent {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @JsonIgnore
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "attempt_id", nullable = false)
    private ExamAttempt attempt;
    @Column(nullable = false, length = 150)
    private String username;
    @Column(nullable = false, length = 80)
    private String eventType;
    @Column(length = 2000)
    private String details;
    @Column(name = "occurred_at", nullable = false)
    private LocalDateTime occurredAt = LocalDateTime.now();

    public Long getId() { return id; }
    public ExamAttempt getAttempt() { return attempt; }
    public Long getAttemptId() { return attempt == null ? null : attempt.getId(); }
    public void setAttempt(ExamAttempt attempt) { this.attempt = attempt; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getEventType() { return eventType; }
    public void setEventType(String eventType) { this.eventType = eventType; }
    public String getDetails() { return details; }
    public void setDetails(String details) { this.details = details; }
    public LocalDateTime getOccurredAt() { return occurredAt; }
}
