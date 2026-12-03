package com.exam.examportal.repo;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.exam.examportal.entity.exam.Answer;
//@Repository
public interface AnswerRepository extends JpaRepository<Answer, Long> {
    java.util.List<Answer> findByManualGradingRequiredTrueAndGradedFalseOrderByAidAsc();
    java.util.List<Answer> findByResultRid(Long resultId);
	

}
