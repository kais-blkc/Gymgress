import 'dart:ui';

import 'package:gymgress/l10n/l10n.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/data/db/database.dart';
import 'package:gymgress/data/progress.dart';
import 'package:gymgress/data/workout_repository.dart';

SetValues wr(double w, int r) => (weightKg: w, reps: r, seconds: null);

final ru = lookupAppLocalizations(const Locale('ru'));

void main() {
  const ex = Exercise(
    id: 1,
    name: 'Тяга',
    muscleGroup: MuscleGroup.back,
    equipment: Equipment.machine,
    tracking: TrackingType.weightReps,
    useWeight: true,
    isCustom: false,
    archived: false,
  );
  ExerciseDay day(int m, int d, double w, int r) =>
      (day: DateTime(2026, m, d), sets: [wr(w, r)]);
  final today = DateTime(2026, 12, 17); // четверг

  test('границы периодов', () {
    expect(ProgressPeriod.month.buckets(today).first, DateTime(2026, 11, 23));
    expect(ProgressPeriod.quarter.buckets(today).first, DateTime(2026, 9, 28));
    expect(ProgressPeriod.year.buckets(today).first, DateTime(2026));
    expect(ProgressPeriod.year.buckets(DateTime(2026, 2, 3)).first, DateTime(2025, 3));
  });

  test('рекорд: первый раз и повтор результата не считаются', () {
    final h = ExerciseHistory(ex, [
      day(11, 30, 40, 10),
      day(12, 3, 40, 10),
      day(12, 7, 42.5, 8),
      day(12, 10, 42.5, 10),
      day(12, 14, 40, 15),
    ]);
    expect(h.recordsSince(DateTime(2026, 11)), 2);
    expect(h.recordsSince(DateTime(2026, 12, 10)), 1);
    expect(h.record!.set, wr(42.5, 10));
    expect(h.record!.day, DateTime(2026, 12, 10));
  });

  test('прирост считается от лучшего до периода', () {
    final h = ExerciseHistory(ex, [day(10, 1, 50, 10), day(12, 1, 45, 10), day(12, 15, 52.5, 8)]);
    expect(h.gainSince(DateTime(2026, 11, 23), ru), '+2,5 кг');
  });

  test('без истории до периода прирост от первого дня, при спаде прироста нет', () {
    final grew = ExerciseHistory(ex, [day(12, 1, 40, 10), day(12, 15, 45, 10)]);
    expect(grew.gainSince(DateTime(2026, 11, 23), ru), '+5 кг');
    final fell = ExerciseHistory(ex, [day(10, 1, 50, 10), day(12, 15, 45, 10)]);
    expect(fell.gainSince(DateTime(2026, 11, 23), ru), isNull);
  });

  test('сводка раскладывает тоннаж по неделям и не берёт будущее', () {
    final s = summarize([
      ExerciseHistory(ex, [day(11, 23, 10, 10), day(12, 14, 20, 10), day(12, 30, 99, 10)]),
    ], ProgressPeriod.month, today);
    expect(s.bars, [100, 0, 0, 200]);
    expect(s.tonnageKg, 300);
    expect(s.workouts, 2);
    expect(s.changePercent, isNull);
  });

  test('сравнение с прошлым периодом берёт отрезок той же длины', () {
    // Текущий: 23 ноя - 17 дек. Прошлый: 26 окт - 19 ноя, 20 ноя уже не входит.
    final s = summarize([
      ExerciseHistory(ex, [day(10, 26, 10, 10), day(11, 20, 50, 10), day(12, 1, 15, 10)]),
    ], ProgressPeriod.month, today);
    expect(s.changePercent, 50);
  });

  test('история из базы: по дням, без пустых упражнений', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = WorkoutRepository(db);
    await repo.setRest(3, false);
    await repo.addToPlan(3, [1, 4]);
    await repo.addSet(DateTime(2026, 12, 16), 1, wr(45, 10));
    await repo.addSet(DateTime(2026, 12, 16), 1, wr(45, 8));
    await repo.addSet(DateTime(2026, 12, 9), 1, wr(40, 12));
    final history = await repo.watchHistory().first;
    expect(history.map((h) => h.exercise.id), [1]);
    expect(history.single.days.map((d) => d.day), [DateTime(2026, 12, 9), DateTime(2026, 12, 16)]);
    expect(history.single.days.last.sets, [wr(45, 10), wr(45, 8)]);
  });
}
