import 'package:flutter/material.dart';

import 'catalog.dart';
import 'exercise_page.dart';
import 'exercise_stats.dart';
import 'l10n.dart';
import 'record_editor.dart';
import 'theme.dart';
import 'training_heatmap.dart';
import 'training_log.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.log, required this.today});

  final TrainingLog log;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return ScreenWidth(
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(tabs: [Tab(text: l.tabByDate), Tab(text: l.tabByExercise)]),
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
}

class _ByExercise extends StatelessWidget {
  const _ByExercise({required this.log});
  final TrainingLog log;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          final l = L.of(context);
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
                    Text(l.practicedCount(trained.length, all.length),
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      l.statsNote,
                      style: const TextStyle(color: muted, fontSize: 13),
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
                          Text(exercise.localizedName(l),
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
        final l = L.of(context);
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
                      ? l.noRecordsDay
                      : _year != null
                          ? l.noRecordsYear
                          : l.noRecordsYet,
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
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showDate)
          Text(
            l.dayGroups(l.dayLabel(day.date), day.groups),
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
                          item.exercise.localizedName(l),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          item.session == null
                              ? '${item.exercise.localizedKind(l)} · ${l.groups(item.sets.length)}'
                              : l.guidedGroups(
                                  item.sets.length,
                                  item.session!.settings.groups,
                                ),
                          style: const TextStyle(color: muted),
                        ),
                        if (item.session case final session?)
                          Text(
                            l.actualPrefix(
                              '${l.goal(session, item.exercise)} · ${l.actual(item.sets, item.exercise)}',
                            ),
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
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
        appBar: AppBar(
            title: Text(session == null ? l.singleSetRecord : l.guidedRecord)),
        body: ScreenWidth(
          child: ListenableBuilder(
            listenable: log,
            builder: (context, _) {
              final sets = log.setsForEntry(exercise, date, session?.id);
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                children: [
                  Text(l.dayLabel(date), style: const TextStyle(color: muted)),
                  const SizedBox(height: 5),
                  Text(
                    exercise.localizedName(l),
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  if (session case final run?) ...[
                    const SizedBox(height: 13),
                    SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.goalAndGroups(
                                l.goal(run, exercise), run.settings.groups),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            exercise.measure == Measure.seconds
                                ? l.holdRest(
                                    l.seconds(run.settings.restSeconds))
                                : l.paceRest(
                                    run.settings.speed.toStringAsFixed(1),
                                    l.seconds(run.settings.restSeconds)),
                            style: const TextStyle(color: muted),
                          ),
                          if (sets.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(l.actualPrefix(l.actual(sets, exercise))),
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
                      label: Text(l.viewExercise),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (sets.isEmpty)
                    SurfaceCard(child: Text(l.noRecordThatDay)),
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
}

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
    final l = L.of(context);
    final time = TimeOfDay.fromDateTime(set.recordedAt).format(context);
    final label = l.setLabel(index);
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
                  set.values.format(measure, l),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l.editSet(label),
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined,
                size: 20, color: pine, semanticLabel: l.editSet(label)),
          ),
        ],
      ),
    );
  }
}
