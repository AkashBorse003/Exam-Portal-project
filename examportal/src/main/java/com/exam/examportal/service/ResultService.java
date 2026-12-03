// ResultService.java
package com.exam.examportal.service;

import java.util.List;

import com.exam.examportal.entity.exam.Result;

public interface ResultService {

    Result getResultById(Long resultid);
    List<Result> getAllResults();
    Boolean addResult(Result result);
    Result updateResultRid(Result result);
    Boolean deleteResultRid(Long resultid);

    List<Result> getResultByUserId(Long userId);
   // Result updateResultUserId(Long userId, Result result);
    Boolean deleteResultUid(Long userId);
    // Method to get results by user ID
     List<Result> getResultsByUserId(Long userId);
     Result addResultByUserId(Long userId, Result result);
    // Result updateResultByUserId(Long userId, Long resultId, Result newResult);
	Result updateResultByUserId(Long userId, Long resultId, Result newResult);
}
