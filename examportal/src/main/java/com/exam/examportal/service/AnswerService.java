package com.exam.examportal.service;

import java.util.List;

import com.exam.examportal.entity.exam.Answer;
import com.exam.examportal.entity.exam.Result;

public interface AnswerService {
	Answer getAnswerById(Long ansid);
	List<Result>getAllAnswer();
	Boolean addAnswer(Answer answer);
	Answer updateAnswerAid(Answer answer);
	Boolean deleteAnswerAid(Long ansid);
	
	List<Answer>getAnswerByUserId(Long userId);
	Answer updateAnswerUid(Long userId);
	Boolean deleteAnswerUid(Long userId);
}
