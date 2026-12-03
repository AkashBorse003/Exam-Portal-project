package com.exam.examportal.dto.exam;

import com.exam.examportal.entity.exam.Answer;
import com.exam.examportal.entity.exam.Question;

public class ExamReviewItem {
    private Long questionId;
    private String content;
    private String selectedAnswer;
    private String correctAnswer;
    private String explanation;
    private boolean correct;
    public ExamReviewItem(Answer answer) {
        Question q = answer.getQuestion();
        this.questionId = q.getQuesid(); this.content = q.getContent();
        this.selectedAnswer = answer.getUserAnswer(); this.correctAnswer = q.getAnswer();
        this.explanation = q.getExplanation();
        String selected = answer.getUserAnswer() == null ? "" : answer.getUserAnswer().trim();
        String expected = q.getAnswer() == null ? "" : q.getAnswer().trim();
        if ("MULTIPLE_SELECT".equalsIgnoreCase(q.getQuestionType())) {
            java.util.Set<String> selectedSet = new java.util.HashSet<>();
            java.util.Set<String> expectedSet = new java.util.HashSet<>();
            for (String value : selected.split(",")) if (!value.trim().isEmpty()) selectedSet.add(value.trim().toLowerCase());
            for (String value : expected.split(",")) if (!value.trim().isEmpty()) expectedSet.add(value.trim().toLowerCase());
            this.correct = !expectedSet.isEmpty() && expectedSet.equals(selectedSet);
        } else {
            this.correct = !expected.isEmpty() && expected.equalsIgnoreCase(selected);
        }
    }
    public Long getQuestionId() { return questionId; }
    public String getContent() { return content; }
    public String getSelectedAnswer() { return selectedAnswer; }
    public String getCorrectAnswer() { return correctAnswer; }
    public String getExplanation() { return explanation; }
    public boolean isCorrect() { return correct; }
}
