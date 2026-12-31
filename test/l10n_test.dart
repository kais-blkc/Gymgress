import 'dart:ui';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/data/db/database.dart';
import 'package:gymgress/data/db/seed_keys.dart';
import 'package:gymgress/data/export.dart';
import 'package:gymgress/data/summary.dart';
import 'package:gymgress/data/workout_repository.dart';
import 'package:gymgress/l10n/l10n.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final ru = lookupAppLocalizations(const Locale('ru'));
  final en = lookupAppLocalizations(const Locale('en'));
  final tr = lookupAppLocalizations(const Locale('tr'));

  Exercise ex(String name, {String? key, bool custom = false}) => Exercise(
    id: 1,
    name: name,
    key: key,
    muscleGroup: MuscleGroup.chest,
    equipment: Equipment.barbell,
    tracking: TrackingType.weightReps,
    useWeight: true,
    isCustom: custom,
    archived: false,
  );

  setUpAll(initializeDateFormatting);

  test('у каждого встроенного упражнения есть перевод', () {
    expect(exerciseTranslations.keys.toSet(), seedExerciseKeys.values.toSet());
  });

  test('название по языку, своё упражнение не переводится', () {
    final plank = ex('Планка', key: 'plank');
    expect([plank.title(ru), plank.title(en), plank.title(tr)], ['Планка', 'Plank', 'Plank']);
    expect(ex('Моя тяга', custom: true).title(en), 'Моя тяга');
  });

  test('поиск идёт по всем языкам', () {
    final pushUp = ex('Отжимания от пола', key: 'push_up');
    for (final q in ['отжим', 'push', 'PUSH-UP', 'şınav', 'sinav', 'ŞINAV']) {
      expect(pushUp.matches(q), isTrue, reason: q);
    }
    expect(pushUp.matches('приседания'), isFalse);
    expect(ex('Жим', custom: true).matches('жим'), isTrue);
  });

  test('десятичный разделитель и единицы', () {
    const set = (weightKg: 47.5, reps: 10, seconds: null);
    expect(formatSet(set, TrackingType.weightReps, ru), '47,5 кг × 10');
    expect(formatSet(set, TrackingType.weightReps, en), '47.5 kg × 10');
    expect(formatSet(set, TrackingType.weightReps, tr), '47,5 kg × 10');
  });

  test('множественное число', () {
    expect([for (final n in [1, 2, 5, 21]) ru.setsCount(n)], ['1 подход', '2 подхода', '5 подходов', '21 подход']);
    expect([en.setsCount(1), en.setsCount(2)], ['1 set', '2 sets']);
    expect([tr.exercisesCount(1), tr.exercisesCount(5)], ['1 egzersiz', '5 egzersiz']);
  });

  for (final l in [en, tr]) {
    test('экспорт целиком на языке ${l.localeName}', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = WorkoutRepository(db);
      await repo.setRest(4, false);
      await repo.addToPlan(4, [1, 4]);
      await repo.addSet(DateTime(2026, 12, 10), 1, (weightKg: 47.5, reps: 12, seconds: null));
      await repo.addSet(DateTime(2026, 12, 17), 1, (weightKg: 50.0, reps: 10, seconds: null));
      await repo.addSet(DateTime(2026, 12, 17), 4, (weightKg: 24.0, reps: 10, seconds: null));
      final text = buildExport(
        log: await repo.watchLog().first,
        plan: await repo.watchPlan().first,
        range: ExportRange.last,
        options: (sets: true, compare: true, ask: true),
        until: DateTime(2026, 12, 17),
        weightStep: 1.25,
        l: l,
      )!;
      expect(text, isNot(matches(RegExp('[а-яА-ЯёЁ]'))));
      expect(text, contains(l.exMyWorkouts));
      expect(text, contains(l.exMyPlan));
    });
  }
}
