
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/app_models.dart';
import 'notes_provider.dart';

class NoteEditorSheet extends ConsumerStatefulWidget {
  final NoteItem? existing;
  const NoteEditorSheet({super.key, this.existing});

  @override
  ConsumerState<NoteEditorSheet> createState() => _NoteEditorSheetState();
}

class _NoteEditorSheetState extends ConsumerState<NoteEditorSheet> {
  late final TextEditingController _title;
  late final TextEditingController _body;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _body = TextEditingController(text: widget.existing?.body ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Note title'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _body,
            decoration: const InputDecoration(labelText: 'Write your note...'),
            maxLines: 6,
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () async {
              await ref.read(notesProvider.notifier).upsertNote(
                id: widget.existing?.id,
                title: _title.text,
                body: _body.text,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save Note'),
          ),
        ],
      ),
    );
  }
}
