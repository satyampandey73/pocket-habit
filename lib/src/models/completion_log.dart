// lib/src/models/completion_log.dart
class CompletionLog {
  final String habitId;
  final DateTime date; // yyyy-MM-dd normalized
  final bool completed;

  CompletionLog({required this.habitId, required this.date, required this.completed});

  Map<String, dynamic> toJson() => {
        'habitId': habitId,
        'date': date.toIso8601String(),
        'completed': completed,
      };

  static CompletionLog fromJson(Map data) => CompletionLog(
        habitId: data['habitId'] as String,
        date: DateTime.parse(data['date'] as String),
        completed: data['completed'] as bool,
      );
}