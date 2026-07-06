# Daily Task Manager

A production-quality **Daily Task Manager** Android application built with **Flutter** following Clean Architecture principles.

---

## ✨ Features

- **Task Management** — Create, read, update, delete, complete, and restore tasks
- **Categories** — Six default categories (Personal, Work, Study, Health, Finance, Others) + custom categories
- **Dashboard** — Animated progress ring, completion rate, total/completed/pending stats
- **Search** — Real-time search by title and description
- **Filter** — By status (All / Pending / Completed), priority, category
- **Sort** — By newest, due date, or priority
- **Notifications** — Daily reminders, task reminders, due-date reminders
- **Light & Dark Theme** — Material 3 adaptive theming
- **100% Offline** — SQLite local database

---

## 🏗 Architecture

```
Presentation  →  Domain  →  Data
```

### Folder Structure

```
lib/
├── app/
│   ├── bindings/       # GetX dependency injection
│   ├── constants/      # App-wide constants
│   ├── routes/         # Named routes & GetX pages
│   ├── themes/         # Material 3 light & dark themes
│   └── utils/          # Date formatting utilities
│
├── data/
│   ├── database/       # SQLite helper (singleton)
│   ├── datasources/    # Raw SQLite queries
│   ├── models/         # DTOs with fromMap/toMap
│   ├── repositories/   # Repository implementations
│   └── services/       # Notification service
│
├── domain/
│   ├── entities/       # Pure Dart entities & enums
│   ├── repositories/   # Abstract repository interfaces
│   └── usecases/       # Single-responsibility use-cases
│
├── presentation/
│   ├── splash/         # Animated splash screen
│   ├── home/           # Tab bar + task list + dashboard
│   ├── add_task/       # Add task form
│   ├── edit_task/      # Edit task form
│   ├── task_detail/    # Task detail read-only view
│   └── category/       # Category management
│
├── shared/
│   └── widgets/        # Reusable UI components
│
└── main.dart
```

---

## 🚀 Setup

### Prerequisites

- Flutter SDK `>=3.44.0`
- Dart `>=3.12.0`
- Android Studio / VS Code with Flutter plugin
- Android device or emulator (API 21+)

### Steps

```bash
# 1. Clone
git clone <repo-url>
cd daily_task_manager

# 2. Install dependencies
flutter pub get

# 3. Run on Android device/emulator
flutter run

# 4. Build release APK
flutter build apk --release
```

---

## 🧪 Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

### Test coverage

| Type | Files | Tests |
|---|---|---|
| Unit | task_use_cases_test.dart | 6 |
| Unit | category_use_cases_test.dart | 3 |
| Widget | task_card_test.dart | 7 |
| Widget | app_button_test.dart | 5 |

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `get` | State management, DI, routing |
| `sqflite` | SQLite local database |
| `path` | DB file path resolution |
| `flutter_local_notifications` | Push notifications |
| `timezone` | Timezone-aware scheduling |
| `intl` | Date formatting |
| `uuid` | Unique ID generation |
| `permission_handler` | Runtime permissions |

---

## 🎨 Design

- **Material 3** with custom `ColorScheme.fromSeed`
- **Roboto** typography
- Animated splash screen, progress ring, task completion checkbox
- Priority color coding: 🟢 Low / 🟠 Medium / 🔴 High
- Overdue tasks highlighted in red

---

## 📱 Screens

| Screen | Description |
|---|---|
| Splash | Logo animation + app init |
| Home > Tasks | Task list with search, filter, sort |
| Home > Dashboard | Stats cards + animated progress ring |
| Add Task | Form with validation, date/time pickers |
| Edit Task | Pre-filled form |
| Task Detail | Read-only view + toggle complete / delete |
| Categories | List + add / edit / delete |

---

## 📄 License

MIT
