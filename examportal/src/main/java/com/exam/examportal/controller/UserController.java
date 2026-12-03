package com.exam.examportal.controller;

import java.util.HashSet;
import java.util.Set;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.exam.examportal.entity.Role;
import com.exam.examportal.entity.User;
import com.exam.examportal.entity.UserRole;
import com.exam.examportal.service.UserService;

@RestController
@RequestMapping("/user")
@CrossOrigin("*")
public class UserController {
    @Autowired private UserService userService;

    @PostMapping("/")
    public User createUser(@RequestBody User user) throws Exception {
        user.setProfile("default.png");
        Set<UserRole> roles = new HashSet<>();
        Role role = new Role();
        role.setRoleid(45L);
        role.setRolename("Normal");
        UserRole userRole = new UserRole();
        userRole.setUser(user);
        userRole.setRole(role);
        roles.add(userRole);
        return userService.createUser(user, roles);
    }

    @GetMapping("/all")
    @PreAuthorize("hasAuthority('ADMIN')")
    public java.util.List<User> getAllUsers() { return userService.getAllUsers(); }

    @GetMapping("/{username}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public User getUser(@PathVariable("username") String username) {
        return userService.getUser(username);
    }

    @DeleteMapping("/{userid}")
    @PreAuthorize("hasAuthority('ADMIN')")
    public void deleteUser(@PathVariable("userid") Long userid) {
        userService.deleteUser(userid);
    }

    @PutMapping("/update")
    @PreAuthorize("hasAuthority('ADMIN')")
    public User updateUser(@RequestBody User user) {
        return userService.updateUser(user);
    }
}
