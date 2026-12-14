import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/date_time_utils.dart';
import '../../shared/widgets/empty_state.dart';
import '../notifications/permission_banner.dart';
import '../notifications/notification_service.dart';
import 'todo_editor_sheet.dart';
import 'todos_provider.dart';

class TodosScreen extends ConsumerWidget {
  const TodosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todos = ref.watch(todosProvider);
    final perms = ref.watch(permissionStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Todos & Alerts')),
      body: Column(
        children: [
          PermissionBanner(
            state: perms,
            onRequest: () => ref.read(permissionStateProvider.notifier).request(),
            onOpenAlarmSettings: () =>
                NotificationService.instance.openExactAlarmSettings(),
          ),
          Expanded(
            child: todos.isEmpty
                ? const EmptyState(
              icon: Icons.check_circle_outline,
              message: 'No todos yet. Tap + to add a task or alarm.',
            )
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final item = todos[index];
                final doneCount =
                    item.subtasks.where((s) => s.isDone).length;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Checkbox(
                      value: item.isCompleted,
                      onChanged: (_) => ref
                          .read(todosProvider.notifier)
                          .toggleComplete(item.id),
                    ),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        decoration: item.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      [
                        item.category,
                        item.priority.name,
                        if (item.dueDateTime != null)
                          DateTimeUtils.dateTimeFormat
                              .format(item.dueDateTime!),
                        if (item.repeatRule != RepeatRule.none)
                          'Repeats ${item.repeatRule.name}',
                        if (item.alertMode == AlertMode.alarm) 'Alarm',
                        if (item.subtasks.isNotEmpty)
                          'Subtasks $doneCount/${item.subtasks.length}',
                      ].join(' • '),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref
                          .read(todosProvider.notifier)
                          .deleteTodo(item.id),
                    ),
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => TodoEditorSheet(existing: item),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const TodoEditorSheet(),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
