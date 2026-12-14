import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/date_time_utils.dart';
import '../calendar/calendar_provider.dart';
import '../settings/settings_provider.dart';
import '../todos/todos_provider.dart';
import 'notification_service.dart';

class AlarmRingScreen extends ConsumerStatefulWidget {
  final String payload;

  const AlarmRingScreen({super.key, required this.payload});

  @override
  ConsumerState<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends ConsumerState<AlarmRingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _dismiss(
      BuildContext context, {
        required bool isTodo,
        required String itemId,
        required int notificationId,
      }) async {
    await NotificationService.instance.cancel(notificationId);

    if (isTodo) {
      final todos = ref.read(todosProvider);
      final target = todos.where((t) => t.id == itemId).firstOrNull;
      if (target != null) {
        // Stop repeating and mark completed so the alarm does not reschedule.
        await ref.read(todosProvider.notifier).updateTodo(
          target.copyWith(
            repeatRule: RepeatRule.none,
            alertMode: AlertMode.none,
            isCompleted: true,
          ),
        );
      }
    } else {
      final events = ref.read(calendarEventsProvider);
      final target = events.where((e) => e.id == itemId).firstOrNull;
      if (target != null) {
        await ref.read(calendarEventsProvider.notifier).updateEvent(
          target.copyWith(alertMode: AlertMode.none),
        );
      }
    }

    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _snooze(
      BuildContext context, {
        required String title,
        required int notificationId,
      }) async {
    await NotificationService.instance.cancel(notificationId);
    final preset = ref.read(settingsProvider).soundPreset;
    await NotificationService.instance.scheduleSnooze(
      notificationId: notificationId,
      title: title,
      payload: widget.payload,
      soundPreset: preset,
      delay: const Duration(minutes: 10),
    );
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final parts = widget.payload.split(':');
    final isTodo = parts.isNotEmpty && parts[0] == 'todo';
    final itemId = parts.length > 1 ? parts[1] : '';

    final todo = isTodo
        ? ref.watch(todosProvider).where((t) => t.id == itemId).firstOrNull
        : null;
    final event = !isTodo
        ? ref
        .watch(calendarEventsProvider)
        .where((e) => e.id == itemId)
        .firstOrNull
        : null;

    final title = todo?.title ?? event?.title ?? 'Scheduled Alarm';
    final subtitle = todo != null
        ? (todo.notes.isNotEmpty ? todo.notes : todo.category)
        : (event?.description.isNotEmpty == true
        ? event!.description
        : 'Event Alarm');
    final notificationId = todo?.notificationId ??
        event?.notificationId ??
        DateTimeUtils.stableNotificationId(widget.payload);

    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: scheme.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    Text(
                      DateTimeUtils.timeFormat.format(DateTime.now()),
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateTimeUtils.shortDate.format(DateTime.now()),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                ScaleTransition(
                  scale: Tween<double>(begin: 0.94, end: 1.06)
                      .animate(_pulseController),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.errorContainer,
                    ),
                    child: Icon(
                      Icons.alarm_on,
                      size: 72,
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.error,
                        foregroundColor: scheme.onError,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                      ),
                      onPressed: () => _dismiss(
                        context,
                        isTodo: isTodo,
                        itemId: itemId,
                        notificationId: notificationId,
                      ),
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: const Text(
                        'Dismiss & Stop Repeating',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () => _snooze(
                        context,
                        title: title,
                        notificationId: notificationId,
                      ),
                      icon: const Icon(Icons.snooze),
                      label: const Text('Snooze 10 Minutes'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
