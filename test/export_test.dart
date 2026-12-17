import 'package:drift/native.dart';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:gymgress/data/db/database.dart';
import 'package:gymgress/data/export.dart';
import 'package:gymgress/data/workout_repository.dart';
import 'package:gymgress/l10n/l10n.dart';

SetValues wr(double w, int r) => (weightKg: w, reps: r, seconds: null);

final ru = lookupAppLocalizations(const Locale('ru'));

void main() {
  setUpAll(initializeDateFormatting);
  late AppDatabase db;
  late WorkoutRepository repo;
  final today = DateTime(2026, 12, 17);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = WorkoutRepository(db);
    await repo.setRest(4, false);
    await repo.setDayName(4, 'Спина');
    await repo.addToPlan(4, [1, 4]);
    await repo.addSet(DateTime(2026, 11, 5), 1, wr(40, 12));
    await repo.addSet(DateTime(2026, 12, 10), 1, wr(47.5, 12));
    await repo.addSet(today, 1, wr(50, 10));
    await repo.addSet(today, 1, wr(50, 8));
    await repo.addSet(today, 4, wr(24, 10));
  });
  tearDown(() => db.close());

  Future<String?> build(
    ExportRange range, {
    bool sets = true,
    bool compare = true,
    bool ask = false,
    DateTime? until,
    AppLocalizations? l,
  }) async => buildExport(
    l: l ?? ru,
    log: await repo.watchLog().first,
    plan: await repo.watchPlan().first,
    range: range,
    options: (sets: sets, compare: compare, ask: ask),
    until: until ?? today,
    weightStep: 1.25,
  );

  test('последняя тренировка: подходы и сравнение с прошлым разом', () async {
    expect(
      await build(ExportRange.last),
      '## Мои тренировки\n'
      '\n'
      '17.12, Спина\n'
      '- Тяга верхнего блока (тренажёр): 50×10, 50×8\n'
      '- Тяга гантели в наклоне (гантели): 24×10\n'
      '\n'
      '## Сравнение лучших подходов\n'
      '- Тяга верхнего блока: было 47,5 кг × 12 (10.12), стало 50 кг × 10 (17.12)\n'
      '- Тяга гантели в наклоне: делал один раз, 24 кг × 10',
    );
  });

  test('неделя не захватывает прошлую', () async {
    final text = await build(ExportRange.week, compare: false);
    expect(text, contains('Период: 14.12–17.12, тренировок: 1'));
    expect(text, isNot(contains('10.12')));
  });

  test('месяц сравнивает с последним разом до периода', () async {
    final text = await build(ExportRange.month);
    expect(text, contains('тренировок: 2'));
    expect(text, contains('было 40 кг × 12 (05.11), стало 50 кг × 10 (17.12)'));
  });

  test('без подходов остаётся только сводка по дню', () async {
    final text = await build(ExportRange.last, sets: false, compare: false);
    expect(text, '## Мои тренировки\n\n17.12, Спина\n- 2 упражнения, 3 подхода');
  });

  test('промпт содержит шаг веса и план с целями', () async {
    await repo.setTargets(4, 1, 3, 10, 12);
    final text = await build(ExportRange.last, ask: true);
    expect(text, startsWith('Ты опытный тренер'));
    expect(text, contains('шагом 1,25 кг'));
    expect(text, contains('- Чт, Спина: Тяга верхнего блока 3 × 10–12; Тяга гантели в наклоне'));
  });

  test('экспорт старой тренировки не видит более поздние', () async {
    final text = await build(ExportRange.last, until: DateTime(2026, 12, 10));
    expect(text, contains('10.12'));
    expect(text, isNot(contains('17.12')));
  });

  test('нет записей: null', () async {
    expect(await build(ExportRange.last, until: DateTime(2026, 10)), isNull);
    expect(await build(ExportRange.week, until: DateTime(2026, 11, 30)), isNull);
  });
}
