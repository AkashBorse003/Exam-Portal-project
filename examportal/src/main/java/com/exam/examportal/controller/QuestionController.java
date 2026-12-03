package com.exam.examportal.controller;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Set;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.exam.examportal.dto.exam.ExamQuestionResponse;
import com.exam.examportal.entity.exam.Question;
import com.exam.examportal.entity.exam.Quiz;
import com.exam.examportal.service.QuestionService;
import com.exam.examportal.service.QuizService;

@RestController
@RequestMapping("/question")
@CrossOrigin("*")
public class QuestionController {
    @Autowired public QuestionService questionService;
    @Autowired private QuizService quizService;

    @PostMapping("/")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<Question> add(@RequestBody Question question) {
        return ResponseEntity.ok(this.questionService.addQuetion(question));
    }

    @PutMapping("/")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<Question> update(@RequestBody Question question) {
        return ResponseEntity.ok(this.questionService.updateQuestion(question));
    }

    /** Legacy student question endpoint, now safe: it never serializes the answer key. */
    @GetMapping("/quiz/{qid}")
    @PreAuthorize("hasAuthority('Normal')")
    public ResponseEntity<?> getQuestionQuiz(@PathVariable("qid") long qid) {
        Quiz quiz = this.quizService.getQuiz(qid);
        if (quiz == null || !quiz.isActive()) return ResponseEntity.notFound().build();

        int requestedCount;
        try {
            requestedCount = Integer.parseInt(quiz.getNumberOfQuetions().trim());
        } catch (RuntimeException exception) {
            return ResponseEntity.badRequest().body("Quiz question count must be a valid number");
        }
        if (requestedCount <= 0) return ResponseEntity.badRequest().body("Quiz question count must be greater than zero");

        Set<Question> quizQuestions = this.questionService.getQuestionsOfQuiz(quiz);
        List<Question> shuffled = new ArrayList<>(quizQuestions);
        Collections.shuffle(shuffled);
        int selectedCount = Math.min(requestedCount, shuffled.size());
        List<ExamQuestionResponse> response = new ArrayList<>();
        for (Question question : shuffled.subList(0, selectedCount)) response.add(new ExamQuestionResponse(question));
        return ResponseEntity.ok(response);
    }

    @GetMapping("/quiz/all/{qid}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<?> getQuestionQuizAdmin(@PathVariable("qid") long qid) {
        Quiz quiz = this.quizService.getQuiz(qid);
        Set<Question> questionsOfQuiz = this.questionService.getQuestionsOfQuiz(quiz);
        return ResponseEntity.ok(questionsOfQuiz);
    }

    @GetMapping("/{quesId}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public Question get(@PathVariable("quesId") Long quesId) {
        return this.questionService.getQuestion(quesId);
    }

    @DeleteMapping("/{quesId}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public void delete(@PathVariable("quesId") long quesId) {
        this.questionService.deleteQuestion(quesId);
    }
}
