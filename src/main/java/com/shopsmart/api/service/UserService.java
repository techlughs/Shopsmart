package com.shopsmart.api.service;

import com.shopsmart.api.model.User;
import com.shopsmart.api.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class UserService {

    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    @Autowired
    private UserRepository userRepository;

    public User createUser(User user) {
        // The client sends a raw password in this field; we hash it
        // before it ever touches the database. The plain-text value
        // is never persisted or logged.
        String rawPassword = user.getPasswordHash();
        user.setPasswordHash(passwordEncoder.encode(rawPassword));
        return userRepository.save(user);
    }
}