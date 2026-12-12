import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liuya_training/catalog.dart';
import 'package:liuya_training/guide_art.dart';
import 'package:liuya_training/main.dart';
import 'package:liuya_training/training_log.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  testWidgets('finds an exercise, saves two sets and edits the first set',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    final log = await tester.runAsync(
      () => TrainingLog.open(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath,
      ),
    );
    await tester.pumpWidget(TrainingApp(openLog: () async => log!));
    await tester.pumpAndSettle();

    expect(find.text('六艺十式'), findsOneWidget);
    final search = find.byType(TextField);
    await tester.enterText(search, '墙');
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    tester.testTextInput.enterText('墙壁');
    await tester.pumpAndSettle();
    await tester.tap(find.text('墙壁俯卧撑'));
    await tester.pumpAndSettle();

    expect(find.text('动作分解'), findsOneWidget);
    expect(find.byType(GuidePoseView), findsNWidgets(2));
    expect(find.text('开始跟练'), findsOneWidget);

    for (final repetitions in ['15', '12']) {
      await tester.tap(find.text('手动记录'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), repetitions);
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();
    }
    expect(find.text('1 次'), findsOneWidget);
    expect(find.text('2 组'), findsOneWidget);
    expect(find.text('27 次'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('15 次'), 180);
    expect(find.text('15 次'), findsOneWidget);
    expect(find.text('12 次'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('练过 1 次 · 2 组 · 共 27 次'), findsOneWidget);
    await tester.tap(find.byTooltip('清除搜索'));
    await tester.pumpAndSettle();
    expect(find.text('上次训练'), findsOneWidget);
    await tester.tap(find.text('训练记录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('墙壁俯卧撑'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('编辑第 1 组'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '16');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('16 次'), findsOneWidget);
    expect(find.text('12 次'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('按动作'));
    await tester.pumpAndSettle();
    expect(find.text('已练 1 / 106 个动作'), findsOneWidget);
    expect(find.text('练过 1 次 · 2 组 · 共 28 次'), findsOneWidget);
    await tester.tap(find.text('墙壁俯卧撑'));
    await tester.pumpAndSettle();
    expect(find.text('28 次'), findsOneWidget);
  });

  testWidgets('exercise totals use the actual unit and show both sides',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 700);
    addTearDown(tester.view.reset);
    final log = await tester.runAsync(() async {
      final db = await TrainingLog.open(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath,
      );
      await db.add(
          ExerciseCatalog.find('handstand-walk')!, const SetValues.single(20));
      await db.add(ExerciseCatalog.find('lizard-bridge')!,
          const SetValues.sides(left: 30));
      await db.add(ExerciseCatalog.find('lizard-bridge')!,
          const SetValues.sides(right: 20));
      return db;
    });
    await tester.pumpWidget(TrainingApp(openLog: () async => log!));
    await tester.pumpAndSettle();
    await tester.tap(find.text('训练记录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('按动作'));
    await tester.pumpAndSettle();
    expect(find.text('练过 1 次 · 1 组 · 共 20 步'), findsOneWidget);
    expect(find.text('练过 1 次 · 2 组 · 共 50 秒'), findsOneWidget);
    expect(find.text('左 30 秒 · 右 20 秒'), findsOneWidget);
    await tester.tap(find.text('蜥蜴桥'));
    await tester.pumpAndSettle();
    expect(find.text('累计时长'), findsOneWidget);
    expect(find.text('50 秒'), findsOneWidget);
    expect(find.text('左 30 秒 · 右 20 秒'), findsOneWidget);
  });

  testWidgets('records timed holds and validates a single-side set',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    final log = await tester.runAsync(
      () => TrainingLog.open(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath,
      ),
    );
    await tester.pumpWidget(TrainingApp(openLog: () async => log!));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '墙顶');
    await tester.pumpAndSettle();
    await tester.tap(find.text('靠墙顶立'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('手动记录'));
    await tester.pumpAndSettle();
    expect(find.text('时长'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '30');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(log!.latest!.sets.single.values.total, 30);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '单腿深');
    await tester.pumpAndSettle();
    await tester.tap(find.text('单腿深蹲'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('手动记录'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('请填写至少一侧'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, '6');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    final values = log.latest!.sets.single.values;
    expect(values.left, isNull);
    expect(values.right, 6);
    expect(find.text('保存'), findsNothing);
  });

  testWidgets('opens a variant illustration and records the exercise',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    final log = await tester.runAsync(
      () => TrainingLog.open(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath,
      ),
    );
    await tester.pumpWidget(TrainingApp(openLog: () async => log!));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '屈臂');
    await tester.pumpAndSettle();
    await tester.tap(find.text('屈臂撑'));
    await tester.pumpAndSettle();
    expect(find.byType(GuidePoseView), findsNWidgets(2));
    expect(find.text('开始跟练'), findsNothing);

    await tester.tap(find.text('屈肘下降'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byTooltip('关闭图例'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('记录一组'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '5');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    final saved = log!.latest!.sets.single;
    expect(saved.exerciseId, 'dip');
    expect(saved.values.total, 5);
  });
}
