import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'catalog.dart';
import 'l10n.dart';

class GuideSettings {
  const GuideSettings({
    required this.groups,
    required this.target,
    required this.restSeconds,
    required this.speed,
  });

  final int groups;
  final int target;
  final int restSeconds;
  final double speed;
}

class GuideSession {
  const GuideSession(this.id, this.exerciseId, this.startedAt, this.settings);

  factory GuideSession.fromRow(Map<String, Object?> row) => GuideSession(
        row['id'] as int,
        row['exercise_id'] as String,
        DateTime.fromMillisecondsSinceEpoch(row['started_at'] as int),
        GuideSettings(
          groups: row['planned_groups'] as int,
          target: row['target'] as int,
          restSeconds: row['rest_seconds'] as int,
          speed: (row['speed'] as num).toDouble(),
        ),
      );

  final int id;
  final String exerciseId;
  final DateTime startedAt;
  final GuideSettings settings;
}

class SetValues {
  const SetValues.single(int this.total)
      : left = null,
        right = null;

  const SetValues.sides({this.left, this.right}) : total = null;

  final int? total;
  final int? left;
  final int? right;

  bool fits(Exercise exercise) {
    bool positive(int? value) => value == null || value > 0;
    if (exercise.perSide) {
      return total == null &&
          (left != null || right != null) &&
          positive(left) &&
          positive(right);
    }
    return total != null && total! > 0 && left == null && right == null;
  }

  String format(Measure measure, [L? l10n]) {
    final l = l10n ?? const L(AppLanguage.zh);
    if (total case final value?) return l.amount(value, measure);
    return [
      if (left case final value?)
        '${l.leftShort} ${l.amount(value, measure)}',
      if (right case final value?)
        '${l.rightShort} ${l.amount(value, measure)}',
    ].join(l.language == AppLanguage.ja ? '・' : ' · ');
  }

  Map<String, Object?> toRow() => {
        'total': total,
        'left_value': left,
        'right_value': right,
      };
}

class TrainingSet {
  const TrainingSet(this.id, this.exerciseId, this.recordedAt, this.values,
      {this.sessionId, this.groupNumber});

  factory TrainingSet.fromRow(Map<String, Object?> row) {
    final total = row['total'] as int?;
    return TrainingSet(
      row['id'] as int,
      row['exercise_id'] as String,
      DateTime.fromMillisecondsSinceEpoch(row['recorded_at'] as int),
      total == null
          ? SetValues.sides(
              left: row['left_value'] as int?,
              right: row['right_value'] as int?,
            )
          : SetValues.single(total),
      sessionId: row['session_id'] as int?,
      groupNumber: row['group_number'] as int?,
    );
  }

  final int id;
  final String exerciseId;
  final DateTime recordedAt;
  final SetValues values;
  final int? sessionId;
  final int? groupNumber;

  DateTime get day =>
      DateTime(recordedAt.year, recordedAt.month, recordedAt.day);
}

typedef ExerciseHistory = ({Exercise exercise, List<TrainingSet> sets});
typedef HistoryEntry = ({
  Exercise exercise,
  GuideSession? session,
  List<TrainingSet> sets,
});
typedef DayHistory = ({DateTime date, List<HistoryEntry> exercises});

extension DayTotals on DayHistory {
  int get groups => exercises.fold(0, (sum, entry) => sum + entry.sets.length);
}

/// One session is one entry in the history, regardless of the number of sets.
class ExerciseStats {
  const ExerciseStats._({
    this.sessions = 0,
    this.groups = 0,
    this.amount = 0,
    this.left = 0,
    this.right = 0,
  });

  final int sessions;
  final int groups;
  final int amount;
  final int left;
  final int right;

  ExerciseStats _addEntry(HistoryEntry entry) {
    var total = amount;
    var l = left;
    var r = right;
    for (final set in entry.sets) {
      final values = set.values;
      l += values.left ?? 0;
      r += values.right ?? 0;
      total += values.total ?? (values.left ?? 0) + (values.right ?? 0);
    }
    return ExerciseStats._(
      sessions: sessions + 1,
      groups: groups + entry.sets.length,
      amount: total,
      left: l,
      right: r,
    );
  }
}

class TrainingLog extends ChangeNotifier {
  TrainingLog._(this._database, this._sets, this._sessions);

  final Database _database;
  final List<TrainingSet> _sets;
  final Map<int, GuideSession> _sessions;
  Map<String, ExerciseStats>? _stats;
  List<DayHistory>? _history;

  Set<ExerciseFamily> trainedFamiliesOn(DateTime day) => {
        for (final record in history)
          if (record.date == day)
            for (final entry in record.exercises) ...[
              entry.exercise.family,
              if (entry.exercise.alsoIn case final other?) other,
            ],
      };

  ExerciseStats statsFor(Exercise exercise) {
    final stats = _stats ??= _summarize();
    return stats[exercise.id] ?? const ExerciseStats._();
  }

  Map<String, ExerciseStats> _summarize() {
    final result = <String, ExerciseStats>{};
    for (final day in history) {
      for (final entry in day.exercises) {
        final id = entry.exercise.id;
        result[id] = (result[id] ?? const ExerciseStats._())._addEntry(entry);
      }
    }
    return result;
  }

  void _setsChanged() {
    _stats = null;
    _history = null;
    notifyListeners();
  }

  static Future<void> _addGuideTables(Database database) async {
    await database.execute('''
      CREATE TABLE guide_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id TEXT NOT NULL,
        started_at INTEGER NOT NULL,
        planned_groups INTEGER NOT NULL CHECK (planned_groups > 0),
        target INTEGER NOT NULL CHECK (target > 0),
        rest_seconds INTEGER NOT NULL CHECK (rest_seconds >= 0),
        speed REAL NOT NULL CHECK (speed > 0)
      )
    ''');
    await database.execute(
      'ALTER TABLE training_sets ADD COLUMN session_id INTEGER REFERENCES guide_sessions(id)',
    );
    await database.execute('''
      ALTER TABLE training_sets ADD COLUMN group_number INTEGER CHECK (
        (session_id IS NULL AND group_number IS NULL) OR
        (session_id IS NOT NULL AND group_number IS NOT NULL AND group_number > 0)
      )
    ''');
    await database.execute(
      'CREATE UNIQUE INDEX guide_set_number ON training_sets(session_id, group_number)',
    );
  }

  static Future<TrainingLog> open({
    DatabaseFactory? factory,
    String? databasePath,
  }) async {
    final databaseFactoryToUse = factory ?? databaseFactory;
    final location = databasePath ??
        path.join(
          await databaseFactoryToUse.getDatabasesPath(),
          'training.sqlite',
        );
    final database = await databaseFactoryToUse.openDatabase(
      location,
      options: OpenDatabaseOptions(
        version: 2,
        onConfigure: (database) => database.execute('PRAGMA foreign_keys = ON'),
        onUpgrade: (database, oldVersion, _) async {
          if (oldVersion < 2) await _addGuideTables(database);
        },
        onCreate: (database, _) async {
          await database.execute('''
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
          ''');
          await _addGuideTables(database);
        },
      ),
    );
    try {
      final rows = await database.query(
        'training_sets',
        orderBy: 'recorded_at DESC, id DESC',
      );
      final sessionRows = await database.query('guide_sessions', orderBy: 'id');
      return TrainingLog._(
        database,
        rows.map(TrainingSet.fromRow).toList(),
        {
          for (final row in sessionRows)
            row['id'] as int: GuideSession.fromRow(row)
        },
      );
    } catch (_) {
      await database.close();
      rethrow;
    }
  }

  ExerciseHistory? get latest {
    for (final set in _sets) {
      if (ExerciseCatalog.find(set.exerciseId) case final exercise?) {
        return (
          exercise: exercise,
          sets: setsForEntry(exercise, set.day, set.sessionId)
        );
      }
    }
    return null;
  }

  List<TrainingSet> latestSetsFor(Exercise exercise) {
    for (final set in _sets) {
      if (set.exerciseId == exercise.id) {
        return setsForEntry(exercise, set.day, set.sessionId);
      }
    }
    return const [];
  }

  List<TrainingSet> setsOn(Exercise exercise, DateTime day) => _sets.reversed
      .where((set) => set.exerciseId == exercise.id && set.day == day)
      .toList();

  List<TrainingSet> setsForEntry(
      Exercise exercise, DateTime day, int? sessionId) {
    if (sessionId == null) {
      return setsOn(exercise, day)
          .where((set) => set.sessionId == null)
          .toList();
    }
    return _sets
        .where((set) =>
            set.sessionId == sessionId && set.exerciseId == exercise.id)
        .toList()
      ..sort((a, b) => a.groupNumber!.compareTo(b.groupNumber!));
  }

  List<DayHistory> get history => _history ??= _groupHistory();

  List<DayHistory> _groupHistory() {
    final days = <DateTime, Map<(Exercise, int?), List<TrainingSet>>>{};
    for (final set in _sets) {
      final exercise = ExerciseCatalog.find(set.exerciseId);
      if (exercise == null) continue;
      final started = _sessions[set.sessionId]?.startedAt ?? set.recordedAt;
      final date = DateTime(started.year, started.month, started.day);
      final day = days.putIfAbsent(date, () => {});
      day.putIfAbsent((exercise, set.sessionId), () => []).add(set);
    }
    final dates = days.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final date in dates)
        (
          date: date,
          exercises: [
            for (final item in days[date]!.entries)
              (
                exercise: item.key.$1,
                session: _sessions[item.key.$2],
                sets: item.key.$2 == null
                    ? item.value.reversed.toList()
                    : (item.value.toList()
                      ..sort(
                          (a, b) => a.groupNumber!.compareTo(b.groupNumber!))),
              ),
          ],
        ),
    ];
  }

  GuideSettings? lastGuideSettings(Exercise exercise) {
    GuideSession? last;
    for (final session in _sessions.values) {
      if (session.exerciseId == exercise.id &&
          (last == null || session.id > last.id)) {
        last = session;
      }
    }
    return last?.settings;
  }

  Future<int> startGuide(Exercise exercise, GuideSettings settings) async {
    if (settings.groups <= 0 ||
        settings.target <= 0 ||
        settings.restSeconds < 0 ||
        !settings.speed.isFinite ||
        settings.speed <= 0) {
      throw ArgumentError('Invalid guide settings');
    }
    final now = DateTime.now();
    final id = await _database.insert('guide_sessions', {
      'exercise_id': exercise.id,
      'started_at': now.millisecondsSinceEpoch,
      'planned_groups': settings.groups,
      'target': settings.target,
      'rest_seconds': settings.restSeconds,
      'speed': settings.speed,
    });
    _sessions[id] = GuideSession(id, exercise.id, now, settings);
    notifyListeners();
    return id;
  }

  Future<void> confirmGuideSet({
    required int sessionId,
    required int groupNumber,
    required Exercise exercise,
    required SetValues values,
  }) async {
    _validate(exercise, values);
    final session = _sessions[sessionId];
    if (session == null ||
        session.exerciseId != exercise.id ||
        groupNumber < 1 ||
        groupNumber > session.settings.groups) {
      throw ArgumentError('Invalid session or group number');
    }
    final now = DateTime.now();
    final id = await _database.transaction<int?>((txn) async {
      final existing = await txn.query('training_sets',
          columns: ['id'],
          where: 'session_id = ? AND group_number = ?',
          whereArgs: [sessionId, groupNumber],
          limit: 1);
      if (existing.isNotEmpty) return null;
      return txn.insert('training_sets', {
        'exercise_id': exercise.id,
        'recorded_at': now.millisecondsSinceEpoch,
        'session_id': sessionId,
        'group_number': groupNumber,
        ...values.toRow(),
      });
    });
    if (id != null) {
      _insertSet(TrainingSet(id, exercise.id, now, values,
          sessionId: sessionId, groupNumber: groupNumber));
    }
  }

  Future<void> add(Exercise exercise, SetValues values) async {
    _validate(exercise, values);
    final now = DateTime.now();
    final id = await _database.insert('training_sets', {
      'exercise_id': exercise.id,
      'recorded_at': now.millisecondsSinceEpoch,
      ...values.toRow(),
    });
    _insertSet(TrainingSet(id, exercise.id, now, values));
  }

  void _insertSet(TrainingSet set) {
    _sets.add(set);
    _sets.sort((a, b) {
      final byTime = b.recordedAt.compareTo(a.recordedAt);
      return byTime == 0 ? b.id.compareTo(a.id) : byTime;
    });
    _setsChanged();
  }

  Future<void> edit(TrainingSet set, SetValues values) async {
    final exercise = ExerciseCatalog.find(set.exerciseId);
    if (exercise == null) throw StateError('Exercise is unavailable');
    _validate(exercise, values);
    final updated = await _database.update(
      'training_sets',
      values.toRow(),
      where: 'id = ?',
      whereArgs: [set.id],
    );
    if (updated == 0) throw StateError('Training set is unavailable');
    final index = _sets.indexWhere((entry) => entry.id == set.id);
    _sets[index] = TrainingSet(set.id, set.exerciseId, set.recordedAt, values,
        sessionId: set.sessionId, groupNumber: set.groupNumber);
    _setsChanged();
  }

  Future<void> remove(TrainingSet set) async {
    await _database.delete(
      'training_sets',
      where: 'id = ?',
      whereArgs: [set.id],
    );
    _sets.removeWhere((entry) => entry.id == set.id);
    _setsChanged();
  }

  int get setsCount => _sets.length;

  int get sessionsCount => _sessions.values
      .where((session) => _sets.any((set) => set.sessionId == session.id))
      .length;

  Future<void> clearAll() async {
    await _database.transaction((txn) async {
      await txn.delete('training_sets');
      await txn.delete('guide_sessions');
    });
    _sets.clear();
    _sessions.clear();
    _setsChanged();
  }

  Future<void> close() async {
    await _database.close();
    dispose();
  }

  void _validate(Exercise exercise, SetValues values) {
    if (!values.fits(exercise)) {
      throw ArgumentError('Invalid values for ${exercise.id}');
    }
  }
}
