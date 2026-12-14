import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../calendar/calendar_provider.dart';
import '../notifications/notification_service.dart';
import '../notes/notes_provider.dart';
import '../todos/todos_provider.dart';
import 'backup_service.dart';
import 'settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final storage = ref.read(localStorageProvider);
    final backup = BackupService(storage);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark Theme'),
            value: settings.darkMode,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).setDarkMode(v),
          ),
          ListTile(
            title: const Text('Notification Sound'),
            trailing: DropdownButton<String>(
              value: settings.soundPreset,
              items: AppConstants.soundPresets
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  ref.read(settingsProvider.notifier).setSoundPreset(v);
                }
              },
            ),
          ),
          ListTile(
            title: const Text('Default Reminder Lead'),
            trailing: DropdownButton<int>(
              value: settings.defaultReminderMinutes,
              items: AppConstants.reminderLeadMinutes
                  .map(
                    (m) => DropdownMenuItem(
                  value: m,
                  child: Text(m == 0 ? 'At time' : '$m min'),
                ),
              )
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  ref
                      .read(settingsProvider.notifier)
                      .setDefaultReminderMinutes(v);
                }
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.upload_file),
            title: const Text('Export Backup (JSON)'),
            onTap: () async {
              await backup.exportJsonFile();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Backup JSON exported.')),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.file_open),
            title: const Text('Import Backup (JSON)'),
            onTap: () async {
              final ok = await backup.importJsonFile();
              if (!ok) return;
              ref.read(todosProvider.notifier).reloadFromStorage();
              ref.read(calendarEventsProvider.notifier).reloadFromStorage();
              ref.read(notesProvider.notifier).reloadFromStorage();
              ref.read(settingsProvider.notifier).reloadFromStorage();

              await NotificationService.instance.syncAllScheduled(
                todos: storage.getTodos(),
                events: storage.getEvents(),
                settings: storage.getSettings(),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Backup restored.')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
