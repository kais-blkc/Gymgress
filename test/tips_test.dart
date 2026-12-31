import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/data/db/database.dart';
import 'package:gymgress/data/progress.dart';
import 'package:gymgress/data/providers.dart';
import 'package:gymgress/data/tips.dart';
import 'package:gymgress/data/workout_repository.dart';
import 'package:gymgress/l10n/l10n.dart';

SetValues wr(double w, int r) => (weightKg: w, reps: r, seconds: null);

void main() {
  final ru = lookupAppLocalizations(const Locale('ru'));
  final today = DateTime(2026, 12, 31);

  /// Тренировки раз в неделю, последняя [ago] дней назад.
  String? tip(
    List<List<SetValues>> trainings, {
    TrackingType t = TrackingType.weightReps,
    bool useWeight = true,
    int? sets,
    int? goal,
    double step = 2.5,
    int ago = 7,
    List<ExerciseDay> earlier = const [],
  }) => tipFor(
    exercise: Exercise(
      id: 1,
      name: 'Тест',
      muscleGroup: MuscleGroup.back,
      equipment: Equipment.machine,
      tracking: t,
      useWeight: useWeight,
      isCustom: true,
      archived: false,
    ),
    days: [
      ...earlier,
      for (final (i, s) in trainings.indexed)
        (day: DateTime(2026, 12, 31 - ago - 7 * (trainings.length - 1 - i)), sets: s),
    ],
    target: ProgramExercise(id: 0, weekday: 1, exerciseId: 1, position: 0, targetSets: sets, targetRepsMax: goal),
    weightStep: step,
    today: today,
  )?.text(t, ru);

  final top = [wr(50, 12), wr(50, 12), wr(50, 12)];

  test('мало истории: молчим', () {
    expect(tip([top, top], goal: 12), isNull);
    expect(tip([top, top], goal: 12, ago: 60), isNull);
  });

  test('цель выполнена дважды: добавь вес', () {
    expect(tip([[wr(50, 10)], top, top], sets: 3, goal: 12), 'Пора добавить вес: попробуй 52,5 кг');
    // Подходов меньше цели, один подход недотянут, цель выполнена один раз.
    expect(tip([[wr(50, 10)], top, top], sets: 4, goal: 12), isNull);
    expect(tip([[wr(50, 10)], top, [wr(50, 12), wr(50, 11)]], goal: 12), isNull);
    expect(tip([[wr(47.5, 12)], [wr(50, 10)], top], goal: 12), isNull);
  });

  test('растёт: молчим', () {
    expect(tip([[wr(50, 8)], [wr(50, 9)], [wr(50, 10)]], goal: 12), isNull);
    expect(tip([[wr(50, 12)], [wr(52.5, 8)], [wr(52.5, 9)]], goal: 12), isNull);
  });

  test('большой шаг: сначала повторы, потом вес', () {
    expect(tip([[wr(10, 10)], [wr(10, 12)], [wr(10, 12)]], goal: 12), 'Цель выполнена 2 раза подряд. Попробуй по 15 повт.');
    expect(tip([[wr(10, 12)], [wr(10, 14)], [wr(10, 15)]], goal: 12), 'Пора добавить вес: попробуй 12,5 кг');
  });

  test('свой вес: повторы, потом доп. вес; без веса про него молчим', () {
    SetValues r(int n) => (weightKg: null, reps: n, seconds: null);
    expect(tip([[r(10)], [r(12)], [r(12)]], t: TrackingType.reps, goal: 12), contains('15 повт.'));
    expect(tip([[r(12)], [r(14)], [r(15)]], t: TrackingType.reps, goal: 12), 'Пора добавить вес: попробуй ещё 2,5 кг к своему');
    expect(tip([[r(12)], [r(14)], [r(15)]], t: TrackingType.reps, goal: 12, useWeight: false), isNull);
  });

  test('застой: конкретный следующий подход', () {
    final same = [wr(50, 10)];
    expect(tip([same, same, same]), '3 раза без роста. Попробуй 50 кг × 11');
    final uneven = [wr(50, 12), wr(50, 9)];
    expect(tip([uneven, uneven, uneven], goal: 12), '3 раза без роста. Дотяни все подходы до 12 повт.');
    const plank = [(weightKg: null, reps: null, seconds: 60)];
    expect(tip([plank, plank, plank], t: TrackingType.time), '3 раза без роста. Попробуй 1:05');
  });

  test('откат: сбавить один раз, а не по кругу', () {
    expect(tip([[wr(50, 10)], [wr(50, 8)], [wr(50, 7)]]), 'Два раза подряд слабее, чем раньше. Попробуй 45 кг вместо 50 кг');
    expect(tip([[wr(50, 10)], [wr(50, 8)], [wr(45, 10)]]), isNull);
    expect(tip([[wr(60, 10)], [wr(60, 8)], [wr(60, 7)]]), contains('55 кг вместо 60 кг'));
    // Одна слабая тренировка ещё не откат.
    expect(tip([[wr(50, 9)], [wr(50, 10)], [wr(50, 8)]]), isNull);
    // Для маленького веса шаг слишком крупный: без цифр.
    expect(tip([[wr(5, 10)], [wr(5, 8)], [wr(5, 7)]]), 'Два раза подряд слабее, чем раньше. Сделай полегче');
  });

  test('перерыв важнее всего и начинает счёт заново', () {
    expect(tip([top, top, top], goal: 12, ago: 21), 'Был перерыв. Начни полегче: 45 кг вместо 50 кг');
    expect(tip([top, top, top], goal: 12, ago: 20), 'Пора добавить вес: попробуй 52,5 кг');
    final old = [(day: DateTime(2026, 6, 1), sets: [wr(80, 10)])];
    expect(tip([[wr(60, 8)], [wr(60, 9)]], earlier: old), isNull);
  });

  group('на экранах', () {
    late AppDatabase db;
    late WorkoutRepository repo;
    final thu = [for (final d in [10, 17, 24, 31]) DateTime(2026, 12, d)];
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = WorkoutRepository(db, now: () => today);
      await repo.setRest(4, false);
      await repo.addToPlan(4, [1, 4]);
      for (final d in thu.take(3)) {
        await repo.addSet(d, 1, wr(50, 12));
      }
    });
    tearDown(() => db.close());

    test('цель из плана доходит и до начатой тренировки', () async {
      await repo.setTargets(4, 1, 1, 8, 12);
      var view = await repo.loadDay(today);
      expect(tipsBefore(view, await repo.watchHistory().first, today, 2.5)[1]!.kind, TipKind.addWeight);
      await repo.addSet(today, 1, wr(52.5, 8));
      view = await repo.loadDay(today);
      final history = await repo.watchHistory().first;
      // Сегодняшний подход не меняет совет, с которым пришли в зал.
      expect(tipsBefore(view, history, today, 2.5)[1]!.kind, TipKind.addWeight);
      final after = tipsAfter(view, history, today, 2.5);
      expect(after.tips, isEmpty);
      expect(after.askGoal, isFalse);
    });

    test('без цели просим её поставить; старый итог советов не даёт', () async {
      await repo.addSet(today, 1, wr(50, 12));
      final history = await repo.watchHistory().first;
      final after = tipsAfter(await repo.loadDay(today), history, today, 2.5);
      expect(after.askGoal, isTrue);
      expect(after.tips.single.tip.kind, TipKind.plateau);
      final old = tipsAfter(await repo.loadDay(thu[2]), history, thu[2], 2.5);
      expect(old.tips, isEmpty);
      expect(old.askGoal, isFalse);
    });

    test('выключатель хранится в настройках', () async {
      await db.setSetting(tipsSettingKey, '0');
      expect(await db.watchSetting(tipsSettingKey).first, '0');
    });
  });
}
