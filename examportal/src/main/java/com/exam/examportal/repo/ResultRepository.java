package com.exam.examportal.repo;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import com.exam.examportal.entity.exam.Result;

public interface ResultRepository extends JpaRepository<Result, Long> {
    List<Result> findByQuizQid(Long qid);
    List<Result> findByUserId(Long userId);
    List<Result> findByUser_UsernameOrderBySubmittedAtDesc(String username);
    Optional<Result> findByRidAndUser_Username(Long rid, String username);
}
