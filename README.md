# Daymark

Daymark is a Flutter task manager for planning a day and keeping track of what
needs to get done. It supports creating, editing, completing, and deleting
tasks, with optional notes and due dates.

## Features

- Create and edit tasks with optional notes and due dates.
- Mark tasks complete and view remaining and completed counts.
- Delete tasks and restore them with the undo action.
- Switch between light and dark themes.
- Start with a small set of sample tasks.

## Built with

- Flutter and Dart
- Provider for app state
- Material 3 widgets

## Requirements

- Flutter SDK (includes the Dart SDK)
- An emulator, simulator, or supported device

## Run locally

```bash
git clone https://github.com/TesfayeCodes/daymark_todo.git
cd daymark_todo
flutter pub get
flutter run
```

## Validate

```bash
flutter analyze
flutter test
```

## Project layout

```text
lib/
  models/       Task data model
  providers/    Task and theme state
  screens/      Task list and create/edit screens
  theme/        Light and dark themes
test/           Widget tests
```

## Data storage

Tasks and theme selection currently live in memory. They reset when the app
restarts; the app starts with sample tasks on each launch.
