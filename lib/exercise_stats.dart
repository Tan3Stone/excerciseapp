import 'package:flutter/material.dart';

import 'catalog.dart';
import 'l10n.dart';
import 'theme.dart';
import 'training_log.dart';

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
    final l = L.of(context);
    if (stats.sessions == 0) {
      return Text(exercise.perSide ? l.notTrainedSplit : l.notTrained,
          style: const TextStyle(color: muted, fontSize: 13));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.trainedSummary(stats.sessions, stats.groups, stats.amount, exercise.measure),
          style: const TextStyle(
              color: pine, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        if (showSides && exercise.perSide)
          Text(l.sideTotals(stats.left, stats.right, exercise.measure),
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
    final l = L.of(context);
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
                  (l.sessionsStat, '${stats.sessions} ${l.sessionUnit}'),
                  (l.groupsStat, l.groups(stats.groups)),
                  (l.totalMeasureLabel(exercise.measure),
                      l.amount(stats.amount, exercise.measure)),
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
              Text(l.sideTotals(stats.left, stats.right, exercise.measure),
                  style: const TextStyle(color: pine)),
            ],
          ],
        ),
      ),
    );
  }
}
