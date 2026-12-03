package com.exam.examportal.controller;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.exam.examportal.entity.User;
import com.exam.examportal.entity.UserRole;
import com.exam.examportal.entity.exam.Quiz;
import com.exam.examportal.entity.exam.Result;
import com.exam.examportal.repo.QuizRepository;
import com.exam.examportal.repo.ResultRepository;
import com.exam.examportal.repo.UserRepository;

@RestController
@RequestMapping("/analytics")
@CrossOrigin("*")
public class AnalyticsController {
    @Autowired private QuizRepository quizRepository;
    @Autowired private ResultRepository resultRepository;
    @Autowired private UserRepository userRepository;

    @GetMapping("/admin/overview")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<Map<String, Object>> adminOverview() {
        List<Result> results = resultRepository.findAll();
        List<User> users = userRepository.findAll();
        List<Quiz> activeQuizzes = quizRepository.findByActive(true);
        int students = 0;
        for (User user : users) {
            for (UserRole userRole : user.getUserRoles()) {
                if (userRole.getRole() != null && "Normal".equalsIgnoreCase(userRole.getRole().getRolename())) {
                    students++;
                    break;
                }
            }
        }
        double totalPercentage = 0;
        int passed = 0;
        for (Result result : results) {
            totalPercentage += result.getPercentage();
            if (result.isPassed()) passed++;
        }
        Map<String, Object> response = new LinkedHashMap<>();
        response.put("totalUsers", users.size());
        response.put("totalStudents", students);
        response.put("totalQuizzes", quizRepository.count());
        response.put("activeQuizzes", activeQuizzes.size());
        response.put("totalSubmissions", results.size());
        response.put("passedSubmissions", passed);
        response.put("failedSubmissions", results.size() - passed);
        response.put("averagePercentage", results.isEmpty() ? 0.0 : totalPercentage / results.size());
        return ResponseEntity.ok(response);
    }
}
