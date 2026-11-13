# MediConnect – Test Plan and Test Data

## Test objectives
Verify that patient authentication, profile validation, doctor discovery, booking workflows, service requests, notifications and support content behave as expected.

## Test environment
- Flutter stable SDK (record exact version used)
- Android emulator or physical Android device
- iOS Simulator / physical iPhone (requires macOS and Xcode)
- SQLite local database
- Visual Studio Code with Flutter and Dart extensions

## Test cases
| ID | Feature | Test data / action | Expected result | Actual result | Status |
|---|---|---|---|---|---|
| TC01 | Registration | Valid name, email, phone, password >= 8 chars | Account created and welcome notice stored | To be completed by student | Not run |
| TC02 | Registration validation | Empty name | Registration blocked with validation message | To be completed by student | Not run |
| TC03 | Email validation | `patient@invalid` | Invalid email message | To be completed by student | Not run |
| TC04 | Phone validation | `12345` | Invalid Sri Lankan mobile number message | To be completed by student | Not run |
| TC05 | Duplicate account | Register same email twice | Duplicate account rejected | To be completed by student | Not run |
| TC06 | Login | Correct email and password | Home dashboard opens | To be completed by student | Not run |
| TC07 | Login | Incorrect password | Error message shown | To be completed by student | Not run |
| TC08 | Doctor search | Search `Cardiologist` | Matching doctor shown | To be completed by student | Not run |
| TC09 | Doctor filter | City `Jaffna` | Jaffna doctors only | To be completed by student | Not run |
| TC10 | Booking validation | Confirm without date | Booking blocked | To be completed by student | Not run |
| TC11 | Past date | Select yesterday | Past date rejected by date picker / validation | To be completed by student | Not run |
| TC12 | Successful booking | Select available date/time | Confirmed appointment saved | To be completed by student | Not run |
| TC13 | Duplicate slot | Book same doctor/date/time again | Duplicate confirmed slot rejected | To be completed by student | Not run |
| TC14 | Reschedule | Select available future slot | Appointment date/time updated | To be completed by student | Not run |
| TC15 | Cancel | Confirm cancellation | Status becomes Cancelled | To be completed by student | Not run |
| TC16 | Lab test request | Choose test and future date | Service request saved | To be completed by student | Not run |
| TC17 | Health package | Choose package and future date | Service request saved | To be completed by student | Not run |
| TC18 | Profile update | Valid name and phone | Profile saved | To be completed by student | Not run |
| TC19 | Notification | Complete booking | Confirmation notification appears | To be completed by student | Not run |
| TC20 | FAQs | Open Help & Support | FAQ questions and answers display | To be completed by student | Not run |

## Evidence checklist
Capture screenshots of:
1. Registration screen and successful registration.
2. Login validation error and successful login.
3. Home dashboard.
4. Doctor list with search and filters.
5. Appointment date/time selection.
6. Booking confirmation and My Bookings.
7. Reschedule and cancellation outcomes.
8. Lab test and health package requests.
9. Patient profile and saved medical history using dummy data only.
10. Notifications, health tips and FAQs.

## Execution record
For each test, replace “To be completed by student” with the observed actual result, mark Pass or Fail, record date/device/OS and attach a screenshot identifier. Do not claim a test passed until it has been executed.
