// lib/src/pages/today_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/habits_providers.dart';
import '../providers/mood_providers.dart';
import '../models/habit.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(dueTodayProvider);
    final completion = ref.watch(todayCompletionProvider);
    final mood = ref.watch(moodTodayProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Today', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: List.generate(5, (i) {
            final rating = i + 1;
            final selected = mood?.rating == rating;
            return ChoiceChip(
              label: Text('$rating'),
              selected: selected,
              onSelected: (_) => ref.read(moodTodayProvider.notifier).set(rating),
            );
          }),
        ),
        const SizedBox(height: 16),
        if (due.isEmpty) const Text('No habits due today 🎉', textAlign: TextAlign.center),
        for (final h in due) _HabitTile(habit: h, completed: completion[h.id] == true),
      ],
    );
  }
}

class _HabitTile extends ConsumerStatefulWidget {
  final Habit habit;
  final bool completed;
  const _HabitTile({required this.habit, required this.completed});

  @override
  ConsumerState<_HabitTile> createState() => _HabitTileState();
}

class _HabitTileState extends ConsumerState<_HabitTile> with SingleTickerProviderStateMixin {
  late bool _completed;
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _completed = widget.completed;
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
    if (_completed) _ctrl.value = 1;
  }

  @override
  void didUpdateWidget(covariant _HabitTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.completed != _completed) {
      _completed = widget.completed;
      if (_completed) {
        _ctrl.forward(from: 0);
      } else {
        _ctrl.reverse(from: 1);
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.lightImpact();
    ref.read(todayCompletionProvider.notifier).toggle(widget.habit.id);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: _toggle,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              AnimatedScale(
                scale: _completed ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 180),
                child: AnimatedOpacity(
                  opacity: _completed ? 1.0 : 0.5,
                  duration: const Duration(milliseconds: 180),
                  child: Text(widget.habit.icon, style: const TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.habit.name, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(widget.habit.reminder ?? 'No reminder', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Checkbox(value: _completed, onChanged: (_) => _toggle()),
            ],
          ),
        ),
      ),
    );
  }
}