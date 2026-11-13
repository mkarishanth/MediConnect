# MediConnect – Flutter + SQLite Patient Healthcare App

A cross-platform Flutter educational prototype for the MediConnect assignment. It is designed for **patients only** and demonstrates local registration/login, patient profiles, doctor discovery, appointment booking and management, lab test and health package requests, notifications, health tips and FAQs.

## Technology
- Flutter / Dart
- SQLite via `sqflite`
- Visual Studio Code (recommended IDE)
- Material 3 responsive UI

## Included functionality
- Register and log in with email or Sri Lankan mobile number
- Patient profile: name, phone, date of birth, gender, medical history and allergies
- Doctor search by name, speciality or hospital
- Filter doctors by city and speciality
- Doctor details in listing: speciality, hospital, location, consultation fee, experience and sample available days
- Book, reschedule and cancel appointments
- Prevent duplicate confirmed bookings for the same doctor/date/time in this local database
- Consultation type: in-person or online
- Lab test and health package request booking
- Booking history
- In-app notifications for booking events
- Health tips and FAQs
- Basic field validation

## Run in Visual Studio Code
1. Install Flutter SDK and add Flutter to the Windows PATH.
2. Install Visual Studio Code and the Flutter and Dart extensions.
3. Extract this ZIP.
4. Open the `mediconnect` folder in VS Code.
5. Open Terminal in VS Code and run:

```bash
flutter doctor
flutter create --platforms=android,ios .
flutter pub get
flutter run
```

`flutter create` generates the standard Android and iOS runner folders for your installed Flutter version. For iOS builds, a Mac with Xcode is required.

## Important demo credentials
There are no pre-created credentials. On first launch choose **Create an account** and register a patient. Data is stored in the app's local SQLite database.

## Project structure
```text
mediconnect/
  lib/
    main.dart
    data/
      app_database.dart
    screens/
      auth_screen.dart
      main_shell.dart
      home_screen.dart
      doctors_screen.dart
      booking_form_screen.dart
      services_screen.dart
      bookings_screen.dart
      reschedule_screen.dart
      notifications_screen.dart
      profile_screen.dart
      tips_screen.dart
      support_screen.dart
    widgets/
      common.dart
  docs/
    SYSTEM_DESIGN.md
    TEST_PLAN.md
    TECHNICAL_NOTES.md
  pubspec.yaml
  analysis_options.yaml
```

## Database tables
- `users`
- `hospitals`
- `doctors`
- `appointments`
- `lab_tests`
- `health_packages`
- `service_bookings`
- `notifications`
- `health_tips`
- `faqs`

## Important limitations and production requirements
This project is a functional **local SQLite prototype**, not a production healthcare platform:
- Local authentication stores the password as entered. This is only for demonstration. Production must use a secure authentication provider and salted password hashing; never store plaintext passwords.
- SQLite data is device-local. It does not synchronize between patient devices or hospital systems. A secure backend/API and central database are required for real multi-user bookings.
- In-app notifications are stored locally. Push notifications and scheduled reminders require a backend/push service and platform configuration.
- Doctor availability and time slots are sample data. A production service must fetch live availability from hospital scheduling systems and enforce booking atomically on the server.
- No payment gateway, video consultation, medical-record interoperability or real hospital integrations are included.
- Do not enter real patient or sensitive health information in this academic prototype.
- Healthcare content is general information and is not a diagnosis or substitute for a qualified clinician.
- For emergencies, users must contact local emergency services or attend an emergency department.

## Assignment alignment
See `docs/SYSTEM_DESIGN.md`, `docs/TEST_PLAN.md` and `docs/TECHNICAL_NOTES.md` for design, test and documentation material. You should customize the diagrams, run the app on Android and iOS simulators/devices, execute the test cases and capture your own evidence before submission.
