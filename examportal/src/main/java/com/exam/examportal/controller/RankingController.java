package com.exam.examportal.controller;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.exam.examportal.entity.exam.Result;
import com.exam.examportal.repo.ResultRepository;

@RestController
@RequestMapping("/analytics")
public class RankingController {
    private final ResultRepository results;
    public RankingController(ResultRepository results) { this.results = results; }

    @GetMapping("/quiz/{quizId}/ranking")
    @PreAuthorize("hasAuthority('ADMIN')")
    public List<Map<String, Object>> ranking(@PathVariable Long quizId) {
        List<Result> rows = results.findByQuizQid(quizId);
        rows.sort(Comparator.comparingDouble(Result::getPercentage).reversed());
        List<Map<String, Object>> response = new ArrayList<>();
        int rank = 0;
        for (Result r : rows) {
            rank++;
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("rank", rank); item.put("student", r.getUser() == null ? "" : r.getUser().getUsername());
            item.put("percentage", r.getPercentage()); item.put("passed", r.isPassed());
            item.put("percentile", rows.size() <= 1 ? 100.0 : 100.0 * (rows.size() - rank) / (rows.size() - 1));
            response.add(item);
        }
        return response;
    }

    @GetMapping("/my/summary")
    public Map<String, Object> mySummary(java.security.Principal principal) {
        List<Result> mine = results.findByUser_UsernameOrderBySubmittedAtDesc(principal.getName());
        double average = mine.stream().mapToDouble(Result::getPercentage).average().orElse(0.0);
        long passed = mine.stream().filter(Result::isPassed).count();
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("attempts", mine.size()); result.put("passed", passed); result.put("failed", mine.size() - passed);
        result.put("averagePercentage", average); result.put("bestPercentage", mine.stream().mapToDouble(Result::getPercentage).max().orElse(0.0));
        return result;
    }
}
