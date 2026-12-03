package com.exam.examportal.service.impl;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.exam.examportal.entity.User;
import com.exam.examportal.entity.exam.Result;
import com.exam.examportal.repo.ResultRepository;
import com.exam.examportal.repo.UserRepository;
import com.exam.examportal.service.ResultService;

@Service
public class ResultServiceImpl implements ResultService {
    @Autowired private ResultRepository resultRepository;
    @Autowired private UserRepository userRepository;

    @Override
    @Transactional(readOnly = true)
    public Result getResultById(Long resultId) {
        return resultRepository.findById(resultId).orElse(null);
    }

    @Override
    @Transactional(readOnly = true)
    public List<Result> getAllResults() {
        return resultRepository.findAll();
    }

    @Override
    @Transactional
    public Boolean addResult(Result result) {
        if (result == null) return false;
        resultRepository.save(result);
        return true;
    }

    @Override
    @Transactional
    public Result updateResultRid(Result newResult) {
        if (newResult == null || newResult.getRid() == null) return null;
        Result existing = resultRepository.findById(newResult.getRid()).orElse(null);
        if (existing == null) return null;
        copyEditableFields(existing, newResult);
        return resultRepository.save(existing);
    }

    @Override
    @Transactional
    public Boolean deleteResultRid(Long resultId) {
        if (resultId == null || !resultRepository.existsById(resultId)) return false;
        resultRepository.deleteById(resultId);
        return true;
    }

    @Override
    @Transactional(readOnly = true)
    public List<Result> getResultByUserId(Long userId) {
        return resultRepository.findByUserId(userId);
    }

    @Override
    @Transactional
    public Boolean deleteResultUid(Long userId) {
        List<Result> results = resultRepository.findByUserId(userId);
        if (results.isEmpty()) return false;
        // Use entity deletion so the mapped Answer rows are removed by cascade.
        resultRepository.deleteAll(results);
        return true;
    }

    @Override
    @Transactional(readOnly = true)
    public List<Result> getResultsByUserId(Long userId) {
        return resultRepository.findByUserId(userId);
    }

    @Override
    @Transactional
    public Result addResultByUserId(Long userId, Result result) {
        User user = userRepository.findById(userId).orElse(null);
        if (user == null || result == null) return null;
        result.setUser(user);
        return resultRepository.save(result);
    }

    @Override
    @Transactional
    public Result updateResultByUserId(Long userId, Long resultId, Result newResult) {
        if (userId == null || resultId == null || newResult == null) return null;
        Result existing = resultRepository.findById(resultId).orElse(null);
        if (existing == null || existing.getUser() == null || existing.getUser().getId() != userId.longValue()) return null;
        copyEditableFields(existing, newResult);
        return resultRepository.save(existing);
    }

    private void copyEditableFields(Result target, Result source) {
        target.setMarks(source.getMarks());
        target.setCorrectAns(source.getCorrectAns());
        target.setIncorrectAns(source.getIncorrectAns());
        target.setAttempted(source.getAttempted());
        target.setTotalQuestions(source.getTotalQuestions());
        target.setPercentage(source.getPercentage());
        if (source.getSubmittedAt() != null) target.setSubmittedAt(source.getSubmittedAt());
    }
}
