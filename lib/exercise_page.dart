import 'package:flutter/material.dart';

import 'catalog.dart';
import 'exercise_stats.dart';
import 'guide_art.dart';
import 'l10n.dart';
import 'guided_page.dart';
import 'movement_guide.dart';
import 'record_editor.dart';
import 'theme.dart';
import 'training_log.dart';

void openExercise(BuildContext context, Exercise exercise, TrainingLog log) {
  Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) => _ExercisePage(exercise: exercise, log: log),
    ),
  );
}

class _ExercisePage extends StatelessWidget {
  const _ExercisePage({required this.exercise, required this.log});

  final Exercise exercise;
  final TrainingLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = L.of(context);
    final guide = guideFor(exercise);
    final captions = (guide?.poses ?? GuidePoseView.variantCaptionsFor(exercise))
        .map(l.text)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(exercise.family.localizedTitle(l))),
      body: ScreenWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          children: [
            Text(
              '${exercise.localizedSource(l)} · ${exercise.localizedKind(l)}',
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 5),
            Text(exercise.localizedName(l), style: theme.textTheme.headlineLarge),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: log,
              builder: (context, _) => ExerciseTotals(
                exercise: exercise,
                stats: log.statsFor(exercise),
              ),
            ),
            const SizedBox(height: 16),
            if (captions.isNotEmpty) ...[
              _PosePreview(exercise: exercise, captions: captions),
              const SizedBox(height: 19),
            ],
            if (guide != null) ...[
              _GuideRhythm(exercise: exercise, guide: guide),
              const SizedBox(height: 19),
            ],
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailLine(
                    icon: Icons.place_outlined,
                    label: l.equipment,
                    value: exercise.localizedEquipment(l),
                  ),
                  const SizedBox(height: 12),
                  _DetailLine(
                    icon: Icons.straighten_rounded,
                    label: l.logging,
                    value: exercise.perSide
                        ? l.recordPerSide(exercise.measure.localizedLabel(l))
                        : l.recordPerSet(exercise.measure.localizedLabel(l)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(l.keyPoints, style: theme.textTheme.titleLarge),
            const SizedBox(height: 7),
            Text(exercise.localizedCue(l), style: theme.textTheme.bodyLarge),
            const SizedBox(height: 22),
            ListenableBuilder(
              listenable: log,
              builder: (context, _) => _ExerciseRecent(
                exercise: exercise,
                sets: log.latestSetsFor(exercise),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Material(
        color: card,
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Row(
                children: [
                  if (guide != null) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            showRecordEditor(context, exercise, log),
                        style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 52)),
                        child: Text(l.manualRecord, textAlign: TextAlign.center),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: guide == null
                          ? () => showRecordEditor(context, exercise, log)
                          : () => openGuidedWorkout(context, exercise, log),
                      icon: Icon(guide == null
                          ? Icons.add_rounded
                          : Icons.play_arrow_rounded),
                      label: Text(guide == null ? l.recordOneSet : l.startGuided),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, color: pine, size: 19),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: '$label  ',
                style: const TextStyle(fontWeight: FontWeight.w700),
                children: [
                  TextSpan(
                    text: value,
                    style: const TextStyle(
                      color: muted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

class _PosePreview extends StatelessWidget {
  const _PosePreview({required this.exercise, required this.captions});

  final Exercise exercise;
  final List<String> captions;

  GuidePoseView _pose(int index) => GuidePoseView(
        exercise: exercise,
        pose: index,
        fromPose:
            exercise.step == null && exercise.id != 'bar-pull' && index > 0
                ? index - 1
                : null,
      );

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l.poseBreakdown, style: type.titleLarge),
            Text.rich(
              TextSpan(
                children: [
                  const WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child:
                        Icon(Icons.circle, size: 8, color: Color(0xFFB2473C)),
                  ),
                  TextSpan(text: '  ${l.redHighlight}'),
                ],
              ),
              style: type.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, box) {
            final columns = box.maxWidth >= 275 && captions.length > 1 ? 2 : 1;
            final width = (box.maxWidth - (columns - 1) * 8) / columns;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (index, caption) in captions.indexed)
                  SizedBox(
                    width: width,
                    child: SurfaceCard(
                      padding: EdgeInsets.zero,
                      onTap: () => _zoom(context, index, caption),
                      child: Column(
                        children: [
                          _pose(index),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 9),
                            child: Text(caption,
                                style: type.bodyMedium,
                                textAlign: TextAlign.center),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  void _zoom(BuildContext context, int index, String caption) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: InteractiveViewer(
                  maxScale: 4,
                  child: _pose(index),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 5, 6, 5),
                child: Row(
                  children: [
                    Expanded(child: Text(caption)),
                    IconButton(
                      tooltip: L.of(context).closeDiagram,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideRhythm extends StatelessWidget {
  const _GuideRhythm({required this.exercise, required this.guide});

  final Exercise exercise;
  final MovementGuide guide;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final l = L.of(context);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.measure == Measure.seconds
                ? l.holdAndExit
                : l.standardRhythm(guide.cycleSeconds),
            style: type.titleMedium,
          ),
          for (final phase in guide.phases)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: Text(l.text(phase.title), style: type.bodyMedium)),
                  Text(
                    phase.seconds == 0
                        ? l.text(phase.breath.label)
                        : l.phaseSeconds(
                            l.text(phase.breath.label), phase.seconds),
                    style: type.bodyMedium?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ExerciseRecent extends StatelessWidget {
  const _ExerciseRecent({required this.exercise, required this.sets});

  final Exercise exercise;
  final List<TrainingSet> sets;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.recentTraining, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 9),
          if (sets.isEmpty)
            Text(l.noRecords, style: const TextStyle(color: muted))
          else
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.dayLabel(sets.first.day),
                    style: const TextStyle(color: muted),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final set in sets)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: mist,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                            child:
                                Text(set.values.format(exercise.measure, l)),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      );
  }
}
