import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/data/db/database.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('новая база: 7 дней отдыха и справочник упражнений', () async {
    final days = await db.watchProgramDays().first;
    expect(days.map((d) => d.weekday), [1, 2, 3, 4, 5, 6, 7]);
    expect(days.every((d) => d.isRest), isTrue);
    final exercises = await db.select(db.exercises).get();
    expect(exercises.map((e) => e.muscleGroup).toSet(), MuscleGroup.values.toSet());
  });

  test('настройка сохраняется и перезаписывается', () async {
    await db.setSetting('theme', 'dark');
    await db.setSetting('theme', 'light');
    expect(await db.watchSetting('theme').first, 'light');
  });

  test('правка программы не трогает историю', () async {
    final id = await db.into(db.sessions).insert(SessionsCompanion.insert(
      day: '2026-12-16',
      name: const Value('Спина'),
      sourceWeekday: const Value(3),
      startedAt: DateTime(2026, 12, 16),
    ));
    await (db.update(db.programDays)..where((t) => t.weekday.equals(3)))
        .write(const ProgramDaysCompanion(name: Value('Ноги')));
    final session = await (db.select(db.sessions)..where((t) => t.id.equals(id))).getSingle();
    expect(session.name, 'Спина');
  });

  test('удаление тренировки удаляет её упражнения и подходы', () async {
    final s = await db.into(db.sessions).insert(SessionsCompanion.insert(
      day: '2026-12-16', startedAt: DateTime(2026, 12, 16)));
    final se = await db.into(db.sessionExercises).insert(
      SessionExercisesCompanion.insert(sessionId: s, exerciseId: 1, position: 0));
    await db.into(db.workoutSets).insert(WorkoutSetsCompanion.insert(
      sessionExerciseId: se, position: 0,
      weightKg: const Value(50), reps: const Value(12)));
    await (db.delete(db.sessions)..where((t) => t.id.equals(s))).go();
    expect(await db.select(db.sessionExercises).get(), isEmpty);
    expect(await db.select(db.workoutSets).get(), isEmpty);
  });
}
