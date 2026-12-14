import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/date_time_utils.dart';
import '../../shared/widgets/empty_state.dart';
import 'note_editor_sheet.dart';
import 'notes_provider.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(notesQueryProvider).toLowerCase();
    final notes = ref.watch(notesProvider).where((n) {
      if (query.isEmpty) return true;
      return n.title.toLowerCase().contains(query) ||
          n.body.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search notes...',
              ),
              onChanged: (v) => ref.read(notesQueryProvider.notifier).setQuery(v),
            ),
          ),
          Expanded(
            child: notes.isEmpty
                ? const EmptyState(
              icon: Icons.note_alt_outlined,
              message: 'No matching notes.',
            )
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(note.title),
                    subtitle: Text(
                      '${note.body}\n${DateTimeUtils.shortDate.format(note.updatedAt)}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref
                          .read(notesProvider.notifier)
                          .deleteNote(note.id),
                    ),
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => NoteEditorSheet(existing: note),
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
          builder: (_) => const NoteEditorSheet(),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
