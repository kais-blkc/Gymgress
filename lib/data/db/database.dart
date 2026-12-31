import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'seed.dart';
import 'seed_keys.dart';
import 'tables.dart';

export 'tables.dart' show Equipment, MuscleGroup, TrackingType;

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Exercises,
    ProgramDays,
    ProgramDayGroups,
    ProgramExercises,
    Sessions,
    SessionExercises,
    WorkoutSets,
    SettingEntries,
    DayOverrides,
    PlanSnapshots,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'gymgress'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await batch((b) {
        b.insertAll(programDays, [
          for (var d = 1; d <= 7; d++)
            ProgramDaysCompanion.insert(weekday: Value(d)),
        ]);
        b.insertAll(exercises, [
          for (final (name, group, equipment, tracking) in seedExercises)
            ExercisesCompanion.insert(
              name: name,
              key: Value(seedExerciseKeys[name]),
              muscleGroup: group,
              equipment: equipment,
              tracking: tracking,
            ),
        ]);
      });
    },
    onUpgrade: (m, from, to) async {
      // Раньше остальных шагов: они читают упражнения уже по новой схеме.
      if (from < 5) await m.addColumn(exercises, exercises.useWeight);
      if (from < 2) {
        await m.createTable(dayOverrides);
        await m.createTable(planSnapshots);
      }
      if (from < 3) {
        await m.addColumn(exercises, exercises.key);
        await fillExerciseKeys();
        // До 1.4 приложение было только на русском: обновление не должно менять язык.
        // Экран первого запуска им тоже не нужен.
        for (final entry in const [
          SettingEntry(key: 'language', value: 'ru'),
          SettingEntry(key: 'onboarded', value: '1'),
        ]) {
          await into(settingEntries).insert(entry, mode: InsertMode.insertOrIgnore);
        }
      }
      if (from < 4) await addMissingSeedExercises();
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Проставляет ключи встроенным упражнениям из базы или копии старой версии.
  Future<void> fillExerciseKeys() async {
    for (final MapEntry(key: name, value: key) in seedExerciseKeys.entries) {
      await (update(exercises)
            ..where((t) => t.name.equals(name) & t.isCustom.equals(false) & t.key.isNull()))
          .write(ExercisesCompanion(key: Value(key)));
    }
  }

  /// Добавляет встроенные упражнения, появившиеся после создания базы или копии.
  /// Вызывать после [fillExerciseKeys].
  Future<void> addMissingSeedExercises() async {
    final present = {for (final e in await select(exercises).get()) e.key};
    await batch((b) {
      b.insertAll(exercises, [
        for (final (name, group, equipment, tracking) in seedExercises)
          if (!present.contains(seedExerciseKeys[name]))
            ExercisesCompanion.insert(
              name: name,
              key: Value(seedExerciseKeys[name]),
              muscleGroup: group,
              equipment: equipment,
              tracking: tracking,
            ),
      ]);
    });
  }

  Stream<List<ProgramDay>> watchProgramDays() => (select(
    programDays,
  )..orderBy([(t) => OrderingTerm.asc(t.weekday)])).watch();

  Stream<String?> watchSetting(String key) => (select(settingEntries)
        ..where((t) => t.key.equals(key)))
      .watchSingleOrNull()
      .map((row) => row?.value);

  Future<void> setSetting(String key, String value) => into(
    settingEntries,
  ).insertOnConflictUpdate(SettingEntry(key: key, value: value));
}
