# Developer Environment Setup

This guide walks a new developer through setting up SmartByte from scratch.

## Prerequisites

- **Flutter 3.41.6** (stable channel) — [install guide](https://docs.flutter.dev/get-started/install)
  - Dart 3.11+ is bundled with Flutter
- **Xcode 14+** (macOS, for iOS builds) — install from the Mac App Store
- **Android Studio** (for Android builds/emulator) — [install guide](https://developer.android.com/studio)
- **CocoaPods** (iOS dependency manager):
  ```bash
  sudo gem install cocoapods
  ```

Verify your Flutter setup is complete before continuing:
```bash
flutter doctor
```
Resolve any issues reported before proceeding.

---

## 1. Clone the Repository

```bash
git clone git@github.com:LEIC-ES-2025-26-2LEIC13/T3.git
cd smart_byte
```

---

## 2. Install Flutter Dependencies

```bash
flutter pub get
```

---

## 3. Set Up the `.env` File

The app requires a `.env` file in the `smart_byte/` root for external API credentials. Feel free to aks any team member for the development .env file, or create your own: 

```bash
touch .env
```

Fill in the following values:

```env
EDAMAM_APP_ID=your_edamam_app_id
EDAMAM_APP_KEY=your_edamam_app_key
TEST_EMAIL=your_test_email@example.com   # only needed for running tests
TEST_PASSWORD=your_test_password         # only needed for running tests
```

Get your Edamam credentials by registering at [developer.edamam.com](https://developer.edamam.com) and creating a **Recipe Search API** application.


---

## 4. Firebase Setup

The app uses Firebase for authentication, Firestore, and Storage. Both `GoogleService-Info.plist` (iOS) and `google-services.json` (Android) need to be downloaded from Firebase. 

### Option A — Use the existing Firebase project (recommended for team members)

1. Log in to Firebase online
2. Download the required files from the settings

### Option B — Use your own Firebase project

1. Create a new project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Authentication** (Email/Password provider), **Cloud Firestore**, and **Storage**
3. Download the required files

---

## 5. iOS — Install CocoaPods Dependencies

```bash
cd ios && pod install && cd ..
```

This is required after the first clone and whenever `Podfile.lock` changes.

---

## 6. Run the App

Start a simulator/emulator or connect a physical device, then:

```bash
flutter run
```

---

## 7. Running Tests

```bash
# Unit and widget tests
flutter test

# Integration tests (requires a running device/emulator)
flutter test integration_test/
```

For integration tests, make sure `TEST_EMAIL` and `TEST_PASSWORD` in your `.env` match a valid Firebase test account.

