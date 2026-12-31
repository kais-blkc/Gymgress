import 'dart:convert';

import 'package:drift/drift.dart';

import 'db/database.dart';
import 'plan_json.dart';

enum BackupError { notBackup, newerVersion, corrupted }

/// Ошибка, причину которой можно показать пользователю.
class BackupException implements Exception {
  const BackupException(this.error);
  final BackupError error;
  @override
  String toString() => 'BackupException(${error.name})';
}

// 2: добавились разовые правки дней и снимки плана.
const _format = 2;

Future<Uint8List> createBackup(AppDatabase db) => db.transaction(() async {
  List<Map<String, dynamic>> dump(List<DataClass> rows) =>
      [for (final r in rows) r.toJson()];
  final json = {
    'app': 'gymgress',
    'format': _format,
    'exercises': dump(await db.select(db.exercises).get()),
    'programDays': dump(await db.select(db.programDays).get()),
    'programDayGroups': dump(await db.select(db.programDayGroups).get()),
    'programExercises': dump(await db.select(db.programExercises).get()),
    'sessions': dump(await db.select(db.sessions).get()),
    'sessionExercises': dump(await db.select(db.sessionExercises).get()),
    'workoutSets': dump(await db.select(db.workoutSets).get()),
    'settings': dump(await db.select(db.settingEntries).get()),
    'dayOverrides': dump(await db.select(db.dayOverrides).get()),
    'planSnapshots': dump(await db.select(db.planSnapshots).get()),
  };
  return utf8.encode(jsonEncode(json));
});

/// Заменяет все данные содержимым копии. Файл сначала разбирается целиком,
/// а запись идёт одной транзакцией: при любой ошибке база остаётся как была.
Future<void> restoreBackup(AppDatabase db, Uint8List bytes) async {
  final Object? root;
  try {
    root = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    throw const BackupException(BackupError.notBackup);
  }
  if (root is! Map<String, dynamic> || root['app'] != 'gymgress') {
    throw const BackupException(BackupError.notBackup);
  }
  final format = root['format'];
  if (format is int && format > _format) {
    throw const BackupException(BackupError.newerVersion);
  }

  List<T> read<T>(String key, T Function(Map<String, dynamic>) parse) => [
    for (final row in (root as Map<String, dynamic>)[key] as List)
      parse(row as Map<String, dynamic>),
  ];
  final List<Exercise> exercises;
  final List<ProgramDay> days;
  final List<ProgramDayGroup> groups;
  final List<ProgramExercise> planned;
  final List<Session> sessions;
  final List<SessionExercise> sessionExercises;
  final List<WorkoutSet> sets;
  final List<SettingEntry> settings;
  final List<DayOverride> overrides;
  final List<PlanSnapshot> snapshots;
  try {
    exercises = read(
      'exercises',
      // В копиях до 1.6 флага веса нет.
      (row) => Exercise.fromJson({'useWeight': true, ...row}),
    );
    days = read('programDays', ProgramDay.fromJson);
    groups = read('programDayGroups', ProgramDayGroup.fromJson);
    planned = read('programExercises', ProgramExercise.fromJson);
    sessions = read('sessions', Session.fromJson);
    sessionExercises = read('sessionExercises', SessionExercise.fromJson);
    sets = read('workoutSets', WorkoutSet.fromJson);
    settings = read('settings', SettingEntry.fromJson);
    overrides = format == 1 ? [] : read('dayOverrides', DayOverride.fromJson);
    snapshots = format == 1 ? [] : read('planSnapshots', PlanSnapshot.fromJson);
    for (final s in sessions) {
      DateTime.parse(s.day);
    }
    for (final o in overrides) {
      decodePlanDay(DateTime.parse(o.day).weekday, o.data, const {});
    }
    for (final s in snapshots) {
      DateTime.parse(s.untilDay);
      decodePlanDay(s.weekday, s.data, const {});
    }
  } catch (_) {
    throw const BackupException(BackupError.corrupted);
  }
  if ({for (final d in days) d.weekday}.difference({1, 2, 3, 4, 5, 6, 7}).isNotEmpty ||
      days.length != 7) {
    throw const BackupException(BackupError.corrupted);
  }

  try {
    await db.transaction(() async {
      // Сначала зависимые таблицы, вставка в обратном порядке.
      // В копиях до 1.4 этих настроек нет: оставляем текущие.
      final kept = await (db.select(db.settingEntries)
            ..where((t) => t.key.isIn(['language', 'onboarded'])))
          .get();
      await db.delete(db.workoutSets).go();
      await db.delete(db.sessionExercises).go();
      await db.delete(db.sessions).go();
      await db.delete(db.programExercises).go();
      await db.delete(db.programDayGroups).go();
      await db.delete(db.programDays).go();
      await db.delete(db.exercises).go();
      await db.delete(db.settingEntries).go();
      await db.delete(db.dayOverrides).go();
      await db.delete(db.planSnapshots).go();
      await db.batch((b) {
        b.insertAll(db.dayOverrides, overrides);
        b.insertAll(db.planSnapshots, snapshots);
        b.insertAll(db.exercises, exercises);
        b.insertAll(db.programDays, days);
        b.insertAll(db.programDayGroups, groups);
        b.insertAll(db.programExercises, planned);
        b.insertAll(db.sessions, sessions);
        b.insertAll(db.sessionExercises, sessionExercises);
        b.insertAll(db.workoutSets, sets);
        b.insertAll(db.settingEntries, settings);
      });
      await db.fillExerciseKeys();
      await db.addMissingSeedExercises();
      for (final entry in kept) {
        await db.into(db.settingEntries).insert(entry, mode: InsertMode.insertOrIgnore);
      }
    });
  } catch (_) {
    throw const BackupException(BackupError.corrupted);
  }
}
