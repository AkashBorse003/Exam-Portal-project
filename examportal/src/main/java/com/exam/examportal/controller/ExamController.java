package com.exam.examportal.controller;

import java.security.Principal;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.exam.examportal.dto.exam.ExamResultResponse;
import com.exam.examportal.dto.exam.ExamProgressRequest;
import com.exam.examportal.dto.exam.ExamResumeResponse;
import com.exam.examportal.dto.exam.ExamStartResponse;
import com.exam.examportal.dto.exam.ExamSubmissionRequest;
import com.exam.examportal.service.impl.ExamSubmissionService;

@RestController
@RequestMapping("/exam")
@CrossOrigin("*")
@PreAuthorize("hasAuthority('Normal')")
public class ExamController {
    @Autowired private ExamSubmissionService examSubmissionService;

    @PostMapping("/start/{quizId}")
    public ResponseEntity<ExamStartResponse> startExam(@PathVariable Long quizId, Principal principal) {
        return ResponseEntity.ok(examSubmissionService.startExam(quizId, principal.getName()));
    }

    @GetMapping("/resume/{quizId}")
    public ResponseEntity<ExamResumeResponse> resumeExam(@PathVariable Long quizId, Principal principal) {
        return ResponseEntity.ok(examSubmissionService.resumeExam(quizId, principal.getName()));
    }

    @PutMapping("/progress/{attemptId}")
    public ResponseEntity<Void> saveProgress(@PathVariable Long attemptId,
            @RequestBody ExamProgressRequest request, Principal principal) {
        examSubmissionService.saveProgress(attemptId, principal.getName(), request);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/submit/{attemptId}")
    public ResponseEntity<ExamResultResponse> submitExam(@PathVariable Long attemptId,
            @RequestBody ExamSubmissionRequest request, Principal principal) {
        return ResponseEntity.ok(examSubmissionService.submitExam(attemptId, principal.getName(), request));
    }
}
