import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/settings.dart';
import '../repositories/settings_repository.dart';

final settingsRepoProvider = Provider((ref) => SettingsRepository());

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref);
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  final Ref ref;
  SettingsNotifier(this.ref) : super(ref.read(settingsRepoProvider).get());

  void setTheme(AppTheme t) {
    final next = state.copyWith(theme: t);
    ref.read(settingsRepoProvider).set(next);
    state = next;
  }
}

final themeModeProvider = Provider<ThemeMode>((ref) {
  final s = ref.watch(settingsProvider);
  return switch (s.theme) {
    AppTheme.light => ThemeMode.light,
    AppTheme.dark => ThemeMode.dark,
    AppTheme.system => ThemeMode.system,
  };
});
