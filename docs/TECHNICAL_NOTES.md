# MediConnect – User and Technical Documentation

## Patient quick-start guide
1. Launch MediConnect.
2. Select Create an account.
3. Enter full name, email or Sri Lankan mobile number and a password of at least eight characters.
4. Log in with the registered email/mobile number and password.
5. Use Home quick actions or the bottom navigation to open Doctors, Services, Bookings or Profile.
6. In Doctors, search by doctor name, speciality or hospital and use the city/speciality filters.
7. Open a doctor booking form, select a future date, time and consultation type, then confirm.
8. Open Bookings to view, reschedule or cancel confirmed doctor appointments.
9. Open Services to request a lab test or health package.
10. Open the bell icon to view local notifications.
11. Open Help to read FAQs. Health tips are available from the Home page.

## Developer setup
Prerequisites:
- Flutter SDK (stable channel)
- Android Studio / Android SDK for Android builds
- Xcode for iOS builds (macOS only)
- VS Code with Flutter and Dart extensions

Commands:
```bash
flutter doctor
flutter create --platforms=android,ios .
flutter pub get
flutter analyze
flutter test
flutter run
```

## Key dependencies
- `sqflite`: SQLite persistence on Android/iOS
- `path`: safe database file path construction
- `intl`: date and currency formatting
- Flutter Material 3: responsive UI components

## Database lifecycle
The database is initialized in `main.dart`. The first launch creates the schema and seeds sample hospitals, doctors, lab tests, packages, tips and FAQs. The database file is named `mediconnect.db`.

## Maintenance notes
- Increment database version and add an `onUpgrade` migration when changing schema.
- Keep SQL parameterized; avoid string concatenation for user input.
- Add indexes for frequently queried fields in a production build.
- Move identity verification and appointment conflict checks to a trusted backend for multi-device usage.
- Add secure secret management, encrypted storage, access control, consent and audit logging before any real patient data is processed.
- Use a push notification provider for remote reminders and campaigns.
