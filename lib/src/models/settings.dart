// lib/src/models/settings.dart
enum AppTheme { system, light, dark }

class AppSettings {
  final AppTheme theme;

  AppSettings({required this.theme});

  Map<String, dynamic> toJson() => {'theme': theme.name};

  static AppSettings fromJson(Map data) {
    final t = switch (data['theme']) {
      'light' => AppTheme.light,
      'dark' => AppTheme.dark,
      _ => AppTheme.system,
    };
    return AppSettings(theme: t);
  }

  AppSettings copyWith({AppTheme? theme}) => AppSettings(theme: theme ?? this.theme);
}