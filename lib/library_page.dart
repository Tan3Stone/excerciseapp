import 'package:flutter/material.dart';

import 'catalog.dart';
import 'exercise_page.dart';
import 'exercise_stats.dart';
import 'l10n.dart';
import 'theme.dart';
import 'training_log.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.log, required this.today});

  final TrainingLog log;
  final DateTime today;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _search = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final searching = _search.text.trim().isNotEmpty;
    final results = ExerciseCatalog.search(_search.text, l: l);

    return ScreenWidth(
      child: ListView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          ListenableBuilder(
            listenable: widget.log,
            builder: (context, _) => searching || widget.log.history.isNotEmpty
                ? const SizedBox.shrink()
                : const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: _LibraryCover(),
                  ),
          ),
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            maxLines: 1,
            onChanged: (_) {
              if (_scroll.hasClients) _scroll.jumpTo(0);
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: l.searchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l.clearSearch,
                      onPressed: _clearSearch,
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 22),
          if (searching) ...[
            Text(
              l.resultsCount(results.length),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (results.isEmpty)
              SurfaceCard(child: Text(l.noResults)),
            for (final exercise in results) ...[
              _ExerciseRow(
                exercise: exercise,
                log: widget.log,
                title: exercise.localizedName(l),
                subtitle:
                    '${exercise.family.localizedTitle(l)} · ${exercise.localizedKind(l)}',
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  openExercise(context, exercise, widget.log);
                },
              ),
              const SizedBox(height: 8),
            ],
          ] else ...[
            ListenableBuilder(
              listenable: widget.log,
              builder: (context, _) {
                final latest = widget.log.latest;
                if (latest == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: _RecentTraining(latest: latest, log: widget.log),
                );
              },
            ),
            Text(l.categories, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: widget.log,
              builder: (context, _) => _FamilyGrid(
                log: widget.log,
                trained: widget.log.trainedFamiliesOn(widget.today),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LibraryCover extends StatelessWidget {
  const _LibraryCover();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = L.of(context);
    final entries = ExerciseCatalog.all;
    final mainCount = entries.where((exercise) => exercise.step != null).length;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: ColoredBox(
        color: pine,
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: _CoverLines())),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 19, 20, 19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.bookTitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFCEDDD1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    l.coverTitle,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 38,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 20,
                    runSpacing: 6,
                    children: [
                      _CoverStat(value: mainCount, label: l.mainExercises),
                      _CoverStat(
                        value: entries.length - mainCount,
                        label: l.variations,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverLines extends CustomPainter {
  const _CoverLines();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF456B57)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;
    final center = Offset(size.width + 18, size.height * .30);
    for (var radius = 40.0; radius <= 154.0; radius += 19) {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_CoverLines oldDelegate) => false;
}

class _CoverStat extends StatelessWidget {
  const _CoverStat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$value',
              style: const TextStyle(
                color: lime,
                fontSize: 23,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextSpan(text: '  $label'),
          ],
        ),
        style: const TextStyle(color: Colors.white, fontSize: 12),
      );
}

class _RecentTraining extends StatelessWidget {
  const _RecentTraining({required this.latest, required this.log});

  final ExerciseHistory latest;
  final TrainingLog log;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final exercise = latest.exercise;
    final last = latest.sets.last;
    final theme = Theme.of(context);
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
                Text(l.lastTraining, style: const TextStyle(color: muted)),
                Text(
                  '${exercise.localizedName(l)} · ${exercise.localizedKind(l)}',
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  l.recentSummary(latest.sets.length,
                      last.values.format(exercise.measure, l)),
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_rounded, color: pine),
        ],
      ),
    );
  }
}

class _FamilyGrid extends StatelessWidget {
  const _FamilyGrid({required this.log, required this.trained});

  final TrainingLog log;
  final Set<ExerciseFamily> trained;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          const gap = 10.0;
          final twoColumns = constraints.maxWidth >= 300 &&
              MediaQuery.textScalerOf(context).scale(16) < 25;
          final width = twoColumns
              ? (constraints.maxWidth - gap) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final family in ExerciseFamily.values)
                SizedBox(
                  width: width,
                  child: _FamilyCard(
                    family: family,
                    trained: trained.contains(family),
                    onTap: () => _openFamily(context, family, log),
                  ),
                ),
            ],
          );
        },
      );
}

class _FamilyCard extends StatelessWidget {
  const _FamilyCard({
    required this.family,
    required this.trained,
    required this.onTap,
  });

  final ExerciseFamily family;
  final bool trained;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return SurfaceCard(
        highlighted: trained,
        padding: const EdgeInsets.all(13),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FamilyIcon(family, highlighted: trained),
                if (trained) ...[
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l.trainedToday,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: lime,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.check_circle_rounded, color: lime, size: 17),
                ] else
                  const Icon(Icons.chevron_right_rounded,
                      color: muted, size: 19),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              family.localizedTitle(l),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: trained ? Colors.white : ink,
                  ),
            ),
            Text(
              family.localizedFocus(l),
              style: TextStyle(
                fontSize: 12,
                color: trained ? const Color(0xFFCEDDD1) : muted,
              ),
            ),
          ],
        ),
      );
  }
}

void _openFamily(
  BuildContext context,
  ExerciseFamily family,
  TrainingLog log,
) {
  Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) => _FamilyPage(family: family, log: log),
    ),
  );
}

class _FamilyPage extends StatelessWidget {
  const _FamilyPage({required this.family, required this.log});

  final ExerciseFamily family;
  final TrainingLog log;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final variants = ExerciseCatalog.variants(family);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(family.localizedTitle(l)),
          bottom: TabBar(
            tabs: [
              Tab(text: l.tenSteps),
              Tab(text: l.variationsTab(variants.length)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _FamilyList(
              source: family.localizedSource(l),
              children: [
                for (final exercise in ExerciseCatalog.steps(family))
                  _ExerciseRow(
                    exercise: exercise,
                    log: log,
                    title: exercise.localizedName(l),
                    step: exercise.step,
                    onTap: () => openExercise(context, exercise, log),
                  ),
              ],
            ),
            _FamilyList(
              source: family.localizedSource(l),
              children: [
                for (final entry in variants)
                  _ExerciseRow(
                    exercise: entry.exercise,
                    log: log,
                    title: l.text(entry.title),
                    subtitle: entry.destination == null
                        ? null
                        : l.seeChapter(entry.destination!.chapter),
                    onTap: () {
                      if (entry.exercise case final exercise?) {
                        openExercise(context, exercise, log);
                      } else {
                        _openFamily(context, entry.destination!, log);
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyList extends StatelessWidget {
  const _FamilyList({required this.source, required this.children});

  final String source;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ScreenWidth(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          itemCount: children.length + 1,
          itemBuilder: (context, index) => index == 0
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Text(source, style: const TextStyle(color: muted)),
                )
              : children[index - 1],
          separatorBuilder: (context, index) => const SizedBox(height: 8),
        ),
      );
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({
    required this.exercise,
    required this.log,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.step,
  });

  final Exercise? exercise;
  final TrainingLog log;
  final String title;
  final VoidCallback onTap;
  final String? subtitle;
  final int? step;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            if (step case final number?) ...[
              Container(
                constraints: const BoxConstraints(minWidth: 36),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: mist,
                  borderRadius: BorderRadius.circular(9),
                ),
                padding: const EdgeInsets.all(7),
                child: Text(
                  number.toString().padLeft(2, '0'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: pine,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  if (subtitle case final caption?)
                    Text(caption, style: const TextStyle(color: muted)),
                  if (exercise case final item?)
                    ListenableBuilder(
                      listenable: log,
                      builder: (context, _) => ExerciseSummary(
                        exercise: item,
                        stats: log.statsFor(item),
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: muted),
          ],
        ),
      );
}
