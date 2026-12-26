import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'l10n.dart';
import 'theme.dart';
import 'training_log.dart';

const _levels = [
  (0, '0', Color(0xFFE8ECE5)),
  (2, '1–2', Color(0xFFB9DE9F)),
  (5, '3–5', Color(0xFF79BE88)),
  (9, '6–9', Color(0xFF418965)),
  (null, '10+', pine),
];

Color _shade(int groups) =>
    _levels.firstWhere((level) => level.$1 == null || groups <= level.$1!).$3;

class TrainingHeatmap extends StatelessWidget {
  const TrainingHeatmap({
    super.key,
    required this.history,
    required this.today,
    required this.year,
    required this.selected,
    required this.onYearChanged,
    required this.onSelected,
  });

  final List<DayHistory> history;
  final DateTime today;
  final int? year;
  final DateTime? selected;
  final ValueChanged<int?> onYearChanged;
  final ValueChanged<DateTime?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final start =
        year == null ? DateUtils.addDaysToDate(today, -364) : DateTime(year!);
    final end =
        year == null || year == today.year ? today : DateTime(year!, 12, 31);
    final years = {
      today.year,
      if (year != null) year!,
      for (final day in history)
        if (day.date.year < today.year) day.date.year,
    }.toList()
      ..sort((a, b) => b.compareTo(a));
    final counts = {
      for (final day in history)
        if (!day.date.isBefore(start) && !day.date.isAfter(end))
          day.date: day.groups,
    };
    final total = counts.values.fold(0, (sum, value) => sum + value);

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(l.trainingDays(counts.length, total),
                  style: Theme.of(context).textTheme.titleMedium),
              PopupMenuButton<int>(
                tooltip: l.selectYear,
                initialValue: year ?? 0,
                onSelected: (value) => onYearChanged(value == 0 ? null : value),
                itemBuilder: (context) => [
                  PopupMenuItem(value: 0, child: Text(l.pastYear)),
                  for (final y in years)
                    PopupMenuItem(value: y, child: Text(l.yearItem(y))),
                ],
                child: SizedBox(
                  height: 44,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(year == null ? l.pastYear : l.yearItem(year!),
                          style: const TextStyle(
                              color: pine, fontWeight: FontWeight.w600)),
                      const Icon(Icons.expand_more_rounded,
                          color: pine, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _WeekGrid(
            start: start,
            end: end,
            today: today,
            counts: counts,
            selected: selected,
            onSelected: onSelected,
          ),
          const SizedBox(height: 10),
          const _Legend(),
          if (selected case final date?) ...[
            const SizedBox(height: 8),
            const Divider(height: 1),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l.dayGroups(l.dayLabel(date), counts[date] ?? 0),
                    style: const TextStyle(
                        color: pine, fontWeight: FontWeight.w600)),
                TextButton(
                  onPressed: () => onSelected(null),
                  child: Text(l.allDates),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 10),
            Text(
              l.heatmapHint,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _WeekGrid extends StatelessWidget {
  const _WeekGrid({
    required this.start,
    required this.end,
    required this.today,
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  final DateTime start;
  final DateTime end;
  final DateTime today;
  final Map<DateTime, int> counts;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => _grid(context, constraints.maxWidth),
      );

  Widget _grid(BuildContext context, double width) {
    final labels = L.of(context).weekdays;
    final scale = MediaQuery.textScalerOf(context);
    final labelWidth = scale.scale(12) + 7;
    final available = width - labelWidth;
    final minPitch = math.max(20.0, scale.scale(14) + 6);
    final pitch = available / math.max(1, (available / minPitch).floor());
    final weeks = [
      for (var monday = DateUtils.addDaysToDate(start, 1 - start.weekday);
          !monday.isAfter(end);
          monday = DateUtils.addDaysToDate(monday, 7))
        monday,
    ];
    return DefaultTextStyle(
      style: const TextStyle(color: muted, fontSize: 11, height: 1.1),
      child: SizedBox(
        height: 8 * pitch,
        child: Row(
          children: [
            SizedBox(
              width: labelWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: pitch),
                  for (final label in labels)
                    SizedBox(
                        height: pitch,
                        child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(label))),
                ],
              ),
            ),
            SizedBox(
              width: math.min(available, weeks.length * pitch),
              child: ListView.builder(
                key: PageStorageKey((start, end)),
                primary: false,
                addSemanticIndexes: false,
                scrollDirection: Axis.horizontal,
                reverse: true,
                itemExtent: pitch,
                itemCount: weeks.length,
                itemBuilder: (context, index) {
                  final monday = weeks[weeks.length - 1 - index];
                  final sunday = DateUtils.addDaysToDate(monday, 6);
                  final first = DateTime(sunday.year, sunday.month);
                  final showMonth =
                      !first.isBefore(monday) && !first.isAfter(end);
                  return Column(
                    children: [
                      SizedBox(
                        height: pitch,
                        width: pitch,
                        child: showMonth
                            ? OverflowBox(
                                alignment: index == 0
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                maxWidth: 3 * pitch,
                                child: Text(L.of(context).monthLabel(first.month),
                                    maxLines: 1),
                              )
                            : null,
                      ),
                      for (var row = 0; row < 7; row++)
                        _cell(
                            context, DateUtils.addDaysToDate(monday, row), pitch),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, DateTime date, double pitch) {
    if (date.isBefore(start) || date.isAfter(end)) {
      return SizedBox.square(dimension: pitch);
    }
    final l = L.of(context);
    final groups = counts[date] ?? 0;
    final active = date == selected;
    return Semantics(
      container: true,
      button: true,
      selected: active,
      label: l.cellLabel(l.dayLabel(date), groups),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(date),
        child: Container(
          height: pitch,
          width: pitch,
          padding: const EdgeInsets.all(1.5),
          decoration: active
              ? BoxDecoration(
                  border: Border.all(color: pine, width: 2),
                  borderRadius: BorderRadius.circular(5),
                )
              : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _shade(groups),
              borderRadius: BorderRadius.circular(3),
              border: !active && date == today
                  ? Border.all(color: pine, width: 1.5)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) => DefaultTextStyle(
        style: const TextStyle(color: muted, fontSize: 11),
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 9,
          runSpacing: 4,
          children: [
            Text(L.of(context).dailySets),
            for (final (_, label, color) in _levels)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(label),
                ],
              ),
          ],
        ),
      );
}
