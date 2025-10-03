// lib/src/pages/habit_editor_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/habit.dart';
import '../providers/habits_providers.dart';

class HabitEditorPage extends ConsumerStatefulWidget {
  final Habit? initial;
  const HabitEditorPage({super.key, this.initial});

  @override
  ConsumerState<HabitEditorPage> createState() => _HabitEditorPageState();
}

class _HabitEditorPageState extends ConsumerState<HabitEditorPage> {
  final nameCtrl = TextEditingController();
  final iconCtrl = TextEditingController(text: '💧');
  FrequencyType freq = FrequencyType.daily;
  final Set<int> days = {1, 2, 3, 4, 5}; // Mon-Fri default
  TimeOfDay? reminder;

  @override
  void initState() {
    super.initState();
    final h = widget.initial;
    if (h != null) {
      nameCtrl.text = h.name;
      iconCtrl.text = h.icon;
      freq = h.frequencyType;
      days
        ..clear()
        ..addAll(h.weekdays);
      if (h.reminder != null) {
        final parts = h.reminder!.split(':');
        reminder = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    iconCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final res = await showTimePicker(context: context, initialTime: reminder ?? const TimeOfDay(hour: 8, minute: 30));
    if (res != null) setState(() => reminder = res);
  }

  void _save() {
    final name = nameCtrl.text.trim();
    final icon = iconCtrl.text.trim().isEmpty ? '⭐' : iconCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a name')));
      return;
    }
    final reminderStr = reminder == null ? null : '${reminder!.hour.toString().padLeft(2, '0')}:${reminder!.minute.toString().padLeft(2, '0')}';

    if (widget.initial == null) {
      ref.read(habitsProvider.notifier).create(
            name: name,
            icon: icon,
            frequencyType: freq,
            weekdays: freq == FrequencyType.weekdays ? days.toList() : const [],
            reminder: reminderStr,
          );
    } else {
      final updated = widget.initial!.copyWith(
        name: name,
        icon: icon,
        frequencyType: freq,
        weekdays: freq == FrequencyType.weekdays ? days.toList() : const [],
        reminder: reminderStr,
      );
      ref.read(habitsProvider.notifier).update(updated);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.initial == null ? 'New Habit' : 'Edit Habit')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Name', hintText: 'Drink Water'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: iconCtrl,
            decoration: const InputDecoration(labelText: 'Emoji/Icon', hintText: '💧'),
          ),
          const SizedBox(height: 12),
          SegmentedButton<FrequencyType>(
            segments: const [
              ButtonSegment(value: FrequencyType.daily, label: Text('Daily'), icon: Icon(Icons.calendar_view_day)),
              ButtonSegment(value: FrequencyType.weekdays, label: Text('Weekdays'), icon: Icon(Icons.view_week)),
            ],
            selected: {freq},
            onSelectionChanged: (s) => setState(() => freq = s.first),
          ),
          if (freq == FrequencyType.weekdays) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: List.generate(7, (i) {
                final id = i; // 0 Sun ... 6 Sat
                final labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
                final selected = days.contains(id);
                return FilterChip(
                  label: Text(labels[id]),
                  selected: selected,
                  onSelected: (v) => setState(() {
                    if (v) {
                      days.add(id);
                    } else {
                      days.remove(id);
                    }
                  }),
                );
              }),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(reminder == null ? 'No reminder' : 'Reminder: ${reminder!.format(context)}')),
              TextButton.icon(onPressed: _pickTime, icon: const Icon(Icons.alarm), label: const Text('Pick time')),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Save')),
        ],
      ),
    );
  }
}