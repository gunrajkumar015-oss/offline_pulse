# Offline Pulse

Offline Pulse is a cross-platform, privacy-focused personal organization app built with Flutter. It combines todos, alarms, calendar events, birthdays, notes, and app settings in a single offline experience.

All data is stored locally using Hive CE. No account, backend server, or internet connection is required for normal use.

## Features

### Home Dashboard

- Displays overdue tasks
- Displays remaining tasks scheduled for today
- Displays the next five upcoming calendar events
- Shows task completion status
- Provides a quick summary of today’s responsibilities

### Todos and Alerts

- Create, edit, complete, and delete todos
- Add titles and descriptions
- Select due dates and times
- Add subtasks
- Mark subtasks as complete
- Assign priorities:
  - Low
  - Medium
  - High
- Assign categories:
  - General
  - Work
  - Study
  - Personal
  - Health
- Configure repeat schedules:
  - None
  - Daily
  - Weekly
  - Monthly
- Choose reminder or alarm alert mode
- Snooze todo notifications
- Complete todos directly from notification actions
- Automatically create the next occurrence of repeating todos
- Display notification and exact-alarm permission status

### Calendar

- Switch between month and week views
- Add, edit, and delete calendar events
- Select event dates and times
- Add event descriptions
- Mark events as birthdays
- Configure reminder lead time
- Choose reminder or alarm mode
- View events for the selected date
- Display birthdays throughout the matching month and day

### Notes

- Create, edit, and delete notes
- Search notes by title or content
- Store notes locally
- Display updated dates
- Sort notes by most recently updated

### Notifications and Alarms

- Initialize local notifications
- Schedule todo and calendar notifications
- Sync scheduled notifications at startup
- Request notification permissions
- Open Android exact-alarm settings
- Display a full-screen alarm screen
- Snooze or stop alarms
- Use notification actions to complete or snooze todos
- Support configurable notification sounds:
  - Soft chime
  - Classic bell
  - Urgent alarm

### Settings

- Enable or disable dark mode
- Change notification sound
- Configure the default reminder lead time:
  - At the scheduled time
  - 5 minutes
  - 10 minutes
  - 15 minutes
  - 30 minutes
  - 60 minutes
  - 24 hours
- Export all app data as JSON
- Import and restore JSON backups
- Reschedule notifications after restoring backups

## Technology Stack

- **Framework:** Flutter
- **Language:** Dart
- **State Management:** Flutter Riverpod
- **Local Database:** Hive CE
- **Notifications:** flutter_local_notifications
- **Timezone:** timezone and flutter_timezone
- **Calendar:** table_calendar
- **Date Formatting:** intl
- **File Selection:** file_picker
- **Local Files:** dart:io and path_provider
- **Sharing:** share_plus
- **UI:** Material 3

## Supported Platforms

The project includes configuration for:

- Android
- iOS
- Web
- Windows
- macOS
- Linux

Platform behavior depends on the Flutter SDK and notification support of the target platform.

## Project Structure

```text
offline_pulse/
├── android/
├── ios/
├── linux/
├── macos/
├── web/
├── windows/
├── lib/
│   ├── app/
│   │   ├── app.dart
│   │   ├── router_shell.dart
│   │   └── theme.dart
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart
│   │   ├── models/
│   │   │   └── app_models.dart
│   │   └── utils/
│   │       └── date_time_utils.dart
│   ├── features/
│   │   ├── calendar/
│   │   ├── home/
│   │   ├── notes/
│   │   ├── notifications/
│   │   ├── settings/
│   │   ├── storage/
│   │   └── todos/
│   ├── shared/
│   │   └── widgets/
│   │       └── empty_state.dart
│   └── main.dart
├── test/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## Data Models

### TodoItem

- ID
- Notification ID
- Title
- Notes
- Due date and time
- Priority
- Category
- Repeat rule
- Alert mode
- Subtasks
- Completion status
- Creation date

### SubTask

- ID
- Title
- Completion status

### CalendarEventItem

- ID
- Notification ID
- Title
- Description
- Date and time
- Birthday status
- Reminder lead time
- Alert mode

### NoteItem

- ID
- Title
- Body
- Updated date

### AppSettings

- Dark mode
- Notification sound
- Default reminder lead time

## Local Storage

Offline Pulse uses four Hive CE boxes:

- `todos_box`
- `events_box`
- `notes_box`
- `settings_box`

Every update is saved to its local box and flushed to storage.

## Backup Format

A JSON backup contains:

- App settings
- Todos and subtasks
- Calendar events
- Notes
- Export date
- Backup format version

## Prerequisites

Install the following:

- Flutter SDK
- Dart SDK included with Flutter
- Android Studio or Visual Studio Code
- Android SDK for Android development
- Xcode for iOS development
- Platform-specific desktop build tools
- Git

The project requires Dart SDK `^3.12.0`.

Verify the environment:

```bash
flutter doctor
```

## Installation

Clone the repository:

```bash
git clone https://github.com/gunrajkumar015-oss/offline_pulse.git
cd offline_pulse
```

Install dependencies:

```bash
flutter pub get
```

Run the app:

```bash
flutter run
```

List available devices:

```bash
flutter devices
```

Run on a selected device:

```bash
flutter run -d <device-id>
```

Run on common platforms:

```bash
flutter run -d chrome
flutter run -d android
flutter run -d ios
flutter run -d windows
flutter run -d linux
flutter run -d macos
```

## Development Commands

Format Dart files:

```bash
dart format .
```

Analyze the project:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

Run tests with expanded output:

```bash
flutter test --reporter expanded
```

Check outdated dependencies:

```bash
flutter pub outdated
```

Upgrade dependencies:

```bash
flutter pub upgrade
```

## Build Commands

### Android APK

```bash
flutter build apk --release
```

Generated APK:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### Android App Bundle

```bash
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

Open the iOS workspace:

```bash
open ios/Runner.xcworkspace
```

### Web

```bash
flutter build web --release
```

### Windows

```bash
flutter build windows --release
```

### Linux

```bash
flutter build linux --release
```

### macOS

```bash
flutter build macos --release
```

## Notification Setup

Notification behavior depends on the target platform and operating system.

Android users may need to grant:

- Notification permission
- Exact alarm permission

The app provides permission and exact-alarm controls where the notification service supports them.

Notification actions include:

- Tap an alarm to open the alarm screen
- Complete a todo
- Snooze a todo

Alarm behavior should be tested on the target Android API level because notification and exact-alarm permissions vary between Android versions.

## Backup and Restore

### Export a backup

1. Open **Settings**
2. Select **Export Backup (JSON)**
3. Save or share the generated backup file

### Restore a backup

1. Open **Settings**
2. Select **Import Backup (JSON)**
3. Select the backup JSON file
4. Wait for the data to be restored
5. Verify todos, events, notes, and settings

Importing replaces existing todos, calendar events, notes, and app settings.

## Privacy

Offline Pulse is designed for local use.

- No account is required
- No personal data is uploaded to a server
- Core features do not require internet access
- Notifications are handled locally
- Backups contain personal application data
- Shared backups are sent using a service selected by the user

## Testing

The existing widget test verifies that the OfflinePulse app builds without crashing and that the **Today** screen is visible.

Run tests:

```bash
flutter test
```

Additional tests can cover:

- Todo creation and completion
- Subtask completion
- Repeating todo behavior
- Calendar event filtering
- Birthday matching
- Note search
- Hive storage operations
- JSON backup and restore
- Notification scheduling
- Theme settings
- Import data replacement

## Troubleshooting

### Dependencies fail to install

```bash
flutter clean
flutter pub get
```

### Android build fails

```bash
flutter clean
flutter pub get
cd android
./gradlew clean
cd ..
flutter run
```

### iOS dependencies fail

```bash
cd ios
pod install --repo-update
cd ..
flutter run
```

### Notification permission is missing

Open the app permission banner and grant notification access.

On Android, exact-alarm permission may also be required.

### Recreate platform folders

Only recreate platform folders if they were accidentally removed:

```bash
flutter create .
```

Review all generated changes carefully before committing.

## Contributing

1. Fork the repository
2. Create a feature branch:

```bash
git checkout -b feature/your-feature-name
```

3. Format and analyze the code:

```bash
dart format .
flutter analyze
flutter test
```

4. Commit and push the changes:

```bash
git commit -m "Add new feature"
git push origin feature/your-feature-name
```

5. Open a pull request

## License

No license file is currently included. Add a license before publishing or distributing the project publicly.

## Author

Gunraj Kumar

## Repository

[https://github.com/gunrajkumar015-oss/offline_pulse](https://github.com/gunrajkumar015-oss/offline_pulse)
