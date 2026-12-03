package com.exam.examportal.service;

import com.exam.examportal.entity.User;
import com.exam.examportal.repo.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsPasswordService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserDetailsPasswordUpgradeService implements UserDetailsPasswordService {

    @Autowired
    private UserRepository userRepository;

    @Override
    @Transactional
    public UserDetails updatePassword(UserDetails userDetails, String newPassword) {
        User user = userRepository.findByusername(userDetails.getUsername());
        if (user == null) {
            throw new IllegalStateException("User disappeared while upgrading password");
        }

        user.setPassword(newPassword);
        return userRepository.save(user);
    }
}
