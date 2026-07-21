package com.chat.backend.controller;

import com.chat.backend.dto.SyncUserRequest;
import com.chat.backend.model.User;
import com.chat.backend.repository.UserRepository;
import com.chat.backend.security.UserPrincipal;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.Optional;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final UserRepository userRepository;

    public AuthController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @PostMapping("/sync")
    public ResponseEntity<User> syncUser(
            @AuthenticationPrincipal UserPrincipal principal,
            @RequestBody SyncUserRequest request) {
        
        if (principal == null) {
            return ResponseEntity.status(401).build();
        }

        Optional<User> existingUser = userRepository.findById(principal.getUid());
        User user;
        if (existingUser.isPresent()) {
            user = existingUser.get();
            user.setDisplayName(request.getDisplayName());
            user.setPhotoUrl(request.getPhotoUrl());
            user.setLastSeen(LocalDateTime.now());
        } else {
            user = new User(principal.getUid(), principal.getUsername(), request.getDisplayName(), request.getPhotoUrl());
        }

        userRepository.save(user);
        return ResponseEntity.ok(user);
    }
}
