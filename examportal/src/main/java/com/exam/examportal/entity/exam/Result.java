package com.exam.examportal.entity.exam;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import javax.persistence.CascadeType;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.ManyToOne;
import javax.persistence.OneToMany;

import com.exam.examportal.entity.User;

@Entity
public class Result {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long rid;

    @ManyToOne
    private User user;

    @ManyToOne
    private Quiz quiz;

    @OneToMany(mappedBy = "result", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Answer> answer = new ArrayList<>();

    private double marks;
    private int correctAns;
    private int incorrectAns;
    private int attempted;
    private int totalQuestions;
    private double percentage;
    private boolean passed;
    private LocalDateTime submittedAt;
    private boolean pendingGrading = false;

    public Result() { }

    public Long getRid() { return rid; }
    public void setRid(Long rid) { this.rid = rid; }
    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }
    public Quiz getQuiz() { return quiz; }
    public void setQuiz(Quiz quiz) { this.quiz = quiz; }
    public List<Answer> getAnswer() { return answer; }
    public void setAnswer(List<Answer> answer) { this.answer = answer; }
    public double getMarks() { return marks; }
    public void setMarks(double marks) { this.marks = marks; }
    public int getCorrectAns() { return correctAns; }
    public void setCorrectAns(int correctAns) { this.correctAns = correctAns; }
    public int getIncorrectAns() { return incorrectAns; }
    public void setIncorrectAns(int incorrectAns) { this.incorrectAns = incorrectAns; }
    public int getAttempted() { return attempted; }
    public void setAttempted(int attempted) { this.attempted = attempted; }
    public int getTotalQuestions() { return totalQuestions; }
    public void setTotalQuestions(int totalQuestions) { this.totalQuestions = totalQuestions; }
    public double getPercentage() { return percentage; }
    public void setPercentage(double percentage) { this.percentage = percentage; }
    public boolean isPassed() { return passed; }
    public void setPassed(boolean passed) { this.passed = passed; }
    public boolean isPendingGrading() { return pendingGrading; }
    public void setPendingGrading(boolean pendingGrading) { this.pendingGrading = pendingGrading; }
    public LocalDateTime getSubmittedAt() { return submittedAt; }
    public void setSubmittedAt(LocalDateTime submittedAt) { this.submittedAt = submittedAt; }
}
