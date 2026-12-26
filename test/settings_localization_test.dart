import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liuya_training/catalog.dart';
import 'package:liuya_training/l10n.dart';
import 'package:liuya_training/main.dart';
import 'package:liuya_training/movement_guide.dart';
import 'package:liuya_training/settings.dart';
import 'package:liuya_training/training_log.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('every canonical Chinese content string has English and Japanese text',
      () {
    final keys = <String>{};
    for (final file in [
      'lib/catalog.dart',
      'lib/catalog_content.dart',
      'lib/movement_guide.dart',
      'lib/variant_poses.dart',
    ]) {
      var source = File(file).readAsStringSync();
      if (file.endsWith('movement_guide.dart')) {
        source = source.replaceFirst(
          RegExp(r'enum GuideVoice \{.*?\n\}', dotAll: true),
          '',
        );
      }
      keys.addAll(
        RegExp(r"'([^'\\]*[\u4e00-\u9fff][^'\\]*)'")
            .allMatches(source)
            .map((match) => match.group(1)!),
      );
    }
    // Dynamic templates and unit labels are formatted by L methods.
    keys.removeWhere((key) => key.contains(r'$'));
    keys.removeAll(['次', '秒', '步', '章末变式']);

    const en = L(AppLanguage.en);
    const ja = L(AppLanguage.ja);
    expect(contentEntries.length, contentEntries.map((e) => e.$1).toSet().length,
        reason: 'Duplicate content keys');
    for (final key in keys) {
      expect(en.text(key), isNot(key), reason: 'Missing English: $key');
      expect(ja.text(key), isNot(key), reason: 'Missing Japanese: $key');
    }
    for (final (zh, english, japanese) in contentEntries) {
      expect(english.trim(), isNotEmpty, reason: zh);
      expect(japanese.trim(), isNotEmpty, reason: zh);
    }
    expect(en.text(ExerciseFamily.push.title), 'Push-Up');
    expect(ja.text(ExerciseFamily.push.title), '腕立て伏せ');
    expect(en.text(GuideBreath.inhale.label), 'Inhale');
    expect(ja.text(GuideBreath.inhale.label), '吸う');
  });

  testWidgets('settings switch language, coach and clear history', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    final log = await tester.runAsync(
      () => TrainingLog.open(
        factory: databaseFactoryFfiNoIsolate,
        databasePath: inMemoryDatabasePath,
      ),
    );
    await log!.add(ExerciseCatalog.find('push-05')!, const SetValues.single(8));

    final settings = AppSettings(language: AppLanguage.en);
    await tester.pumpWidget(
      TrainingApp(openLog: () async => log, settings: settings),
    );
    await tester.pumpAndSettle();

    expect(find.text('Search exercises'), findsOneWidget);
    expect(find.text('Push-Up'), findsOneWidget);
    expect(find.text('Exercises'), findsWidgets);
    expect(find.text('History'), findsWidgets);

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Default workout settings'), 200);
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();

    // Switch to Japanese and confirm both interface and exercise content.
    await tester.tap(find.text('Japanese').first);
    await tester.pumpAndSettle();
    expect(settings.language, AppLanguage.ja);
    expect(find.text('設定'), findsWidgets);
    expect(find.text('言語'), findsOneWidget);
    expect(find.text('日本語'), findsOneWidget);

    // Coach voice and switches update the shared settings.
    await tester.ensureVisible(find.text('落ち着いた男性の声'));
    await tester.tap(find.text('落ち着いた男性の声'));
    await tester.pumpAndSettle();
    expect(settings.coach, GuideCoach.calm);

    final cueSwitch = find
        .ancestor(
          of: find.text('音声ガイド'),
          matching: find.byType(SwitchListTile),
        )
        .evaluate()
        .single
        .widget as SwitchListTile;
    expect(cueSwitch.value, isTrue);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(settings.voiceEnabled, isFalse);

    // Clear history with confirmation.
    expect(log.setsCount, 1);
    await tester.ensureVisible(find.text('トレーニング記録を消去'));
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('トレーニング記録を消去'));
    await tester.pumpAndSettle();
    expect(find.text('すべてのトレーニング記録を消去しますか？'), findsOneWidget);
    await tester.tap(find.text('消去').last);
    await tester.pumpAndSettle();
    expect(log.setsCount, 0);
    expect(log.history, isEmpty);

    // Search uses translated exercise names.
    await tester.tap(find.text('動作庫'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '壁面');
    await tester.pumpAndSettle();
    expect(find.text('壁面腕立て伏せ'), findsOneWidget);

    // Switch back to Chinese.
    await tester.tap(find.text('設定'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('簡体字中国語').first);
    await tester.pumpAndSettle();
    expect(settings.language, AppLanguage.zh);
    expect(find.text('语言'), findsOneWidget);
    expect(find.text('设置'), findsWidgets);
  });
}
