import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/date_time_utils.dart';
import '../notifications/notification_service.dart';
import '../settings/settings_provider.dart';
import '../storage/local_storage_service.dart';
import '../todos/todos_provider.dart';

final calendarEventsProvider =
NotifierProvider<CalendarEventsNotifier, List<CalendarEventItem>>(
  CalendarEventsNotifier.new,
);

class CalendarEventsNotifier extends Notifier<List<CalendarEventItem>> {
  @override
  List<CalendarEventItem> build() => ref.read(localStorageProvider).getEvents();

  Future<void> _resync() async {
    final storage = ref.read(localStorageProvider);
    await NotificationService.instance.syncAllScheduled(
      todos: storage.getTodos(),
      events: state,
      settings: ref.read(settingsProvider),
    );
  }

  Future<void> addEvent({
    required String title,
    String description = '',
    required DateTime dateTime,
    bool isBirthday = false,
    int remindBeforeMinutes = 15,
    AlertMode alertMode = AlertMode.reminder,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final item = CalendarEventItem(
      id: id,
      notificationId: DateTimeUtils.stableNotificationId('event_$id'),
      title: title.trim(),
      description: description.trim(),
      dateTime: dateTime,
      isBirthday: isBirthday,
      remindBeforeMinutes: remindBeforeMinutes,
      alertMode: alertMode,
    );
    await ref.read(localStorageProvider).putEvent(item);
    state = ref.read(localStorageProvider).getEvents();
    await _resync();
  }

  Future<void> updateEvent(CalendarEventItem item) async {
    await ref.read(localStorageProvider).putEvent(item);
    state = ref.read(localStorageProvider).getEvents();
    await _resync();
  }

  Future<void> deleteEvent(String id) async {
    final existing = state.where((e) => e.id == id).firstOrNull;
    if (existing != null) {
      await NotificationService.instance.cancel(existing.notificationId);
    }
    await ref.read(localStorageProvider).deleteEvent(id);
    state = ref.read(localStorageProvider).getEvents();
    await _resync();
  }

  void reloadFromStorage() {
    state = ref.read(localStorageProvider).getEvents();
  }
}
