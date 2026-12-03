package com.exam.examportal.service;
//
//import java.util.Set;


import com.exam.examportal.entity.User;
import com.exam.examportal.entity.UserRole;
import java.util.Set;
import org.springframework.stereotype.Service;

@Service
public interface UserService {
    java.util.List<com.exam.examportal.entity.User> getAllUsers();
  User createUser(User paramUser, Set<UserRole> paramSet) throws Exception;
  
  User getUser(String paramString);
  
  void deleteUser(Long paramLong);
  
  User updateUser(User paramUser);
}

//
//import org.springframework.stereotype.Service;
//
//import com.exam.examportal.entity.User;
//import com.exam.examportal.entity.UserRole;
//
//@Service
//public interface UserService {
//
//	//creating user
//	public User createUser(User user,Set<UserRole> userRoles) throws Exception;
//
//	//get user by username
//	public User getUser(String username);
//
//	//delete user by id
//	public void deleteUser(Long userid);
//
//	//update user
//	public User updateUser(User user);
//
//	//find user by id
//	//public User getUserById(Long id);
//}
