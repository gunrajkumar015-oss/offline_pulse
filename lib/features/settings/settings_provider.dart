import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/app_models.dart';
import '../notifications/notification_service.dart';
import '../storage/local_storage_service.dart';
import '../todos/todos_provider.dart';

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(localStorageProvider).getSettings();

  Future<void> setDarkMode(bool enabled) async {
    final next = state.copyWith(darkMode: enabled);
    await ref.read(localStorageProvider).putSettings(next);
    state = next;
  }

  Future<void> setSoundPreset(String preset) async {
    final next = state.copyWith(soundPreset: preset);
    await ref.read(localStorageProvider).putSettings(next);
    state = next;
    final storage = ref.read(localStorageProvider);
    await NotificationService.instance.syncAllScheduled(
      todos: storage.getTodos(),
      events: storage.getEvents(),
      settings: next,
    );
  }

  Future<void> setDefaultReminderMinutes(int minutes) async {
    final next = state.copyWith(defaultReminderMinutes: minutes);
    await ref.read(localStorageProvider).putSettings(next);
    state = next;
  }

  void reloadFromStorage() {
    state = ref.read(localStorageProvider).getSettings();
  }
}
