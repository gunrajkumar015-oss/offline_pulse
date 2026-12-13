I’m reviewing the repository structure and existing README so the replacement matches the project accurately.

# Offline Pulse

Offline Pulse is a completely offline Flutter application for organizing tasks, reminders, alarms, notes, and calendar events. It is designed to keep all personal data on the device without requiring an internet connection or online account.

## Features

- Create, edit, complete, and delete tasks
- Add due dates and reminders to tasks
- Create local alarms and notifications
- View scheduled activities using a calendar
- Create and organize notes
- Store data locally using Hive
- Export or import application data
- Share content through supported device apps
- Run on Android, iOS, web, Windows, Linux, and macOS

## Technology Stack

- **Framework:** Flutter
- **Language:** Dart
- **State Management:** Flutter Riverpod
- **Local Database:** Hive CE
- **Notifications:** Flutter Local Notifications
- **Timezone Support:** Timezone and Flutter Timezone
- **Calendar:** Table Calendar
- **Internationalization:** Intl
- **File Operations:** File Picker and Path Provider
- **Sharing:** Share Plus
- **UI:** Material Design

## Project Structure

```text
offline_pulse/
├── android/
├── ios/
├── lib/
│   ├── app/
│   │   ├── app.dart
│   │   ├── router_shell.dart
│   │   └── theme.dart
│   ├── core/
│   │   ├── constants/
│   │   ├── models/
│   │   └── utils/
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
│   └── main.dart
├── linux/
├── macos/
├── test/
├── web/
├── windows/
├── pubspec.yaml
└── pubspec.lock
```

## Prerequisites

Install the following before running the project:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- Dart SDK included with Flutter
- Android Studio or Visual Studio Code
- Android SDK and emulator for Android development
- Xcode and CocoaPods for iOS development
- Git

Verify the Flutter installation:

```bash
flutter doctor
```

The project requires Dart SDK `^3.12.0`.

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

Run the application:

```bash
flutter run
```

Run on a specific platform:

```bash
flutter run -d windows
flutter run -d linux
flutter run -d macos
flutter run -d chrome
flutter run -d android
flutter run -d ios
```

List available devices:

```bash
flutter devices
```

## Dependencies

The main application dependencies are:

```yaml
hive_ce: ^2.6.0
hive_ce_flutter: ^2.6.0
flutter_riverpod: ^3.5.0
flutter_local_notifications: ^23.0.4
timezone: ^0.11.2
flutter_timezone: ^5.1.1
table_calendar: ^3.2.1
intl: ^0.20.2
path_provider: ^2.1.5
file_picker: ^8.1.7
share_plus: ^10.1.4
```

## Application Modules

### Tasks and Todos

The todos module will manage all task-related operations, including:

- Creating tasks
- Updating task titles and descriptions
- Setting due dates
- Marking tasks as completed
- Deleting tasks
- Managing task categories or priorities
- Linking reminders to tasks

### Calendar

The calendar module provides a calendar-based overview of todos, alarms, reminders, and notes with scheduled dates.

### Notes

The notes module is intended to provide:

- Creating notes
- Editing notes
- Deleting notes
- Searching notes
- Organizing notes locally
- Exporting or sharing notes

### Reminders and Notifications

Local notifications can be used to remind users about:

- Task deadlines
- Scheduled alarms
- Upcoming events
- Daily or repeated reminders

Notification behavior may differ across Android, iOS, Windows, Linux, and web platforms.

### Storage

Hive CE is used as the local database. Application data may include:

- Todo items
- Notes
- Calendar events
- Alarm schedules
- User settings
- App configuration
- Backup preferences

No internet connection or backend server is required.

### Import and Export

The storage module will support backing up and restoring application data through local files. File Picker is used to select files, while Share Plus can share exported data.

## Development

Format the Dart code:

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

Check for outdated packages:

```bash
flutter pub outdated
```

Upgrade packages:

```bash
flutter pub upgrade
```

## Platform Setup

### Android

Enable the required notification and exact alarm permissions if Android notifications are implemented.

Typical Android requirements include:

- Notification permission
- Exact alarm permission
- Scheduled notification support
- Storage and file access where required
- Proper Android manifest configuration

Build an APK:

```bash
flutter build apk --release
```

Build an Android App Bundle:

```bash
flutter build appbundle --release
```

### iOS

Open the iOS project in Xcode:

```bash
open ios/Runner.xcworkspace
```

Configure:

- Development team
- Bundle identifier
- Notification capabilities
- Background modes if required
- Minimum supported iOS version

Build the application:

```bash
flutter build ios --release
```

### Web

Run locally:

```bash
flutter run -d chrome
```

Build for deployment:

```bash
flutter build web --release
```

Hive and notifications may have platform-specific behavior on web.

### Windows

Build a Windows executable:

```bash
flutter build windows --release
```

### Linux

Install required Linux build tools:

```bash
sudo apt update
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev
```

Build:

```bash
flutter build linux --release
```

### macOS

Open the macOS project:

```bash
open macos/Runner.xcworkspace
```

Build:

```bash
flutter build macos --release
```

## Data and Privacy

Offline Pulse is intended to operate completely offline.

- Data is stored locally on the user's device
- No account or login is required
- No data is sent to a remote server
- No internet API is required for core features
- Users remain responsible for device backups and exports
- Shared or exported files may contain personal information

## Testing

Widget tests are located in the `test` directory.

To add tests, create files inside `test/` and follow this structure:

```dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Example test', () {
    expect(1 + 1, 2);
  });
}
```

## Troubleshooting

### Dependencies fail to download

```bash
flutter clean
flutter pub get
```

### Flutter cache problems

```bash
flutter doctor -v
flutter clean
flutter pub get
```

### Android build issues

```bash
flutter clean
cd android
./gradlew clean
cd ..
flutter pub get
flutter run
```

### iOS dependencies fail to install

```bash
cd ios
pod install --repo-update
cd ..
flutter run
```

### Platform project is missing

Recreate generated platform files only if they were accidentally removed:

```bash
flutter create .
```

Review Git changes carefully after running this command because it may modify platform configuration.

## Contributing

Contributions are welcome.

1. Fork the repository
2. Create a feature branch:

```bash
git checkout -b feature/your-feature-name
```

3. Make the changes
4. Format and analyze the code:

```bash
dart format .
flutter analyze
```

5. Run tests:

```bash
flutter test
```

6. Commit your changes:

```bash
git commit -m "Add your feature"
```

7. Push the branch:

```bash
git push origin feature/your-feature-name
```

8. Open a pull request

## Planned Improvements

- Complete todo and note management screens
- Implement alarm scheduling
- Add recurring reminders
- Add categories and priorities
- Improve calendar synchronization between features
- Add backup and restore
- Add themes and appearance settings
- Add search and filtering
- Add data encryption
- Improve accessibility
- Add automated unit and widget tests
- Add app icons and branded splash screen
- Improve desktop and web support

## License

Add your preferred license here, such as MIT, Apache 2.0, or GPL-3.0.

## Author

Developed by Gunraj Kumar.

## Repository

[https://github.com/gunrajkumar015-oss/offline_pulse](https://github.com/gunrajkumar015-oss/offline_pulse)
