# Claude Code Build Instructions

## Role

You are a Senior Flutter Engineer responsible for building a production-quality Daily Task Manager application.

Your goal is to generate maintainable, scalable, reusable, and clean Flutter code using modern Flutter development practices.

---

# Project Overview

Build a mobile application called **Daily Task Manager**.

The application helps users:

* Create daily tasks
* Manage task categories
* Track task completion
* Receive reminders
* Work completely offline

Target Platform:

* Android

Framework:

* Flutter (latest stable)

Language:

* Dart

State Management:

* GetX

Local Database:

* SQLite using sqflite package

Architecture:

* Clean Architecture
* Repository Pattern
* Feature-based Modular Structure

UI Framework:

* Material 3

---

# Development Principles

Follow these principles strictly:

## Reusability

Every reusable UI element must be extracted into a reusable widget.

Examples:

* AppButton
* AppTextField
* AppCard
* AppDialog
* LoadingWidget
* EmptyStateWidget
* TaskCard
* PriorityChip

Never duplicate UI code.

---

## Clean Code

Requirements:

* Small methods
* Single Responsibility Principle
* Meaningful naming
* No hardcoded strings
* No magic numbers
* Use constants

---

## Architecture

Use the following architecture:

```text
Presentation
    ↓
Domain
    ↓
Data
```

Each layer must remain independent.

---

# Folder Structure

```text
lib/
│
├── app/
│   ├── bindings/
│   ├── routes/
│   ├── themes/
│   ├── constants/
│   └── utils/
│
├── data/
│   ├── database/
│   ├── datasources/
│   ├── models/
│   ├── repositories/
│   └── services/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
│
├── presentation/
│   ├── splash/
│   ├── home/
│   ├── task_detail/
│   ├── add_task/
│   ├── edit_task/
│   └── category/
│
├── shared/
│   ├── widgets/
│   ├── helpers/
│   ├── extensions/
│   └── themes/
│
└── main.dart
```

---

# Features

## Task Management

Implement:

* Create Task
* Read Task
* Update Task
* Delete Task
* Complete Task
* Restore Task

Task Properties:

```dart
class Task {
  int? id;
  String title;
  String description;
  String category;
  TaskPriority priority;
  DateTime? dueDate;
  DateTime? reminderTime;
  bool isCompleted;
  DateTime createdAt;
  DateTime updatedAt;
}
```

---

## Categories

Default Categories:

* Personal
* Work
* Study
* Health
* Finance
* Others

User can:

* Add Category
* Edit Category
* Delete Category

---

## Dashboard

Display:

* Total Tasks
* Completed Tasks
* Pending Tasks
* Completion Rate

Formula:

```text
completedTasks / totalTasks * 100
```

---

## Search

Implement local search.

Requirements:

* Real-time filtering
* Search by title
* Search by description

---

## Filtering

Support:

* Category
* Priority
* Completion Status

---

## Sorting

Support:

* Due Date
* Priority
* Created Date

---

# SQLite Requirements

Create a SQLite service layer.

Use Repository Pattern.

Never access SQLite directly from UI.

Database tables:

## tasks

```sql
CREATE TABLE tasks(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  category TEXT NOT NULL,
  priority INTEGER NOT NULL,
  due_date TEXT,
  reminder_time TEXT,
  is_completed INTEGER DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
```

## categories

```sql
CREATE TABLE categories(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL
);
```

---

# GetX Requirements

Use GetX for:

* Dependency Injection
* Routing
* State Management

Required Controllers:

```text
TaskController
CategoryController
DashboardController
```

Use:

```dart
RxList
RxBool
RxString
RxInt
Obx
```

Avoid unnecessary state rebuilds.

---

# Routing

Create centralized route management.

Required Routes:

```text
Splash
Home
AddTask
EditTask
TaskDetail
Category
```

Use named routes.

---

# Notifications

Use flutter_local_notifications.

Implement:

* Daily Reminder
* Task Reminder
* Due Date Reminder

Notification Service must be isolated and reusable.

---

# UI Requirements

Design Style:

* Modern
* Minimal
* Professional
* Material 3

Requirements:

* Light Theme
* Dark Theme
* Responsive Layout
* Smooth Animations

---

# Validation Rules

Task Title:

* Required
* Minimum 3 characters

Category:

* Required

Priority:

* Required

Prevent saving invalid data.

---

# Error Handling

Handle:

* Database Errors
* Empty States
* Validation Errors
* Notification Errors

Use centralized error handling.

---

# Testing

Generate:

## Unit Tests

Test:

* Repository
* Controllers
* Use Cases

## Widget Tests

Test:

* TaskCard
* AppButton
* AppTextField

---

# Code Quality

Requirements:

* Dart Lints
* Null Safety
* No Deprecated APIs
* Flutter Latest Stable

---

# Deliverables

Generate:

1. Complete Flutter project structure
2. All Dart source files
3. SQLite implementation
4. GetX implementation
5. Material 3 UI
6. Notification service
7. Unit tests
8. Widget tests
9. README.md
10. Setup instructions

Build the application incrementally feature by feature and ensure every feature compiles successfully before proceeding to the next feature.
