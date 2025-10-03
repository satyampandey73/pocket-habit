// lib/src/repositories/log_repository.dart
import 'package:hive/hive.dart';
import '../models/completion_log.dart';
import '../models/mood_log.dart';
import '../utils/date_utils.dart';
import 'hive_boxes.dart';

class LogRepository {
  final Box<Map> _completion = HiveBoxes.completionBox();
  final Box<Map> _moods = HiveBoxes.moodsBox();

  String _ck(String habitId, DateTime date) => '$habitId|${ymd(normalizeDay(date))}';
  String _mk(DateTime date) => ymd(normalizeDay(date));

  CompletionLog? getCompletion(String habitId, DateTime date) {
    final m = _completion.get(_ck(habitId, date));
    return m == null ? null : CompletionLog.fromJson(m);
    }

  void setCompletion(String habitId, DateTime date, bool value) {
    final log = CompletionLog(habitId: habitId, date: normalizeDay(date).toUtc(), completed: value);
    _completion.put(_ck(habitId, date), log.toJson());
  }

  Map<String, bool> completionsForDate(DateTime date) {
    final d = ymd(normalizeDay(date));
    final Map<String, bool> m = {};
    for (final entry in _completion.toMap().entries) {
      final key = entry.key as String;
      if (key.endsWith('|$d')) {
        final cl = CompletionLog.fromJson(entry.value);
        m[cl.habitId] = cl.completed;
      }
    }
    return m;
  }

  List<CompletionLog> completionsForHabit(String habitId, Iterable<DateTime> days) {
    return days.map((d) => getCompletion(habitId, d)).whereType<CompletionLog>().toList();
  }

  MoodLog? getMood(DateTime date) {
    final m = _moods.get(_mk(date));
    return m == null ? null : MoodLog.fromJson(m);
  }

  void setMood(DateTime date, int rating, {String? note}) {
    final log = MoodLog(date: normalizeDay(date).toUtc(), rating: rating, note: note);
    _moods.put(_mk(date), log.toJson());
  }

  List<MoodLog?> moodsForDays(Iterable<DateTime> days) {
    return days.map(getMood).toList();
  }
}