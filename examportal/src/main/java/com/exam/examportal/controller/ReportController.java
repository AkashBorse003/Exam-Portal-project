package com.exam.examportal.controller;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.List;

import javax.servlet.http.HttpServletResponse;

import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.font.PDType1Font;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.exam.examportal.entity.exam.Result;
import com.exam.examportal.repo.ResultRepository;

@RestController
@RequestMapping("/api/reports")
public class ReportController {
    private final ResultRepository results;
    public ReportController(ResultRepository results) { this.results = results; }

    @GetMapping(value = "/results.xlsx", produces = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<byte[]> exportXlsx() throws IOException {
        List<Result> data = results.findAll();
        try (XSSFWorkbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = workbook.createSheet("Exam Results");
            Row header = sheet.createRow(0);
            String[] columns = {"Result ID", "Student", "Email", "Quiz", "Marks", "Percentage", "Correct", "Incorrect", "Attempted", "Total", "Passed", "Submitted At"};
            for (int i = 0; i < columns.length; i++) header.createCell(i).setCellValue(columns[i]);
            int rowIndex = 1;
            for (Result r : data) {
                Row row = sheet.createRow(rowIndex++);
                row.createCell(0).setCellValue(r.getRid() == null ? 0 : r.getRid());
                row.createCell(1).setCellValue(r.getUser() == null ? "" : safe(r.getUser().getUsername()));
                row.createCell(2).setCellValue(r.getUser() == null ? "" : safe(r.getUser().getEmail()));
                row.createCell(3).setCellValue(r.getQuiz() == null ? "" : safe(r.getQuiz().getTitle()));
                row.createCell(4).setCellValue(r.getMarks()); row.createCell(5).setCellValue(r.getPercentage());
                row.createCell(6).setCellValue(r.getCorrectAns()); row.createCell(7).setCellValue(r.getIncorrectAns());
                row.createCell(8).setCellValue(r.getAttempted()); row.createCell(9).setCellValue(r.getTotalQuestions());
                row.createCell(10).setCellValue(r.isPassed() ? "YES" : "NO");
                row.createCell(11).setCellValue(r.getSubmittedAt() == null ? "" : r.getSubmittedAt().toString());
            }
            for (int i = 0; i < columns.length; i++) sheet.autoSizeColumn(i);
            workbook.write(out);
            return ResponseEntity.ok().header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=exam-results.xlsx")
                    .contentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")).body(out.toByteArray());
        }
    }

    @GetMapping(value = "/results.pdf", produces = MediaType.APPLICATION_PDF_VALUE)
    @PreAuthorize("hasAuthority('ADMIN')")
    public ResponseEntity<byte[]> exportPdf() throws IOException {
        List<Result> data = results.findAll();
        try (PDDocument doc = new PDDocument(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            PDPage page = new PDPage(); doc.addPage(page);
            PDPageContentStream cs = new PDPageContentStream(doc, page);
            cs.beginText(); cs.setFont(PDType1Font.HELVETICA_BOLD, 16); cs.newLineAtOffset(50, 750); cs.showText("Exam Portal - Result Report");
            cs.setFont(PDType1Font.HELVETICA, 9); cs.newLineAtOffset(0, -25); cs.showText("ID | Student | Quiz | Marks | Percentage | Status");
            int y = 0;
            for (Result r : data) {
                if (y++ >= 48) break;
                cs.newLineAtOffset(0, -13);
                String line = (r.getRid() == null ? "" : r.getRid()) + " | " + safe(r.getUser() == null ? "" : r.getUser().getUsername())
                        + " | " + safe(r.getQuiz() == null ? "" : r.getQuiz().getTitle()) + " | " + r.getMarks()
                        + " | " + r.getPercentage() + "% | " + (r.isPassed() ? "PASS" : "FAIL");
                cs.showText(line.length() > 115 ? line.substring(0, 115) : line);
            }
            cs.endText(); cs.close(); doc.save(out);
            return ResponseEntity.ok().header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=exam-results.pdf").contentType(MediaType.APPLICATION_PDF).body(out.toByteArray());
        }
    }

    @GetMapping(value = "/certificate/{resultId}.pdf", produces = MediaType.APPLICATION_PDF_VALUE)
    public ResponseEntity<byte[]> certificate(@PathVariable Long resultId, java.security.Principal principal) throws IOException {
        Result result = results.findByRidAndUser_Username(resultId, principal.getName()).orElse(null);
        if (result == null) return ResponseEntity.notFound().build();
        if (!result.isPassed()) return ResponseEntity.badRequest().build();
        try (PDDocument doc = new PDDocument(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            PDPage page = new PDPage(); doc.addPage(page); PDPageContentStream cs = new PDPageContentStream(doc, page);
            cs.beginText(); cs.setFont(PDType1Font.HELVETICA_BOLD, 24); cs.newLineAtOffset(105, 680); cs.showText("CERTIFICATE OF ACHIEVEMENT");
            cs.setFont(PDType1Font.HELVETICA, 14); cs.newLineAtOffset(55, -70); cs.showText("This certifies that " + safe(result.getUser().getUsername()));
            cs.newLineAtOffset(0, -28); cs.showText("has successfully completed " + safe(result.getQuiz().getTitle()));
            cs.newLineAtOffset(0, -28); cs.showText("with a score of " + result.getPercentage() + "%.");
            cs.newLineAtOffset(0, -55); cs.showText("Issued: " + (result.getSubmittedAt() == null ? "" : result.getSubmittedAt().toLocalDate().toString()));
            cs.endText(); cs.close(); doc.save(out);
            return ResponseEntity.ok().header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=certificate-" + resultId + ".pdf").contentType(MediaType.APPLICATION_PDF).body(out.toByteArray());
        }
    }
    private static String safe(String value) { return value == null ? "" : value.replaceAll("[\\r\\n\\t]", " ").replaceAll("[^\\x20-\\x7E]", "?"); }
}
