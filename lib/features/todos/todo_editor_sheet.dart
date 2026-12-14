import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/date_time_utils.dart';
import '../settings/settings_provider.dart';
import 'todos_provider.dart';

class TodoEditorSheet extends ConsumerStatefulWidget {
  final TodoItem? existing;

  const TodoEditorSheet({super.key, this.existing});

  @override
  ConsumerState<TodoEditorSheet> createState() => _TodoEditorSheetState();
}

class _TodoEditorSheetState extends ConsumerState<TodoEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late final TextEditingController _subtaskController;

  DateTime? _dueDateTime;
  late ItemPriority _priority;
  late String _category;
  late RepeatRule _repeatRule;
  late AlertMode _alertMode;
  late List<SubTask> _subtasks;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _notesController = TextEditingController(text: e?.notes ?? '');
    _subtaskController = TextEditingController();
    _dueDateTime = e?.dueDateTime;
    _priority = e?.priority ?? ItemPriority.medium;
    _category = e?.category ?? 'General';
    _repeatRule = e?.repeatRule ?? RepeatRule.none;
    _alertMode = e?.alertMode ?? AlertMode.reminder;
    _subtasks = List<SubTask>.from(e?.subtasks ?? const []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final defaultLead = ref.read(settingsProvider).defaultReminderMinutes;
    final initial = _dueDateTime ?? now.add(Duration(minutes: defaultLead));

    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      initialDate: initial,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;

    setState(() {
      _dueDateTime = DateTime(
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
    final notifier = ref.read(todosProvider.notifier);
    if (widget.existing == null) {
      await notifier.addTodo(
        title: _titleController.text,
        notes: _notesController.text,
        dueDateTime: _dueDateTime,
        priority: _priority,
        category: _category,
        repeatRule: _repeatRule,
        alertMode: _alertMode,
        subtasks: _subtasks,
      );
    } else {
      await notifier.updateTodo(
        widget.existing!.copyWith(
          title: _titleController.text.trim(),
          notes: _notesController.text.trim(),
          dueDateTime: _dueDateTime,
          clearDueDate: _dueDateTime == null,
          priority: _priority,
          category: _category,
          repeatRule: _repeatRule,
          alertMode: _alertMode,
          subtasks: _subtasks,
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
              widget.existing == null ? 'New Todo' : 'Edit Todo',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              autofocus: true,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
              maxLines: 2,
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(
                _dueDateTime == null
                    ? 'No due date/time'
                    : DateTimeUtils.dateTimeFormat.format(_dueDateTime!),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_dueDateTime != null)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _dueDateTime = null),
                    ),
                  TextButton(
                    onPressed: _pickDateTime,
                    child: const Text('Pick'),
                  ),
                ],
              ),
            ),
            DropdownButtonFormField<ItemPriority>(
              initialValue: _priority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: ItemPriority.values
                  .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                  .toList(),
              onChanged: (v) => setState(() => _priority = v ?? _priority),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: AppConstants.categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<RepeatRule>(
              initialValue: _repeatRule,
              decoration: const InputDecoration(labelText: 'Repeat'),
              items: RepeatRule.values
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.name)))
                  .toList(),
              onChanged: (v) => setState(() => _repeatRule = v ?? _repeatRule),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<AlertMode>(
              initialValue: _alertMode,
              decoration: const InputDecoration(labelText: 'Alert Type'),
              items: AlertMode.values
                  .map((a) => DropdownMenuItem(value: a, child: Text(a.name)))
                  .toList(),
              onChanged: (v) => setState(() => _alertMode = v ?? _alertMode),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _subtaskController,
                    decoration: const InputDecoration(labelText: 'Add subtask'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    final text = _subtaskController.text.trim();
                    if (text.isEmpty) return;
                    setState(() {
                      _subtasks.add(
                        SubTask(
                          id: DateTime.now().microsecondsSinceEpoch.toString(),
                          title: text,
                        ),
                      );
                      _subtaskController.clear();
                    });
                  },
                ),
              ],
            ),
            ..._subtasks.map(
                  (s) => CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(s.title),
                value: s.isDone,
                onChanged: (val) {
                  setState(() {
                    _subtasks = _subtasks
                        .map(
                          (item) => item.id == s.id
                          ? item.copyWith(isDone: val ?? false)
                          : item,
                    )
                        .toList();
                  });
                },
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Todo'),
            ),
          ],
        ),
      ),
    );
  }
}
