// lib/src/pages/calendar_stats_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/habits_providers.dart';
import '../providers/mood_providers.dart';
import '../utils/date_utils.dart';

class CalendarStatsPage extends ConsumerStatefulWidget {
  const CalendarStatsPage({super.key});

  @override
  ConsumerState<CalendarStatsPage> createState() => _CalendarStatsPageState();
}

class _CalendarStatsPageState extends ConsumerState<CalendarStatsPage> {
  DateTime focused = normalizeDay(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(weeklyStatsProvider);
    final moods = ref.watch(last7MoodsProvider);

    double completionPct(String ymdKey) {
      final c = stats.completedPerDay[ymdKey] ?? 0;
      final d = stats.duePerDay[ymdKey] ?? 0;
      if (d == 0) return 1.0;
      return c / d;
    }

    final barSpots = stats.days.map((d) {
      final k = ymd(d);
      return BarChartGroupData(
        x: d.weekday, // for spacing only
        barRods: [
          BarChartRodData(
            toY: (completionPct(k) * 100).clamp(0, 100),
            color: Theme.of(context).colorScheme.primary,
            width: 14,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ],
      );
    }).toList();

    final lineSpots = <FlSpot>[];
    for (int i = 0; i < moods.length; i++) {
      final m = moods[i];
      if (m != null) lineSpots.add(FlSpot(i.toDouble(), m.rating.toDouble()));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Calendar & Stats', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        TableCalendar(
          firstDay: DateTime.utc(2023, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: focused,
          calendarFormat: CalendarFormat.month,
          availableGestures: AvailableGestures.all,
          onPageChanged: (d) => setState(() => focused = d),
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, day, focusedDay) {
              final k = ymd(day);
              final allDue = (ref.read(weeklyStatsProvider).duePerDay[k] ?? 0) > 0;
              final allCompleted = (ref.read(weeklyStatsProvider).completedPerDay[k] ?? 0) ==
                  (ref.read(weeklyStatsProvider).duePerDay[k] ?? 0);
              final bg = !allDue
                  ? null
                  : (allCompleted ? Colors.green.withOpacity(0.2) : Colors.orange.withOpacity(0.15));
              return Container(
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                margin: const EdgeInsets.all(4),
                alignment: Alignment.center,
                child: Text('${day.day}'),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Text('Weekly Completion %', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 1.8,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, meta) {
                      final idx = v.toInt().clamp(1, 7);
                      const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                      return Text(labels[(idx - 1) % 7]);
                    },
                  ),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: barSpots,
              maxY: 100,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Mood (last 7 days)', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 1.8,
          child: LineChart(
            LineChartData(
              minY: 1,
              maxY: 5,
              titlesData: const FlTitlesData(show: false),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  isCurved: true,
                  color: Theme.of(context).colorScheme.primary,
                  barWidth: 3,
                  dotData: const FlDotData(show: true),
                  spots: lineSpots,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}