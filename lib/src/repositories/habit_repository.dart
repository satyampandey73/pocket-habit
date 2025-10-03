// lib/src/repositories/habit_repository.dart
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/habit.dart';
import 'hive_boxes.dart';

class HabitRepository {
  final Box<Map> _box = HiveBoxes.habitsBox();
  final _uuid = const Uuid();

  List<Habit> getAll() {
    return _box.values.map((m) => Habit.fromJson(m)).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Habit create({
    required String name,
    required String icon,
    required FrequencyType frequencyType,
    required List<int> weekdays,
    String? reminder,
  }) {
    final h = Habit(
      id: _uuid.v4(),
      name: name,
      icon: icon,
      frequencyType: frequencyType,
      weekdays: weekdays,
      reminder: reminder,
      createdAt: DateTime.now().toUtc(),
    );
    _box.put(h.id, h.toJson());
    return h;
  }

  void update(Habit h) {
    _box.put(h.id, h.toJson());
  }

  void delete(String id) {
    _box.delete(id);
  }
}