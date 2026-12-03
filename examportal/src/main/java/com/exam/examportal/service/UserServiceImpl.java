package com.exam.examportal.service;

import java.util.Set;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.exam.examportal.entity.User;
import com.exam.examportal.entity.UserRole;
import com.exam.examportal.repo.RoleRepository;
import com.exam.examportal.repo.UserRepository;

@Service
public class UserServiceImpl implements UserService {
    @Override public java.util.List<User> getAllUsers() { return userRepository.findAll(); }
    @Autowired private UserRepository userRepository;
    @Autowired private RoleRepository roleRepository;
    @Autowired private PasswordEncoder passwordEncoder;

    @Override
    @Transactional
    public User createUser(User user, Set<UserRole> userRoles) throws Exception {
        if (user == null || user.getUsername() == null || user.getUsername().trim().isEmpty()) {
            throw new IllegalArgumentException("Username is required");
        }
        if (userRepository.findByusername(user.getUsername().trim()) != null) {
            throw new Exception("User already Present!");
        }
        if (user.getPassword() == null || user.getPassword().isEmpty()) {
            throw new IllegalArgumentException("Password is required");
        }
        user.setUsername(user.getUsername().trim());
        user.setPassword(passwordEncoder.encode(user.getPassword()));
        for (UserRole userRole : userRoles) roleRepository.save(userRole.getRole());
        user.getUserRoles().addAll(userRoles);
        return userRepository.save(user);
    }

    @Override
    @Transactional(readOnly = true)
    public User getUser(String username) {
        return userRepository.findByusername(username);
    }

    @Override
    public void deleteUser(Long userId) {
        userRepository.deleteById(userId);
    }

    @Override
    @Transactional
    public User updateUser(User user) {
        if (user == null || user.getId() <= 0) throw new IllegalArgumentException("A valid user id is required");
        User existing = userRepository.findById(user.getId())
                .orElseThrow(() -> new IllegalArgumentException("User not found"));
        // Profile updates cannot change credentials, username, account state or roles.
        existing.setFirstname(user.getFirstname());
        existing.setLastname(user.getLastname());
        existing.setEmail(user.getEmail());
        existing.setPhone(user.getPhone());
        existing.setProfile(user.getProfile());
        return userRepository.save(existing);
    }
}
