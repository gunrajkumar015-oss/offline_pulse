import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/models/app_models.dart';
import '../storage/local_storage_service.dart';

class BackupService {
  final LocalStorageService storage;

  const BackupService(this.storage);

  Future<String> exportJsonFile() async {
    final payload = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': storage.getSettings().toJson(),
      'todos': storage.getTodos().map((e) => e.toJson()).toList(),
      'events': storage.getEvents().map((e) => e.toJson()).toList(),
      'notes': storage.getNotes().map((e) => e.toJson()).toList(),
    };

    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/offline_pulse_backup_${DateTime.now().millisecondsSinceEpoch}.json',
    );
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(payload));
    await Share.shareXFiles([XFile(file.path)], text: 'OfflinePulse JSON Backup');
    return file.path;
  }

  Future<bool> importJsonFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    final path = result?.files.single.path;
    if (path == null) return false;

    final raw = await File(path).readAsString();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;

    final todos = (decoded['todos'] as List<dynamic>? ?? [])
        .map((e) => TodoItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final events = (decoded['events'] as List<dynamic>? ?? [])
        .map(
          (e) => CalendarEventItem.fromJson(Map<String, dynamic>.from(e as Map)),
    )
        .toList();
    final notes = (decoded['notes'] as List<dynamic>? ?? [])
        .map((e) => NoteItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final settings = decoded['settings'] != null
        ? AppSettings.fromJson(
      Map<String, dynamic>.from(decoded['settings'] as Map),
    )
        : const AppSettings();

    await storage.replaceAll(
      todos: todos,
      events: events,
      notes: notes,
      settings: settings,
    );
    return true;
  }
}
