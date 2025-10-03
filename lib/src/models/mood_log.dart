// lib/src/models/mood_log.dart
class MoodLog {
  final DateTime date; // yyyy-MM-dd normalized
  final int rating; // 1..5
  final String? note;

  MoodLog({required this.date, required this.rating, this.note});

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'rating': rating,
        'note': note,
      };

  static MoodLog fromJson(Map data) => MoodLog(
        date: DateTime.parse(data['date'] as String),
        rating: data['rating'] as int,
        note: data['note'] as String?,
      );
}