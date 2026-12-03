package com.exam.examportal.dto.exam;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

public class ExamResumeResponse {
    private Long attemptId;
    private Long quizId;
    private String quizTitle;
    private LocalDateTime startedAt;
    private LocalDateTime expiresAt;
    private Map<Long, String> answers;
    private List<ExamQuestionResponse> questions;
    public ExamResumeResponse(Long attemptId, Long quizId, String quizTitle, LocalDateTime startedAt, LocalDateTime expiresAt, Map<Long, String> answers, List<ExamQuestionResponse> questions) {
        this.attemptId = attemptId; this.quizId = quizId; this.quizTitle = quizTitle; this.startedAt = startedAt; this.expiresAt = expiresAt; this.answers = answers; this.questions = questions;
    }
    public Long getAttemptId() { return attemptId; }
    public Long getQuizId() { return quizId; }
    public String getQuizTitle() { return quizTitle; }
    public LocalDateTime getStartedAt() { return startedAt; }
    public LocalDateTime getExpiresAt() { return expiresAt; }
    public Map<Long, String> getAnswers() { return answers; }
    public List<ExamQuestionResponse> getQuestions() { return questions; }
}
