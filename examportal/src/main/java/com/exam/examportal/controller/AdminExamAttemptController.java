package com.exam.examportal.controller;

import com.exam.examportal.entity.exam.ExamAttempt;
import com.exam.examportal.repo.ExamAttemptRepository;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/admin/exams/attempts")
@CrossOrigin("*")
@PreAuthorize("hasAuthority('ADMIN')")
public class AdminExamAttemptController {
    private final ExamAttemptRepository attempts;
    public AdminExamAttemptController(ExamAttemptRepository attempts) { this.attempts = attempts; }

    @GetMapping
    public List<AttemptSummary> listAttempts(@RequestParam(required = false) String status) {
        List<ExamAttempt> all = attempts.findAll();
        all.sort(Comparator.comparing(ExamAttempt::getStartedAt, Comparator.nullsLast(Comparator.naturalOrder())).reversed());
        List<AttemptSummary> result = new ArrayList<AttemptSummary>();
        for (ExamAttempt a : all) {
            if (status != null && !status.trim().isEmpty() && !status.equalsIgnoreCase(a.getStatus())) continue;
            result.add(new AttemptSummary(a));
        }
        return result;
    }

    public static class AttemptSummary {
        private final Long attemptId;
        private final String username;
        private final Long quizId;
        private final String quizTitle;
        private final String status;
        private final LocalDateTime startedAt;
        private final LocalDateTime expiresAt;
        private final LocalDateTime submittedAt;
        public AttemptSummary(ExamAttempt a) {
            this.attemptId=a.getId();
            this.username=a.getUser()==null?"":a.getUser().getUsername();
            this.quizId=a.getQuiz()==null?null:a.getQuiz().getQid();
            this.quizTitle=a.getQuiz()==null?"":a.getQuiz().getTitle();
            this.status=a.getStatus();
            this.startedAt=a.getStartedAt();
            this.expiresAt=a.getExpiresAt();
            this.submittedAt=a.getSubmittedAt();
        }
        public Long getAttemptId(){return attemptId;}
        public String getUsername(){return username;}
        public Long getQuizId(){return quizId;}
        public String getQuizTitle(){return quizTitle;}
        public String getStatus(){return status;}
        public LocalDateTime getStartedAt(){return startedAt;}
        public LocalDateTime getExpiresAt(){return expiresAt;}
        public LocalDateTime getSubmittedAt(){return submittedAt;}
    }
}
