// lib/src/models/habit.dart
import 'package:intl/intl.dart';

enum FrequencyType { daily, weekdays }

class Habit {
  final String id;
  final String name;
  final String icon; // emoji or short symbol
  final FrequencyType frequencyType;
  final List<int> weekdays; // 0=Sun...6=Sat, used if frequencyType == weekdays
  final String? reminder; // "HH:mm"
  final DateTime createdAt;

  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.frequencyType,
    required this.weekdays,
    required this.createdAt,
    this.reminder,
  });

  bool dueOn(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    if (frequencyType == FrequencyType.daily) return true;
    return weekdays.contains(d.weekday % 7); // weekday Mon=1..Sun=7 -> %7 yields 0=Sun
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'frequencyType': frequencyType.name,
        'weekdays': weekdays,
        'reminder': reminder,
        'createdAt': createdAt.toIso8601String(),
      };

  static Habit fromJson(Map data) {
    return Habit(
      id: data['id'] as String,
      name: data['name'] as String,
      icon: data['icon'] as String,
      frequencyType: (data['frequencyType'] == 'weekdays') ? FrequencyType.weekdays : FrequencyType.daily,
      weekdays: List<int>.from(data['weekdays'] ?? []),
      reminder: data['reminder'] as String?,
      createdAt: DateTime.parse(data['createdAt'] as String),
    );
  }

  String reminderFormatted() {
    if (reminder == null) return 'No reminder';
    final parts = reminder!.split(':');
    final dt = DateTime(0, 1, 1, int.parse(parts[0]), int.parse(parts[1]));
    return DateFormat.Hm().format(dt);
  }

  Habit copyWith({
    String? name,
    String? icon,
    FrequencyType? frequencyType,
    List<int>? weekdays,
    String? reminder,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      frequencyType: frequencyType ?? this.frequencyType,
      weekdays: weekdays ?? this.weekdays,
      reminder: reminder,
      createdAt: createdAt,
    );
  }
}