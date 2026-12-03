package com.exam.examportal.entity;
import com.exam.examportal.entity.JwtRequest;

public class JwtRequest {
  String username;
  
  String password;
  
  public JwtRequest() {}
  
  public JwtRequest(String username, String password) {
    this.username = username;
    this.password = password;
  }
  
  public String getUsername() {
    return this.username;
  }
  
  public void setUsername(String username) {
    this.username = username;
  }
  
  public String getPassword() {
    return this.password;
  }
  
  public void setPassword(String password) {
    this.password = password;
  }
}


//
//public class JwtRequest {
//
//	String username;
//	String password;
//
//	public JwtRequest()
//	{
//
//	}
//
//	public JwtRequest(String username, String password) {
//		super();
//		this.username = username;
//		this.password = password;
//	}
//
//	public String getUsername() {
//		return username;
//	}
//
//	public void setUsername(String username) {
//		this.username = username;
//	}
//
//	public String getPassword() {
//		return password;
//	}
//
//	public void setPassword(String password) {
//		this.password = password;
//	}
//}
