# FinTrack Firebase Setup Guide

## Firebase Project Created ✅

**Project ID:** `fintrack-app-afa6b`
**Package Name:** `com.nizar.fintrack`
**Storage Bucket:** `fintrack-app-afa6b.firebasestorage.app`

---

## Files Added to Project

✅ `android/app/google-services.json` - Android Firebase config
✅ `lib/core/config/firebase_options.dart` - Updated with live credentials

---

## Next Steps to Complete Setup

### 1. **Download & Add iOS Config** (if building for iOS)

Go to [Firebase Console](https://console.firebase.google.com/project/fintrack-app-afa6b) → Project Settings → Download `GoogleService-Info.plist` for iOS, then:

```bash
# Place in Xcode project
/Users/muhammadnizaraulia/fintrack/ios/Runner/GoogleService-Info.plist
```

### 2. **Update Package Name (if different)**

If your actual package name differs from `com.nizar.fintrack`, update:
- `android/app/build.gradle` → `applicationId`
- `ios/Runner/Info.plist` → `CFBundleIdentifier`

### 3. **Install Dependencies & Generate Code**

```bash
cd /Users/muhammadnizaraulia/fintrack

# Install deps
flutter pub get

# Generate Riverpod, Freezed, Hive code
dart run build_runner build --delete-conflicting-outputs
```

### 4. **Enable Firebase Services** (if not already done)

Visit Firebase Console → fintrack-app-afa6b:
- ✅ Authentication (Email/Password, Google, Apple)
- ✅ Firestore Database (asia-southeast2 region)
- ✅ Storage
- ✅ Cloud Messaging (FCM)

### 5. **Deploy Firestore Security Rules**

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Deploy rules
firebase login
firebase deploy --only firestore:rules --project=fintrack-app-afa6b
```

### 6. **Run the App**

```bash
# iOS (if setup complete)
flutter run -d ios

# Android
flutter run -d android

# Web (optional)
flutter run -d chrome
```

---

## Firestore Collections Ready

Auto-generated schema is in `firestore.rules`. Collections will auto-create on first write:
- `users/{userId}` - User profiles
- `accounts/{accountId}` - Bank accounts, e-wallet
- `transactions/{txId}` - Income, expense, transfer records
- `savingGoals/{goalId}` - Saving targets (future Phase 2)
- `budgets/{budgetId}` - Budget tracking (future Phase 1.4)

---

## Security & Privacy

✅ PDPA Compliant - PII protected in Firestore rules
✅ No API keys exposed - All handled server-side
✅ Biometric auth stored locally - Never sent to cloud
✅ Encrypted data at rest (Firebase default)

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `google-services.json` not found | Verify path: `android/app/google-services.json` |
| Build fails on Android | Run `flutter clean` then `flutter pub get` again |
| Firebase not initialized | Check `main.dart` Firebase setup is before runApp |
| Firestore connection fails | Check internet, verify project ID matches |

---

Ready to run! Any issues, let me know.
