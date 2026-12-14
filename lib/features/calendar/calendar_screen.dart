import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/models/app_models.dart';
import '../../core/utils/date_time_utils.dart';
import '../../shared/widgets/empty_state.dart';
import 'calendar_provider.dart';
import 'event_editor_sheet.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _format = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  List<CalendarEventItem> _eventsForDay(
      List<CalendarEventItem> all,
      DateTime day,
      ) {
    return all.where((e) {
      if (e.isBirthday) {
        return e.dateTime.month == day.month && e.dateTime.day == day.day;
      }
      return DateTimeUtils.isSameDay(e.dateTime, day);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(calendarEventsProvider);
    final selectedEvents = _eventsForDay(events, _selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          SegmentedButton<CalendarFormat>(
            segments: const [
              ButtonSegment(value: CalendarFormat.month, label: Text('Month')),
              ButtonSegment(value: CalendarFormat.week, label: Text('Week')),
            ],
            selected: {_format},
            onSelectionChanged: (s) => setState(() => _format = s.first),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          TableCalendar<CalendarEventItem>(
            firstDay: DateTime(1920),
            lastDay: DateTime(2100),
            focusedDay: _focusedDay,
            calendarFormat: _format,
            selectedDayPredicate: (d) => DateTimeUtils.isSameDay(d, _selectedDay),
            eventLoader: (d) => _eventsForDay(events, d),
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDay = selected;
                _focusedDay = focused;
              });
            },
            onFormatChanged: (f) => setState(() => _format = f),
          ),
          const Divider(height: 1),
          Expanded(
            child: selectedEvents.isEmpty
                ? const EmptyState(
              icon: Icons.event_available,
              message: 'No events or birthdays on this date.',
            )
                : ListView.builder(
              itemCount: selectedEvents.length,
              itemBuilder: (context, index) {
                final ev = selectedEvents[index];
                return ListTile(
                  leading: Icon(
                    ev.isBirthday ? Icons.cake : Icons.event,
                  ),
                  title: Text(ev.title),
                  subtitle: Text(
                    '${DateTimeUtils.timeFormat.format(ev.dateTime)} • '
                        '${ev.remindBeforeMinutes}m lead',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => ref
                        .read(calendarEventsProvider.notifier)
                        .deleteEvent(ev.id),
                  ),
                  onTap: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => EventEditorSheet(
                      initialDate: _selectedDay,
                      existing: ev,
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
          builder: (_) => EventEditorSheet(initialDate: _selectedDay),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
