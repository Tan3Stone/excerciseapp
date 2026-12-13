import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:liuya_training/catalog.dart';
import 'package:liuya_training/training_log.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('saves repetitions, holds and sides in SQLite across reopens', () async {
    final directory = await Directory.systemTemp.createTemp('liuya_training_');
    final database = path.join(directory.path, 'training.sqlite');
    Future<TrainingLog> open() => TrainingLog.open(
          factory: databaseFactoryFfiNoIsolate,
          databasePath: database,
        );
    var log = await open();
    addTearDown(() async {
      await log.close();
      await directory.delete(recursive: true);
    });

    final push = ExerciseCatalog.find('push-01')!;
    final hold = ExerciseCatalog.find('handstand-01')!;
    final oneLeg = ExerciseCatalog.find('squat-10')!;

    await Future.wait([
      log.add(push, const SetValues.single(15)),
      log.add(push, const SetValues.single(12)),
    ]);
    await log.add(hold, const SetValues.single(30));
    await log.add(oneLeg, const SetValues.sides(left: 5, right: 6));
    await log.add(oneLeg, const SetValues.sides(right: 7));
    await expectLater(
      log.add(oneLeg, const SetValues.sides()),
      throwsArgumentError,
    );
    await expectLater(
      log.add(push, const SetValues.single(0)),
      throwsArgumentError,
    );

    await log.close();
    log = await open();
    expect(log.history.single.exercises.length, 3);
    expect(log.history.single.groups, 5);
    expect(log.trainedFamiliesOn(log.history.single.date), {
      ExerciseFamily.push,
      ExerciseFamily.squat,
      ExerciseFamily.handstand,
    });
    expect(log.latestSetsFor(push).map((set) => set.values.total), [15, 12]);
    expect(log.latestSetsFor(hold).single.values.format(hold.measure), '30 秒');
    expect(log.latest?.exercise.id, oneLeg.id);
    final legs = log.statsFor(oneLeg);
    expect((legs.sessions, legs.groups, legs.amount, legs.left, legs.right),
        (1, 2, 18, 5, 13));
    expect(log.statsFor(hold).amount, 30);
    expect(log.statsFor(push).amount, 27);
    expect(
      log.latest!.sets.map((set) => set.values.format(oneLeg.measure)),
      ['左 5 次 · 右 6 次', '右 7 次'],
    );

    final firstPush = log.latestSetsFor(push).first;
    await log.edit(firstPush, const SetValues.single(16));
    expect(log.statsFor(push).amount, 28);
    await log.remove(log.latestSetsFor(oneLeg).last);
    expect(log.statsFor(oneLeg).amount, 11);
    await log.close();
    log = await open();
    final edited = log.latestSetsFor(push).first;
    expect(edited.id, firstPush.id);
    expect(edited.recordedAt, firstPush.recordedAt);
    expect(edited.values.total, 16);
    expect(log.latestSetsFor(oneLeg).single.values.right, 6);
    expect(log.statsFor(oneLeg).right, 6);
    await log.remove(log.latestSetsFor(oneLeg).single);
    expect(log.statsFor(oneLeg).sessions, 0);
    expect(log.statsFor(oneLeg).amount, 0);
  });

  test('upgrades a 1.0 database and records each guided group once', () async {
    final directory = await Directory.systemTemp.createTemp('liuya_v1_');
    addTearDown(() => directory.delete(recursive: true));
    final file = path.join(directory.path, 'training.sqlite');
    final factory = databaseFactoryFfiNoIsolate;
    final legacy = await factory.openDatabase(file,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute('''
        CREATE TABLE training_sets (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          exercise_id TEXT NOT NULL,
          recorded_at INTEGER NOT NULL,
          total INTEGER CHECK (total > 0),
          left_value INTEGER CHECK (left_value > 0),
          right_value INTEGER CHECK (right_value > 0),
          CHECK (
            (total IS NOT NULL AND left_value IS NULL AND right_value IS NULL)
            OR
            (total IS NULL AND (left_value IS NOT NULL OR right_value IS NOT NULL))
          )
        )
      '''),
        ));
    final originalId = await legacy.insert('training_sets', {
      'exercise_id': 'push-05',
      'recorded_at': DateTime.now().millisecondsSinceEpoch,
      'total': 10,
    });
    await legacy.close();

    final exercise = ExerciseCatalog.find('push-05')!;
    var log = await TrainingLog.open(factory: factory, databasePath: file);
    addTearDown(() => log.close());
    final old = log.latest!.sets.single;
    expect(old.id, originalId);
    expect(old.sessionId, isNull);
    await log.edit(old, const SetValues.single(12));

    const settings =
        GuideSettings(groups: 3, target: 8, restSeconds: 60, speed: 0.8);
    final session = await log.startGuide(exercise, settings);
    Future<void> confirm(int index, int reps) => log.confirmGuideSet(
          sessionId: session,
          groupNumber: index,
          exercise: exercise,
          values: SetValues.single(reps),
        );
    await Future.wait([confirm(1, 6), confirm(1, 7)]);
    await confirm(2, 5);

    await log.close();
    log = await TrainingLog.open(factory: factory, databasePath: file);
    final entries = log.history.single.exercises;
    final manual = entries.singleWhere((entry) => entry.session == null);
    final guided = entries.singleWhere((entry) => entry.session != null);
    expect(manual.sets.single.values.total, 12);
    expect(guided.sets.map((set) => set.groupNumber), [1, 2]);
    expect(guided.sets.map((set) => set.values.total), [6, 5]);
    expect(guided.session!.settings.target, 8);
    expect(log.lastGuideSettings(exercise)?.speed, 0.8);
    final stats = log.statsFor(exercise);
    expect((stats.sessions, stats.groups, stats.amount), (2, 3, 23));
  });

  test('each saved guide counts once across midnight, manual sets by day',
      () async {
    final dir = await Directory.systemTemp.createTemp('liuyi_stats_');
    final file = path.join(dir.path, 'training.sqlite');
    final factory = databaseFactoryFfiNoIsolate;
    Future<TrainingLog> open() =>
        TrainingLog.open(factory: factory, databasePath: file);
    var log = await open();
    addTearDown(() async {
      await log.close();
      await dir.delete(recursive: true);
    });
    final push = ExerciseCatalog.find('push-05')!;
    const settings =
        GuideSettings(groups: 3, target: 12, restSeconds: 0, speed: 1);
    await log.startGuide(push, settings);
    expect(log.statsFor(push).sessions, 0);
    expect(log.history, isEmpty);
    final started = DateTime(2026, 1, 3, 23, 59);
    final nextDay = DateTime(2026, 1, 4, 0, 1);
    await log.close();
    final db = await factory.openDatabase(file);
    for (final at in [started, started, nextDay]) {
      await db.insert('training_sets', {
        'exercise_id': push.id,
        'recorded_at': at.millisecondsSinceEpoch,
        'total': 3,
      });
    }
    for (final amount in [5, 7]) {
      final id = await db.insert('guide_sessions', {
        'exercise_id': push.id,
        'started_at': started.millisecondsSinceEpoch,
        'planned_groups': 3,
        'target': 12,
        'rest_seconds': 0,
        'speed': 1,
      });
      for (final (index, at) in [started, nextDay].indexed) {
        await db.insert('training_sets', {
          'exercise_id': push.id,
          'session_id': id,
          'group_number': index + 1,
          'recorded_at': at.millisecondsSinceEpoch,
          'total': amount,
        });
      }
    }
    await db.close();
    log = await open();
    final stats = log.statsFor(push);
    expect((stats.sessions, stats.groups, stats.amount), (4, 7, 33));
    expect(log.history.first.exercises, hasLength(1));
    expect(log.history.last.exercises, hasLength(3));
    expect(log.history.map((day) => day.groups), [1, 6]);
    await log.remove(log.history.first.exercises.single.sets.single);
    expect(log.trainedFamiliesOn(DateTime(2026, 1, 4)), isEmpty);
    expect(log.trainedFamiliesOn(DateTime(2026, 1, 3)), {ExerciseFamily.push});
    expect(log.history.single.groups, 6);
  });

  test('shared variant marks both families but counts each saved set once',
      () async {
    final log = await TrainingLog.open(
      factory: databaseFactoryFfiNoIsolate,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(log.close);
    final dip = ExerciseCatalog.find('dip')!;
    await log.add(dip, const SetValues.single(8));
    final day = log.history.single.date;
    expect(
        log.trainedFamiliesOn(day), {ExerciseFamily.push, ExerciseFamily.pull});
    expect(log.history.single.groups, 1);
    await log.edit(log.latest!.sets.single, const SetValues.single(4));
    expect(log.history.single.groups, 1);
    await log.remove(log.latest!.sets.single);
    expect(log.trainedFamiliesOn(day), isEmpty);
    expect(log.history, isEmpty);
  });

  test('all 106 stable IDs track actual units without duplicating variants',
      () async {
    final log = await TrainingLog.open(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath);
    addTearDown(log.close);
    for (final (i, exercise) in ExerciseCatalog.all.indexed) {
      await log.add(
          exercise,
          exercise.perSide
              ? SetValues.sides(left: i + 1, right: 1)
              : SetValues.single(i + 2));
    }
    for (final (i, exercise) in ExerciseCatalog.all.indexed) {
      final stats = log.statsFor(exercise);
      expect((stats.sessions, stats.groups, stats.amount), (1, 1, i + 2),
          reason: exercise.id);
    }
    final dips = [
      for (final f in [ExerciseFamily.push, ExerciseFamily.pull])
        ExerciseCatalog.variants(f)
            .singleWhere((e) => e.exercise?.id == 'dip')
            .exercise!
    ];
    expect(log.statsFor(dips.first), same(log.statsFor(dips.last)));
  });
}
