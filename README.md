# palliative_task

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

---
# Project Setup

## Prerequisites

- Flutter SDK 3.x
- Dart SDK
- VS Code or Android Studio

## Installation

Clone the repository

```bash
git clone https://github.com/Tanzin70/palliative_task.git
```

Go to the project

```bash
cd palliative_task
```

Install packages

```bash
flutter pub get
```

Run the application

```bash
flutter run
```

---

# Architecture

The project follows the **MVC (Model-View-Controller)** architecture.

```
lib/
│
├── controllers/
├── models/
├── repositories/
├── services/
├── views/
└── main.dart
```

---

# State Management

The project uses **Provider**.

Reasons:

- Lightweight
- Easy to understand
- Official Flutter recommendation
- Clean separation between UI and business logic

---

# Mock API Setup

The application uses a local mock REST API running on:

```
https://cyan-rat-801750.hostingersite.com/api
```

Available endpoints:

```
POST /login
GET /patients
POST /patients
GET /patients/:id
GET /invoices
POST /invoices
POST /payments

```

Start the mock server before running the application.

---

# Packages Used

| Package | Purpose |
|----------|----------|
| provider | State Management |
| http | REST API Calls |
| shared_preferences | Auto Login |
| intl | Date Formatting |

---

# Known Limitations

- Data is not permanently stored.
- After restarting the mock server, manually created data is lost.
- Authentication uses a mock JWT token.
- No image upload support.
- No offline synchronization.

---

# Time Spent

| Module | Time |
|----------|-------|
| UI Development | 8 Hours |
| API Integration | 9 Hours |
| State Management | 5 Hours |
| Testing & Bug Fixes | 4 Hours |
| Documentation | 1 Hour |

**Total Time:** Approximately **27 Hours**

---

# Login Credentials

Email

```
candidate@palcare-test.com  
```

Password

```
Test@1234
```

---
