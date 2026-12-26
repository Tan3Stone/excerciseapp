import 'package:flutter/material.dart';

import 'catalog.dart';
import 'l10n/catalog_translations.dart';
import 'l10n/guide_translations.dart';
import 'l10n/variant_translations.dart';
import 'training_log.dart';

/// User-selectable app language. [system] follows the device locale.
enum AppLanguage {
  system,
  zh,
  en,
  ja;

  String label(L l) => switch (this) {
        system => l.systemDefault,
        zh => l.languageZh,
        en => l.languageEn,
        ja => l.languageJa,
      };
}

const supportedLocales = [
  Locale('zh', 'CN'),
  Locale('en'),
  Locale('ja'),
];

Locale? localeFor(AppLanguage language) => switch (language) {
      AppLanguage.system => null,
      AppLanguage.zh => const Locale('zh', 'CN'),
      AppLanguage.en => const Locale('en'),
      AppLanguage.ja => const Locale('ja'),
    };

AppLanguage languageOf(Locale? locale) => switch (locale?.languageCode) {
      'en' => AppLanguage.en,
      'ja' => AppLanguage.ja,
      _ => AppLanguage.zh,
    };

final Map<String, String> _enContent = {
  for (final (zh, en, _) in contentEntries) zh: en,
};
final Map<String, String> _jaContent = {
  for (final (zh, _, ja) in contentEntries) zh: ja,
};

const contentEntries = <(String, String, String)>[
  ...catalogTranslations,
  ...guideTranslations,
  ...variantTranslations,
];

/// Localized strings for the whole interface, resolved from [MaterialApp.locale].
class L {
  const L(this.language);

  final AppLanguage language;

  static L of(BuildContext context) => L(languageOf(Localizations.maybeLocaleOf(context)));

  String _pick(String zh, String en, String ja) => switch (language) {
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        _ => zh,
      };

  /// Translate canonical Chinese content (exercise names, cues, pose captions).
  String text(String zh) => switch (language) {
        AppLanguage.en => _enContent[zh] ?? zh,
        AppLanguage.ja => _jaContent[zh] ?? zh,
        _ => zh,
      };

  String get appTitle => _pick('六艺训练', 'Six Arts Training', '六芸トレーニング');
  String get navLibrary => _pick('动作库', 'Exercises', '動作庫');
  String get navHistory => _pick('训练记录', 'History', 'トレーニング記録');
  String get navSettings => _pick('设置', 'Settings', '設定');
  String get aboutBook => _pick('关于本书', 'About the Book', '本书について');
  String get bookTitle => _pick(
        '《囚徒健身》第一卷',
        'Convict Conditioning, Vol. 1',
        '『コンビクト・コンディショニング』第1巻',
      );
  String get aboutContent => _pick(
        '保罗·威德 著 · 谷红岩 译\n'
        '北京科学技术出版社\n'
        'ISBN 9787530467558\n\n'
        '六艺十式及章末变式参照第一卷第 5 至 10 章。训练记录保存在本机。',
        'By Paul Wade · Translated by Gu Hongyan\n'
        'Beijing Science and Technology Press\n'
        'ISBN 9787530467558\n\n'
        'The Six Arts, ten steps and end-of-chapter variations follow '
        'Chapters 5–10 of Volume 1. Workout logs are stored on this device.',
        'ポール・ウェイド 著・谷紅岩 訳\n'
        '北京科学技術出版社\n'
        'ISBN 9787530467558\n\n'
        '「六芸十式」および章末バリエーションは第1巻第5〜10章に基づきます。'
        'トレーニング記録は端末内に保存されます。',
      );
  String get close => _pick('关闭', 'Close', '閉じる');
  String get retry => _pick('重试', 'Retry', '再試行');
  String get cannotOpenLog => _pick(
        '暂时无法打开训练记录',
        'Could not open the workout log',
        'トレーニング記録を開けません',
      );
  String get openingLibrary => _pick(
        '正在打开动作库',
        'Opening the exercise library',
        '動作ライブラリを開いています',
      );

  String sourceChapter(int chapter) => _pick(
        '第一卷 · 第 $chapter 章',
        'Vol. 1 · Chapter $chapter',
        '第1巻・第$chapter章',
      );
  String sourceChapters(String chapters) => _pick(
        '第一卷 · 第 $chapters 章',
        'Vol. 1 · Chapter $chapters',
        '第1巻・第$chapters章',
      );
  String stepKind(int step) => _pick('第 $step 式', 'Step $step', '第$step式');
  String get variationKind => _pick('章末变式', 'Variation', '章末バリエーション');
  String get variations => _pick('章末变式', 'Variations', '章末バリエーション');

  String unit(Measure measure) => switch (measure) {
        Measure.reps => _pick('次', 'reps', '回'),
        Measure.seconds => _pick('秒', 'sec', '秒'),
        Measure.steps => _pick('步', 'steps', '歩'),
      };
  String amount(int value, Measure measure) => switch (language) {
        AppLanguage.en => switch (measure) {
            Measure.reps => '$value ${value == 1 ? 'rep' : 'reps'}',
            Measure.seconds => '$value sec',
            Measure.steps => '$value ${value == 1 ? 'step' : 'steps'}',
          },
        AppLanguage.ja => '$value${unit(measure)}',
        _ => '$value ${unit(measure)}',
      };
  String get groupUnit => _pick('组', 'sets', 'セット');
  String get sessionUnit => _pick('次', 'times', '回');
  String groups(int count) => switch (language) {
        AppLanguage.en => '$count ${count == 1 ? 'set' : 'sets'}',
        AppLanguage.ja => '$countセット',
        _ => '$count 组',
      };
  String sessions(int count) => switch (language) {
        AppLanguage.en => '$count ${count == 1 ? 'time' : 'times'}',
        AppLanguage.ja => '$count回',
        _ => '$count 次',
      };
  String seconds(int count) => switch (language) {
        AppLanguage.en => '$count sec',
        AppLanguage.ja => '$count秒',
        _ => '$count 秒',
      };
  String dayLabel(DateTime day) => switch (language) {
        AppLanguage.en =>
          '${_monthName(day.month)} ${day.day}, ${day.year}',
        _ => '${day.year}年${day.month}月${day.day}日',
      };
  String monthLabel(int month) => switch (language) {
        AppLanguage.en => _monthName(month),
        _ => '$month月',
      };
  List<String> get weekdays => switch (language) {
        AppLanguage.en => const ['M', '', 'W', '', 'F', '', 'S'],
        AppLanguage.ja => const ['月', '', '水', '', '金', '', '日'],
        _ => const ['一', '', '三', '', '五', '', '日'],
      };
  String _monthName(int month) => const [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December',
      ][month - 1];

  String get searchHint => _pick('搜索动作', 'Search exercises', '動作を検索');
  String get clearSearch => _pick('清除搜索', 'Clear search', '検索をクリア');
  String resultsCount(int count) => _pick(
        '找到 $count 个条目',
        '$count ${count == 1 ? 'result' : 'results'}',
        '$count件見つかりました',
      );
  String get noResults => _pick(
        '没有找到匹配的动作。试试动作名称中的一部分。',
        'No matching exercises. Try part of an exercise name.',
        '一致する動作がありません。動作名の一部で検索してください。',
      );
  String get categories => _pick('动作分类', 'Exercise categories', '動作カテゴリー');
  String get coverTitle => _pick('六艺十式', 'The Six Arts · Ten Steps', '六芸十式');
  String get mainExercises => _pick('主线动作', 'Core exercises', '主线動作');
  String get lastTraining => _pick('上次训练', 'Last workout', '前回のトレーニング');
  String recentSummary(int count, String lastAmount) => _pick(
        '$count 组 · 最近一组 $lastAmount',
        '$count ${count == 1 ? 'set' : 'sets'} · last set $lastAmount',
        '$countセット・直近 $lastAmount',
      );
  String get trainedToday => _pick('今日已练', 'Trained today', '本日実施済み');
  String get tenSteps => _pick('十式', 'Ten Steps', '十式');
  String variationsTab(int count) => _pick(
        '章末变式 $count',
        'Variations $count',
        '章末バリエーション $count',
      );
  String seeChapter(int chapter) => _pick(
        '见第 $chapter 章',
        'See Chapter $chapter',
        '第$chapter章へ',
      );

  String get tabByDate => _pick('按日期', 'By Date', '日付別');
  String get tabByExercise => _pick('按动作', 'By Exercise', '動作別');
  String practicedCount(int done, int total) => _pick(
        '已练 $done / $total 个动作',
        'Trained $done / $total exercises',
        '実施済み $done / $total 動作',
      );
  String get statsNote => _pick(
        '每次跟练至少确认一组才计入。同一动作当天手动记录的多组合计为一次训练。',
        'A guided workout counts once at least one set is confirmed. Multiple '
        'manual sets of the same exercise on one day count as one session.',
        'ガイド付きトレーニングは1セット以上保存すると1回として数えます。'
        '同一日の手動記録はまとめて1回とします。',
      );
  String get noRecordsDay => _pick(
        '这一天没有训练记录',
        'No workouts on this day',
        'この日の記録はありません',
      );
  String get noRecordsYear => _pick(
        '这一年没有训练记录',
        'No workouts in this year',
        'この年の記録はありません',
      );
  String get noRecordsYet => _pick(
        '还没有训练记录\n在动作详情里记录第一组。',
        'No workout records yet\nLog your first set in an exercise detail page.',
        'まだ記録がありません\n動作詳細から最初の1セットを記録しましょう。',
      );
  String dayGroups(String day, int count) => _pick(
        '$day · $count 组',
        '$day · $count ${count == 1 ? 'set' : 'sets'}',
        '$day · $countセット',
      );
  String guidedGroups(int done, int planned) => _pick(
        '跟练 · $done / $planned 组',
        'Guided · $done / $planned sets',
        'ガイド付き・$done / $plannedセット',
      );
  String goal(GuideSession session, Exercise exercise) {
    final target = amount(session.settings.target, exercise.measure);
    return switch (language) {
      AppLanguage.en => exercise.perSide
          ? 'Target $target per side'
          : 'Target $target per set',
      AppLanguage.ja => exercise.perSide
          ? '目標 片側$target'
          : '目標 1セット$target',
      _ => exercise.perSide
          ? '目标每侧 $target'
          : '目标每组 $target',
    };
  }
  String actual(List<TrainingSet> sets, Exercise exercise) {
    if (exercise.perSide) {
      return sets.map((set) => text(set.values.format(exercise.measure, this))).join('／');
    }
    final total = sets.fold<int>(0, (sum, set) => sum + (set.values.total ?? 0));
    return amount(total, exercise.measure);
  }
  String get singleSetRecord => _pick('单组记录', 'Single Set', '単発記録');
  String get guidedRecord => _pick('跟练记录', 'Guided Session', 'ガイド記録');
  String get viewExercise => _pick('查看动作', 'View Exercise', '動作を見る');
  String get noRecordThatDay => _pick(
        '当天没有这个动作的记录。',
        'No records for this exercise on that day.',
        'この日のこの動作の記録はありません。',
      );
  String goalAndGroups(String goalText, int groupCount) => _pick(
        '$goalText · $groupCount 组',
        '$goalText · $groupCount sets',
        '$goalText · $groupCountセット',
      );
  String holdRest(String rest) => _pick(
        '保持计时 · 组间休息 $rest',
        'Timed hold · $rest rest between sets',
        '保持タイム・セット間休息 $rest',
      );
  String paceRest(String pace, String rest) => _pick(
        '$pace× 节奏 · 组间休息 $rest',
        '$pace× pace · $rest rest between sets',
        '$pace× ペース・セット間休息 $rest',
      );
  String actualPrefix(String actualText) => _pick(
        '实际 $actualText',
        'Actual $actualText',
        '実績 $actualText',
      );
  String setLabel(int index) => _pick('第 $index 组', 'Set $index', '第$indexセット');
  String editSet(String label) => _pick('编辑$label', 'Edit $label', '$labelを編集');

  String get equipment => _pick('器材', 'Equipment', '器具');
  String get logging => _pick('记录', 'Logging', '記録');
  String recordPerSide(String unitLabel) => _pick(
        '左右侧分别记$unitLabel数',
        'Record left and right separately in $unitLabel',
        '左右それぞれを$unitLabelで記録',
      );
  String recordPerSet(String unitLabel) => _pick(
        '每组按$unitLabel记录',
        'Log $unitLabel per set',
        '1セットあたり$unitLabelで記録',
      );
  String get keyPoints => _pick('动作要点', 'Key Points', '動作のポイント');
  String get manualRecord => _pick('手动记录', 'Log Manually', '手動記録');
  String get recordOneSet => _pick('记录一组', 'Log a Set', '1セット記録');
  String get startGuided => _pick('开始跟练', 'Start Guided Workout', 'ガイド付き開始');
  String get poseBreakdown => _pick('动作分解', 'Pose Breakdown', '姿勢の分解');
  String get redHighlight => _pick(
        '红色标示发力重点',
        'Red highlights the working muscles',
        '赤色は主に効く部位を示します',
      );
  String get closeDiagram => _pick('关闭图例', 'Close diagram', '図を閉じる');
  String get holdAndExit => _pick('保持与退出', 'Hold and Exit', '保持と終了');
  String standardRhythm(int cycleSeconds) => _pick(
        '标准节奏 · $cycleSeconds 秒／次',
        'Standard pace · $cycleSeconds sec / rep',
        '標準ペース・1回あたり$cycleSeconds秒',
      );
  String phaseSeconds(String breath, int seconds) => _pick(
        '$breath · $seconds 秒',
        '$breath · $seconds sec',
        '$breath・$seconds秒',
      );
  String get recentTraining => _pick('最近训练', 'Recent Workouts', '最近のトレーニング');
  String get noRecords => _pick('还没有记录', 'No records yet', 'まだ記録がありません');

  String get startError => _pick(
        '未能开启跟练，请重试。',
        'Could not start the guided workout. Please try again.',
        'ガイド付きトレーニングを開始できませんでした。もう一度お試しください。',
      );
  String get leaveTitle => _pick(
        '结束这次跟练？',
        'End this guided workout?',
        'このガイド付きトレーニングを終了しますか？',
      );
  String get leaveContent => _pick(
        '已确认的训练组会保留在训练记录里。',
        'Confirmed sets will be kept in your history.',
        '保存済みのセットはトレーニング記録に残ります。',
      );
  String get returnToWorkout => _pick('返回跟练', 'Resume', 'トレーニングへ戻る');
  String get endWorkout => _pick('结束跟练', 'End Workout', '終了する');
  String get setupTitle => _pick('跟练准备', 'Workout Setup', 'トレーニング準備');
  String get preparing => _pick('正在准备…', 'Preparing…', '準備中…');
  String get start => _pick('开始', 'Start', '開始');
  String get voiceSection => _pick('跟练语音', 'Guided Voice', 'ガイド音声');
  String get preview => _pick('试听口令', 'Preview Cues', '音声を試聴');
  String get stopPreview => _pick('停止试听', 'Stop Preview', '試聴を停止');
  String get groupsField => _pick('组数', 'Sets', 'セット数');
  String get perSetDuration => _pick('每组时长', 'Duration per set', '1セットの時間');
  String get perSideReps => _pick('每侧次数', 'Reps per side', '片側の回数');
  String get perSetReps => _pick('每组次数', 'Reps per set', '1セットの回数');
  String get restBetweenSets => _pick('组间休息', 'Rest between sets', 'セット間休息');
  String get secondsUnit => _pick('秒', 'sec', '秒');
  String get pace => _pick('跟练速度', 'Workout Pace', 'トレーニング速度');
  String get slowPace => _pick('慢 0.8×', 'Slow 0.8×', '遅め 0.8×');
  String get normalPace => _pick('标准 1.0×', 'Standard 1.0×', '標準 1.0×');
  String get fastPace => _pick('快 1.2×', 'Fast 1.2×', '速め 1.2×');
  String cycleSeconds(num value) => _pick(
        '每次约 ${_decimal(value)} 秒',
        '~${_decimal(value)} sec per rep',
        '1回あたり約${_decimal(value)}秒',
      );
  String inputRange(int min, int max) => _pick(
        '输入 $min–$max',
        'Enter $min–$max',
        '$min〜$maxを入力',
      );
  String get restoreVoice => _pick('恢复语音', 'Unmute', '音声を戻す');
  String get mute => _pick('静音', 'Mute', 'ミュート');
  String get preparePosition => _pick('准备就位', 'Get Ready', '準備する');
  String get switchToRight => _pick('换到右侧', 'Switch to Right Side', '右側へ切り替え');
  String get workoutDone => _pick('跟练结束', 'Workout Complete', 'トレーニング終了');
  String get prepareShort => _pick('准备', 'Ready', '準備');
  String groupProgress(int group, int total) => _pick(
        '第 $group / $total 组',
        'Set $group / $total',
        '第$group / $totalセット',
      );
  String leftGuided(int count) => _pick(
        '左侧已引导 $count 次',
        'Left side: $count reps guided',
        '左側 $count回ガイド済み',
      );
  String get rightSide => _pick('右侧', 'Right', '右側');
  String get leftSideText => _pick('左侧', 'Left', '左側');
  String guidedReps(int done, int target) => _pick(
        '已引导 $done / $target 次',
        'Guided $done / $target reps',
        '$done / $target回ガイド済み',
      );
  String get paused => _pick('已暂停', 'Paused', '一時停止');
  String savedGroups(int count) => _pick(
        '已保存 $count 组训练',
        '$count sets saved',
        '$countセット保存しました',
      );
  String nextGroup(int group) => _pick(
        '下一组为第 $group 组',
        'Next up: Set $group',
        '次のセットは第$groupセット',
      );
  String get switchCue => _pick(
        '换好支撑侧，再开始右侧。',
        'Set up on the other side, then start the right side.',
        '支える側を整え、右側を始めます。',
      );
  String get readyButton => _pick('已就位', 'In Position', '構えた');
  String get endSetEarly => _pick('提前结束本组', 'End Set Early', 'このセットを早く終える');
  String get exitedPose => _pick('已退出姿势', 'Exited Pose', '姿勢から抜けた');
  String get startRight => _pick('开始右侧', 'Start Right Side', '右側を開始');
  String get skipRest => _pick('跳过休息', 'Skip Rest', '休息をスキップ');
  String get resumeRest => _pick('继续休息', 'Resume Rest', '休息を再開');
  String get pauseRest => _pick('暂停休息', 'Pause Rest', '休息を一時停止');
  String get doneButton => _pick('完成', 'Done', '完了');
  String get resume => _pick('继续', 'Resume', '再開');
  String get pause => _pick('暂停', 'Pause', '一時停止');
  String get switchSideEarly => _pick('提前换侧', 'Switch Side Early', '早めに左右を替える');
  String remaining(int ms) =>
      '${_decimal(ms <= 3000 ? (ms / 100).ceil() / 10 : (ms / 1000).ceil())} $secondsUnit';
  String get actualCompleted => _pick('实际完成', 'Actual Completed', '実際の実施量');
  String get confirmError => _pick(
        '请填写完成量，或跳过本组。',
        'Enter the amount completed, or skip this set.',
        '実施量を入力するか、このセットをスキップしてください。',
      );
  String get saveError => _pick(
        '未能保存本组，请重试。',
        'Could not save this set. Please try again.',
        'このセットを保存できませんでした。もう一度お試しください。',
      );
  String get holdDuration => _pick('保持时长', 'Hold duration', '保持時間');
  String get completedReps => _pick('完成次数', 'Reps completed', '実施回数');
  String get saving => _pick('正在保存…', 'Saving…', '保存中…');
  String get confirmSet => _pick('确认本组', 'Confirm Set', 'このセットを確認');
  String get skipSet => _pick('跳过本组', 'Skip Set', 'このセットをスキップ');

  String get deleteConfirm => _pick('删除这组记录？', 'Delete this set?', 'このセットを削除しますか？');
  String get cancel => _pick('取消', 'Cancel', 'キャンセル');
  String get delete => _pick('删除', 'Delete', '削除');
  String get editorSaveError => _pick(
        '这次更改未保存，请重试。',
        'Changes were not saved. Please try again.',
        '変更を保存できませんでした。もう一度お試しください。',
      );
  String get editRecord => _pick('编辑记录', 'Edit Set', '記録を編集');
  String get left => _pick('左侧', 'Left', '左側');
  String get right => _pick('右侧', 'Right', '右側');
  String get leftShort => _pick('左', 'Left', '左');
  String get rightShort => _pick('右', 'Right', '右');
  String get onlyOneSide => _pick(
        '只练一侧时，另一侧留空。',
        'Leave the other side blank if you trained only one side.',
        '片側のみ行った場合は、反対側は空欄にしてください。',
      );
  String get repsLabel => _pick('次数', 'Reps', '回数');
  String get durationLabel => _pick('时长', 'Duration', '時間');
  String get stepsLabel => _pick('步数', 'Steps', '歩数');
  String measureFieldLabel(Measure measure) => switch (measure) {
        Measure.reps => repsLabel,
        Measure.seconds => durationLabel,
        Measure.steps => stepsLabel,
      };
  String get save => _pick('保存', 'Save', '保存');
  String get deleteSet => _pick('删除这组', 'Delete Set', 'このセットを削除');
  String get enterAtLeastOneSide => _pick(
        '请填写至少一侧',
        'Enter at least one side',
        '少なくとも片側を入力してください',
      );
  String enterLabel(String label) => _pick(
        '请输入$label',
        'Enter $label',
        '$labelを入力',
      );
  String get positiveInteger => _pick(
        '请输入正整数',
        'Enter a positive whole number',
        '正の整数を入力してください',
      );

  String get notTrained => _pick('未训练', 'Not trained', '未実施');
  String get notTrainedSplit => _pick(
        '未训练 · 分左右记录',
        'Not trained · logged per side',
        '未実施・左右別に記録',
      );
  String trainedSummary(int sessions, int groups, int amount, Measure measure) {
    final unitText = unit(measure);
    return switch (language) {
      AppLanguage.en =>
        'Trained $sessions times · $groups sets · $amount $unitText total',
      AppLanguage.ja =>
        '$sessions回実施・$groupsセット・合計$amount$unitText',
      _ => '练过 $sessions 次 · $groups 组 · 共 $amount $unitText',
    };
  }
  String sideTotals(int left, int right, Measure measure) {
    final unitText = unit(measure);
    return switch (language) {
      AppLanguage.en => 'Left $left $unitText · Right $right $unitText',
      AppLanguage.ja => '左$left$unitText・右$right$unitText',
      _ => '左 $left $unitText · 右 $right $unitText',
    };
  }
  String get totalReps => _pick('动作次数', 'Total reps', '合計回数');
  String get totalDuration => _pick('累计时长', 'Total duration', '累計時間');
  String get totalSteps => _pick('累计步数', 'Total steps', '累計歩数');
  String get sessionsStat => _pick('训练次数', 'Sessions', '実施回数');
  String get groupsStat => _pick('完成组数', 'Sets', 'セット数');
  String totalMeasureLabel(Measure measure) => switch (measure) {
        Measure.reps => totalReps,
        Measure.seconds => totalDuration,
        Measure.steps => totalSteps,
      };

  String trainingDays(int days, int sets) => _pick(
        '训练 $days 天 · $sets 组',
        '$days ${days == 1 ? 'day' : 'days'} · $sets ${sets == 1 ? 'set' : 'sets'}',
        '$days日・$setsセット',
      );
  String get selectYear => _pick('选择统计年份', 'Select year', '集計年を選択');
  String get pastYear => _pick('近一年', 'Past year', '過去1年間');
  String yearItem(int year) => _pick('$year 年', '$year', '$year年');
  String get allDates => _pick('全部日期', 'All dates', '全日付');
  String get heatmapHint => _pick(
        '左右滑动看更多，点方格看当天记录',
        'Swipe for more; tap a square for that day',
        '横にスワイプして表示、マスをタップして当日の記録へ',
      );
  String get dailySets => _pick('每日组数', 'Sets per day', '1日のセット数');
  String cellLabel(String day, int count) => _pick(
        '$day，$count 组',
        '$day, $count ${count == 1 ? 'set' : 'sets'}',
        '$day、$countセット',
      );

  String get languageLabel => _pick('语言', 'Language', '言語');
  String get systemDefault => _pick('跟随系统', 'System default', 'システム設定に従う');
  String get languageZh => _pick('简体中文', 'Chinese (Simplified)', '簡体字中国語');
  String get languageEn => _pick('English', 'English', '英語');
  String get languageJa => _pick('日本語', 'Japanese', '日本語');
  String get languageHint => _pick(
        '更改后立即生效',
        'Applies immediately',
        '変更はすぐに反映されます',
      );
  String get coachVoice => _pick('跟练语音', 'Coach voice', 'ガイド音声');
  String get voiceCues => _pick('语音提示', 'Voice cues', '音声ガイド');
  String get voiceCuesSubtitle => _pick(
        '跟练时播放口令',
        'Play spoken cues during workouts',
        'トレーニング中に音声を再生',
      );
  String get keepAwake => _pick(
        '跟练时屏幕常亮',
        'Keep screen awake during workouts',
        'トレーニング中は画面を消灯しない',
      );
  String get defaultWorkout => _pick(
        '默认跟练设置',
        'Default workout settings',
        'トレーニングの初期設定',
      );
  String get defaultGroups => _pick('默认组数', 'Default sets', '初期セット数');
  String get defaultRest => _pick('默认组间休息', 'Default rest', '初期セット間休息');
  String get defaultPace => _pick('默认速度', 'Default pace', '初期ペース');
  String get defaultsHint => _pick(
        '仅在没有上次跟练记录的动作中生效',
        'Used for exercises without a previous guided session',
        '過去のガイド記録がない動作に適用されます',
      );
  String get dataSection => _pick('数据', 'Data', 'データ');
  String recordSummary(int sets, int sessions) => _pick(
        '共 $sets 组记录 · $sessions 次训练',
        '$sets sets · $sessions sessions',
        '合計$setsセット・$sessions回',
      );
  String get clearHistory => _pick('清空训练记录', 'Clear workout history', 'トレーニング記録を消去');
  String get clearHistoryConfirm => _pick(
        '确定清空全部训练记录？',
        'Delete all workout history?',
        'すべてのトレーニング記録を消去しますか？',
      );
  String get clearHistoryContent => _pick(
        '此操作不可撤销。',
        'This cannot be undone.',
        'この操作は取り消せません。',
      );
  String get clear => _pick('清空', 'Clear', '消去');
  String get aboutSection => _pick('关于', 'About', 'このアプリについて');
  String get version => _pick('版本', 'Version', 'バージョン');
  String get offlineNote => _pick(
        '离线动作库与普通话语音包',
        'Offline exercise library with Mandarin voice cues',
        'オフライン動作ライブラリ・標準中国語音声付き',
      );
  String get voiceLanguageNote => _pick(
        '语音口令为普通话，界面文字支持多语言。',
        'Audio cues are in Mandarin; interface text supports multiple languages.',
        '音声ガイドは標準中国語です。画面表示は多言語に対応します。',
      );

  static String _decimal(num value) =>
      value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
}
