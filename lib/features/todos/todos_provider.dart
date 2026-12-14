import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/date_time_utils.dart';
import '../notifications/notification_service.dart';
import '../settings/settings_provider.dart';
import '../storage/local_storage_service.dart';

final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final permissionStateProvider =
NotifierProvider<PermissionStateNotifier, NotificationPermissionState>(
  PermissionStateNotifier.new,
);

class PermissionStateNotifier extends Notifier<NotificationPermissionState> {
  @override
  NotificationPermissionState build() {
    Future.microtask(refresh);
    return const NotificationPermissionState(
      notificationsGranted: true,
      exactAlarmsGranted: true,
    );
  }

  Future<void> refresh() async {
    state = await NotificationService.instance.checkPermissions();
  }

  Future<void> request() async {
    state = await NotificationService.instance.requestPermissions();
  }
}

final todosProvider = NotifierProvider<TodosNotifier, List<TodoItem>>(
  TodosNotifier.new,
);

class TodosNotifier extends Notifier<List<TodoItem>> {
  @override
  List<TodoItem> build() => ref.read(localStorageProvider).getTodos();

  Future<void> _resync() async {
    final storage = ref.read(localStorageProvider);
    final settings = ref.read(settingsProvider);
    await NotificationService.instance.syncAllScheduled(
      todos: state,
      events: storage.getEvents(),
      settings: settings,
    );
  }

  Future<void> addTodo({
    required String title,
    String notes = '',
    DateTime? dueDateTime,
    ItemPriority priority = ItemPriority.medium,
    String category = 'General',
    RepeatRule repeatRule = RepeatRule.none,
    AlertMode alertMode = AlertMode.reminder,
    List<SubTask> subtasks = const [],
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final item = TodoItem(
      id: id,
      notificationId: DateTimeUtils.stableNotificationId('todo_$id'),
      title: title.trim(),
      notes: notes.trim(),
      dueDateTime: dueDateTime,
      priority: priority,
      category: category,
      repeatRule: repeatRule,
      alertMode: alertMode,
      subtasks: subtasks,
      createdAt: DateTime.now(),
    );
    await ref.read(localStorageProvider).putTodo(item);
    state = ref.read(localStorageProvider).getTodos();
    await _resync();
  }

  Future<void> updateTodo(TodoItem updated) async {
    await ref.read(localStorageProvider).putTodo(updated);
    state = ref.read(localStorageProvider).getTodos();
    await _resync();
  }

  Future<void> toggleComplete(String id) async {
    final index = state.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final current = state[index];
    final nextCompleted = !current.isCompleted;

    await NotificationService.instance.cancel(current.notificationId);

    final updated = current.copyWith(isCompleted: nextCompleted);
    await ref.read(localStorageProvider).putTodo(updated);

    if (nextCompleted &&
        current.repeatRule != RepeatRule.none &&
        current.dueDateTime != null) {
      final nextId = '${DateTime.now().microsecondsSinceEpoch}';
      final nextItem = TodoItem(
        id: nextId,
        notificationId: DateTimeUtils.stableNotificationId('todo_$nextId'),
        title: current.title,
        notes: current.notes,
        dueDateTime: DateTimeUtils.nextOccurrence(
          current.dueDateTime!,
          current.repeatRule,
        ),
        priority: current.priority,
        category: current.category,
        repeatRule: current.repeatRule,
        alertMode: current.alertMode,
        subtasks: current.subtasks
            .map((s) => s.copyWith(isDone: false))
            .toList(),
        createdAt: DateTime.now(),
      );
      await ref.read(localStorageProvider).putTodo(nextItem);
    }

    state = ref.read(localStorageProvider).getTodos();
    await _resync();
  }

  Future<void> deleteTodo(String id) async {
    final existing = state.where((t) => t.id == id).firstOrNull;
    if (existing != null) {
      await NotificationService.instance.cancel(existing.notificationId);
    }
    await ref.read(localStorageProvider).deleteTodo(id);
    state = ref.read(localStorageProvider).getTodos();
    await _resync();
  }

  Future<void> snoozeTodo(String id) async {
    final existing = state.where((t) => t.id == id).firstOrNull;
    if (existing == null) return;
    final settings = ref.read(settingsProvider);
    await NotificationService.instance.scheduleSnooze(
      notificationId: existing.notificationId,
      title: existing.title,
      payload: 'todo:${existing.id}',
      soundPreset: settings.soundPreset,
    );
  }

  void reloadFromStorage() {
    state = ref.read(localStorageProvider).getTodos();
  }
}
