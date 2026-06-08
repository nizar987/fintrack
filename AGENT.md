# AGENT.md - FinTrack Development Agent Workspace

Welcome to FinTrack Agent Workspace. This document details the technical setup, project architecture, standards, and workflow instructions for the AI agents collaborating on the development of the **FinTrack** application.

---

## 1. Project Overview & Context
- **Project Name:** FinTrack
- **Description:** AI-Powered Financial Tracking App. Fully online, real-time sync, cross-platform mobile app targeting Indonesian users.
- **Frontend Stack:** Flutter 3.x (Dart 3.x)
- **State Management:** Riverpod 2.x
- **Routing:** go_router
- **Backend Infrastructure:** Firebase Suite (Auth, Firestore, Cloud Functions, FCM, Crashlytics, Analytics) + Supabase (Storage)
- **AI Engine:** Google Gemini 1.5 Flash API via Vertex AI (hosted in GCP `asia-southeast2` Jakarta)
- **OCR Engine:** Google ML Kit (on-device) + Cloud Vision API (fallback)
- **Local Cache:** Hive

---

## 2. Architecture & Design Patterns
We adhere strictly to **Clean Architecture** combined with Riverpod for state management:

### 2.1 Layer Breakdown
1. **Presentation Layer (`lib/presentation/`)**
   - **Widgets / Screens:** Pure UI rendering. No direct business logic.
   - **Riverpod Providers/Notifiers:** Manages UI states and acts as a bridge between the Presentation and Domain layers.
2. **Domain Layer (`lib/domain/`)**
   - **Entities:** Plain Dart classes representing business data. Must be immutable.
   - **Use Cases:** Contains application-specific business rules.
   - **Repository Interfaces:** Defines contracts for data operations.
3. **Data Layer (`lib/data/`)**
   - **Models:** Extends Entities with serialization logic (e.g., `fromJson`, `toJson`).
   - **Repository Implementations:** Implements Domain Repository interfaces. Coordinates data retrieval from Remote and Local sources.
   - **Data Sources:** 
     - `RemoteDataSource`: Interacts with Cloud Firestore, Firebase Storage, and Firebase Functions.
     - `LocalDataSource`: Handles offline caching via Hive.

### 2.2 Directory Structure
```text
lib/
├── core/
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   └── errors/
├── domain/
│   ├── entities/
│   ├── usecases/
│   └── repositories/
├── data/
│   ├── models/
│   ├── datasources/
│   │   ├── remote/
│   │   └── local/
│   └── repositories/
└── presentation/
    ├── screens/
    ├── widgets/
    └── providers/
```

---

## 3. Data Schema & Contracts (Firestore Model)
Ensure database mutations align with the following schemas defined in the PRD:

### 3.1 `users/{userId}`
```json
{
  "email": "string",
  "displayName": "string",
  "photoUrl": "string?",
  "currency": "IDR",
  "timezone": "Asia/Jakarta",
  "createdAt": "timestamp",
  "settings": {
    "biometricEnabled": "boolean",
    "dailyReminderTime": "string",
    "lowBalanceThreshold": "double"
  }
}
```

### 3.2 `accounts/{accountId}`
```json
{
  "userId": "string",
  "name": "string",
  "type": "bank | ewallet | cash | credit",
  "balance": "double",
  "color": "string",
  "icon": "string",
  "isActive": "boolean",
  "createdAt": "timestamp"
}
```

### 3.3 `transactions/{txId}`
```json
{
  "userId": "string",
  "accountId": "string",
  "type": "income | expense | transfer",
  "amount": "double",
  "categoryId": "string",
  "subcategory": "string?",
  "date": "timestamp",
  "note": "string?",
  "attachments": ["string"],
  "location": {
    "latitude": "double",
    "longitude": "double"
  }?,
  "isRecurring": "boolean",
  "recurringConfig": {
    "frequency": "daily | weekly | monthly",
    "nextRun": "timestamp"
  }?,
  "createdAt": "timestamp"
}
```

### 3.4 `savingGoals/{goalId}`
```json
{
  "userId": "string",
  "name": "string",
  "targetAmount": "double",
  "currentAmount": "double",
  "deadline": "timestamp",
  "icon": "string",
  "status": "active | completed | paused",
  "contributions": [
    {
      "amount": "double",
      "date": "timestamp",
      "accountId": "string"
    }
  ]
}
```

---

## 4. Coding Standards & Guidelines
- **Null Safety:** Strict Dart Null Safety is required. Do not use `!` operator blindly; use safe-guards, null checks, and assertions.
- **Immutability:** Use `@immutable` or annotations like `freezed` for models and domain entities.
- **State Management:** Avoid using `StatefulWidget` unless necessary for local widget lifecycle operations (like animations, controller management). Use Riverpod `Notifier` or `AsyncNotifier` for business logic states.
- **Localization:** Ensure support for Indonesian (`id`) and English (`en`). Localized strings must be stored in standard translation maps/files.
- **Error Handling:** Avoid silencing exceptions. Wrap API calls in `Either` (using `fpdart` or custom classes) to gracefully pass failures (e.g., `ServerFailure`, `CacheFailure`) to the UI.
- **Security:** Do not expose Vertex AI/Gemini API keys directly in the frontend app. All AI processing and orchestrations must route via Firebase Cloud Functions.

---

## 5. Security & Privacy Compliance
- **PDPA & OJK Compliance:** Personally Identifiable Information (PII) like names or emails should not be sent directly to external AI models. Send only aggregate, anonymized data for insights generation.
- **Network Security:** Use HTTPS/TLS 1.3 only. 
- **Local Storage Security:** Sensitive data in the app (e.g. session tokens) must be saved securely (e.g., using `flutter_secure_storage`). Standard configs can use Hive.
