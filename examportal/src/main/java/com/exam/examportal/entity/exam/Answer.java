package com.exam.examportal.entity.exam;

import javax.persistence.Entity;
import javax.persistence.Column;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.ManyToOne;

import com.fasterxml.jackson.annotation.JsonIgnore;

@Entity
public class Answer {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long aid;
	
	public Answer(Long aid, Result result, Question question, String userAnswer) {
		super();
		this.aid = aid;
		this.result = result;
		this.question = question;
		this.userAnswer = userAnswer;
	}

	@Override
	public String toString() {
		return "Answer [aid=" + aid + ", result=" + result + ", question=" + question + ", userAnswer=" + userAnswer
				+ "]";
	}

	public Long getAid() {
		return aid;
	}

	public void setAid(Long aid) {
		this.aid = aid;
	}

	public Result getResult() {
		return result;
	}

	public void setResult(Result result) {
		this.result = result;
	}

	public Question getQuestion() {
		return question;
	}

	public void setQuestion(Question question) {
		this.question = question;
	}

	public String getUserAnswer() {
		return userAnswer;
	}

	public void setUserAnswer(String userAnswer) {
		this.userAnswer = userAnswer;
	}

	@JsonIgnore
	@ManyToOne
	private Result result;
	
	@ManyToOne
	private Question question;
	
	private String userAnswer;

	@Column(nullable = false)
	private boolean manualGradingRequired = false;
	@Column(nullable = false)
	private boolean graded = true;
	private double awardedMarks = 0.0;
	@Column(length = 2000)
	private String gradingFeedback;

	public boolean isManualGradingRequired() { return manualGradingRequired; }
	public void setManualGradingRequired(boolean value) { this.manualGradingRequired = value; }
	public boolean isGraded() { return graded; }
	public void setGraded(boolean value) { this.graded = value; }
	public double getAwardedMarks() { return awardedMarks; }
	public void setAwardedMarks(double value) { this.awardedMarks = value; }
	public String getGradingFeedback() { return gradingFeedback; }
	public void setGradingFeedback(String value) { this.gradingFeedback = value; }

	public Answer() {
		super();
		// TODO Auto-generated constructor stub
	}
	
	
}
