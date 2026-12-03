package com.exam.examportal.service;

import java.util.List;
import java.util.Set;

import com.exam.examportal.entity.exam.Category;
import com.exam.examportal.entity.exam.Quiz;



public interface QuizService {

	public Quiz addQuiz(Quiz quiz);

	public Quiz updateQuiz(Quiz quiz);

	public Set<Quiz>getQuizzes();

	public Quiz getQuiz(Long quizid);

	public void deleteQuiz(Long quizId);

	public List<Quiz> getQuzzesOfCategory(Category category);

	public List<Quiz> getActiveQuizzes();

	public List<Quiz> getActiveQuizzesOfCategory(Category category);
}
