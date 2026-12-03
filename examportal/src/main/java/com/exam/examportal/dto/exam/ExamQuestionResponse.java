package com.exam.examportal.dto.exam;

import com.exam.examportal.entity.exam.Question;

/** Student-safe question DTO. Deliberately excludes the correct answer. */
public class ExamQuestionResponse {
    private Long quesid;
    private String content;
    private String image;
    private String option1;
    private String option2;
    private String option3;
    private String option4;
    private String questionType;
    private String difficulty;
    private double marks;
    private String tags;
    private QuizSummary quiz;

    public ExamQuestionResponse(Question question) {
        this.quesid = question.getQuesid();
        this.content = question.getContent();
        this.image = question.getImage();
        this.option1 = question.getOption1();
        this.option2 = question.getOption2();
        this.option3 = question.getOption3();
        this.option4 = question.getOption4();
        this.questionType = question.getQuestionType();
        this.difficulty = question.getDifficulty();
        this.marks = question.getMarks();
        this.tags = question.getTags();
        if (question.getQuiz() != null) {
            this.quiz = new QuizSummary(question.getQuiz().getQid(), question.getQuiz().getTitle(),
                    question.getQuiz().getMaxMarks(), question.getQuiz().getNumberOfQuetions());
        }
    }

    public Long getQuesid() { return quesid; }
    public String getContent() { return content; }
    public String getImage() { return image; }
    public String getOption1() { return option1; }
    public String getOption2() { return option2; }
    public String getOption3() { return option3; }
    public String getOption4() { return option4; }
    public String getQuestionType() { return questionType; }
    public String getDifficulty() { return difficulty; }
    public double getMarks() { return marks; }
    public String getTags() { return tags; }
    public QuizSummary getQuiz() { return quiz; }

    public static class QuizSummary {
        private Long qid;
        private String title;
        private String maxMarks;
        private String numberOfQuetions;

        public QuizSummary(Long qid, String title, String maxMarks, String numberOfQuetions) {
            this.qid = qid;
            this.title = title;
            this.maxMarks = maxMarks;
            this.numberOfQuetions = numberOfQuetions;
        }
        public Long getQid() { return qid; }
        public String getTitle() { return title; }
        public String getMaxMarks() { return maxMarks; }
        public String getNumberOfQuetions() { return numberOfQuetions; }
    }
}
