package com.exam.examportal.entity.exam;

import javax.persistence.Entity;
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

	public Answer() {
		super();
		// TODO Auto-generated constructor stub
	}
	
	
}
