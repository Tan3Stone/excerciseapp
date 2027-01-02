import 'package:flutter/material.dart';

import 'catalog.dart';
import 'exercise_page.dart';
import 'exercise_stats.dart';
import 'record_editor.dart';
import 'theme.dart';
import 'training_heatmap.dart';
import 'training_log.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.log, required this.today});

  final TrainingLog log;
  final DateTime today;

  @override
  Widget build(BuildContext context) => ScreenWidth(
        child: DefaultTabController(
          length: 2,
          child: Column(
            children: [
              const TabBar(tabs: [Tab(text: '按日期'), Tab(text: '按动作')]),
              Expanded(
                child: TabBarView(
                  children: [
                    _ByDate(log: log, today: today),
                    _ByExercise(log: log),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _ByExercise extends StatelessWidget {
  const _ByExercise({required this.log});
  final TrainingLog log;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          final all = ExerciseCatalog.all;
          final trained =
              all.where((e) => log.statsFor(e).sessions > 0).toList()
                ..sort((a, b) {
                  final x = log.statsFor(a);
                  final y = log.statsFor(b);
                  final sessions = y.sessions.compareTo(x.sessions);
                  if (sessions != 0) return sessions;
                  final groups = y.groups.compareTo(x.groups);
                  return groups != 0 ? groups : a.id.compareTo(b.id);
                });
          return ListView.separated(
            key: const PageStorageKey('history-by-exercise'),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            itemCount: trained.length + 1,
            separatorBuilder: (context, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('已练 ${trained.length} / ${all.length} 个动作',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    const Text(
                      '每次跟练至少确认一组才计入。同一动作当天手动记录的多组合计为一次训练。',
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                  ],
                );
              }
              final exercise = trained[index - 1];
              return SurfaceCard(
                onTap: () => openExercise(context, exercise, log),
                child: Row(
                  children: [
                    FamilyIcon(exercise.family),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(exercise.name,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 3),
                          ExerciseSummary(
                            exercise: exercise,
                            stats: log.statsFor(exercise),
                            showSides: true,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: muted),
                  ],
                ),
              );
            },
          );
        },
      );
}

class _ByDate extends StatefulWidget {
  const _ByDate({required this.log, required this.today});
  final TrainingLog log;
  final DateTime today;

  @override
  State<_ByDate> createState() => _ByDateState();
}

class _ByDateState extends State<_ByDate> with AutomaticKeepAliveClientMixin {
  int? _year;
  DateTime? _selected;

  @override
  bool get wantKeepAlive => true;

  @override
  void didUpdateWidget(_ByDate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.today != widget.today) {
      _selected = null;
      _year = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ListenableBuilder(
      listenable: widget.log,
      builder: (context, _) {
        final history = widget.log.history;
        final days = history.where((day) {
          if (_selected != null) return day.date == _selected;
          return _year == null || day.date.year == _year;
        }).toList();
        return ListView.separated(
          key: const PageStorageKey('history-by-date'),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          itemCount: 1 + (days.isEmpty ? 1 : days.length),
          separatorBuilder: (context, index) => const SizedBox(height: 18),
          itemBuilder: (context, index) {
            if (index == 0) {
              return TrainingHeatmap(
                history: history,
                today: widget.today,
                year: _year,
                selected: _selected,
                onYearChanged: (year) => setState(() {
                  _year = year;
                  _selected = null;
                }),
                onSelected: (date) => setState(() {
                  _selected = date == _selected ? null : date;
                }),
              );
            }
            if (days.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  _selected != null
                      ? '这一天没有训练记录'
                      : _year != null
                          ? '这一年没有训练记录'
                          : '还没有训练记录\n在动作详情里记录第一组。',
                  style: const TextStyle(color: muted),
                  textAlign: TextAlign.center,
                ),
              );
            }
            return _HistoryDay(
              day: days[index - 1],
              log: widget.log,
              showDate: _selected == null,
            );
          },
        );
      },
    );
  }
}

typedef _DayExerciseGroup = ({
  Exercise exercise,
  List<HistoryEntry> entries,
  List<TrainingSet> sets,
});

_DayExerciseGroup _buildGroup(Exercise exercise, List<HistoryEntry> raw) {
  final entries = raw.toList()
    ..sort((a, b) {
      final aTime = a.session?.startedAt ?? a.sets.first.recordedAt;
      final bTime = b.session?.startedAt ?? b.sets.first.recordedAt;
      final byTime = aTime.compareTo(bTime);
      if (byTime != 0) return byTime;
      return (a.session?.id ?? 0).compareTo(b.session?.id ?? 0);
    });
  return (
    exercise: exercise,
    entries: entries,
    sets: [for (final entry in entries) ...entry.sets],
  );
}

List<_DayExerciseGroup> _mergeDayExercises(List<HistoryEntry> entries) {
  final grouped = <String, List<HistoryEntry>>{};
  for (final entry in entries) {
    grouped.putIfAbsent(entry.exercise.id, () => []).add(entry);
  }
  return [
    for (final raw in grouped.values) _buildGroup(raw.first.exercise, raw),
  ];
}

({int amount, int left, int right}) _sumSets(List<TrainingSet> sets) {
  var amount = 0;
  var left = 0;
  var right = 0;
  for (final set in sets) {
    final values = set.values;
    left += values.left ?? 0;
    right += values.right ?? 0;
    amount += values.total ?? (values.left ?? 0) + (values.right ?? 0);
  }
  return (amount: amount, left: left, right: right);
}

class _HistoryDay extends StatelessWidget {
  const _HistoryDay({
    required this.day,
    required this.log,
    required this.showDate,
  });

  final DayHistory day;
  final TrainingLog log;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final groups = _mergeDayExercises(day.exercises);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showDate)
          Text(
            '${dayLabel(day.date)} · ${day.groups} 组',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        for (final group in groups)
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: SurfaceCard(
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (context) => _DayExercisePage(
                    exercise: group.exercise,
                    date: day.date,
                    log: log,
                  ),
                ),
              ),
              child: Row(
                children: [
                  FamilyIcon(group.exercise.family),
                  const SizedBox(width: 12),
                  Expanded(child: _groupSummary(context, group)),
                  const Icon(Icons.chevron_right_rounded, color: muted),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _groupSummary(BuildContext context, _DayExerciseGroup group) {
    final exercise = group.exercise;
    if (group.entries.length == 1) {
      final item = group.entries.single;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            item.session == null
                ? '${exercise.kind} · ${item.sets.length} 组'
                : '跟练 · ${item.sets.length} / ${item.session!.settings.groups} 组',
            style: const TextStyle(color: muted),
          ),
          if (item.session case final session?)
            Text(
              '${_goal(session, exercise)} · 实际 ${_actual(item.sets, exercise)}',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: muted),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      );
    }

    final guidedCount =
        group.entries.where((entry) => entry.session != null).length;
    final manualSets = group.entries
        .where((entry) => entry.session == null)
        .fold(0, (sum, entry) => sum + entry.sets.length);
    final totals = _sumSets(group.sets);
    final unit = exercise.measure.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exercise.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(
          manualSets == 0
              ? '跟练 $guidedCount 次 · 共 ${group.sets.length} 组'
              : '共 ${group.sets.length} 组 · 跟练 $guidedCount 次 · 手动 $manualSets 组',
          style: const TextStyle(color: muted),
        ),
        Text(
          exercise.perSide
              ? '合计 ${totals.amount} $unit · 左 ${totals.left} $unit · 右 ${totals.right} $unit'
              : '合计 ${totals.amount} $unit · 实际 ${_actual(group.sets, exercise)}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: muted),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _DayExercisePage extends StatelessWidget {
  const _DayExercisePage({
    required this.exercise,
    required this.date,
    required this.log,
  });

  final Exercise exercise;
  final DateTime date;
  final TrainingLog log;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          final day = log.history.where((d) => d.date == date).firstOrNull;
          final raw = [
            if (day != null)
              for (final entry in day.exercises)
                if (entry.exercise.id == exercise.id) entry,
          ];
          final group = raw.isEmpty ? null : _buildGroup(exercise, raw);
          final entries = group?.entries ?? const <HistoryEntry>[];
          final allSets = group?.sets ?? const <TrainingSet>[];
          final single = entries.length == 1 ? entries.single : null;
          final title = single != null
              ? (single.session == null ? '单组记录' : '跟练记录')
              : '当日记录';
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: ScreenWidth(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                children: [
                  Text(dayLabel(date), style: const TextStyle(color: muted)),
                  const SizedBox(height: 5),
                  Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  if (single != null) ...[
                    if (single.session case final run?) ...[
                      const SizedBox(height: 13),
                      SurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_goal(run, exercise)} · ${run.settings.groups} 组',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              exercise.measure == Measure.seconds
                                  ? '保持计时 · 组间休息 ${run.settings.restSeconds} 秒'
                                  : '${run.settings.speed.toStringAsFixed(1)}× 节奏 · 组间休息 ${run.settings.restSeconds} 秒',
                              style: const TextStyle(color: muted),
                            ),
                            if (single.sets.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text('实际 ${_actual(single.sets, exercise)}'),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ] else if (entries.length > 1) ...[
                    const SizedBox(height: 13),
                    _mergedSummaryCard(context, entries, allSets),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => openExercise(context, exercise, log),
                      icon: const Icon(Icons.arrow_outward_rounded, size: 18),
                      label: const Text('查看动作'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (entries.isEmpty)
                    const SurfaceCard(child: Text('当天没有这个动作的记录。'))
                  else if (single != null)
                    for (final (index, set) in single.sets.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: _SetRow(
                          index: set.groupNumber ?? index + 1,
                          set: set,
                          measure: exercise.measure,
                          onEdit: () => showRecordEditor(context, exercise, log,
                              set: set),
                        ),
                      )
                  else
                    ..._buildEntrySections(context, entries),
                ],
              ),
            ),
          );
        },
      );

  Widget _mergedSummaryCard(
    BuildContext context,
    List<HistoryEntry> entries,
    List<TrainingSet> allSets,
  ) {
    final guidedCount = entries.where((entry) => entry.session != null).length;
    final manualSets = entries
        .where((entry) => entry.session == null)
        .fold(0, (sum, entry) => sum + entry.sets.length);
    final totals = _sumSets(allSets);
    final unit = exercise.measure.label;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '共 ${allSets.length} 组 · 合计 ${totals.amount} $unit',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (exercise.perSide) ...[
            const SizedBox(height: 4),
            Text(
              '左 ${totals.left} $unit · 右 ${totals.right} $unit',
              style: const TextStyle(color: muted),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            manualSets == 0
                ? '跟练 $guidedCount 次'
                : '跟练 $guidedCount 次 · 手动 $manualSets 组',
            style: const TextStyle(color: muted),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildEntrySections(
    BuildContext context,
    List<HistoryEntry> entries,
  ) {
    final widgets = <Widget>[];
    var guidedIndex = 0;
    for (final entry in entries) {
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: 8));
      }
      if (entry.session case final run?) {
        guidedIndex++;
        final time = TimeOfDay.fromDateTime(run.startedAt).format(context);
        final pace = exercise.measure == Measure.seconds
            ? '保持计时'
            : '${run.settings.speed.toStringAsFixed(1)}× 节奏';
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '第 $guidedIndex 次跟练 · $time',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${_goal(run, exercise)} · ${entry.sets.length} / ${run.settings.groups} 组 · $pace · 休 ${run.settings.restSeconds} 秒',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: muted),
                ),
              ],
            ),
          ),
        );
        for (final (index, set) in entry.sets.indexed) {
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _SetRow(
                index: set.groupNumber ?? index + 1,
                set: set,
                measure: exercise.measure,
                onEdit: () =>
                    showRecordEditor(context, exercise, log, set: set),
              ),
            ),
          );
        }
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '手动记录 · ${entry.sets.length} 组',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        );
        for (final (index, set) in entry.sets.indexed) {
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _SetRow(
                index: index + 1,
                set: set,
                measure: exercise.measure,
                onEdit: () =>
                    showRecordEditor(context, exercise, log, set: set),
              ),
            ),
          );
        }
      }
    }
    return widgets;
  }
}

String _goal(GuideSession session, Exercise exercise) {
  final scope = exercise.perSide ? '每侧' : '每组';
  return '目标$scope ${session.settings.target} ${exercise.measure.label}';
}

String _actual(List<TrainingSet> sets, Exercise exercise) => exercise.perSide
    ? sets.map((set) => set.values.format(exercise.measure)).join('／')
    : "${sets.map((set) => set.values.total).join('／')} ${exercise.measure.label}";

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.index,
    required this.set,
    required this.measure,
    required this.onEdit,
  });

  final int index;
  final TrainingSet set;
  final Measure measure;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(set.recordedAt).format(context);
    final label = '第 $index 组';
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 7, 5, 7),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$label · $time', style: const TextStyle(color: muted)),
                Text(
                  set.values.format(measure),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '编辑$label',
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined,
                size: 20, color: pine, semanticLabel: '编辑$label'),
          ),
        ],
      ),
    );
  }
}
