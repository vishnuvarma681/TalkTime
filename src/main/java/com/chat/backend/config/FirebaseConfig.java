package com.chat.backend.config;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.Resource;
import org.springframework.core.io.ResourceLoader;

import jakarta.annotation.PostConstruct;
import java.io.InputStream;

@Configuration
public class FirebaseConfig {

    private final ResourceLoader resourceLoader;

    @Value("${app.firebase.config-path}")
    private String configPath;

    public FirebaseConfig(ResourceLoader resourceLoader) {
        this.resourceLoader = resourceLoader;
    }

    @PostConstruct
    public void initializeFirebase() {
        try {
            Resource resource = resourceLoader.getResource(configPath);
            if (!resource.exists()) {
                System.err.println("Firebase configuration file not found at: " + configPath);
                System.err.println("Running without Firebase Admin initialization. Requests verifying Firebase ID tokens will fail.");
                return;
            }

            try (InputStream serviceAccount = resource.getInputStream()) {
                byte[] bytes = serviceAccount.readAllBytes();
                String content = new String(bytes);
                if (content.contains("PLACEHOLDER-YOUR-KEY-HERE")) {
                    System.err.println("WARNING: Firebase service account file contains placeholder values!");
                    System.err.println("Please replace src/main/resources/firebase-service-account.json with your actual service account key from the Firebase console.");
                    return;
                }

                try (InputStream configStream = resource.getInputStream()) {
                    FirebaseOptions options = FirebaseOptions.builder()
                            .setCredentials(GoogleCredentials.fromStream(configStream))
                            .build();

                    if (FirebaseApp.getApps().isEmpty()) {
                        FirebaseApp.initializeApp(options);
                        System.out.println("Firebase Admin SDK initialized successfully.");
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Error initializing Firebase Admin SDK: " + e.getMessage());
            System.err.println("Note: The server will start, but Firebase Authentication verification will fail until a valid key is provided.");
        }
    }
}
