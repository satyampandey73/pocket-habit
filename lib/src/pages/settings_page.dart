// lib/src/pages/settings_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/settings.dart';
import '../providers/settings_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        ListTile(
          title: const Text('Theme'),
          subtitle: Text(settings.theme.name),
          trailing: DropdownButton<AppTheme>(
            value: settings.theme,
            onChanged: (v) {
              if (v != null) ref.read(settingsProvider.notifier).setTheme(v);
            },
            items: const [
              DropdownMenuItem(value: AppTheme.system, child: Text('System')),
              DropdownMenuItem(value: AppTheme.light, child: Text('Light')),
              DropdownMenuItem(value: AppTheme.dark, child: Text('Dark')),
            ],
          ),
        ),
        const Divider(),
        ListTile(
          title: const Text('About'),
          subtitle: const Text('Pocket Habits • Offline-first habit + mood tracker'),
          trailing: const Icon(Icons.info_outline),
        ),
      ],
    );
  }
}