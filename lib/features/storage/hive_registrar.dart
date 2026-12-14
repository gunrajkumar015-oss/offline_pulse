// lib/features/storage/hive_registrar.dart
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../../core/constants/app_constants.dart';

class HiveRegistrar {
  HiveRegistrar._();

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(AppConstants.todosBox);
    await Hive.openBox(AppConstants.eventsBox);
    await Hive.openBox(AppConstants.notesBox);
    await Hive.openBox(AppConstants.settingsBox);
  }
}
