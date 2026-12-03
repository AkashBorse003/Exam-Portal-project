package com.exam.examportal.controller;

import com.exam.examportal.entity.ProctoringEvent;
import com.exam.examportal.entity.exam.ExamAttempt;
import com.exam.examportal.repo.ExamAttemptRepository;
import com.exam.examportal.repo.ProctoringEventRepository;
import java.security.Principal;
import java.util.List;
import javax.validation.Valid;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.Size;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/proctoring")
@CrossOrigin("*")
public class ProctoringController {
    private final ExamAttemptRepository attempts;
    private final ProctoringEventRepository events;

    public ProctoringController(ExamAttemptRepository attempts, ProctoringEventRepository events) {
        this.attempts = attempts;
        this.events = events;
    }

    @PostMapping("/attempts/{attemptId}/events")
    @PreAuthorize("hasAuthority('Normal')")
    public ResponseEntity<?> record(@PathVariable Long attemptId, @Valid @RequestBody EventRequest request, Principal principal) {
        ExamAttempt attempt = attempts.findByIdAndUser_Username(attemptId, principal.getName()).orElse(null);
        if (attempt == null) return ResponseEntity.notFound().build();
        if (!"IN_PROGRESS".equals(attempt.getStatus())) return ResponseEntity.status(409).body("Attempt is not active");
        ProctoringEvent event = new ProctoringEvent();
        event.setAttempt(attempt);
        event.setUsername(principal.getName());
        event.setEventType(request.getEventType().trim().toUpperCase());
        event.setDetails(request.getDetails());
        return ResponseEntity.status(201).body(events.save(event));
    }

    @GetMapping("/events")
    @PreAuthorize("hasAuthority('ADMIN')")
    public List<ProctoringEvent> allEvents() { return events.findAllByOrderByOccurredAtDesc(); }

    public static class EventRequest {
        @NotBlank @Size(max = 80)
        private String eventType;
        @Size(max = 2000)
        private String details;
        public String getEventType() { return eventType; }
        public void setEventType(String eventType) { this.eventType = eventType; }
        public String getDetails() { return details; }
        public void setDetails(String details) { this.details = details; }
    }
}
