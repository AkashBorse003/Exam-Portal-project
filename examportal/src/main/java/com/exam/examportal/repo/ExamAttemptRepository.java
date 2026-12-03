package com.exam.examportal.repo;

import java.util.Optional;
import java.util.List;
import javax.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import com.exam.examportal.entity.exam.ExamAttempt;

public interface ExamAttemptRepository extends JpaRepository<ExamAttempt, Long> {
    Optional<ExamAttempt> findByIdAndUser_Username(Long id, String username);
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select attempt from ExamAttempt attempt where attempt.id = :id and attempt.user.username = :username")
    Optional<ExamAttempt> findForSubmission(@Param("id") Long id, @Param("username") String username);
    List<ExamAttempt> findByUser_UsernameAndStatusOrderByStartedAtDesc(String username, String status);
    long countByUser_UsernameAndQuiz_QidAndStatus(String username, Long quizId, String status);
    Optional<ExamAttempt> findFirstByUser_UsernameAndQuiz_QidAndStatusOrderByStartedAtDesc(String username, Long quizId, String status);
}
