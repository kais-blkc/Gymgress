import 'dart:ui';

import 'package:gymgress/l10n/l10n.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/data/db/database.dart';
import 'package:gymgress/data/summary.dart';
import 'package:gymgress/data/workout_repository.dart';

SetValues wr(double w, int r) => (weightKg: w, reps: r, seconds: null);

final ru = lookupAppLocalizations(const Locale('ru'));

void main() {
  late AppDatabase db;
  late WorkoutRepository repo;
  final wed = DateTime(2026, 12, 16);
  final prevWed = DateTime(2026, 12, 9);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = WorkoutRepository(db);
    await repo.setRest(3, false);
    await repo.setDayName(3, 'Спина');
    await repo.addToPlan(3, [1, 4]);
  });
  tearDown(() => db.close());

  test('открытие дня показывает план и ничего не записывает', () async {
    final view = await repo.loadDay(wed);
    expect(view.name, 'Спина');
    expect(view.exercises.map((e) => e.exercise.id), [1, 4]);
    expect(await db.select(db.sessions).get(), isEmpty);
  });

  test('первый подход создаёт одну тренировку со всеми упражнениями плана', () async {
    await repo.addSet(wed, 4, wr(24, 12));
    await repo.addSet(wed, 4, wr(24, 10));
    expect(await db.select(db.sessions).get(), hasLength(1));
    final view = await repo.loadDay(wed);
    expect(view.exercises.map((e) => e.exercise.id), [1, 4]);
    expect(view.setCount, 2);
  });

  test('одновременные подходы не создают две тренировки', () async {
    await Future.wait([repo.addSet(wed, 1, wr(50, 12)), repo.addSet(wed, 1, wr(50, 12))]);
    expect(await db.select(db.sessions).get(), hasLength(1));
  });

  test('прошлый раз берётся из последней более ранней даты', () async {
    await repo.addSet(DateTime(2026, 12, 2), 1, wr(40, 12));
    await repo.addSet(prevWed, 1, wr(45, 10));
    await repo.addSet(DateTime(2026, 12, 23), 1, wr(99, 1));
    final e = (await repo.loadDay(wed)).exercises.first;
    expect(e.previous, [wr(45, 10)]);
  });

  test('подстановка: прошлый раз по номеру, потом последний подход, иначе пусто', () async {
    expect((await repo.loadDay(wed)).exercises.first.suggestion, isNull);
    await repo.addSet(prevWed, 1, wr(50, 12));
    await repo.addSet(prevWed, 1, wr(45, 10));
    expect((await repo.loadDay(wed)).exercises.first.suggestion, wr(50, 12));
    await repo.addSet(wed, 1, wr(52.5, 8));
    expect((await repo.loadDay(wed)).exercises.first.suggestion, wr(45, 10));
    await repo.addSet(wed, 1, wr(47.5, 9));
    expect((await repo.loadDay(wed)).exercises.first.suggestion, wr(47.5, 9));
  });

  test('вес убрали: записи целы, в новый подход не подставляется, можно вернуть', () async {
    await repo.addSet(prevWed, 1, wr(50, 12));
    await repo.setUseWeight(1, false);
    var e = (await repo.loadDay(wed)).exercises.first;
    expect(e.previous, [wr(50, 12)]);
    expect(e.suggestion, (weightKg: null, reps: 12, seconds: null));
    await repo.setUseWeight(1, true);
    e = (await repo.loadDay(wed)).exercises.first;
    expect(e.suggestion, wr(50, 12));
  });

  test('вес есть у всех встроенных, у своих по выбору', () async {
    expect((await db.select(db.exercises).get()).every((e) => e.useWeight), isTrue);
    final ids = [
      for (final t in TrackingType.values)
        await repo.createExercise(t.name, MuscleGroup.abs, Equipment.bodyweight, t),
    ];
    final own = {for (final e in await db.select(db.exercises).get()) e.id: e.useWeight};
    expect([for (final id in ids) own[id]], [true, false, false]);
  });

  test('дополнительный вес: сравнение и запись', () {
    const none = (weightKg: null, reps: 12, seconds: null);
    const plank = (weightKg: 10.0, reps: null, seconds: 90);
    expect(improvementOf(wr(10, 8), none, TrackingType.reps, ru), '+10 кг');
    expect(improvementOf(none, wr(10, 8), TrackingType.reps, ru), isNull);
    expect(isBetter(wr(0, 12), none, TrackingType.reps), isFalse);
    expect(formatSet(none, TrackingType.reps, ru), '12 повт.');
    expect(formatSet(wr(0, 12), TrackingType.weightReps, ru), '12 повт.');
    expect(formatSetShort(wr(10, 8), TrackingType.reps, ru), '10×8');
    expect(formatSet(plank, TrackingType.time, ru), '10 кг × 1:30');
  });

  test('удалённый подход восстанавливается на своё место', () async {
    await repo.addSet(wed, 1, wr(50, 12));
    await repo.addSet(wed, 1, wr(50, 11));
    final first = (await repo.loadDay(wed)).exercises.first.sets.first;
    await repo.deleteSet(first.id);
    await repo.restoreSet(first);
    expect((await repo.loadDay(wed)).exercises.first.sets.map((s) => s.reps), [12, 11]);
  });

  test('тренировка другого дня: можно, пока нет подходов', () async {
    final thu = DateTime(2026, 12, 17);
    expect(await repo.useTemplate(thu, 3), isTrue);
    var view = await repo.loadDay(thu);
    expect(view.name, 'Спина');
    expect(view.sourceWeekday, 3);
    await repo.addSet(thu, 1, wr(50, 12));
    expect(await repo.useTemplate(thu, 3), isFalse);
    view = await repo.loadDay(thu);
    expect(view.setCount, 1);
  });

  test('упражнение посреди тренировки добавляется в конец и не дублируется', () async {
    await repo.addSet(wed, 1, wr(50, 12));
    await repo.addExercisesToDay(wed, [37, 1]);
    expect((await repo.loadDay(wed)).exercises.map((e) => e.exercise.id), [1, 4, 37]);
  });

  test('итог: тоннаж и улучшения', () async {
    await repo.addSet(prevWed, 1, wr(50, 10));
    await repo.addSet(prevWed, 4, wr(24, 10));
    await repo.addSet(wed, 1, wr(50, 12));
    await repo.addSet(wed, 4, wr(22, 15));
    final view = await repo.loadDay(wed);
    expect(tonnageKg(view), 600 + 330);
    expect(improvements(view, ru).map((i) => i.delta), ['+2 повт.']);
  });

  test('улучшения для повторов и времени', () {
    expect(improvementOf((weightKg: null, reps: 9, seconds: null), (weightKg: null, reps: 8, seconds: null), TrackingType.reps, ru), '+1 повт.');
    expect(improvementOf((weightKg: null, reps: null, seconds: 50), (weightKg: null, reps: null, seconds: 45), TrackingType.time, ru), '+5 с');
    expect(improvementOf(wr(50, 10), wr(50, 10), TrackingType.weightReps, ru), isNull);
  });

  test('порядок в плане меняется', () async {
    final plan = (await repo.watchPlan().first)[2];
    await repo.reorderPlan(3, plan.exercises.reversed.map((e) => e.exercise.id).toList());
    expect((await repo.loadDay(wed)).exercises.map((e) => e.exercise.id), [4, 1]);
  });
}
