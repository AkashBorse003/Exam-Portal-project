package com.exam.examportal.repo;

import com.exam.examportal.entity.ProctoringEvent;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProctoringEventRepository extends JpaRepository<ProctoringEvent, Long> {
    List<ProctoringEvent> findByAttempt_IdOrderByOccurredAtAsc(Long attemptId);
    List<ProctoringEvent> findAllByOrderByOccurredAtDesc();
}
