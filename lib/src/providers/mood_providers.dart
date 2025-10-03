import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/mood_log.dart';
import '../utils/date_utils.dart';
import 'habits_providers.dart' show logRepoProvider;

final moodTodayProvider =
    StateNotifierProvider<MoodTodayNotifier, MoodLog?>((ref) {
  return MoodTodayNotifier(ref);
});

class MoodTodayNotifier extends StateNotifier<MoodLog?> {
  final Ref ref;
  MoodTodayNotifier(this.ref) : super(null) {
    load();
  }

  void load() {
    final today = normalizeDay(DateTime.now());
    state = ref.read(logRepoProvider).getMood(today);
  }

  void set(int rating, {String? note}) {
    final today = normalizeDay(DateTime.now());
    ref.read(logRepoProvider).setMood(today, rating, note: note);
    state = ref.read(logRepoProvider).getMood(today);
  }
}

final last7MoodsProvider = Provider<List<MoodLog?>>((ref) {
  ref.watch(moodTodayProvider);
  final days = lastNDays(7).toList().reversed.toList();
  return ref.read(logRepoProvider).moodsForDays(days);
});
