// lib/src/repositories/settings_repository.dart
import 'package:hive/hive.dart';
import '../models/settings.dart';
import 'hive_boxes.dart';

class SettingsRepository {
  final Box<Map> _box = HiveBoxes.settingsBox();

  AppSettings get() {
    final m = _box.get('settings');
    if (m == null) return AppSettings(theme: AppTheme.system);
    return AppSettings.fromJson(m);
  }

  void set(AppSettings s) {
    _box.put('settings', s.toJson());
  }
}