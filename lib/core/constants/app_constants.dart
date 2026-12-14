class AppConstants {
  AppConstants._();

  static const String todosBox = 'todos_box';
  static const String eventsBox = 'events_box';
  static const String notesBox = 'notes_box';
  static const String settingsBox = 'settings_box';

  static const String settingsKey = 'app_settings';
  static const int iosPendingNotificationCap = 64;

  static const List<String> categories = [
    'General',
    'Work',
    'Study',
    'Personal',
    'Health',
  ];

  static const List<String> soundPresets = [
    'chime_soft',
    'bell_classic',
    'alarm_urgent',
  ];

  static const List<int> reminderLeadMinutes = [0, 5, 10, 15, 30, 60, 1440];
}