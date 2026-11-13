# MediConnect – System Design Notes

## Scope and actor
The application is patient-facing. The only interactive actor in this prototype is **Patient**. Hospital staff and doctors are external service providers and are not given application accounts in the stated scope.

## Main use cases
- Register / log in
- View and update patient profile
- Browse and filter doctors
- View doctor and hospital information
- Book appointment (date, time, consultation type)
- Reschedule appointment
- Cancel appointment
- Browse and request lab tests
- Browse and request health packages
- View booking history
- View notifications
- Read health tips and FAQs

## Class model (conceptual)
- Patient(userId, fullName, email, phone, dateOfBirth, gender, medicalHistory, allergies)
- Hospital(hospitalId, name, city, address, phone)
- Doctor(doctorId, name, specialization, fee, experience, availableDays, consultationTypes, hospitalId)
- Appointment(appointmentId, patientId, doctorId, hospitalId, date, time, consultationType, status, fee)
- LabTest(testId, name, description, price)
- HealthPackage(packageId, name, description, price, duration)
- ServiceBooking(bookingId, patientId, serviceType, serviceName, bookingDate, status, price)
- Notification(notificationId, patientId, title, message, createdAt, isRead)

## Relationships
- One Hospital has many Doctors.
- One Patient has many Appointments.
- One Doctor has many Appointments.
- One Hospital is associated with many Appointments.
- One Patient has many ServiceBookings and Notifications.

## Activity flow: appointment booking
1. Patient logs in.
2. Patient searches / filters doctors.
3. Patient selects a doctor.
4. Patient selects a date, time and consultation type.
5. System validates required values and rejects past dates.
6. System checks whether the doctor/date/time slot is already confirmed.
7. If occupied, patient selects another slot.
8. If available, appointment is saved with Confirmed status.
9. A local in-app notification is created.
10. Patient can later view, reschedule or cancel the appointment.

## ER model and normalized relational schema
- USERS(**user_id**, full_name, email [UNIQUE], phone, password_demo_only, date_of_birth, gender, medical_history, allergies, created_at)
- HOSPITALS(**hospital_id**, name, city, address, phone)
- DOCTORS(**doctor_id**, name, specialization, hospital_id FK, fee, experience, available_days, consultation_types)
- APPOINTMENTS(**appointment_id**, user_id FK, doctor_id FK, hospital_id FK, appointment_date, appointment_time, consultation_type, status, fee, created_at)
- LAB_TESTS(**lab_test_id**, name, description, price)
- HEALTH_PACKAGES(**package_id**, name, description, price, duration)
- SERVICE_BOOKINGS(**service_booking_id**, user_id FK, service_type, service_name, booking_date, status, price, created_at)
- NOTIFICATIONS(**notification_id**, user_id FK, title, message, created_at, is_read)
- HEALTH_TIPS(**tip_id**, title, category, content)
- FAQS(**faq_id**, question, answer)

### Normalization decisions
- 1NF: each column stores a single value; repeating groups are avoided.
- 2NF: each table uses a single-column primary key, so non-key attributes depend on the whole key.
- 3NF: hospital details are held in HOSPITALS rather than repeated in DOCTORS; doctor details are held in DOCTORS rather than repeated in APPOINTMENTS. This reduces update anomalies.
- `available_days` and `consultation_types` are comma-separated sample attributes for this prototype. For a stricter production 3NF design, normalize these into DOCTOR_AVAILABILITY and DOCTOR_CONSULTATION_TYPES child tables.

## Design decisions
SQLite is used because the assignment permits a relational local database and it is simple to package with a Flutter prototype. Foreign keys represent core relationships. The prototype uses local data and sample providers to demonstrate interactions. A production multi-hospital service needs a secure API, server-side transactions, access control, audit logging, encryption and central booking conflict prevention.

## Diagram source (Mermaid)
Paste these blocks into a Mermaid-compatible editor or recreate them in diagrams.net for submission.

### Use case diagram
```mermaid
flowchart LR
  P([Patient])
  subgraph MediConnect
    A((Register / Login))
    B((Manage Profile))
    C((Browse Doctors))
    D((Filter by City / Specialty))
    E((Book Appointment))
    F((Reschedule / Cancel))
    G((Book Lab Test))
    H((Book Health Package))
    I((View Booking History))
    J((View Notifications))
    K((Read Health Tips / FAQs))
  end
  P --> A
  P --> B
  P --> C
  C --> D
  P --> E
  P --> F
  P --> G
  P --> H
  P --> I
  P --> J
  P --> K
```

### Class diagram
```mermaid
classDiagram
  class Patient {
    +int userId
    +String fullName
    +String email
    +String phone
    +String medicalHistory
    +updateProfile()
  }
  class Hospital {
    +int hospitalId
    +String name
    +String city
    +String address
  }
  class Doctor {
    +int doctorId
    +String name
    +String specialization
    +double fee
    +int hospitalId
  }
  class Appointment {
    +int appointmentId
    +Date date
    +String time
    +String consultationType
    +String status
    +reschedule()
    +cancel()
  }
  class ServiceBooking {
    +int bookingId
    +String serviceType
    +String serviceName
    +String status
  }
  class Notification {
    +int notificationId
    +String title
    +String message
    +bool isRead
  }
  Hospital "1" --> "*" Doctor
  Patient "1" --> "*" Appointment
  Doctor "1" --> "*" Appointment
  Hospital "1" --> "*" Appointment
  Patient "1" --> "*" ServiceBooking
  Patient "1" --> "*" Notification
```

### Activity diagram
```mermaid
flowchart TD
  A([Start]) --> B[Patient logs in]
  B --> C[Search and select doctor]
  C --> D[Select date, time and consultation type]
  D --> E{Inputs valid?}
  E -- No --> F[Show validation message]
  F --> D
  E -- Yes --> G{Slot already booked?}
  G -- Yes --> H[Ask patient to choose another slot]
  H --> D
  G -- No --> I[Save appointment]
  I --> J[Create confirmation notification]
  J --> K[Show booking confirmation]
  K --> L([End])
```

### ER diagram
```mermaid
erDiagram
  USERS ||--o{ APPOINTMENTS : makes
  HOSPITALS ||--o{ DOCTORS : employs
  DOCTORS ||--o{ APPOINTMENTS : receives
  HOSPITALS ||--o{ APPOINTMENTS : hosts
  USERS ||--o{ SERVICE_BOOKINGS : requests
  USERS ||--o{ NOTIFICATIONS : receives
  USERS {
    int id PK
    string full_name
    string email UK
    string phone
    string password
    string medical_history
  }
  HOSPITALS {
    int id PK
    string name
    string city
    string address
  }
  DOCTORS {
    int id PK
    string name
    string specialization
    int hospital_id FK
    real fee
  }
  APPOINTMENTS {
    int id PK
    int user_id FK
    int doctor_id FK
    int hospital_id FK
    string appointment_date
    string appointment_time
    string status
  }
  SERVICE_BOOKINGS {
    int id PK
    int user_id FK
    string service_type
    string service_name
    string booking_date
    string status
  }
  NOTIFICATIONS {
    int id PK
    int user_id FK
    string title
    string message
    int is_read
  }
```
