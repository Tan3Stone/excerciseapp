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
    expect(log.latestSetsFor(push).map((set) => set.values.total), [15, 12]);
    expect(log.latestSetsFor(hold).single.values.format(hold.measure), '30 秒');
    expect(log.latest?.exercise.id, oneLeg.id);
    expect(
      log.latest!.sets.map((set) => set.values.format(oneLeg.measure)),
      ['左 5 次 · 右 6 次', '右 7 次'],
    );

    final firstPush = log.latestSetsFor(push).first;
    await log.edit(firstPush, const SetValues.single(16));
    await log.remove(log.latestSetsFor(oneLeg).last);
    await log.close();
    log = await open();
    final edited = log.latestSetsFor(push).first;
    expect(edited.id, firstPush.id);
    expect(edited.recordedAt, firstPush.recordedAt);
    expect(edited.values.total, 16);
    expect(log.latestSetsFor(oneLeg).single.values.right, 6);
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
  });
}
