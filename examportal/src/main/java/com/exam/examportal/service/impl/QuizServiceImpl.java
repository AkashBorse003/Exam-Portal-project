package com.exam.examportal.service.impl;

import java.util.HashSet;
import java.util.List;
import java.util.Set;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import com.exam.examportal.entity.exam.Category;
import com.exam.examportal.entity.exam.Quiz;
import com.exam.examportal.repo.QuizRepository;
import com.exam.examportal.service.QuizService;



@Service
public class QuizServiceImpl implements QuizService{

	@Autowired
	private QuizRepository quizRepository;

	@Override
	public Quiz addQuiz(Quiz quiz) {
        validateQuiz(quiz);
		return this.quizRepository.save(quiz);
	}

	@Override
	public Quiz updateQuiz(Quiz quiz) {
        validateQuiz(quiz);
		return this.quizRepository.save(quiz);
	}

    private void validateQuiz(Quiz quiz) {
        if (quiz == null || quiz.getTitle() == null || quiz.getTitle().trim().isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Quiz title is required");
        }
        double maxMarks;
        int questionCount;
        try {
            maxMarks = Double.parseDouble(quiz.getMaxMarks());
            questionCount = Integer.parseInt(quiz.getNumberOfQuetions());
        } catch (RuntimeException ex) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Maximum marks and question count must be valid numbers");
        }
        if (maxMarks <= 0 || questionCount <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Maximum marks and question count must be positive");
        }
        if (quiz.getDurationMinutes() < 0 || quiz.getNegativeMarking() < 0 || quiz.getMaxAttempts() < 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Duration, negative marking and maximum attempts cannot be negative");
        }
        if (quiz.getPassPercentage() < 0 || quiz.getPassPercentage() > 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Pass percentage must be between 0 and 100");
        }
        if (quiz.getAvailableFrom() != null && quiz.getAvailableUntil() != null
                && quiz.getAvailableUntil().isBefore(quiz.getAvailableFrom())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Exam end time must be after start time");
        }
    }

	@Override
	public Set<Quiz> getQuizzes() {

		return new HashSet<>(this.quizRepository.findAll());
	}

	@Override
	public Quiz getQuiz(Long quizid) {

		return this.quizRepository.findById(quizid).get();
	}

	@Override
	public void deleteQuiz(Long quizId) {
		this.quizRepository.deleteById(quizId);
	}

	@Override
	public List<Quiz> getQuzzesOfCategory(Category category) {

		return this.quizRepository.findByCategory(category);
	}

	@Override
	public List<Quiz> getActiveQuizzes() {
		return this.quizRepository.findByActive(true);
	}

	@Override
	public List<Quiz> getActiveQuizzesOfCategory(Category category) {

		return this.quizRepository.findByCategoryAndActive(category, true);
	}

}
