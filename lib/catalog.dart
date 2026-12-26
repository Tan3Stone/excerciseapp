import 'l10n.dart';

part 'catalog_content.dart';

enum ExerciseFamily {
  push('push', '俯卧撑', '胸部与手臂', 5),
  squat('squat', '深蹲', '大腿与臀部', 6),
  pull('pull', '引体向上', '背部与手臂', 7),
  leg('leg', '举腿', '腹部与髋部', 8),
  bridge('bridge', '桥', '脊柱与后链', 9),
  handstand('handstand', '倒立撑', '肩部与手臂', 10);

  const ExerciseFamily(this.code, this.title, this.focus, this.chapter);

  final String code;
  final String title;
  final String focus;
  final int chapter;

  String get source => '第一卷 · 第 $chapter 章';

  String localizedSource(L l) => l.sourceChapter(chapter);
  String localizedTitle(L l) => l.text(title);
  String localizedFocus(L l) => l.text(focus);
}

enum Measure {
  reps('次'),
  seconds('秒'),
  steps('步');

  const Measure(this.label);

  final String label;

  String localizedLabel(L l) => l.unit(this);
}

class Exercise {
  const Exercise.step(
    this.family,
    int this.step,
    this.name,
    this.equipment,
    this.cue, {
    this.measure = Measure.reps,
    this.perSide = false,
  })  : _variantId = null,
        alsoIn = null;

  const Exercise.variant(
    String this._variantId,
    this.family,
    this.name,
    this.equipment,
    this.cue, {
    this.measure = Measure.reps,
    this.perSide = false,
    this.alsoIn,
  }) : step = null;

  final ExerciseFamily family;
  final String name;
  final String equipment;
  final String cue;
  final Measure measure;
  final bool perSide;
  final int? step;
  final String? _variantId;
  final ExerciseFamily? alsoIn;

  String get id =>
      _variantId ?? '${family.code}-${step.toString().padLeft(2, '0')}';

  String get kind => step == null ? '章末变式' : '第 $step 式';

  String get source {
    final other = alsoIn;
    final chapters = other == null
        ? '${family.chapter}'
        : '${family.chapter}、${other.chapter}';
    return '第一卷 · 第 $chapters 章';
  }

  String localizedSource(L l) {
    final other = alsoIn;
    final chapters = other == null
        ? '${family.chapter}'
        : '${family.chapter}、${other.chapter}';
    return l.sourceChapters(chapters);
  }

  String localizedKind(L l) =>
      step == null ? l.variationKind : l.stepKind(step!);

  String localizedName(L l) => l.text(name);
  String localizedEquipment(L l) => l.text(equipment);
  String localizedCue(L l) => l.text(cue);
}

class VariantEntry {
  const VariantEntry.exercise(Exercise this.exercise) : destination = null;

  const VariantEntry.chapter(ExerciseFamily this.destination) : exercise = null;

  final Exercise? exercise;
  final ExerciseFamily? destination;

  String get title => exercise?.name ?? destination!.title;
}

class ExerciseCatalog {
  static final Map<String, Exercise> _byId = Map.unmodifiable({
    for (final family in ExerciseFamily.values) ...{
      for (final exercise in steps(family)) exercise.id: exercise,
      for (final entry in variants(family))
        if (entry.exercise case final exercise?) exercise.id: exercise,
    },
  });

  static const _steps = {
    ExerciseFamily.push: _pushSteps,
    ExerciseFamily.squat: _squatSteps,
    ExerciseFamily.pull: _pullSteps,
    ExerciseFamily.leg: _legSteps,
    ExerciseFamily.bridge: _bridgeSteps,
    ExerciseFamily.handstand: _handstandSteps,
  };

  static const _variants = {
    ExerciseFamily.push: _pushVariants,
    ExerciseFamily.squat: _squatVariants,
    ExerciseFamily.pull: _pullVariants,
    ExerciseFamily.leg: _legVariants,
    ExerciseFamily.bridge: _bridgeVariants,
    ExerciseFamily.handstand: _handstandVariants,
  };

  static List<Exercise> steps(ExerciseFamily family) => _steps[family]!;

  static List<VariantEntry> variants(ExerciseFamily family) =>
      _variants[family]!;

  static Iterable<Exercise> get all => _byId.values;

  static Exercise? find(String id) => _byId[id];

  static List<Exercise> search(String input, {L? l}) {
    final query = input.trim().toLowerCase();
    if (query.isEmpty) return const [];
    return all
        .where((exercise) => [exercise.name, if (l != null) l.text(exercise.name)]
            .any((name) => name.toLowerCase().contains(query)))
        .toList();
  }
}
