import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liuya_training/catalog.dart';
import 'package:liuya_training/history_page.dart';
import 'package:liuya_training/library_page.dart';
import 'package:liuya_training/theme.dart';
import 'package:liuya_training/training_heatmap.dart';
import 'package:liuya_training/training_log.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  void phone(WidgetTester tester, {Size size = const Size(360, 800)}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  Future<TrainingLog> openLog(WidgetTester tester) async {
    final log = await tester.runAsync(() => TrainingLog.open(
          factory: databaseFactoryFfiNoIsolate,
          databasePath: inMemoryDatabasePath,
        ));
    addTearDown(log!.close);
    return log;
  }

  Widget view(Widget content) => MaterialApp(
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [
          Locale('zh', 'CN'),
          Locale('en'),
          Locale('ja')
        ],
        theme: trainingTheme,
        home: Scaffold(body: content),
      );

  testWidgets('family cards follow confirmed sets, deletion and the local day',
      (tester) async {
    phone(tester);
    final log = await openLog(tester);
    final exercise = ExerciseCatalog.find('leg-05')!;
    final today = DateUtils.dateOnly(DateTime.now());
    Widget library(DateTime date) => view(LibraryPage(log: log, today: date));

    await tester.pumpWidget(library(today));
    final session = await log.startGuide(
      exercise,
      const GuideSettings(groups: 2, target: 8, restSeconds: 60, speed: 1),
    );
    await tester.pumpAndSettle();
    expect(find.text('今日已练'), findsNothing);

    await log.confirmGuideSet(
      sessionId: session,
      groupNumber: 1,
      exercise: exercise,
      values: const SetValues.single(5),
    );
    await tester.pumpAndSettle();
    expect(find.text('今日已练'), findsOneWidget);
    final card =
        find.ancestor(of: find.text('举腿'), matching: find.byType(SurfaceCard));
    expect(tester.widget<SurfaceCard>(card).highlighted, isTrue);
    expect(find.text('倒立撑').hitTestable(), findsOneWidget);
    await tester.tap(find.text('举腿'));
    await tester.pumpAndSettle();
    expect(find.text('平卧直举腿'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.pumpWidget(library(DateUtils.addDaysToDate(today, 1)));
    expect(find.text('今日已练'), findsNothing);
    await tester.pumpWidget(library(today));
    expect(find.text('今日已练'), findsOneWidget);
    await log.remove(log.latest!.sets.single);
    await tester.pumpAndSettle();
    expect(find.text('今日已练'), findsNothing);
    expect(tester.widget<SurfaceCard>(card).highlighted, isFalse);
  });

  testWidgets('select an active or empty day, update records and clear filter',
      (tester) async {
    phone(tester);
    final log = await openLog(tester);
    await log.add(
        ExerciseCatalog.find('handstand-02')!, const SetValues.single(15));
    await log.add(ExerciseCatalog.find('squat-07')!,
        const SetValues.sides(left: 6, right: 4));
    final today = log.history.single.date;
    final yesterday = DateUtils.addDaysToDate(today, -1);
    final tomorrow = DateUtils.addDaysToDate(today, 1);
    await tester.pumpWidget(view(HistoryPage(log: log, today: today)));
    await tester.pumpAndSettle();
    expect(find.text('训练 1 天 · 2 组'), findsOneWidget);
    expect(find.bySemanticsLabel('${dayLabel(tomorrow)}，0 组'), findsNothing);

    await tester.tap(find.bySemanticsLabel('${dayLabel(yesterday)}，0 组'));
    await tester.pumpAndSettle();
    expect(find.text('这一天没有训练记录'), findsOneWidget);
    expect(find.text('乌鸦式'), findsNothing);
    await tester.tap(find.text('全部日期'));
    await tester.pumpAndSettle();
    expect(find.text('乌鸦式'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('${dayLabel(today)}，2 组'));
    await tester.pumpAndSettle();
    expect(find.text('偏重深蹲'), findsOneWidget);
    await tester.tap(find.text('按动作'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('按日期'));
    await tester.pumpAndSettle();
    expect(find.text('全部日期'), findsOneWidget);

    await log.remove(log.latest!.sets.single);
    await tester.pumpAndSettle();
    expect(find.text('训练 1 天 · 1 组'), findsOneWidget);
    expect(find.text('${dayLabel(today)} · 1 组'), findsOneWidget);
    await log.remove(log.latest!.sets.single);
    await tester.pumpAndSettle();
    expect(find.text('训练 0 天 · 0 组'), findsOneWidget);
    expect(find.text('这一天没有训练记录'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('${dayLabel(today)}，0 组'));
    await tester.pumpAndSettle();
    expect(find.textContaining('还没有训练记录'), findsOneWidget);
  });

  testWidgets('rolling window, leap day, horizontal scrolling and year switch',
      (tester) async {
    phone(tester);
    final today = DateTime(2025, 1, 2);
    final log = await tester.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('liuyi_calendar_');
      addTearDown(() => dir.delete(recursive: true));
      final file = path.join(dir.path, 'training.sqlite');
      final factory = databaseFactoryFfiNoIsolate;
      Future<TrainingLog> open() =>
          TrainingLog.open(factory: factory, databasePath: file);
      await (await open()).close();
      final db = await factory.openDatabase(file);
      for (final date in [
        DateUtils.addDaysToDate(today, -365),
        DateUtils.addDaysToDate(today, -364),
        DateTime(2024, 2, 29),
        DateTime(2024, 12, 31),
        today,
      ]) {
        await db.insert('training_sets', {
          'exercise_id': 'push-05',
          'recorded_at': date.millisecondsSinceEpoch,
          'total': 8,
        });
      }
      await db.close();
      return open();
    });
    addTearDown(log!.close);
    await tester.pumpWidget(view(HistoryPage(log: log, today: today)));
    await tester.pumpAndSettle();
    expect(find.text('训练 4 天 · 4 组'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('2024年12月31日，1 组'));
    await tester.pumpAndSettle();
    expect(find.text('2025年1月2日 · 1 组'), findsNothing);
    await tester.tap(find.text('近一年'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2024 年'));
    await tester.pumpAndSettle();
    expect(find.text('全部日期'), findsNothing);
    expect(find.text('2025年1月2日 · 1 组'), findsNothing);
    expect(find.text('2024年2月29日 · 1 组'), findsOneWidget);
    final weeks = find.descendant(
      of: find.byType(TrainingHeatmap),
      matching: find.byType(ListView),
    );
    await tester.drag(weeks, const Offset(1150, 0));
    await tester.pumpAndSettle();
    final leap = find.bySemanticsLabel('2024年2月29日，1 组');
    await tester.tap(leap);
    await tester.pumpAndSettle();
    expect(find.text('2024年2月29日 · 1 组'), findsOneWidget);
    expect(find.text('2024年12月31日 · 1 组'), findsNothing);
    expect(find.text('标准俯卧撑'), findsOneWidget);
    await tester.tap(find.text('2024 年'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2025 年'));
    await tester.pumpAndSettle();
    expect(find.text('训练 1 天 · 1 组'), findsOneWidget);
    expect(
        find.bySemanticsLabel('2025年1月2日，1 组').hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('2024年12月31日，1 组'), findsNothing);
  });

  testWidgets('empty calendar remains usable with large text on a narrow phone',
      (tester) async {
    phone(tester, size: const Size(320, 700));
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final log = await openLog(tester);
    await tester.pumpWidget(view(HistoryPage(
      log: log,
      today: DateTime(2026, 12, 7),
    )));
    await tester.pumpAndSettle();
    expect(find.text('训练 0 天 · 0 组'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('2026年12月7日，0 组'));
    await tester.pumpAndSettle();
    expect(find.text('2026年12月7日 · 0 组'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
