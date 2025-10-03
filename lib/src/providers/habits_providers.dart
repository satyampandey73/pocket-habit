// lib/src/providers/habits_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/habit.dart';
import '../repositories/habit_repository.dart';
import '../repositories/log_repository.dart';
import '../utils/date_utils.dart';
import '../services/notification_service.dart';

final habitRepoProvider = Provider((ref) => HabitRepository());
final logRepoProvider = Provider((ref) => LogRepository());

final habitsProvider = StateNotifierProvider<HabitsNotifier, List<Habit>>((ref) {
  // <CHANGE> pass Ref instead of Reader
  return HabitsNotifier(ref);
});

class HabitsNotifier extends StateNotifier<List<Habit>> {
  // <CHANGE> store Ref instead of Reader
  final Ref ref;
  HabitsNotifier(this.ref) : super(ref.read(habitRepoProvider).getAll());

  void refresh() => state = ref.read(habitRepoProvider).getAll();

  Habit create({
    required String name,
    required String icon,
    required FrequencyType frequencyType,
    required List<int> weekdays,
    String? reminder,
  }) {
    final h = ref.read(habitRepoProvider).create(
          name: name,
          icon: icon,
          frequencyType: frequencyType,
          weekdays: weekdays,
          reminder: reminder,
        );
    state = [...state, h];
    if (reminder != null) {
      NotificationService.instance.scheduleDailyReminder(h);
    }
    return h;
  }

  void update(Habit h) {
    ref.read(habitRepoProvider).update(h);
    state = [
      for (final x in state) if (x.id == h.id) h else x,
    ];
    NotificationService.instance.cancelReminder(h.id);
    if (h.reminder != null) {
      NotificationService.instance.scheduleDailyReminder(h);
    }
  }

  void delete(String id) {
    ref.read(habitRepoProvider).delete(id);
    state = state.where((e) => e.id != id).toList();
    NotificationService.instance.cancelReminder(id);
  }
}

final todayDateProvider = Provider<DateTime>((ref) => normalizeDay(DateTime.now()));

final dueTodayProvider = Provider<List<Habit>>((ref) {
  final today = ref.watch(todayDateProvider);
  final habits = ref.watch(habitsProvider);
  return habits.where((h) => h.dueOn(today)).toList();
});

final todayCompletionProvider = StateNotifierProvider<TodayCompletionNotifier, Map<String, bool>>((ref) {
  // <CHANGE> pass Ref instead of Reader
  return TodayCompletionNotifier(ref);
});

class TodayCompletionNotifier extends StateNotifier<Map<String, bool>> {
  // <CHANGE> store Ref instead of Reader
  final Ref ref;
  TodayCompletionNotifier(this.ref) : super({}) {
    load();
  }

  void load() {
    final today = ref.read(todayDateProvider);
    state = ref.read(logRepoProvider).completionsForDate(today);
  }

  void toggle(String habitId) {
    final today = ref.read(todayDateProvider);
    final current = state[habitId] ?? false;
    final next = !current;
    ref.read(logRepoProvider).setCompletion(habitId, today, next);
    state = {...state, habitId: next};
  }
}

final weeklyStatsProvider = Provider<({List<DateTime> days, Map<String, int> completedPerDay, Map<String, int> duePerDay})>((ref) {
  final habits = ref.watch(habitsProvider);
  final logRepo = ref.watch(logRepoProvider);
  final days = lastNDays(7).toList().reversed.toList();
  final completedPerDay = <String, int>{};
  final duePerDay = <String, int>{};

  for (final d in days) {
    final due = habits.where((h) => h.dueOn(d)).map((h) => h.id).toList();
    final completions = logRepo.completionsForDate(d);
    final completed = due.where((id) => completions[id] == true).length;
    completedPerDay[ymd(d)] = completed;
    duePerDay[ymd(d)] = due.length;
  }

  return (days: days, completedPerDay: completedPerDay, duePerDay: duePerDay);
});