package com.exam.examportal.controller;

import com.exam.examportal.entity.exam.Answer;
import com.exam.examportal.entity.exam.Result;
import com.exam.examportal.repo.AnswerRepository;
import com.exam.examportal.repo.ResultRepository;
import java.util.List;
import javax.transaction.Transactional;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/admin/grading")
@CrossOrigin("*")
@PreAuthorize("hasAuthority('ADMIN')")
public class ManualGradingController {
    private final AnswerRepository answers;
    private final ResultRepository results;

    public ManualGradingController(AnswerRepository answers, ResultRepository results) {
        this.answers = answers;
        this.results = results;
    }

    @GetMapping("/pending")
    public List<Answer> pending() {
        return answers.findByManualGradingRequiredTrueAndGradedFalseOrderByAidAsc();
    }

    @PutMapping("/answers/{answerId}")
    @Transactional
    public ResponseEntity<?> grade(@PathVariable Long answerId, @RequestBody GradeRequest request) {
        if (request == null || request.getAwardedMarks() == null || request.getAwardedMarks() < 0
                || request.getFeedback() != null && request.getFeedback().length() > 2000) {
            return ResponseEntity.badRequest().body("A valid awardedMarks value and feedback are required");
        }
        Answer answer = answers.findById(answerId).orElse(null);
        if (answer == null) return ResponseEntity.notFound().build();
        if (!answer.isManualGradingRequired()) return ResponseEntity.badRequest().body("This answer does not require manual grading");
        if (answer.isGraded()) return ResponseEntity.status(409).body("This answer has already been graded");
        double maximum = answer.getQuestion() == null ? 0 : (answer.getQuestion().getMarks() > 0 ? answer.getQuestion().getMarks() : 1.0);
        if (request.getAwardedMarks() > maximum) return ResponseEntity.badRequest().body("Awarded marks cannot exceed question marks");

        Result result = answer.getResult();
        if (result == null || result.getQuiz() == null) return ResponseEntity.status(409).body("Answer is not linked to a result");
        double maxMarks;
        try { maxMarks = Double.parseDouble(result.getQuiz().getMaxMarks()); }
        catch (RuntimeException ex) { return ResponseEntity.status(409).body("Quiz maximum marks are invalid"); }
        double totalQuestionMarks = 0;
        for (Answer row : answers.findByResultRid(result.getRid())) {
            if (row.getQuestion() != null) totalQuestionMarks += row.getQuestion().getMarks() > 0 ? row.getQuestion().getMarks() : 1.0;
        }
        if (totalQuestionMarks <= 0 || maxMarks <= 0) return ResponseEntity.status(409).body("Result marking configuration is invalid");

        answer.setAwardedMarks(request.getAwardedMarks());
        answer.setGradingFeedback(request.getFeedback());
        answer.setGraded(true);
        answers.save(answer);

        double awardedRaw = 0;
        boolean pending = false;
        for (Answer row : answers.findByResultRid(result.getRid())) {
            awardedRaw += row.getAwardedMarks();
            if (row.isManualGradingRequired() && !row.isGraded()) pending = true;
        }
        double penalty = result.getIncorrectAns() * Math.max(0.0, result.getQuiz().getNegativeMarking());
        double scaledMarks = Math.min(maxMarks, maxMarks * Math.max(0.0, awardedRaw - penalty) / totalQuestionMarks);
        result.setMarks(Math.round(scaledMarks * 100.0) / 100.0);
        result.setPercentage(Math.round((result.getMarks() * 100.0 / maxMarks) * 100.0) / 100.0);
        result.setPassed(!pending && (result.getQuiz().getPassPercentage() <= 0 || result.getPercentage() >= result.getQuiz().getPassPercentage()));
        result.setPendingGrading(pending);
        results.save(result);
        return ResponseEntity.ok(result);
    }

    public static class GradeRequest {
        private Double awardedMarks;
        private String feedback;
        public Double getAwardedMarks() { return awardedMarks; }
        public void setAwardedMarks(Double awardedMarks) { this.awardedMarks = awardedMarks; }
        public String getFeedback() { return feedback; }
        public void setFeedback(String feedback) { this.feedback = feedback; }
    }
}
