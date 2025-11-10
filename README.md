# Personal Finance Management Auth Module

This project provides a complete Flutter authentication module for a Personal Finance Management app. It features Firebase Authentication, Firestore user profiles, a default wallet on sign-up, and routing guards powered by GoRouter and Riverpod.

## Getting Started

1. Install Flutter 3.x and Dart 3.x.
2. Run the commands below inside the project directory:

```
flutter pub get
```

## Firebase Setup

1. Install the FlutterFire CLI if you have not already:

```
dart pub global activate flutterfire_cli
```

2. Configure Firebase for this project:

```
flutterfire configure
```

This command generates `lib/firebase_options.dart`. Replace the placeholder file with the generated one.

3. Enable **Email/Password** sign-in in the Firebase Console.

## Platform Assets

Generate native splash screens and app icons after configuring Firebase:

```
dart run flutter_native_splash:create
dart run flutter_launcher_icons
```

## Run the App

```
flutter run
```

## Optional Next Steps

- Consider adding Google Sign-In support in the future.

## Firestore Security Rules (sample)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
    match /wallets/{doc} {
      allow read, write: if request.auth != null;
    }
  }
}
```
