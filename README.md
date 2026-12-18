# Daymark – Todo App

Daymark is a simple Todo management application built with Flutter. It allows users to create tasks, update them, mark them as completed, and delete them when they are no longer needed.

The goal of this project was to build a practical mobile application with a clean interface and working task management features.

## Demo Video

Watch the Daymark demo video: [Loom Video](https://www.loom.com/share/153bd0a3a97f4bc18009188f799317e2)

## Features

- Add new tasks with a title.
- Add optional notes to tasks.
- Set an optional due date.
- Edit existing tasks.
- Mark tasks as completed or pending.
- Display completed tasks with a strikethrough title.
- Delete tasks.
- Undo a deletion and restore the task.
- View completed and remaining task counts.
- Switch between light and dark themes.
- Display an empty state when there are no tasks.

## Technologies Used

- **Flutter** – Mobile application development.
- **Dart** – Main programming language.
- **Provider** – State management.
- **Material Design 3** – UI components and styling.
- **Android Studio** – Development environment.

## Project Structure

```text
lib/
├── models/
│   └── todo.dart
│
├── providers/
│   └── todo_provider.dart
│
├── screens/
│   ├── home_screen.dart
│   └── edit_task_screen.dart
│
├── theme/
│   └── app_theme.dart
│
├── widgets/
│
└── main.dart

test/
└── widget_test.dart

pubspec.yaml
README.md
```

## Getting Started

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio
- Android Emulator or Android device

### Installation

1. Clone the repository:

```bash
git clone https://github.com/TesfayeCodes/daymark_todo.git
```

2. Open the project folder:

```bash
cd daymark_todo
```

3. Install the required packages:

```bash
flutter pub get
```

4. Check available devices:

```bash
flutter devices
```

5. Run the application:

```bash
flutter run
```

To run on a specific emulator:

```bash
flutter run -d emulator-5556
```

## Project Architecture

The project is organized into separate folders to keep the code easier to understand and maintain.

- **Models:** Defines the Todo data structure.
- **Providers:** Handles task operations and application state.
- **Screens:** Contains the home screen and the screen used for creating and editing tasks.
- **Theme:** Contains the light and dark theme configurations.
- **Main:** Initializes the application, Provider, and navigation.

## State Management

Provider is used to manage the application's state through `ChangeNotifier`.

The TodoProvider handles adding, editing, completing, deleting, and restoring tasks. When the data changes, the interface updates automatically.

## Data Storage

Currently, tasks are stored in memory. This means they are available while the application is running but are not permanently saved. Restarting the application resets the task data.

## AI Usage

AI tools were used for guidance during development, mainly to understand Flutter concepts, investigate errors, and improve parts of the implementation.

I worked on building the application, integrating the different files, resolving errors, and testing the features throughout development.

## Running Analysis and Tests

To check the project for issues:

```bash
flutter analyze
```

To run the automated tests:

```bash
flutter test
```

## Project Information

- **Name:** Daymark
- **Type:** Todo Management Mobile Application
- **Framework:** Flutter
- **Language:** Dart
- **State Management:** Provider

---

**Daymark – Plan your day. Complete what matters.**
