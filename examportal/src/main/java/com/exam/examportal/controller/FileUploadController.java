package com.exam.examportal.controller;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/files")
public class FileUploadController {
 @Value("${app.upload-dir:uploads}") private String uploadDir;
 @PostMapping("/upload") @PreAuthorize("isAuthenticated()")
 public ResponseEntity<?> upload(@RequestParam("file") MultipartFile file) throws IOException {
  if(file.isEmpty() || file.getSize()>10_000_000) return ResponseEntity.badRequest().body("File is empty or exceeds 10 MB.");
  String type=file.getContentType()==null?"":file.getContentType();
  if(!(type.startsWith("image/") || type.equals("application/pdf") || type.equals("text/plain"))) return ResponseEntity.badRequest().body("Only images, PDF and text files are allowed.");
  String ext=""; String name=file.getOriginalFilename(); if(name!=null&&name.lastIndexOf('.')>=0) ext=name.substring(name.lastIndexOf('.')).replaceAll("[^A-Za-z0-9.]","");
  Path root=Paths.get(uploadDir).toAbsolutePath().normalize(); Files.createDirectories(root); String stored=UUID.randomUUID()+ext; Path target=root.resolve(stored).normalize(); if(!target.startsWith(root)) return ResponseEntity.badRequest().build();
  Files.copy(file.getInputStream(),target); return ResponseEntity.ok(java.util.Collections.singletonMap("url","/uploads/"+stored));
 }
}
