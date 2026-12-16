import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'features/notifications/alarm_ring_screen.dart';
import 'features/notifications/notification_service.dart';
import 'features/storage/hive_registrar.dart';
import 'features/storage/local_storage_service.dart';
import 'features/todos/todos_provider.dart';

void _openAlarmIfNeeded(String rawPayload) {
  if (!rawPayload.endsWith('|alarm')) return;
  final cleanPayload = rawPayload.replaceFirst('|alarm', '');
  WidgetsBinding.instance.addPostFrameCallback((_) {
    rootNavigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => AlarmRingScreen(payload: cleanPayload),
      ),
    );
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveRegistrar.init();

  final container = ProviderContainer();
  final storage = LocalStorageService();

  await NotificationService.instance.initialize(
    actionCallback: (actionId, rawPayload) async {
      final isAlarm = rawPayload.endsWith('|alarm');
      final cleanPayload = rawPayload.replaceFirst('|alarm', '');
      final parts = cleanPayload.split(':');
      if (parts.length != 2) return;
      final kind = parts[0];
      final id = parts[1];

      if (actionId == 'tap' && isAlarm) {
        _openAlarmIfNeeded(rawPayload);
        return;
      }

      if (kind == 'todo') {
        if (actionId == 'done_action') {
          await container.read(todosProvider.notifier).toggleComplete(id);
        } else if (actionId == 'snooze_action') {
          await container.read(todosProvider.notifier).snoozeTodo(id);
        }
      }
    },
  );

  //final launchPayload = await NotificationService.instance.getLaunchPayload();

  //await NotificationService.instance.syncAllScheduled(
  //  todos: storage.getTodos(),
  //  events: storage.getEvents(),
  //  settings: storage.getSettings(),
  //);

  String? launchPayload;
  try {
    launchPayload = await NotificationService.instance.getLaunchPayload();
    await NotificationService.instance.syncAllScheduled(
      todos: storage.getTodos(),
      events: storage.getEvents(),
      settings: storage.getSettings(),
    );
  } catch (e, st) {
    debugPrint('startup error: $e');
    debugPrint('$st');
  }


  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const OfflinePulseApp(),
    ),
  );

  if (launchPayload != null) {
    _openAlarmIfNeeded(launchPayload);
  }
}
