package com.exam.examportal.controller;

import java.security.Principal;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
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

import com.exam.examportal.dto.exam.ExamResultResponse;
import com.exam.examportal.dto.exam.ExamReviewItem;
import com.exam.examportal.entity.exam.Result;
import com.exam.examportal.service.ResultService;
import com.exam.examportal.service.impl.ExamSubmissionService;

@RestController
@RequestMapping("/result")
@CrossOrigin("*")
public class ResultController {
    @Autowired private ResultService resultService;
    @Autowired private ExamSubmissionService examSubmissionService;

    /** A student can only retrieve their own result history. */
    @GetMapping("/my")
    @PreAuthorize("hasAuthority('Normal')")
    public ResponseEntity<List<ExamResultResponse>> getMyResults(Principal principal) {
        return ResponseEntity.ok(examSubmissionService.getMyResults(principal.getName()));
    }

    @GetMapping("/my/{resultId}/review")
    @PreAuthorize("hasAuthority('Normal')")
    public ResponseEntity<List<ExamReviewItem>> getMyReview(@PathVariable Long resultId, Principal principal) {
        return ResponseEntity.ok(examSubmissionService.getMyReview(resultId, principal.getName()));
    }

    @GetMapping("/{resultId}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<?> getResultById(@PathVariable Long resultId) {
        Result result = resultService.getResultById(resultId);
        if (result == null) return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Result not found with ID: " + resultId);
        return ResponseEntity.ok(result);
    }

    @GetMapping("/all")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<List<Result>> getAllResults() {
        return ResponseEntity.ok(resultService.getAllResults());
    }

    @GetMapping("/user/{userId}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<List<Result>> getResultsByUserIds(@PathVariable Long userId) {
        return ResponseEntity.ok(resultService.getResultsByUserId(userId));
    }

    /** Legacy admin-only endpoint; student submissions must use POST /exam/submit/{attemptId}. */
    @PostMapping("/user/add/{userId}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<?> addResultByUserId(@PathVariable Long userId, @RequestBody Result result) {
        Result addedResult = resultService.addResultByUserId(userId, result);
        if (addedResult == null) return ResponseEntity.status(HttpStatus.NOT_FOUND).body("User not found with ID: " + userId);
        return ResponseEntity.status(HttpStatus.CREATED).body(addedResult);
    }

    @PutMapping("/user/{userId}/result/{resultId}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<?> updateResultByUserId(@PathVariable Long userId, @PathVariable Long resultId, @RequestBody Result newResult) {
        Result updatedResult = resultService.updateResultByUserId(userId, resultId, newResult);
        if (updatedResult == null) return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Result not found or does not belong to the user");
        return ResponseEntity.ok(updatedResult);
    }

    @DeleteMapping("/user/{userId}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<?> deleteResultsByUserId(@PathVariable Long userId) {
        boolean deleted = resultService.deleteResultUid(userId);
        if (!deleted) return ResponseEntity.status(HttpStatus.NOT_FOUND).body("Results not found for user ID: " + userId);
        return ResponseEntity.ok("Results for user ID: " + userId + " deleted successfully");
    }
}
