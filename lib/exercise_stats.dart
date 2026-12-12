import 'package:flutter/material.dart';

import 'catalog.dart';
import 'theme.dart';
import 'training_log.dart';

String _sideTotals(ExerciseStats stats, String unit) =>
    '左 ${stats.left} $unit · 右 ${stats.right} $unit';

class ExerciseSummary extends StatelessWidget {
  const ExerciseSummary({
    super.key,
    required this.exercise,
    required this.stats,
    this.showSides = false,
  });

  final Exercise exercise;
  final ExerciseStats stats;
  final bool showSides;

  @override
  Widget build(BuildContext context) {
    final unit = exercise.measure.label;
    if (stats.sessions == 0) {
      return Text(exercise.perSide ? '未训练 · 分左右记录' : '未训练',
          style: const TextStyle(color: muted, fontSize: 13));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '练过 ${stats.sessions} 次 · ${stats.groups} 组 · 共 ${stats.amount} $unit',
          style: const TextStyle(
              color: pine, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        if (showSides && exercise.perSide)
          Text(_sideTotals(stats, unit),
              style: const TextStyle(color: muted, fontSize: 13)),
      ],
    );
  }
}

class ExerciseTotals extends StatelessWidget {
  const ExerciseTotals(
      {super.key, required this.exercise, required this.stats});

  final Exercise exercise;
  final ExerciseStats stats;

  @override
  Widget build(BuildContext context) {
    final unit = exercise.measure.label;
    final label = switch (exercise.measure) {
      Measure.reps => '动作次数',
      Measure.seconds => '累计时长',
      Measure.steps => '累计步数',
    };
    return DecoratedBox(
      decoration:
          BoxDecoration(color: mist, borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (title, value) in [
                  ('训练次数', '${stats.sessions} 次'),
                  ('完成组数', '${stats.groups} 组'),
                  (label, '${stats.amount} $unit'),
                ])
                  Expanded(
                    child: Column(
                      children: [
                        Text(title,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: muted)),
                        const SizedBox(height: 3),
                        Text(value,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: pine)),
                      ],
                    ),
                  ),
              ],
            ),
            if (exercise.perSide) ...[
              const Divider(height: 18),
              Text(_sideTotals(stats, unit),
                  style: const TextStyle(color: pine)),
            ],
          ],
        ),
      ),
    );
  }
}
