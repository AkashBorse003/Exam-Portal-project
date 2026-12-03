package com.exam.examportal.repo;


import com.exam.examportal.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<User, Long> {
  User findByusername(String paramString);
  User findByEmail(String email);
  long countByUserRolesRoleRolename(String rolename);
}

//import org.springframework.data.jpa.repository.JpaRepository;
//
//import com.exam.examportal.entity.User;
//
//public interface UserRepository extends JpaRepository<User, Long>{
//
//	public User findByusername(String username);
//
//}
