package com.exam.examportal.dto.exam;

import com.exam.examportal.entity.exam.Question;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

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
    private String sectionName;
    private QuizSummary quiz;

    public ExamQuestionResponse(Question question) {
        this.quesid = question.getQuesid();
        this.content = question.getContent();
        this.image = question.getImage();
        List<String> options = new ArrayList<String>();
        for (String option : new String[] { question.getOption1(), question.getOption2(), question.getOption3(), question.getOption4() }) {
            if (option != null && !option.trim().isEmpty()) options.add(option);
        }
        if (question.isShuffleOptions()) Collections.shuffle(options);
        this.option1 = options.size() > 0 ? options.get(0) : null;
        this.option2 = options.size() > 1 ? options.get(1) : null;
        this.option3 = options.size() > 2 ? options.get(2) : null;
        this.option4 = options.size() > 3 ? options.get(3) : null;
        this.questionType = question.getQuestionType();
        this.difficulty = question.getDifficulty();
        this.marks = question.getMarks();
        this.tags = question.getTags();
        this.sectionName = question.getSectionName();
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
    public String getSectionName() { return sectionName; }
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
