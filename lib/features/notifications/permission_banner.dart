import 'package:flutter/material.dart';
import 'notification_service.dart';

class PermissionBanner extends StatelessWidget {
  final NotificationPermissionState state;
  final VoidCallback onRequest;
  final VoidCallback onOpenAlarmSettings;

  const PermissionBanner({
    super.key,
    required this.state,
    required this.onRequest,
    required this.onOpenAlarmSettings,
  });

  @override
  Widget build(BuildContext context) {
    if (!state.hasAnyIssue) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Alert Permissions Needed',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              !state.notificationsGranted
                  ? 'Notifications are disabled. Reminders and alarms will not fire.'
                  : 'Exact alarms are restricted. Timed alerts may be delayed.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: onRequest,
                  child: const Text('Grant Permissions'),
                ),
                if (!state.exactAlarmsGranted)
                  OutlinedButton(
                    onPressed: onOpenAlarmSettings,
                    child: const Text('Alarm Settings'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
