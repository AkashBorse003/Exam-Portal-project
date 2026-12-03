package com.exam.examportal.controller;

import com.exam.examportal.entity.Notification;
import com.exam.examportal.entity.User;
import com.exam.examportal.repo.NotificationRepository;
import com.exam.examportal.repo.UserRepository;
import java.security.Principal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/notifications")
@CrossOrigin("*")
public class NotificationController {
    private final NotificationRepository repo;
    private final UserRepository users;
    public NotificationController(NotificationRepository repo, UserRepository users) { this.repo = repo; this.users = users; }

    @GetMapping
    public List<Notification> mine(Principal principal) {
        return repo.findByUsernameOrderByCreatedAtDesc(principal.getName());
    }

    @GetMapping("/unread-count")
    public Map<String, Long> unreadCount(Principal principal) {
        return Collections.singletonMap("count", repo.countByUsernameAndReadFalse(principal.getName()));
    }

    @PutMapping("/{id}/read")
    public ResponseEntity<?> read(@PathVariable Long id, Principal principal) {
        Notification notification = repo.findById(id).orElse(null);
        if (notification == null) return ResponseEntity.notFound().build();
        if (!notification.getUsername().equals(principal.getName())) return ResponseEntity.status(403).build();
        notification.setRead(true);
        return ResponseEntity.ok(repo.save(notification));
    }

    @PutMapping("/read-all")
    public ResponseEntity<?> readAll(Principal principal) {
        List<Notification> items = repo.findByUsernameAndReadFalseOrderByCreatedAtDesc(principal.getName());
        for (Notification item : items) item.setRead(true);
        repo.saveAll(items);
        return ResponseEntity.ok(Collections.singletonMap("updated", items.size()));
    }

    @PostMapping("/broadcast")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<?> broadcast(@RequestBody BroadcastRequest request) {
        if (request == null || request.getMessage() == null || request.getMessage().trim().isEmpty()
                || request.getMessage().length() > 500) {
            return ResponseEntity.badRequest().body("Message is required and must be at most 500 characters");
        }
        List<String> recipients = new ArrayList<String>();
        if (request.getUsername() != null && !request.getUsername().trim().isEmpty()) {
            recipients.add(request.getUsername().trim());
        } else {
            for (User user : users.findAll()) recipients.add(user.getUsername());
        }
        List<Notification> created = new ArrayList<Notification>();
        for (String username : recipients) {
            Notification notification = new Notification();
            notification.setUsername(username);
            notification.setMessage(request.getMessage().trim());
            notification.setType(request.getType() == null || request.getType().trim().isEmpty() ? "INFO" : request.getType().trim().toUpperCase());
            created.add(notification);
        }
        repo.saveAll(created);
        return ResponseEntity.ok(Collections.singletonMap("created", created.size()));
    }

    public static class BroadcastRequest {
        private String username;
        private String message;
        private String type;
        public String getUsername() { return username; }
        public void setUsername(String username) { this.username = username; }
        public String getMessage() { return message; }
        public void setMessage(String message) { this.message = message; }
        public String getType() { return type; }
        public void setType(String type) { this.type = type; }
    }
}
