package com.exam.examportal.dto.exam;

import java.time.LocalDateTime;
import java.util.List;

public class ExamStartResponse {
    private Long attemptId;
    private Long quizId;
    private String quizTitle;
    private double maxMarks;
    private int secondsAllowed;
    private LocalDateTime startedAt;
    private LocalDateTime expiresAt;
    private List<ExamQuestionResponse> questions;

    public ExamStartResponse(Long attemptId, Long quizId, String quizTitle, double maxMarks,
            int secondsAllowed, LocalDateTime startedAt, LocalDateTime expiresAt,
            List<ExamQuestionResponse> questions) {
        this.attemptId = attemptId;
        this.quizId = quizId;
        this.quizTitle = quizTitle;
        this.maxMarks = maxMarks;
        this.secondsAllowed = secondsAllowed;
        this.startedAt = startedAt;
        this.expiresAt = expiresAt;
        this.questions = questions;
    }
    public Long getAttemptId() { return attemptId; }
    public Long getQuizId() { return quizId; }
    public String getQuizTitle() { return quizTitle; }
    public double getMaxMarks() { return maxMarks; }
    public int getSecondsAllowed() { return secondsAllowed; }
    public LocalDateTime getStartedAt() { return startedAt; }
    public LocalDateTime getExpiresAt() { return expiresAt; }
    public List<ExamQuestionResponse> getQuestions() { return questions; }
}
