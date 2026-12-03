package com.exam.examportal.dto.exam;

import java.util.Map;

/** Incremental answer snapshot from the client; keys are question IDs. */
public class ExamProgressRequest {
    private Map<Long, String> answers;
    public Map<Long, String> getAnswers() { return answers; }
    public void setAnswers(Map<Long, String> answers) { this.answers = answers; }
}
