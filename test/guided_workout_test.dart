import 'dart:io';
import 'dart:typed_data' show Endian;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liuya_training/catalog.dart';
import 'package:liuya_training/guide_art.dart';
import 'package:liuya_training/guided_controller.dart';
import 'package:liuya_training/guided_page.dart';
import 'package:liuya_training/movement_guide.dart';
import 'package:liuya_training/theme.dart';
import 'package:liuya_training/training_log.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _voiceChannel = MethodChannel('liuya/guide');

void main() {
  setUpAll(sqfliteFfiInit);

  test('every progression stage has a pose and playable Mandarin resource', () {
    final steps =
        ExerciseCatalog.all.where((exercise) => exercise.step != null);
    var poses = 0;
    final shortestPhaseByVoice = <GuideVoice, int>{};
    for (final exercise in steps) {
      final guide = guideFor(exercise)!;
      expect(guide.poses.length, GuidePoseView.poseCountFor(exercise),
          reason: exercise.id);
      poses += guide.poses.length;
      final static = exercise.measure == Measure.seconds;
      expect(
          guide.phases.every(
              (phase) => phase.pose >= 0 && phase.pose < guide.poses.length),
          isTrue);
      expect(
          guide.phases.every(
              (phase) => static ? phase.seconds == 0 : phase.seconds > 0),
          isTrue);
      if (!static) expect(guide.phases.last.pose, 0, reason: exercise.id);
      for (final phase in guide.phases.where((phase) => phase.seconds > 0)) {
        for (final voice in [phase.voice, phase.voice.forRep(1)]) {
          final previous = shortestPhaseByVoice[voice];
          if (previous == null || phase.seconds < previous) {
            shortestPhaseByVoice[voice] = phase.seconds;
          }
        }
      }
    }
    expect(poses, 131);
    expect(guideFor(ExerciseCatalog.find('dip')!), isNull);

    for (final coach in GuideCoach.values) {
      for (final voice in GuideVoice.values) {
        final bytes =
            File('android/app/src/main/res/raw/guide_${coach.clip(voice)}.wav')
                .readAsBytesSync();
        expect(String.fromCharCodes(bytes.take(4)), 'RIFF', reason: voice.name);
        expect(String.fromCharCodes(bytes.skip(8).take(4)), 'WAVE',
            reason: voice.name);
        expect(bytes.length, greaterThan(5000), reason: voice.name);
        final pcm = ByteData.sublistView(bytes);
        expect(pcm.getUint16(20, Endian.little), 1, reason: voice.name);
        expect(pcm.getUint16(22, Endian.little), 1, reason: voice.name);
        expect(pcm.getUint16(34, Endian.little), 16, reason: voice.name);
        final sampleRate = pcm.getUint32(24, Endian.little);
        expect(sampleRate, 24000, reason: voice.name);
        final durationMs = (bytes.length - 44) * 1000 / (sampleRate * 2);
        if (shortestPhaseByVoice[voice] case final seconds?) {
          // Allow one UI tick for Android to start a preloaded cue.
          expect(durationMs, lessThan(seconds * 1000 / 1.2 - 70),
              reason: voice.name);
        }
        final deadline = switch (voice) {
          GuideVoice.shortRest => 1000,
          GuideVoice.hold => 2000,
          GuideVoice.rest => 3000,
          GuideVoice.ready || GuideVoice.nextSet => 5000,
          _ => null,
        };
        if (deadline != null) {
          expect(durationMs, lessThan(deadline - 70), reason: voice.name);
        }
        final hasSound = Iterable<int>.generate((bytes.length - 44) ~/ 2).any(
            (sample) =>
                pcm.getInt16(44 + sample * 2, Endian.little).abs() > 500);
        expect(hasSound, isTrue, reason: voice.name);
      }
    }
  });

  test('every variant has captioned art', () {
    final variants =
        ExerciseCatalog.all.where((exercise) => exercise.step == null);
    expect(variants, hasLength(46));
    for (final variant in variants) {
      final captions = GuidePoseView.variantCaptionsFor(variant);
      expect(captions, isNotEmpty, reason: variant.id);
      expect(captions.every((caption) => caption.trim().isNotEmpty), isTrue,
          reason: variant.id);
      expect(GuidePoseView.poseCountFor(variant), captions.length,
          reason: variant.id);
      expect(guideFor(variant), isNull, reason: variant.id);
    }
  });

  test('push-up cadence pauses without drift and counts only completed cycles',
      () {
    final workout = _WorkoutTest('push-05', target: 2, groups: 2, rest: 10);
    workout.advance(4999);
    expect(workout.run.moment, GuideMoment.prepare);
    workout.advance(1);
    expect(workout.run.phase?.voice, GuideVoice.lower);
    workout.advance(650);
    workout.run.pause();
    final remaining = workout.run.remainingMs;
    workout.advance(12000);
    expect(workout.run.remainingMs, remaining);
    expect(workout.run.completedInSide, 0);
    workout.run.resume();
    workout.advance(1350);
    expect(workout.run.phase?.voice, GuideVoice.steady);
    workout.advance(1000);
    expect(workout.run.phase?.voice, GuideVoice.press);
    workout.advance(1999);
    expect(workout.run.completedInSide, 0);
    workout.advance(1);
    expect(workout.run.completedInSide, 1);
    workout.run.endSet();
    expect(workout.run.proposedValues.total, 1);
    workout.run.confirmSet(saved: true);
    expect(workout.run.confirmed, 1);
    workout.advance(5000);
    expect(workout.run.moment, GuideMoment.rest);
    expect(workout.run.remainingMs, 5000);
    workout.run.skipRest();
    expect(workout.run.group, 2);
    expect(workout.run.proposedValues.total, 0);
    expect(workout.run.moment, GuideMoment.prepare);
  });

  test('spoken variations keep the same phases, timing and counts', () {
    final cues = <GuideVoice>[];
    final exercise = ExerciseCatalog.find('push-05')!;
    var time = 0;
    final workout = GuidedWorkout(
      exercise: exercise,
      guide: guideFor(exercise)!,
      settings:
          const GuideSettings(groups: 1, target: 3, restSeconds: 0, speed: 1),
      milliseconds: () => time,
      onCue: cues.add,
    )..start();
    addTearDown(workout.dispose);
    for (final t in [5000, 7000, 8000, 10000, 12000, 13000, 15000]) {
      time = t;
      workout.tick();
    }
    expect(cues, [
      GuideVoice.ready,
      GuideVoice.lower,
      GuideVoice.steady,
      GuideVoice.press,
      GuideVoice.lowerSlow,
      GuideVoice.pauseBriefly,
      GuideVoice.pushUp,
      GuideVoice.lower,
    ]);
    expect(workout.completedInSide, 2);
    expect(workout.phase?.breath, GuideBreath.inhale);
  });

  test('holds start on confirmation and preserve time before early exit', () {
    final test = _WorkoutTest('handstand-02', target: 15, speed: 1.2);
    test.advance(60000);
    expect(test.run.moment, GuideMoment.position);
    expect(test.run.proposedValues.total, 0);
    test.run.startHold();
    expect(test.run.remainingMs, 15000);
    test.advance(4800);
    test.run.endSet();
    expect(test.run.moment, GuideMoment.exit);
    expect(test.run.phase?.pose, 2);
    test.run.finishExit();
    expect(test.run.proposedValues.total, 4);
    expect(test.run.moment, GuideMoment.confirm);
  });

  test('one-second holds and rests use short cues', () {
    var now = 0;
    final voices = <GuideVoice>[];
    final exercise = ExerciseCatalog.find('handstand-02')!;
    final workout = GuidedWorkout(
      exercise: exercise,
      guide: guideFor(exercise)!,
      settings:
          const GuideSettings(groups: 2, target: 1, restSeconds: 1, speed: 1),
      milliseconds: () => now,
      onCue: voices.add,
    )..start();
    addTearDown(workout.dispose);
    workout.startHold();
    expect(voices.last, GuideVoice.steady);
    now = 1000;
    workout.tick();
    expect(voices.last, GuideVoice.exit);
    workout.finishExit();
    workout.confirmSet(saved: true);
    expect(voices.last, GuideVoice.shortRest);
    now = 2000;
    workout.tick();
    expect(voices.last, GuideVoice.enter);
  });

  test('frog raise has a distinct extension stage and applies cadence speed',
      () {
    final test = _WorkoutTest('leg-08', target: 1, speed: .8);
    test.advance(5000);
    expect(test.run.phase?.pose, 1);
    expect(test.run.remainingMs, 2500);
    test.advance(2500);
    expect(test.run.phase?.pose, 2);
    expect(test.run.phase?.voice, GuideVoice.straighten);
    test.advance(1250);
    expect(test.run.phase?.breath, GuideBreath.inhale);
    expect(test.run.phase?.pose, 0);
    test.advance(2500);
    expect(test.run.proposedValues.total, 1);
  });

  test('unilateral sessions wait for the side change and count both sides', () {
    final test = _WorkoutTest('squat-07', target: 1);
    test.advance(10000);
    expect(test.run.moment, GuideMoment.swap);
    expect(test.run.proposedValues.left, 1);
    expect(test.run.proposedValues.right, isNull);
    test.advance(60000);
    expect(test.run.moment, GuideMoment.swap);
    test.run.startOtherSide();
    expect(test.run.rightSide, isTrue);
    test.advance(10000);
    expect(test.run.moment, GuideMoment.confirm);
    expect(test.run.proposedValues.format(Measure.reps), '左 1 次 · 右 1 次');
  });

  test('switching sides while paused keeps only completed left reps', () {
    final test = _WorkoutTest('squat-07', target: 8);
    test.advance(16700);
    test.run.pause();
    test.advance(60000);
    test.run.finishLeftSide();
    expect(test.run.moment, GuideMoment.swap);
    expect(test.run.proposedValues.left, 2);
    test.run.endSet();
    expect(test.run.moment, GuideMoment.confirm);
    expect(test.run.proposedValues.right, isNull);
  });

  test('a paused start or zero-rest transition waits for resume', () {
    final exercise = ExerciseCatalog.find('push-05')!;
    final cues = <GuideVoice>[];
    var now = 0;
    final workout = GuidedWorkout(
      exercise: exercise,
      guide: guideFor(exercise)!,
      settings:
          const GuideSettings(groups: 2, target: 1, restSeconds: 0, speed: 1),
      milliseconds: () => now,
      onCue: cues.add,
    )..start(startPaused: true);
    addTearDown(workout.dispose);
    expect(cues, isEmpty);
    expect(workout.paused, isTrue);
    workout.resume();
    now = 10000;
    workout.tick();
    expect(workout.moment, GuideMoment.confirm);
    cues.clear();
    workout.confirmSet(saved: true, startPaused: true);
    now += 60000;
    workout.tick();
    expect(workout.group, 2);
    expect(workout.remainingMs, 5000);
    expect(workout.completedInSide, 0);
    expect(cues, isEmpty);
  });

  testWidgets('switch early, finish the right side and background during save',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    final log = await tester.runAsync(() => TrainingLog.open(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath));
    addTearDown(() => log!.close());
    final exercise = ExerciseCatalog.find('squat-07')!;
    var now = 0;
    await tester.pumpWidget(MaterialApp(
      theme: trainingTheme,
      home: GuidedWorkoutPage(
        exercise: exercise,
        guide: guideFor(exercise)!,
        log: log!,
        milliseconds: () => now,
      ),
    ));
    await tester.tap(find.text('开始'));
    await tester.pump(const Duration(milliseconds: 300));
    now = 35000;
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('提前换侧'));
    await tester.pump();
    expect(find.text('左侧已引导 6 次'), findsOneWidget);
    expect(find.text('左侧'), findsNothing);
    expect(find.text('提前结束本组'), findsOneWidget);
    await tester.tap(find.text('开始右侧'));
    await tester.pump();
    expect(find.text('右侧'), findsOneWidget);
    now += 45000;
    await tester.pump(const Duration(milliseconds: 100));

    // Interrupt synchronously, before SQLite completes its first await.
    final confirm = find.widgetWithText(FilledButton, '确认本组');
    tester.widget<FilledButton>(confirm).onPressed!();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(milliseconds: 300));
    final values = log.latest!.sets.single.values;
    expect(values.left, 6);
    expect(values.right, 8);
    now += 1000;
    await tester.pump(const Duration(milliseconds: 100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('组间休息'), findsOneWidget);
    expect(find.text('已暂停'), findsNothing);
    expect(find.text('59 秒'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'previews both coaches without saving a session and cancels on background',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    final calls = <MethodCall>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_voiceChannel, (call) async {
      calls.add(call);
      return call.method == 'getCoach' ? 'calm' : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_voiceChannel, null));
    final log = await tester.runAsync(() => TrainingLog.open(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath));
    addTearDown(() => log!.close());
    final exercise = ExerciseCatalog.find('push-05')!;
    await tester.pumpWidget(MaterialApp(
      theme: trainingTheme,
      home: GuidedWorkoutPage(
          exercise: exercise, guide: guideFor(exercise)!, log: log!),
    ));
    await tester.pumpAndSettle();
    final preview = find.text('试听口令');
    await tester.ensureVisible(preview);
    await tester.pumpAndSettle();
    await tester.tap(preview);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 2));
    final plays =
        calls.where((c) => c.method == 'play').map((c) => c.arguments);
    expect(plays, ['calm_lower', 'calm_steady', 'calm_press']);
    await tester.ensureVisible(find.text('温和女声'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('温和女声'));
    await tester.pumpAndSettle();
    expect(calls.singleWhere((c) => c.method == 'setCoach').arguments, 'warm');
    await tester.tap(preview);
    await tester.pump();
    expect(plays.last, 'warm_lower');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 6));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(plays, hasLength(4));
    expect(calls.last.method, 'stop');
    expect(log.history, isEmpty);
    expect(log.lastGuideSettings(exercise), isNull);
    expect(preview, findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('editing the proposed amount saves the actual value after pause',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    final calls = <MethodCall>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_voiceChannel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_voiceChannel, null));

    final log = await tester.runAsync(() => TrainingLog.open(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath));
    addTearDown(() => log!.close());
    final exercise = ExerciseCatalog.find('push-05')!;
    var now = 0;
    await tester.pumpWidget(MaterialApp(
      theme: trainingTheme,
      home: GuidedWorkoutPage(
        exercise: exercise,
        guide: guideFor(exercise)!,
        log: log!,
        milliseconds: () => now,
      ),
    ));
    await tester.tap(find.text('开始'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('准备就位'), findsOneWidget);
    now = 5200;
    await tester.pump(const Duration(milliseconds: 100));
    expect(
        calls.any(
            (call) => call.method == 'play' && call.arguments == 'warm_lower'),
        isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(find.text('已暂停'), findsNothing);
    expect(calls.any((call) => call.method == 'stop'), isFalse);
    expect(
      calls.lastWhere((call) => call.method == 'keepAlive').arguments,
      {'active': true, 'keepCpuAwake': true, 'title': exercise.name},
    );
    now += 2000;
    await tester.pump(const Duration(milliseconds: 100));
    expect(
        calls.any(
            (call) => call.method == 'play' && call.arguments == 'warm_steady'),
        isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('已暂停'), findsNothing);
    await tester.tap(find.text('暂停'));
    await tester.pump();
    expect(find.text('已暂停'), findsOneWidget);
    expect(calls.any((call) => call.method == 'stop'), isTrue);
    expect(calls.lastWhere((call) => call.method == 'awake').arguments, isFalse);
    expect(
      calls.lastWhere((call) => call.method == 'keepAlive').arguments,
      {'active': false, 'keepCpuAwake': false, 'title': exercise.name},
    );
    await tester.tap(find.text('继续'));
    await tester.pump();
    expect(calls.lastWhere((call) => call.method == 'awake').arguments, isTrue);
    expect(
      calls.lastWhere((call) => call.method == 'keepAlive').arguments,
      {'active': true, 'keepCpuAwake': true, 'title': exercise.name},
    );
    expect(
        calls.where(
            (call) => call.method == 'play' && call.arguments == 'warm_lower'),
        hasLength(1));
    now += 2800;
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('提前结束本组'));
    await tester.pump();
    expect(find.text('实际完成'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '2');
    await tester.tap(find.text('确认本组'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('组间休息'), findsOneWidget);
    expect(log.latest!.sets.single.values.total, 2);
    expect(log.history.single.exercises.single.session?.settings.target, 8);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _WorkoutTest {
  _WorkoutTest(
    String exerciseId, {
    required int target,
    int groups = 1,
    int rest = 0,
    double speed = 1,
  }) {
    final exercise = ExerciseCatalog.find(exerciseId)!;
    run = GuidedWorkout(
      exercise: exercise,
      guide: guideFor(exercise)!,
      settings: GuideSettings(
          groups: groups, target: target, restSeconds: rest, speed: speed),
      milliseconds: () => time,
    )..start();
    addTearDown(run.dispose);
  }

  late final GuidedWorkout run;
  int time = 0;

  void advance(int milliseconds) {
    time += milliseconds;
    run.tick();
  }
}
