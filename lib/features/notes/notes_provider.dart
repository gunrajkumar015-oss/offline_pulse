import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/app_models.dart';
import '../todos/todos_provider.dart';

final notesQueryProvider = NotifierProvider<NotesQueryNotifier, String>(
  NotesQueryNotifier.new,
);

class NotesQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

final notesProvider = NotifierProvider<NotesNotifier, List<NoteItem>>(
  NotesNotifier.new,
);

class NotesNotifier extends Notifier<List<NoteItem>> {
  @override
  List<NoteItem> build() => ref.read(localStorageProvider).getNotes();

  Future<void> upsertNote({
    String? id,
    required String title,
    required String body,
  }) async {
    final note = NoteItem(
      id: id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim().isEmpty ? 'Untitled' : title.trim(),
      body: body.trim(),
      updatedAt: DateTime.now(),
    );
    await ref.read(localStorageProvider).putNote(note);
    state = ref.read(localStorageProvider).getNotes();
  }

  Future<void> deleteNote(String id) async {
    await ref.read(localStorageProvider).deleteNote(id);
    state = ref.read(localStorageProvider).getNotes();
  }

  void reloadFromStorage() {
    state = ref.read(localStorageProvider).getNotes();
  }
}
