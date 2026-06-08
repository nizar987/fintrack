# PLAN.md - FinTrack Development & Execution Plan

This document outlines the detailed, step-by-step development roadmap for **FinTrack**, mapping the PRD requirements into actionable engineering phases and tasks.

---

## Phase 1: MVP Foundation (Bulan 1–3)
**Objective:** Launch a functional, reliable financial tracker application with core transactional capabilities and stable cloud synchronization.

### Sprint 1.1: Project Setup & Infrastructure
- [ ] Initialize Flutter project (Android & iOS).
- [ ] Setup Firebase project (Auth, Firestore, Storage, App Check).
- [ ] Configure multiple environments (Development, Staging, Production).
- [ ] Setup Riverpod and Clean Architecture directory structure.
- [ ] Integrate CI/CD (GitHub Actions + Fastlane) for automated builds and testing.
- [ ] Implement initial localized routing using `go_router`.

### Sprint 1.2: Authentication & User Management
- [ ] Implement UI for Splash Screen and Onboarding.
- [ ] Implement Firebase Auth (Email/Password, Google Sign-in, Apple Sign-in).
- [ ] Setup biometric authentication using `local_auth`.
- [ ] Develop PIN Lock functionality (4-6 digits, auto-lock on idle).
- [ ] User profile setup flow (Currency, Timezone, User Document Creation).

### Sprint 1.3: Core Modules - Accounts & Transactions
- [ ] Create domain entities and Firestore repositories for Accounts and Transactions.
- [ ] Build 'Add/Edit Account' UI and logic (manage balances).
- [ ] Build 'Add Transaction' UI (Income, Expense, Transfer) with custom keypad UI.
- [ ] Implement default and custom categories logic.
- [ ] Develop offline caching layer (Hive) for transactions for offline read capabilities.

### Sprint 1.4: Dashboard, Targets & Budgets
- [ ] Build Main Dashboard Overview UI (Total Balance, Pie Chart by Category).
- [ ] Build the "Saving Goals" logic and UI (Create target, view progress bar, top-up).
- [ ] Implement the "Budgeting" feature (Set category limits, visual comparisons).
- [ ] Develop Local and Push Notifications via FCM (Budget limits reached, low balance alert).

---

## Phase 2: AI Integration & Advanced Analytics (Bulan 4–6)
**Objective:** Differentiate FinTrack by integrating Google Gemini 1.5 Flash to provide smart insights, categorization, and chat assistance.

### Sprint 2.1: Cloud Functions & Prompt Engineering
- [ ] Set up Firebase Cloud Functions in Node.js environment (`asia-southeast2`).
- [ ] Integrate Google Vertex AI / Gemini API securely in the backend.
- [ ] Design and refine secure Prompts for transactional data (ensure PII is stripped).
- [ ] Develop anomaly detection background jobs (triggered by Firestore transaction writes).

### Sprint 2.2: AI Chat Assistant
- [ ] Build the Chat UI (messages list, input area, thinking state).
- [ ] Connect the Chat UI to the backend function which pipes data to Gemini.
- [ ] Build data-retrieval tools for Gemini so it can query user's aggregate transaction data (RAG approach).
- [ ] Refine AI tone to match localized Indonesian finance coaching.

### Sprint 2.3: Insights & Intelligent Reporting
- [ ] Implement logic to calculate the "Financial Health Score" based on 4 dimensions.
- [ ] Develop Weekly Insights notification generator (scheduled cloud function every Monday).
- [ ] Enhance Dashboard UI to surface AI Recommendations and Anomaly Alerts.

### Sprint 2.4: Receipt Scanning (OCR)
- [ ] Integrate Google ML Kit locally for fast receipt scanning.
- [ ] Build fallback mechanism: if confidence is low, securely send image to Cloud Vision API.
- [ ] Develop the UI parsing and confirmation screen to allow users to correct scanned totals/merchants.

---

## Phase 3: Enhancement, Reporting, and Scale (Bulan 7–9)
**Objective:** Broaden the financial ecosystem with external integrations, robust reporting, and collaborative features.

### Sprint 3.1: External Data Imports & Reporting
- [ ] Build logic to parse standard CSV formats (BCA, Mandiri, BRI, BNI).
- [ ] Implement detailed Monthly Reports with drill-down line charts and category breakdowns.
- [ ] Add PDF and CSV export functionalities.

### Sprint 3.2: Collaboration & Home Screen Utilities
- [ ] Enhance Firestore Security rules to allow shared/family accounts.
- [ ] Implement permission models (viewer/editor) for shared accounts.
- [ ] Build Android Home Screen Widgets for quick balance checks.
- [ ] Build iOS Widget Gallery components.

### Sprint 3.3: Advanced AI & Optimization
- [ ] Implement AI "What-if" simulation logic and UI.
- [ ] Generate Tax Summary Reports (mapping income to SPT formats).
- [ ] Conduct A/B testing on Onboarding flows based on Firebase Analytics.

---

## Active Development State / Currently Working On
_Status of ongoing tasks should be tracked here._

- **Status:** Setting up.
- **Current Task:** Project initiation and environment setups.
- **Next Steps:** Begin **Phase 1, Sprint 1.1** (Initialize Flutter, setup Firebase & Architecture).
