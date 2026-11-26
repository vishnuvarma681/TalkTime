TalkTime
A real-time one-to-one messaging application built with Flutter and
Spring Boot. TalkTime uses Firebase Authentication for user sign-in,
a Spring Boot backend for authenticated APIs, MySQL for persistent chat
data, and STOMP over WebSocket for real-time messaging.

Features
- Email and password registration and sign-in.
- Google sign-in through Firebase Authentication.
- Firebase ID-token verification in the Spring Boot backend.
- User profile synchronization with the backend.
- Fetching users available to chat.
- One-to-one chat room creation or retrieval.
- Persistent chat history using MySQL and Spring Data JPA.
- Real-time message delivery using STOMP over WebSocket.
Tech Stack
  Layer                     Technologies
  Mobile app                Flutter, Dart
  State management          Provider
  Authentication            Firebase Authentication, Google Sign-In
  Backend                   Java 22, Spring Boot 3.3.1
  API                       Spring Web, REST
  Real-time communication   Spring WebSocket, STOMP
  Persistence               Spring Data JPA, Hibernate
  Database                  MySQL
  Build tools               Maven, Flutter CLI

Repository Structure

  TalkTime/
├── Backend/
│   ├── pom.xml
│   └── src/
│       └── main/
│           ├── java/com/chat/backend/
│           │   ├── config/
│           │   ├── controller/
│           │   ├── dto/
│           │   ├── model/
│           │   ├── repository/
│           │   └── security/
│           └── resources/
│               └── application.yml
│
├── Frontend/
│   ├── android/
│   ├── ios/
│   ├── lib/
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   ├── main.dart
│   │   └── theme.dart
│   └── pubspec.yaml
│
└── README.md

Application Flow

Flutter App
    |
    | Firebase Authentication
    | Firebase ID token
    v
Spring Boot Backend
    |
    | REST API
    | STOMP / WebSocket
    v
MySQL Database

1. A user registers or signs in through Firebase Authentication.
2. The Flutter app obtains a Firebase ID token.
3. The app sends the token to the backend in the
   Authorization: Bearer <token> header.
4. The backend verifies the token and synchronizes the user.
5. The app requests users, chat rooms, and chat history through REST
   endpoints.
6. Messages are sent and received through the STOMP WebSocket
   connection.

   Getting Started
Follow these steps to run the project locally.
Prerequisites
Install the following tools:
- Flutter SDK with
  Dart SDK compatible with the version in Frontend/pubspec.yaml
  (^3.12.0).
- Java JDK 22
  (the backend Maven configuration targets Java 22).
- Apache Maven.
- MySQL Server.
- Android Studio with an
  Android emulator, or a physical Android device.
- A Firebase project with Firebase Authentication enabled.

Verify your installations:
flutter --version
dart --version
java -version
mvn -version

1. Clone the repository
git clone https://github.com/vishnuvarma681/TalkTime.git
cd TalkTime

The commands below assume the merged repository contains the Backend/
and Frontend/ folders at its root.
2. Configure MySQL
Start MySQL and create the database:
CREATE DATABASE chat_db;

The backend uses Spring Data JPA/Hibernate. The current configuration
uses schema update mode, so the application can create or update its
entity tables when it starts.
3. Configure the backend
Open:Backend/src/main/resources/application.yml

Configure it with your local database credentials. Do not commit real
passwords. A suitable local configuration is:

server:
  port: ${SERVER_PORT:8081}

spring:
  datasource:
    url: ${DB_URL:jdbc:mysql://localhost:3306/chat_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true}
    username: ${DB_USERNAME:root}
    password: ${DB_PASSWORD}
    driver-class-name: com.mysql.cj.jdbc.Driver

  jpa:
    hibernate:
      ddl-auto: update
    show-sql: false
    properties:
      hibernate:
        dialect: org.hibernate.dialect.MySQLDialect

app:
  firebase:
    config-path: classpath:firebase-service-account.json

  Set your database password in PowerShell before starting the backend:
    $env:DB_USERNAME = "root"
    $env:DB_PASSWORD = "YOUR_MYSQL_PASSWORD"
    $env:SERVER_PORT = "8081"

    You can also set DB_URL if your MySQL host, port, or database name
differs from the example.
Port configuration: The Flutter source currently points to backend
port 8081, while the checked-in backend configuration has used port
8080. The example above sets the backend to 8081 so it matches the
Flutter URLs. If you choose another port, update the Flutter URLs in
Frontend/lib/services/auth_service.dart and
Frontend/lib/services/chat_service.dart to match.

4. Configure Firebase
TalkTime uses Firebase on both the Flutter client and the Spring Boot
server. Use the same Firebase project for both.
Android app configuration
1. Open the Firebase Console and create or select your Firebase
   project.
2. Register an Android app with this application ID:
3. Download google-services.json.
4. In Firebase Authentication, enable the Email/Password and
Google sign-in providers.
For Google sign-in, add your Android debug/release SHA fingerprints
in the Firebase project settings as appropriate for your build.
The google-services.json file is required for Android Firebase
initialization. Keep it in the correct local project path.
Backend Firebase Admin configuration
1. In the Firebase Console, open Project settings → Service
   accounts.
2. Generate a private key for the Firebase Admin SDK.
3. Save the downloaded JSON file locally as:
4. Do not commit this service-account file or share it publicly. The
backend .gitignore is expected to exclude it.

The backend configuration refers to this file using:
app:
  firebase:
    config-path: classpath:firebase-service-account.json

5. Run the backend
Open a terminal at the repository root:
cd Backend
mvn clean spring-boot:run

The backend should start on:
http://localhost:8081

Keep this terminal running.
6. Configure and run the Flutter app
Open a second terminal at the repository root:
cd Frontend
flutter pub get
flutter run

Select an Android emulator or connected device when prompted.
Backend URL for Android emulator
The current Flutter services use the Android Emulator host alias:
http://10.0.2.2:8081/api
ws://10.0.2.2:8081/ws

10.0.2.2 allows the Android emulator to reach services running on your
development computer.
Backend URL for a physical Android device
If you run the app on a physical phone:
1. Connect the phone and computer to the same network.
2. Find your computer's local network IP address.
3. Replace 10.0.2.2 in these files with that IP address:
   - Frontend/lib/services/auth_service.dart
   - Frontend/lib/services/chat_service.dart
4. Keep the HTTP and WebSocket ports consistent with the backend port.
For example, if your computer's local IP is 192.168.1.10 and the
backend runs on port 8081, use:

Make sure your firewall allows the phone to reach the backend port.
Configuration Checklist
Before testing the app, confirm:
- [ ] MySQL is running and the chat_db database exists.
- [ ] Backend database username and password are configured locally.
- [ ] Backend listens on the same port used by the Flutter app.
- [ ] Firebase Authentication has Email/Password enabled.
- [ ] Google sign-in is enabled if you want to use it.
- [ ] Frontend/android/app/google-services.json exists locally.
- [ ] Backend/src/main/resources/firebase-service-account.json
  exists locally.
- [ ] Firebase service-account and database credentials are not
  committed to Git.
- [ ] Backend is running before launching the Flutter app.
Troubleshooting

Problem What to check
Firebase initialization fails in    Confirm google-services.json is
Flutter                             in Frontend/android/app/ and the
Android application ID matches the
Firebase app.

  Backend cannot verify Firebase      Confirm the Firebase Admin
tokens                              service-account JSON exists at the
configured classpath location and
belongs to the same Firebase
project.

  MySQL connection fails              Check that MySQL is running,
chat_db exists, and the local
database credentials are correct.

  Flutter cannot reach the backend    Check the backend port and URL. Use
10.0.2.2 for the Android
emulator, not localhost.

  WebSocket connection fails          Confirm the backend is running and
the Flutter WebSocket URL uses the
correct host and port.
Google sign-in fails                Check that Google is enabled in
Firebase Authentication and the
relevant SHA fingerprints are
registered.
Security Notes
- Never commit database passwords, Firebase Admin service-account JSON
  files, private keys, or other credentials.
- If a credential has previously been committed to a public
  repository, rotate/revoke it. Removing it from the latest version
  does not remove it from Git history.
- Use environment variables or a secrets manager for credentials.
- The local-development settings in this README are not a production
  deployment configuration.
Future Improvements
Potential areas for future development include message delivery/read
indicators, media sharing, push notifications, and production
deployment.

Developed by Vishnu Varma.
