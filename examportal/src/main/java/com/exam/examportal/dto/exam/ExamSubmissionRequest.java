package com.exam.examportal.dto.exam;

import java.util.List;

public class ExamSubmissionRequest {
    private List<SubmittedAnswer> answers;

    public List<SubmittedAnswer> getAnswers() { return answers; }
    public void setAnswers(List<SubmittedAnswer> answers) { this.answers = answers; }

    public static class SubmittedAnswer {
        private Long questionId;
        private String selectedAnswer;

        public Long getQuestionId() { return questionId; }
        public void setQuestionId(Long questionId) { this.questionId = questionId; }
        public String getSelectedAnswer() { return selectedAnswer; }
        public void setSelectedAnswer(String selectedAnswer) { this.selectedAnswer = selectedAnswer; }
    }
}
