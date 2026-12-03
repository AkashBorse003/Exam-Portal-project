package com.exam.examportal.dto.exam;

import java.time.LocalDateTime;

import com.exam.examportal.entity.exam.Result;

public class ExamResultResponse {
    private Long resultId;
    private Long quizId;
    private String quizTitle;
    private double maxMarks;
    private double marks;
    private int correctAnswers;
    private int incorrectAnswers;
    private int attempted;
    private int totalQuestions;
    private double percentage;
    private boolean passed;
    private boolean pendingGrading;
    private boolean reviewAllowed;
    private LocalDateTime submittedAt;

    public ExamResultResponse(Result result) {
        this.resultId = result.getRid();
        this.quizId = result.getQuiz() == null ? null : result.getQuiz().getQid();
        this.quizTitle = result.getQuiz() == null ? "" : result.getQuiz().getTitle();
        this.maxMarks = result.getQuiz() == null ? 0 : parseMarks(result.getQuiz().getMaxMarks());
        this.marks = result.getMarks();
        this.correctAnswers = result.getCorrectAns();
        this.incorrectAnswers = result.getIncorrectAns();
        this.attempted = result.getAttempted();
        this.totalQuestions = result.getTotalQuestions();
        this.percentage = result.getPercentage();
        this.passed = result.isPassed();
        this.pendingGrading = result.isPendingGrading();
        this.reviewAllowed = result.getQuiz() != null && result.getQuiz().isAllowReview();
        this.submittedAt = result.getSubmittedAt();
    }

    private double parseMarks(String value) {
        try { return Double.parseDouble(value); } catch (RuntimeException ex) { return 0; }
    }
    public Long getResultId() { return resultId; }
    public Long getQuizId() { return quizId; }
    public String getQuizTitle() { return quizTitle; }
    public double getMaxMarks() { return maxMarks; }
    public double getMarks() { return marks; }
    public int getCorrectAnswers() { return correctAnswers; }
    public int getIncorrectAnswers() { return incorrectAnswers; }
    public int getAttempted() { return attempted; }
    public int getTotalQuestions() { return totalQuestions; }
    public double getPercentage() { return percentage; }
    public boolean isPassed() { return passed; }
    public boolean isPendingGrading() { return pendingGrading; }
    public boolean isReviewAllowed() { return reviewAllowed; }
    public LocalDateTime getSubmittedAt() { return submittedAt; }
}
