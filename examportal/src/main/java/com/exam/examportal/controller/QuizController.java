package com.exam.examportal.controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.security.access.prepost.PreAuthorize;

import com.exam.examportal.entity.exam.Category;
import com.exam.examportal.entity.exam.Quiz;
import com.exam.examportal.service.QuizService;

@RestController
@RequestMapping("/quiz")
@CrossOrigin("*")
public class QuizController {

	@Autowired
	public QuizService quizService;


	//add quiz service
	@PreAuthorize("hasAuthority('ADMIN')")
	@PostMapping("/")
	public ResponseEntity<Quiz> add(@RequestBody Quiz quiz)
	{
		return ResponseEntity.ok(this.quizService.addQuiz(quiz));
	}

	//update quiz
	@PreAuthorize("hasAuthority('ADMIN')")
	@PutMapping("/")
	public ResponseEntity<Quiz> update(@RequestBody Quiz quiz)
	{
		return ResponseEntity.ok(this.quizService.updateQuiz(quiz));
	}

	//get all quiz
	@PreAuthorize("hasAuthority('ADMIN')")
	@GetMapping("/")
	public ResponseEntity<?> quizzes()
	{
		return ResponseEntity.ok(this.quizService.getQuizzes());
	}

	//get single quiz
	@PreAuthorize("hasAnyAuthority('Normal', 'ADMIN')")
	@GetMapping("/{qid}")
	public Quiz quiz(@PathVariable("qid") Long qid)
	{
		return this.quizService.getQuiz(qid);
	}

	//delete quiz
	@PreAuthorize("hasAuthority('ADMIN')")
	@DeleteMapping("/{qid}")
	public void deletequiz(@PathVariable("qid") Long qid)
	{
		this.quizService.deleteQuiz(qid);
	}

	@PreAuthorize("hasAuthority('ADMIN')")
	@GetMapping("/category/{cid}")
	public List<Quiz> getQuizzesOfCategory(@PathVariable("cid") long cid)
	{
		Category category=new Category();
		category.setCid(cid);
		return this.quizService.getQuzzesOfCategory(category);
	}


	//get Active quizzes

	@PreAuthorize("hasAnyAuthority('Normal', 'ADMIN')")
	@GetMapping("/active")
	public List<Quiz>getActiveQuizzes()
	{
		return this.quizService.getActiveQuizzes();
	}

	//get active quizzes of category
	@PreAuthorize("hasAnyAuthority('Normal', 'ADMIN')")
	@GetMapping("/category/active/{cid}")
	public List<Quiz>getActiveQuizzes(@PathVariable("cid")Long cid)
	{
		Category category=new Category();
		category.setCid(cid);
		return this.quizService.getActiveQuizzesOfCategory(category);
	}
}
