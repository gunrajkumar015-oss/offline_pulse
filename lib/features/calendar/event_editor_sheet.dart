import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/date_time_utils.dart';
import '../settings/settings_provider.dart';
import 'calendar_provider.dart';

class EventEditorSheet extends ConsumerStatefulWidget {
  final DateTime initialDate;
  final CalendarEventItem? existing;

  const EventEditorSheet({
    super.key,
    required this.initialDate,
    this.existing,
  });

  @override
  ConsumerState<EventEditorSheet> createState() => _EventEditorSheetState();
}

class _EventEditorSheetState extends ConsumerState<EventEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late DateTime _dateTime;
  late bool _isBirthday;
  late int _remindBefore;
  late AlertMode _alertMode;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _descController = TextEditingController(text: e?.description ?? '');
    _dateTime = e?.dateTime ??
        DateTime(
          widget.initialDate.year,
          widget.initialDate.month,
          widget.initialDate.day,
          9,
          0,
        );
    _isBirthday = e?.isBirthday ?? false;
    _remindBefore = e?.remindBeforeMinutes ??
        ref.read(settingsProvider).defaultReminderMinutes;
    _alertMode = e?.alertMode ?? AlertMode.reminder;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(1920),
      lastDate: DateTime(2100),
      initialDate: _dateTime,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (time == null) return;
    setState(() {
      _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) return;
    final notifier = ref.read(calendarEventsProvider.notifier);
    if (widget.existing == null) {
      await notifier.addEvent(
        title: _titleController.text,
        description: _descController.text,
        dateTime: _dateTime,
        isBirthday: _isBirthday,
        remindBeforeMinutes: _remindBefore,
        alertMode: _alertMode,
      );
    } else {
      await notifier.updateEvent(
        widget.existing!.copyWith(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          dateTime: _dateTime,
          isBirthday: _isBirthday,
          remindBeforeMinutes: _remindBefore,
          alertMode: _alertMode,
        ),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'New Event' : 'Edit Event',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Important Date / Birthday'),
              value: _isBirthday,
              onChanged: (v) => setState(() => _isBirthday = v),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(DateTimeUtils.dateTimeFormat.format(_dateTime)),
              trailing: TextButton(
                onPressed: _pickDateTime,
                child: const Text('Change'),
              ),
            ),
            DropdownButtonFormField<int>(
              initialValue: _remindBefore,
              decoration: const InputDecoration(labelText: 'Remind before'),
              items: AppConstants.reminderLeadMinutes
                  .map(
                    (m) => DropdownMenuItem(
                  value: m,
                  child: Text(m == 0 ? 'At event time' : '$m min before'),
                ),
              )
                  .toList(),
              onChanged: (v) => setState(() => _remindBefore = v ?? _remindBefore),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<AlertMode>(
              initialValue: _alertMode,
              decoration: const InputDecoration(labelText: 'Alert type'),
              items: AlertMode.values
                  .map((a) => DropdownMenuItem(value: a, child: Text(a.name)))
                  .toList(),
              onChanged: (v) => setState(() => _alertMode = v ?? _alertMode),
            ),
            const SizedBox(height: 14),
            FilledButton(onPressed: _save, child: const Text('Save Event')),
          ],
        ),
      ),
    );
  }
}
