// lib/features/storage/local_storage_service.dart
import 'package:hive_ce/hive_ce.dart';
import '../../core/constants/app_constants.dart';
import '../../core/models/app_models.dart';

class LocalStorageService {
  Box get _todos => Hive.box(AppConstants.todosBox);
  Box get _events => Hive.box(AppConstants.eventsBox);
  Box get _notes => Hive.box(AppConstants.notesBox);
  Box get _settings => Hive.box(AppConstants.settingsBox);

  List<TodoItem> getTodos() {
    return _todos.values
        .map((raw) => TodoItem.fromJson(Map<String, dynamic>.from(raw)))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> putTodo(TodoItem item) async {
    await _todos.put(item.id, item.toJson());
    await _todos.flush();
  }

  Future<void> deleteTodo(String id) async {
    await _todos.delete(id);
    await _todos.flush();
  }

  List<CalendarEventItem> getEvents() {
    return _events.values
        .map((raw) => CalendarEventItem.fromJson(Map<String, dynamic>.from(raw)))
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  Future<void> putEvent(CalendarEventItem item) async {
    await _events.put(item.id, item.toJson());
    await _events.flush();
  }

  Future<void> deleteEvent(String id) async {
    await _events.delete(id);
    await _events.flush();
  }

  List<NoteItem> getNotes() {
    return _notes.values
        .map((raw) => NoteItem.fromJson(Map<String, dynamic>.from(raw)))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> putNote(NoteItem item) async {
    await _notes.put(item.id, item.toJson());
    await _notes.flush();
  }

  Future<void> deleteNote(String id) async {
    await _notes.delete(id);
    await _notes.flush();
  }

  AppSettings getSettings() {
    final raw = _settings.get(AppConstants.settingsKey);
    if (raw == null) return const AppSettings();
    return AppSettings.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> putSettings(AppSettings settings) async {
    await _settings.put(AppConstants.settingsKey, settings.toJson());
    await _settings.flush();
  }

  Future<void> replaceAll({
    required List<TodoItem> todos,
    required List<CalendarEventItem> events,
    required List<NoteItem> notes,
    required AppSettings settings,
  }) async {
    await _todos.clear();
    await _events.clear();
    await _notes.clear();
    for (final t in todos) {
      await _todos.put(t.id, t.toJson());
    }
    for (final e in events) {
      await _events.put(e.id, e.toJson());
    }
    for (final n in notes) {
      await _notes.put(n.id, n.toJson());
    }
    await _settings.put(AppConstants.settingsKey, settings.toJson());
    await Future.wait([
      _todos.flush(),
      _events.flush(),
      _notes.flush(),
      _settings.flush(),
    ]);
  }
}
