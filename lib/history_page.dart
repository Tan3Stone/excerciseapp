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
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showDate)
            Text(
              '${dayLabel(day.date)} · ${day.groups} 组',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          for (final item in day.exercises)
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: SurfaceCard(
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (context) => _DayExercisePage(
                      exercise: item.exercise,
                      date: day.date,
                      log: log,
                      session: item.session,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    FamilyIcon(item.exercise.family),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.exercise.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            item.session == null
                                ? '${item.exercise.kind} · ${item.sets.length} 组'
                                : '跟练 · ${item.sets.length} / ${item.session!.settings.groups} 组',
                            style: const TextStyle(color: muted),
                          ),
                          if (item.session case final session?)
                            Text(
                              '${_goal(session, item.exercise)} · 实际 ${_actual(item.sets, item.exercise)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: muted),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: muted),
                  ],
                ),
              ),
            ),
        ],
      );
}

class _DayExercisePage extends StatelessWidget {
  const _DayExercisePage({
    required this.exercise,
    required this.date,
    required this.log,
    this.session,
  });

  final Exercise exercise;
  final DateTime date;
  final TrainingLog log;
  final GuideSession? session;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(session == null ? '单组记录' : '跟练记录')),
        body: ScreenWidth(
          child: ListenableBuilder(
            listenable: log,
            builder: (context, _) {
              final sets = log.setsForEntry(exercise, date, session?.id);
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                children: [
                  Text(dayLabel(date), style: const TextStyle(color: muted)),
                  const SizedBox(height: 5),
                  Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  if (session case final run?) ...[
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
                          if (sets.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text('实际 ${_actual(sets, exercise)}'),
                          ],
                        ],
                      ),
                    ),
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
                  if (sets.isEmpty)
                    const SurfaceCard(child: Text('当天没有这个动作的记录。')),
                  for (final (index, set) in sets.indexed)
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
                ],
              );
            },
          ),
        ),
      );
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
