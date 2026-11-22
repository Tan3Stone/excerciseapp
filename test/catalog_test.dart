import 'package:flutter_test/flutter_test.dart';
import 'package:liuya_training/catalog.dart';

void main() {
  test('book chapters have ordered progressions and retain all variant links',
      () {
    const chapters = ExerciseFamily.values;
    final steps = chapters.expand(ExerciseCatalog.steps).toList();
    final links = chapters.expand(ExerciseCatalog.variants).toList();

    expect(steps.length, 60);
    expect(steps.map((exercise) => exercise.id).toSet().length, 60);
    for (final chapter in chapters) {
      expect(
        ExerciseCatalog.steps(chapter).map((exercise) => exercise.step),
        List.generate(10, (index) => index + 1),
      );
    }
    expect(
      chapters.map((chapter) => ExerciseCatalog.variants(chapter).length),
      [14, 8, 4, 10, 7, 5],
    );
    expect(links.length, 48);
    expect(
      links.where((entry) => entry.destination != null).single.destination,
      ExerciseFamily.handstand,
    );
    expect(
      links.where((entry) => entry.exercise?.id == 'dip').length,
      2,
    );
    expect(ExerciseCatalog.all.length, 106);
    expect(ExerciseCatalog.search(' 屈臂撑 ').single.id, 'dip');
    expect(ExerciseCatalog.search('未知动作'), isEmpty);
    expect(
      steps
          .where((exercise) => exercise.measure == Measure.seconds)
          .map((exercise) => exercise.id),
      ['handstand-01', 'handstand-02', 'handstand-03'],
    );
  });
}
