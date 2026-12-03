package com.exam.examportal.entity;
import javax.persistence.Column;
import java.time.LocalDateTime; import javax.persistence.*;
@Entity @Table(name="notifications") public class Notification { @Id @GeneratedValue(strategy=GenerationType.IDENTITY) private Long id; @Column(nullable=false) private String username; @Column(nullable=false,length=500) private String message; private String type="INFO";@Column(name = "is_read", nullable = false)
private boolean read; private LocalDateTime createdAt=LocalDateTime.now(); public Long getId(){return id;} public String getUsername(){return username;} public void setUsername(String v){username=v;} public String getMessage(){return message;} public void setMessage(String v){message=v;} public String getType(){return type;} public void setType(String v){type=v;} public boolean isRead(){return read;} public void setRead(boolean v){read=v;} public LocalDateTime getCreatedAt(){return createdAt;} }
