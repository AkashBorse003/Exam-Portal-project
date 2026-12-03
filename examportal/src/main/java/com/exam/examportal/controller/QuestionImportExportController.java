package com.exam.examportal.controller;

import com.exam.examportal.entity.exam.Question;
import com.exam.examportal.entity.exam.Quiz;
import com.exam.examportal.repo.QuestionRepository;
import com.exam.examportal.repo.QuizRepository;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/admin/questions")
public class QuestionImportExportController {
    private final QuestionRepository questions;
    private final QuizRepository quizzes;
    public QuestionImportExportController(QuestionRepository questions, QuizRepository quizzes) { this.questions=questions; this.quizzes=quizzes; }

    // CSV header: content,option1,option2,option3,option4,answer,explanation,difficulty,marks,tags,questionType,sectionName,shuffleOptions
    @PostMapping(value="/import/{quizId}", consumes=MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<?> importCsv(@PathVariable long quizId, @RequestParam("file") MultipartFile file) throws Exception {
        if(file.isEmpty() || file.getSize()>5_000_000) return ResponseEntity.badRequest().body("Upload a CSV smaller than 5 MB.");
        Quiz quiz=quizzes.findById(quizId).orElse(null); if(quiz==null) return ResponseEntity.notFound().build();
        List<Question> batch=new ArrayList<>();
        try(BufferedReader br=new BufferedReader(new InputStreamReader(file.getInputStream(), StandardCharsets.UTF_8))) {
            String line; boolean header=true; int row=0;
            while((line=br.readLine())!=null) { row++; if(header){header=false;continue;} if(line.trim().isEmpty()) continue;
                List<String> c=parseCsv(line); if(c.size()<6) return ResponseEntity.badRequest().body("Invalid CSV at row "+row+": at least 6 columns required.");
                Question q=new Question(); q.setQuiz(quiz); q.setContent(c.get(0)); q.setOption1(c.get(1)); q.setOption2(c.get(2)); q.setOption3(c.get(3)); q.setOption4(c.get(4)); q.setAnswer(c.get(5));
                if(c.size()>6) q.setExplanation(c.get(6)); if(c.size()>7) q.setDifficulty(c.get(7)); if(c.size()>8 && !c.get(8).isEmpty()) q.setMarks(Double.parseDouble(c.get(8))); if(c.size()>9) q.setTags(c.get(9)); if(c.size()>10 && !c.get(10).trim().isEmpty()) q.setQuestionType(c.get(10).trim().toUpperCase()); if(c.size()>11) q.setSectionName(c.get(11)); if(c.size()>12) q.setShuffleOptions(Boolean.parseBoolean(c.get(12)));
                boolean manual = "ESSAY".equalsIgnoreCase(q.getQuestionType()) || "DESCRIPTIVE".equalsIgnoreCase(q.getQuestionType());
                if(q.getContent().trim().isEmpty() || (!manual && q.getAnswer().trim().isEmpty())) return ResponseEntity.badRequest().body("Question and answer are required at row "+row);
                batch.add(q);
            }
        }
        if(batch.isEmpty()) return ResponseEntity.badRequest().body("CSV contains no question rows.");
        questions.saveAll(batch); return ResponseEntity.ok(java.util.Collections.singletonMap("imported",batch.size()));
    }

    @GetMapping(value="/export/{quizId}", produces="text/csv")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<byte[]> exportCsv(@PathVariable long quizId) {
        Quiz quiz=quizzes.findById(quizId).orElse(null); if(quiz==null) return ResponseEntity.notFound().build();
        StringBuilder out=new StringBuilder("content,option1,option2,option3,option4,answer,explanation,difficulty,marks,tags,questionType,sectionName,shuffleOptions\n");
        for(Question q:questions.findByQuiz(quiz)) out.append(csv(q.getContent())).append(',').append(csv(q.getOption1())).append(',').append(csv(q.getOption2())).append(',').append(csv(q.getOption3())).append(',').append(csv(q.getOption4())).append(',').append(csv(q.getAnswer())).append(',').append(csv(q.getExplanation())).append(',').append(csv(q.getDifficulty())).append(',').append(q.getMarks()).append(',').append(csv(q.getTags())).append(',').append(csv(q.getQuestionType())).append(',').append(csv(q.getSectionName())).append(',').append(q.isShuffleOptions()).append('\n');
        return ResponseEntity.ok().header(HttpHeaders.CONTENT_DISPOSITION,"attachment; filename=quiz-"+quizId+"-questions.csv").contentType(MediaType.parseMediaType("text/csv")).body(out.toString().getBytes(StandardCharsets.UTF_8));
    }
    private static String csv(String s){ if(s==null)return "\"\""; return "\""+s.replace("\"","\"\"")+"\""; }
    private static List<String> parseCsv(String line){ List<String> r=new ArrayList<>(); StringBuilder b=new StringBuilder(); boolean quote=false; for(int i=0;i<line.length();i++){char ch=line.charAt(i); if(ch=='\"'){if(quote&&i+1<line.length()&&line.charAt(i+1)=='\"'){b.append('\"');i++;}else quote=!quote;}else if(ch==','&&!quote){r.add(b.toString());b.setLength(0);}else b.append(ch);}r.add(b.toString());return r; }
}
