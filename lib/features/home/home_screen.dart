import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/date_time_utils.dart';
import '../calendar/calendar_provider.dart';
import '../todos/todos_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final todos = ref.watch(todosProvider);
    final events = ref.watch(calendarEventsProvider);

    final overdue = todos
        .where(
          (t) =>
      !t.isCompleted &&
          t.dueDateTime != null &&
          t.dueDateTime!.isBefore(now),
    )
        .toList();

    final todayTasks = todos
        .where(
          (t) =>
      !t.isCompleted &&
          t.dueDateTime != null &&
          DateTimeUtils.isToday(t.dueDateTime!) &&
          !t.dueDateTime!.isBefore(now),
    )
        .toList();

    final upcomingEvents = events
        .where((e) => !e.dateTime.isBefore(DateTime(now.year, now.month, now.day)))
        .take(5)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            title: 'Overdue (${overdue.length})',
            emptyText: 'Nothing overdue.',
            children: overdue
                .map(
                  (t) => CheckboxListTile(
                value: t.isCompleted,
                title: Text(t.title),
                subtitle: Text(
                  DateTimeUtils.dateTimeFormat.format(t.dueDateTime!),
                ),
                onChanged: (_) =>
                    ref.read(todosProvider.notifier).toggleComplete(t.id),
              ),
            )
                .toList(),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: "Today's Tasks (${todayTasks.length})",
            emptyText: 'No remaining tasks for today.',
            children: todayTasks
                .map(
                  (t) => CheckboxListTile(
                value: t.isCompleted,
                title: Text(t.title),
                subtitle: Text(
                  DateTimeUtils.timeFormat.format(t.dueDateTime!),
                ),
                onChanged: (_) =>
                    ref.read(todosProvider.notifier).toggleComplete(t.id),
              ),
            )
                .toList(),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Upcoming Events (${upcomingEvents.length})',
            emptyText: 'No upcoming events.',
            children: upcomingEvents
                .map(
                  (e) => ListTile(
                leading: Icon(e.isBirthday ? Icons.cake : Icons.event),
                title: Text(e.title),
                subtitle: Text(
                  DateTimeUtils.dateTimeFormat.format(e.dateTime),
                ),
              ),
            )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String emptyText;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.emptyText,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            if (children.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(emptyText),
              )
            else
              ...children,
          ],
        ),
      ),
    );
  }
}
