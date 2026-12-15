import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../../core/constants/app_constants.dart';
import '../../core/models/app_models.dart';

typedef NotificationActionCallback = Future<void> Function(
    String actionId,
    String payload,
    );

class NotificationPermissionState {
  final bool notificationsGranted;
  final bool exactAlarmsGranted;

  const NotificationPermissionState({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  bool get hasAnyIssue => !notificationsGranted || !exactAlarmsGranted;
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  NotificationActionCallback? onAction;
  bool _initialized = false;

  Future<void> initialize({NotificationActionCallback? actionCallback}) async {
    onAction = actionCallback;
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      ),
      onDidReceiveNotificationResponse: _handleResponse,
      onDidReceiveBackgroundNotificationResponse: _backgroundResponse,
    );

    _initialized = true;
  }

  @pragma('vm:entry-point')
  static void _backgroundResponse(NotificationResponse response) {
    final cb = instance.onAction;
    if (cb != null && response.payload != null) {
      cb(response.actionId ?? 'tap', response.payload!);
    }
  }

  void _handleResponse(NotificationResponse response) {
    final cb = onAction;
    if (cb != null && response.payload != null) {
      cb(response.actionId ?? 'tap', response.payload!);
    }
  }

  Future<String?> getLaunchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp ?? false) {
      return details?.notificationResponse?.payload;
    }
    return null;
  }


  Future<NotificationPermissionState> checkPermissions() async {
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final notif = await android?.areNotificationsEnabled() ?? false;
      final exact = await android?.canScheduleExactNotifications() ?? true;
      return NotificationPermissionState(
        notificationsGranted: notif,
        exactAlarmsGranted: exact,
      );
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final perms = await ios?.checkPermissions();
    return NotificationPermissionState(
      notificationsGranted: perms?.isEnabled ?? false,
      exactAlarmsGranted: true,
    );
  }

  Future<NotificationPermissionState> requestPermissions() async {
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      await android?.requestExactAlarmsPermission();
    } else if (Platform.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      await ios?.requestPermissions(alert: true, badge: true, sound: true);
    }
    return checkPermissions();
  }

  Future<void> openExactAlarmSettings() async {
    if (!Platform.isAndroid) return;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestExactAlarmsPermission();
  }

  Future<void> cancel(int notificationId) async {
    await _plugin.cancel(id: notificationId);
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> syncAllScheduled({
    required List<TodoItem> todos,
    required List<CalendarEventItem> events,
    required AppSettings settings,
  }) async {
    await _plugin.cancelAll();

    final candidates = <_ScheduledEntry>[];
    final now = DateTime.now();

    for (final todo in todos) {
      if (todo.isCompleted ||
          todo.dueDateTime == null ||
          todo.alertMode == AlertMode.none) {
        continue;
      }
      if (todo.dueDateTime!.isAfter(now)) {
        candidates.add(
          _ScheduledEntry(
            id: todo.notificationId,
            title: todo.title,
            body: todo.notes.isEmpty ? 'Todo due now' : todo.notes,
            scheduledAt: todo.dueDateTime!,
            mode: todo.alertMode,
            // REPLACE the old `payload: 'todo:${todo.id}',` line with:
            payload: todo.alertMode == AlertMode.alarm
                ? 'todo:${todo.id}|alarm'
                : 'todo:${todo.id}',
            withActions: true,
          ),
        );
      }
    }

    for (final event in events) {
      final trigger = event.dateTime.subtract(
        Duration(minutes: event.remindBeforeMinutes),
      );
      if (trigger.isAfter(now) && event.alertMode != AlertMode.none) {
        candidates.add(
          _ScheduledEntry(
            id: event.notificationId,
            title: event.isBirthday ? 'Birthday: ${event.title}' : event.title,
            body: event.description.isEmpty
                ? 'Event starting soon'
                : event.description,
            scheduledAt: trigger,
            mode: event.alertMode,
            // REPLACE the old `payload: 'event:${event.id}',` line with:
            payload: event.alertMode == AlertMode.alarm
                ? 'event:${event.id}|alarm'
                : 'event:${event.id}',
            withActions: false,
          ),
        );
      }
    }

    candidates.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    // Respect iOS 64 pending local notification limit.
    final entries = Platform.isIOS &&
        candidates.length > AppConstants.iosPendingNotificationCap
        ? candidates.sublist(0, AppConstants.iosPendingNotificationCap)
        : candidates;

    for (final entry in entries) {
      await _scheduleEntry(entry, settings.soundPreset);
    }

    if (kDebugMode && Platform.isIOS && candidates.length > entries.length) {
      debugPrint(
        'iOS notification cap applied: ${entries.length}/${candidates.length}',
      );
    }
  }

  Future<void> scheduleSnooze({
    required int notificationId,
    required String title,
    required String payload,
    required String soundPreset,
    Duration delay = const Duration(minutes: 10),
  }) async {
    final target = tz.TZDateTime.now(tz.local).add(delay);
    await _plugin.zonedSchedule(
      id: notificationId,
      title: 'Snoozed: $title',
      body: 'Reminder postponed by ${delay.inMinutes} minutes',
      scheduledDate: target,
      notificationDetails: _details(
        mode: AlertMode.reminder,
        soundPreset: soundPreset,
        withActions: true,
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
    );
  }

  Future<void> _scheduleEntry(
      _ScheduledEntry entry,
      String soundPreset,
      ) async {
    final scheduled = tz.TZDateTime.from(entry.scheduledAt, tz.local);
    await _plugin.zonedSchedule(
      id: entry.id,
      title: entry.title,
      body: entry.body,
      scheduledDate: scheduled,
      notificationDetails: _details(
        mode: entry.mode,
        soundPreset: soundPreset,
        withActions: entry.withActions,
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: entry.payload,
    );
  }

  NotificationDetails _details({
    required AlertMode mode,
    required String soundPreset,
    required bool withActions,
  }) {
    final isAlarm = mode == AlertMode.alarm;
    final vibration = Int64List.fromList(
      isAlarm ? [0, 700, 300, 700, 300, 900] : [0, 250, 150, 250],
    );

    final actions = <AndroidNotificationAction>[
      if (withActions) ...[
        const AndroidNotificationAction(
          'done_action',
          'Done',
          showsUserInterface: false,
        ),
        const AndroidNotificationAction(
          'snooze_action',
          'Snooze 10m',
          showsUserInterface: false,
        ),
      ],
    ];

    final darwinActions = <DarwinNotificationAction>[
      if (withActions) ...[
        DarwinNotificationAction.plain('done_action', 'Done'),
        DarwinNotificationAction.plain('snooze_action', 'Snooze 10m'),
      ],
    ];

    final android = AndroidNotificationDetails(
      isAlarm
          ? 'offline_pulse_alarms_$soundPreset'
          : 'offline_pulse_reminders_$soundPreset',
      isAlarm ? 'Alarms' : 'Reminders',
      channelDescription: isAlarm
          ? 'Full-screen alarm notifications'
          : 'Task and event reminders',
      importance: isAlarm ? Importance.max : Importance.high,
      priority: isAlarm ? Priority.max : Priority.high,
      category: isAlarm
          ? AndroidNotificationCategory.alarm
          : AndroidNotificationCategory.reminder,
      sound: RawResourceAndroidNotificationSound(soundPreset),
      playSound: true,
      enableVibration: true,
      vibrationPattern: vibration,
      fullScreenIntent: isAlarm,
      ongoing: isAlarm,
      autoCancel: !isAlarm,
      audioAttributesUsage:
      isAlarm ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
      actions: actions,
    );


    final ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: '$soundPreset.wav',
      interruptionLevel:
      isAlarm ? InterruptionLevel.timeSensitive : InterruptionLevel.active,
      categoryIdentifier: withActions ? 'todo_actions' : null,
    );

    return NotificationDetails(android: android, iOS: ios);
  }
}

class _ScheduledEntry {
  final int id;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final AlertMode mode;
  final String payload;
  final bool withActions;

  const _ScheduledEntry({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.mode,
    required this.payload,
    required this.withActions,
  });
}
