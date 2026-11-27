# TalkTime – Real-Time One-to-One Messaging Application

TalkTime is a real-time one-to-one messaging application built using Flutter and Spring Boot. It enables users to communicate through instant messaging with secure authentication and persistent chat history.

The application uses Firebase Authentication for user sign-in, Spring Boot for backend services, MySQL for persistent data storage, and STOMP over WebSocket for real-time message delivery.

## Demo Video

[Watch TalkTime Demo](https://drive.google.com/file/d/11Q1Hor_2hInMn1D3KsCoFMXDQ1f1TgB-/view?usp=drive_link)

## Features

- Email and password registration and sign-in.
- Google Sign-In using Firebase Authentication.
- Secure Firebase ID-token verification in the Spring Boot backend.
- User profile synchronization with the backend.
- Fetching registered users available for chatting.
- One-to-one chat room creation and retrieval.
- Persistent chat history using MySQL.
- Real-time message delivery using STOMP over WebSocket.
- REST API integration for user and chat management.
- Android-based messaging interface.

## Tech Stack

| Layer | Technologies |
|---|---|
| Mobile Application | Flutter, Dart |
| State Management | Provider |
| Authentication | Firebase Authentication, Google Sign-In |
| Backend | Java 22, Spring Boot 3.3.1 |
| API | Spring Web, REST APIs |
| Real-Time Communication | Spring WebSocket, STOMP |
| Persistence | Spring Data JPA, Hibernate |
| Database | MySQL |
| Build Tools | Maven, Flutter CLI |

## Application Architecture

TalkTime follows a client-server architecture where Flutter handles the user interface and Spring Boot manages backend operations.

### Application Workflow

1. Users register or sign in using Firebase Authentication.
2. The Flutter application obtains a Firebase ID token.
3. The application sends the token to the Spring Boot backend through the `Authorization: Bearer <token>` header.
4. The backend verifies the Firebase token and synchronizes the authenticated user.
5. The Flutter application fetches available users through REST APIs.
6. Users create or retrieve one-to-one chat rooms.
7. Existing chat history is retrieved from MySQL through backend APIs.
8. Messages are exchanged through a STOMP-based WebSocket connection.
9. Spring Boot processes incoming messages and delivers them to the appropriate chat participants.
10. Chat messages are persisted using Spring Data JPA and MySQL.

## Getting Started

Follow these instructions to configure and run TalkTime locally.

### Prerequisites

Install the following tools:

- Flutter SDK.
- Dart SDK compatible with the version specified in `Frontend/pubspec.yaml` (^3.12.0).
- Java JDK 22.
- Apache Maven.
- MySQL Server.
- Android Studio with an Android emulator or a physical Android device.
- Firebase project with Firebase Authentication enabled.

Verify your installations:

```bash
flutter --version
dart --version
java -version
mvn -version
```

### 1. Clone the Repository

```bash
git clone https://github.com/vishnuvarma681/TalkTime.git
cd TalkTime
```

The merged repository contains the following structure:

```text
TalkTime/
│
├── Backend/
│   ├── src/
│   │   └── main/
│   │       ├── java/
│   │       └── resources/
│   ├── pom.xml
│   └── ...
│
├── Frontend/
│   ├── android/
│   ├── lib/
│   ├── assets/
│   ├── pubspec.yaml
│   └── ...
│
└── README.md
```

### 2. Configure MySQL

Start your MySQL server and create the database:

```sql
CREATE DATABASE chat_db;
```

The backend uses Spring Data JPA and Hibernate for database operations.

The current configuration uses schema update mode, allowing Hibernate to create or update entity tables when the application starts.

### 3. Configure the Backend

Open the backend configuration file:

```text
Backend/src/main/resources/application.yml
```

Configure the MySQL database connection and Firebase Admin SDK settings.

Example configuration:

```yaml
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
```

**Configure environment variables (PowerShell):**

```powershell
$env:DB_USERNAME = "root"
$env:DB_PASSWORD = "YOUR_MYSQL_PASSWORD"
$env:SERVER_PORT = "8081"
```

You can also configure `DB_URL` if your MySQL host, port, or database name differs from the example.

**Important:** The backend port must match the port configured in the Flutter application.

The current Flutter services use port `8081`.

### 4. Configure Firebase

TalkTime uses Firebase Authentication on the Flutter client and Firebase Admin SDK on the Spring Boot backend.

Use the same Firebase project for both.

#### Android Firebase Configuration

1. Open the Firebase Console.
2. Create or select your Firebase project.
3. Register your Android application using its actual application ID.
4. Download `google-services.json`.
5. Place the file inside:

```text
Frontend/android/app/google-services.json
```

6. Open Firebase Authentication.
7. Enable the following authentication providers:
   - Email/Password
   - Google Sign-In

For Google Sign-In, add the required Android SHA-1 and SHA-256 fingerprints in Firebase project settings.

#### Backend Firebase Admin Configuration

1. Open Firebase Console.
2. Navigate to Project Settings → Service Accounts.
3. Generate a private key for the Firebase Admin SDK.
4. Download the service-account JSON file.
5. Save it locally as:

```text
Backend/src/main/resources/firebase-service-account.json
```

The backend configuration references this file through:

```yaml
app:
  firebase:
    config-path: classpath:firebase-service-account.json
```

**Security Warning:** Never commit the Firebase Admin service-account JSON file or expose its private key publicly.

### 5. Run the Backend

Open a terminal at the repository root:

```bash
cd Backend
```

Start the Spring Boot application:

```bash
mvn clean spring-boot:run
```

The backend should start at:

```text
http://localhost:8081
```

Keep the backend terminal running.

### 6. Configure and Run the Flutter Application

Open another terminal at the repository root:

```bash
cd Frontend
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Select an Android emulator or connect a physical Android device.

### 7. Backend Connectivity

The Flutter application communicates with the backend using REST APIs and WebSocket connections.

#### Android Emulator Configuration

The Android Emulator uses `10.0.2.2` to access services running on the development computer.

HTTP API:

```text
http://10.0.2.2:8081/api
```

WebSocket:

```text
ws://10.0.2.2:8081/ws
```

#### Physical Android Device Configuration

To run TalkTime on a physical Android device:

1. Connect your phone and computer to the same Wi-Fi network.
2. Find your computer's local IP address.
3. Replace `10.0.2.2` with your computer's local IP address in:

```text
Frontend/lib/services/auth_service.dart
Frontend/lib/services/chat_service.dart
```

For example, if your computer's local IP is `192.168.1.10`:

HTTP API:

```text
http://192.168.1.10:8081/api
```

WebSocket:

```text
ws://192.168.1.10:8081/ws
```

Ensure that your firewall allows incoming connections on the backend port.

## Configuration Checklist

Before running the application, verify the following:

- [ ] MySQL Server is running.
- [ ] The `chat_db` database exists.
- [ ] Backend database credentials are configured.
- [ ] Backend port matches the Flutter configuration.
- [ ] Firebase Authentication is configured.
- [ ] Email/Password authentication is enabled.
- [ ] Google Sign-In is enabled if required.
- [ ] `google-services.json` exists in the correct Android directory.
- [ ] Firebase Admin service-account JSON exists in the backend resources directory.
- [ ] Firebase credentials and database passwords are not committed to Git.
- [ ] Backend is running before launching the Flutter application.

## Troubleshooting

| Problem | What to Check |
|---|---|
| Firebase initialization fails | Verify `google-services.json` and the Android application ID. |
| Backend cannot verify Firebase tokens | Verify the Firebase Admin service-account JSON and ensure it belongs to the same Firebase project. |
| MySQL connection fails | Check MySQL server status, database existence, and credentials. |
| Flutter cannot reach the backend | Verify the backend port and API URL. Use `10.0.2.2` for Android Emulator. |
| WebSocket connection fails | Confirm the backend is running and the Flutter WebSocket URL uses the correct host and port. |
| Google Sign-In fails | Verify Google authentication is enabled and the required SHA fingerprints are registered. |
| Chat history is not displayed | Check the chat history REST endpoint and MySQL persistence configuration. |
| Messages are not delivered in real time | Verify the STOMP connection, WebSocket endpoint, and message routing configuration. |

## Security Notes

- Never commit database passwords, Firebase Admin service-account files, private keys, or other credentials.
- Use environment variables or a secrets manager to store sensitive configuration.
- Verify Firebase ID tokens on the backend before processing authenticated requests.
- Do not expose Firebase Admin credentials in the Flutter application.
- If a credential has previously been committed to a public repository, rotate or revoke it.
- Use HTTPS and secure WebSocket connections (WSS) for production deployments.
- Local development settings should not be reused directly in production.

## Future Improvements

Potential areas for future development include:

- Message delivery and read indicators.
- Image and media sharing.
- Push notifications for incoming messages.
- Online and offline user status.
- Group messaging functionality.
- Message editing and deletion.
- Production deployment and scalability improvements.

---

**Developed by Vishnu Varma.**
