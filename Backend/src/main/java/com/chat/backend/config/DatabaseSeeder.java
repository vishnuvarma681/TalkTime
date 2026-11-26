package com.chat.backend.config;

import com.chat.backend.model.User;
import com.chat.backend.repository.UserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.LocalDateTime;

@Configuration
public class DatabaseSeeder {

    @Bean
    CommandLineRunner initDatabase(UserRepository userRepository) {
        return args -> {
            if (!userRepository.existsById("echo_bot")) {
                User bot = new User(
                        "echo_bot",
                        "bot@chat.com",
                        "Echo Bot (Auto-Reply)",
                        "https://cdn-icons-png.flaticon.com/512/4712/4712035.png"
                );
                userRepository.save(bot);
                System.out.println("Seeded Echo Bot in database.");
            }

            if (!userRepository.existsById("jane_doe")) {
                User jane = new User(
                        "jane_doe",
                        "jane@chat.com",
                        "Jane Doe",
                        ""
                );
                userRepository.save(jane);
                System.out.println("Seeded Jane Doe in database.");
            }

            if (!userRepository.existsById("john_doe")) {
                User john = new User(
                        "john_doe",
                        "john@chat.com",
                        "John Doe",
                        ""
                );
                userRepository.save(john);
                System.out.println("Seeded John Doe in database.");
            }
        };
    }
}
