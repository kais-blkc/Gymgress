import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'seed.dart';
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
  int get schemaVersion => 2;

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
              muscleGroup: group,
              equipment: equipment,
              tracking: tracking,
            ),
        ]);
      });
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(dayOverrides);
        await m.createTable(planSnapshots);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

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
