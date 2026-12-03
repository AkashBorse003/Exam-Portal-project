package com.exam.examportal.service.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.springframework.beans.factory.annotation.Autowired;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.exam.examportal.dto.exam.ExamQuestionResponse;
import com.exam.examportal.dto.exam.ExamProgressRequest;
import com.exam.examportal.dto.exam.ExamResumeResponse;
import com.exam.examportal.dto.exam.ExamReviewItem;
import com.exam.examportal.dto.exam.ExamResultResponse;
import com.exam.examportal.dto.exam.ExamStartResponse;
import com.exam.examportal.dto.exam.ExamSubmissionRequest;
import com.exam.examportal.entity.User;
import com.exam.examportal.entity.exam.Answer;
import com.exam.examportal.entity.exam.ExamAttempt;
import com.exam.examportal.entity.exam.Question;
import com.exam.examportal.entity.exam.Quiz;
import com.exam.examportal.entity.exam.Result;
import com.exam.examportal.repo.ExamAttemptRepository;
import com.exam.examportal.repo.QuestionRepository;
import com.exam.examportal.repo.QuizRepository;
import com.exam.examportal.repo.ResultRepository;
import com.exam.examportal.repo.UserRepository;

@Service
public class ExamSubmissionService {
    @Autowired private ExamAttemptRepository attemptRepository;
    @Autowired private QuestionRepository questionRepository;
    @Autowired private QuizRepository quizRepository;
    @Autowired private ResultRepository resultRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private ObjectMapper objectMapper;

    @Value("${exam.seconds-per-question:30}")
    private int secondsPerQuestion;

    @Transactional
    public ExamStartResponse startExam(Long quizId, String username) {
        Quiz quiz = quizRepository.findById(quizId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Quiz not found"));
        if (!quiz.isActive()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This quiz is not active");
        }
        LocalDateTime now = LocalDateTime.now();
        if (quiz.getAvailableFrom() != null && now.isBefore(quiz.getAvailableFrom())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This exam is not available yet");
        }
        if (quiz.getAvailableUntil() != null && now.isAfter(quiz.getAvailableUntil())) {
            throw new ResponseStatusException(HttpStatus.GONE, "The exam availability window has ended");
        }
        User user = userRepository.findByusername(username);
        if (user == null) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Student account not found");
        }

        int requestedCount;
        double maxMarks;
        try {
            requestedCount = Integer.parseInt(quiz.getNumberOfQuetions().trim());
            maxMarks = Double.parseDouble(quiz.getMaxMarks().trim());
        } catch (RuntimeException ex) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Quiz question count and maximum marks must be valid numbers");
        }
        if (requestedCount <= 0 || maxMarks <= 0 || secondsPerQuestion <= 0) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Quiz configuration is invalid");
        }

        java.util.Optional<ExamAttempt> existingAttempt = attemptRepository
                .findFirstByUser_UsernameAndQuiz_QidAndStatusOrderByStartedAtDesc(username, quizId, "IN_PROGRESS");
        if (existingAttempt.isPresent()) {
            ExamAttempt current = existingAttempt.get();
            if (LocalDateTime.now().isBefore(current.getExpiresAt().plusSeconds(10))) {
                throw new ResponseStatusException(HttpStatus.CONFLICT, "An exam attempt is already in progress; resume it instead");
            }
            current.setStatus("EXPIRED");
            attemptRepository.save(current);
        }
        if (quiz.getMaxAttempts() > 0 && attemptRepository.countByUser_UsernameAndQuiz_QidAndStatus(username, quizId, "SUBMITTED") >= quiz.getMaxAttempts()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Maximum exam attempts reached");
        }
        List<Question> available = new ArrayList<>(questionRepository.findByQuiz(quiz));
        if (available.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This quiz does not contain questions");
        }
        if (quiz.isShuffleQuestions()) Collections.shuffle(available);
        int selectedCount = Math.min(requestedCount, available.size());
        List<Question> selected = new ArrayList<>(available.subList(0, selectedCount));

        LocalDateTime startedAt = LocalDateTime.now();
        int secondsAllowed = quiz.getDurationMinutes() > 0
                ? Math.multiplyExact(quiz.getDurationMinutes(), 60)
                : Math.multiplyExact(selectedCount, secondsPerQuestion);
        ExamAttempt attempt = new ExamAttempt();
        attempt.setUser(user);
        attempt.setQuiz(quiz);
        attempt.setQuestions(new HashSet<>(selected));
        attempt.setStartedAt(startedAt);
        attempt.setExpiresAt(startedAt.plusSeconds(secondsAllowed));
        attempt.setStatus("IN_PROGRESS");
        attempt = attemptRepository.save(attempt);

        List<ExamQuestionResponse> responseQuestions = new ArrayList<>();
        for (Question question : selected) responseQuestions.add(new ExamQuestionResponse(question));
        return new ExamStartResponse(attempt.getId(), quiz.getQid(), quiz.getTitle(), maxMarks,
                secondsAllowed, attempt.getStartedAt(), attempt.getExpiresAt(), responseQuestions);
    }

    /** Returns the current in-progress attempt, if any, without exposing answer keys. */
    @Transactional(readOnly = true)
    public ExamResumeResponse resumeExam(Long quizId, String username) {
        ExamAttempt attempt = attemptRepository
                .findFirstByUser_UsernameAndQuiz_QidAndStatusOrderByStartedAtDesc(username, quizId, "IN_PROGRESS")
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "No in-progress attempt found"));
        if (LocalDateTime.now().isAfter(attempt.getExpiresAt().plusSeconds(10))) {
            throw new ResponseStatusException(HttpStatus.GONE, "The saved exam has expired");
        }
        List<ExamQuestionResponse> questions = new ArrayList<>();
        for (Question question : attempt.getQuestions()) questions.add(new ExamQuestionResponse(question));
        Map<Long, String> answers = readAnswers(attempt.getAnswersJson());
        return new ExamResumeResponse(attempt.getId(), attempt.getQuiz().getQid(), attempt.getQuiz().getTitle(),
                attempt.getStartedAt(), attempt.getExpiresAt(), answers, questions);
    }

    /** Saves an answer snapshot; the attempt owner and assigned question set are verified server-side. */
    @Transactional
    public void saveProgress(Long attemptId, String username, ExamProgressRequest request) {
        ExamAttempt attempt = attemptRepository.findForSubmission(attemptId, username)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Exam attempt not found"));
        if (!"IN_PROGRESS".equals(attempt.getStatus())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This exam attempt is no longer active");
        }
        if (LocalDateTime.now().isAfter(attempt.getExpiresAt().plusSeconds(10))) {
            throw new ResponseStatusException(HttpStatus.GONE, "The exam time has expired");
        }
        if (request == null || request.getAnswers() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Answer snapshot is required");
        }
        Set<Long> allowed = new HashSet<>();
        for (Question question : attempt.getQuestions()) allowed.add(question.getQuesid());
        Map<Long, String> clean = new HashMap<>();
        for (Map.Entry<Long, String> entry : request.getAnswers().entrySet()) {
            if (entry.getKey() == null || !allowed.contains(entry.getKey())) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Answer contains a question outside this attempt");
            }
            String selected = entry.getValue() == null ? "" : entry.getValue().trim();
            if (!selected.isEmpty()) {
                Question question = null;
                for (Question candidate : attempt.getQuestions()) if (candidate.getQuesid() == entry.getKey()) question = candidate;
                if (question == null || !isValidSubmittedAnswer(question, selected)) {
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid option for question " + entry.getKey());
                }
            }
            clean.put(entry.getKey(), selected);
        }
        try { attempt.setAnswersJson(objectMapper.writeValueAsString(clean)); }
        catch (Exception ex) { throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, "Could not save exam progress"); }
        attemptRepository.save(attempt);
    }

    private Map<Long, String> readAnswers(String json) {
        try {
            if (json == null || json.trim().isEmpty()) return new HashMap<>();
            return objectMapper.readValue(json, new TypeReference<Map<Long, String>>() {});
        } catch (Exception ex) { return new HashMap<>(); }
    }

    @Transactional
    public ExamResultResponse submitExam(Long attemptId, String username, ExamSubmissionRequest request) {
        ExamAttempt attempt = attemptRepository.findForSubmission(attemptId, username)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Exam attempt not found"));
        if (!"IN_PROGRESS".equals(attempt.getStatus())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This exam attempt has already been submitted");
        }
        if (LocalDateTime.now().isAfter(attempt.getExpiresAt().plusSeconds(10))) {
            throw new ResponseStatusException(HttpStatus.GONE, "The exam time has expired. Start a new attempt");
        }
        if (request == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Submission body is required");
        }

        Map<Long, String> submitted = readAnswers(attempt.getAnswersJson());
        Set<Long> allowedQuestionIds = new HashSet<>();
        for (Question question : attempt.getQuestions()) allowedQuestionIds.add(question.getQuesid());
        List<ExamSubmissionRequest.SubmittedAnswer> submittedAnswers = request.getAnswers();
        Map<Long, String> finalSubmitted = new HashMap<>();
        if (submittedAnswers != null) {
            for (ExamSubmissionRequest.SubmittedAnswer item : submittedAnswers) {
                if (item == null || item.getQuestionId() == null || !allowedQuestionIds.contains(item.getQuestionId())) {
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Submission contains a question that was not assigned to this attempt");
                }
                String selected = item.getSelectedAnswer() == null ? "" : item.getSelectedAnswer().trim();
                if (finalSubmitted.put(item.getQuestionId(), selected) != null) {
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "A question was submitted more than once");
                }
            }
        }
        submitted.putAll(finalSubmitted);

        List<Question> attemptQuestions = new ArrayList<>(attempt.getQuestions());
        int attempted = 0;
        int correct = 0;
        int incorrect = 0;
        int pendingManual = 0;
        double earnedQuestionMarks = 0.0;
        double availableQuestionMarks = 0.0;
        List<Answer> answerRows = new ArrayList<>();
        for (Question question : attemptQuestions) {
            String selected = submitted.containsKey(question.getQuesid()) ? submitted.get(question.getQuesid()) : "";
            double questionMarks = question.getMarks() > 0 ? question.getMarks() : 1.0;
            availableQuestionMarks += questionMarks;
            boolean manualQuestion = isManualQuestion(question);
            if (!selected.isEmpty()) {
                if (!isValidSubmittedAnswer(question, selected)) {
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid answer submitted for question " + question.getQuesid());
                }
                attempted++;
                if (manualQuestion) {
                    pendingManual++;
                } else if (isCorrectAnswer(question, selected)) {
                    correct++;
                    earnedQuestionMarks += questionMarks;
                } else {
                    incorrect++;
                }
            }
            Answer answer = new Answer();
            answer.setQuestion(question);
            answer.setUserAnswer(selected);
            answer.setManualGradingRequired(manualQuestion && !selected.isEmpty());
            answer.setGraded(!manualQuestion || selected.isEmpty());
            answer.setAwardedMarks(!manualQuestion && !selected.isEmpty() && isCorrectAnswer(question, selected) ? questionMarks : 0.0);
            answerRows.add(answer);
        }

        double maxMarks;
        try { maxMarks = Double.parseDouble(attempt.getQuiz().getMaxMarks().trim()); }
        catch (RuntimeException ex) { throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Quiz maximum marks are invalid"); }
        double penalty = incorrect * Math.max(0.0, attempt.getQuiz().getNegativeMarking());
        double rawScore = Math.max(0.0, earnedQuestionMarks - penalty);
        double marks = BigDecimal.valueOf(maxMarks)
                .multiply(BigDecimal.valueOf(rawScore))
                .divide(BigDecimal.valueOf(Math.max(availableQuestionMarks, 0.000001)), 2, RoundingMode.HALF_UP)
                .doubleValue();
        double percentage = BigDecimal.valueOf(marks)
                .multiply(BigDecimal.valueOf(100))
                .divide(BigDecimal.valueOf(maxMarks), 2, RoundingMode.HALF_UP)
                .doubleValue();

        Result result = new Result();
        result.setUser(attempt.getUser());
        result.setQuiz(attempt.getQuiz());
        result.setMarks(marks);
        result.setCorrectAns(correct);
        result.setIncorrectAns(incorrect);
        result.setPendingGrading(pendingManual > 0);
        result.setAttempted(attempted);
        result.setTotalQuestions(attemptQuestions.size());
        result.setPercentage(percentage);
        result.setPassed(pendingManual == 0 && (attempt.getQuiz().getPassPercentage() <= 0 || percentage >= attempt.getQuiz().getPassPercentage()));
        result.setSubmittedAt(LocalDateTime.now());
        result = resultRepository.save(result);

        for (Answer answer : answerRows) answer.setResult(result);
        result.setAnswer(answerRows);
        resultRepository.save(result);

        attempt.setStatus("SUBMITTED");
        attempt.setSubmittedAt(result.getSubmittedAt());
        attemptRepository.save(attempt);
        return new ExamResultResponse(result);
    }

    @Transactional(readOnly = true)
    public List<ExamResultResponse> getMyResults(String username) {
        List<Result> results = resultRepository.findByUser_UsernameOrderBySubmittedAtDesc(username);
        List<ExamResultResponse> response = new ArrayList<>();
        for (Result result : results) response.add(new ExamResultResponse(result));
        return response;
    }

    @Transactional(readOnly = true)
    public List<ExamReviewItem> getMyReview(Long resultId, String username) {
        Result result = resultRepository.findByRidAndUser_Username(resultId, username)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Result not found"));
        if (result.getQuiz() != null && !result.getQuiz().isAllowReview()) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Review is disabled for this exam");
        }
        List<ExamReviewItem> review = new ArrayList<>();
        for (Answer answer : result.getAnswer()) review.add(new ExamReviewItem(answer));
        return review;
    }

    private boolean isManualQuestion(Question question) {
        String type = question.getQuestionType() == null ? "" : question.getQuestionType().trim();
        return "ESSAY".equalsIgnoreCase(type) || "DESCRIPTIVE".equalsIgnoreCase(type);
    }

    private boolean isValidSubmittedAnswer(Question question, String selected) {
        String type = question.getQuestionType() == null ? "SINGLE_CHOICE" : question.getQuestionType();
        if ("SHORT_ANSWER".equalsIgnoreCase(type) || "FILL_BLANK".equalsIgnoreCase(type)
                || "ESSAY".equalsIgnoreCase(type) || "DESCRIPTIVE".equalsIgnoreCase(type)) return selected.length() <= 5000;
        if ("MULTIPLE_SELECT".equalsIgnoreCase(type)) {
            String[] values = selected.split(",");
            if (values.length == 0) return false;
            for (String value : values) if (!isOneOfOptions(question, value.trim())) return false;
            return true;
        }
        return isOneOfOptions(question, selected);
    }

    private boolean isCorrectAnswer(Question question, String selected) {
        String expected = question.getAnswer() == null ? "" : question.getAnswer().trim();
        if ("SHORT_ANSWER".equalsIgnoreCase(question.getQuestionType()) || "FILL_BLANK".equalsIgnoreCase(question.getQuestionType())) return expected.equalsIgnoreCase(selected.trim());
        if ("MULTIPLE_SELECT".equalsIgnoreCase(question.getQuestionType())) {
            Set<String> expectedSet = new HashSet<>();
            Set<String> selectedSet = new HashSet<>();
            for (String value : expected.split(",")) expectedSet.add(value.trim().toLowerCase());
            for (String value : selected.split(",")) selectedSet.add(value.trim().toLowerCase());
            return !expectedSet.isEmpty() && expectedSet.equals(selectedSet);
        }
        return expected.equalsIgnoreCase(selected.trim());
    }

    private boolean isOneOfOptions(Question question, String selected) {
        return equalsOption(question.getOption1(), selected)
                || equalsOption(question.getOption2(), selected)
                || equalsOption(question.getOption3(), selected)
                || equalsOption(question.getOption4(), selected);
    }

    private boolean equalsOption(String option, String selected) {
        return option != null && option.trim().equalsIgnoreCase(selected);
    }
}
