import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/data/backup.dart';
import 'package:gymgress/data/db/database.dart';
import 'package:gymgress/data/workout_repository.dart';

const SetValues set = (weightKg: 50, reps: 10, seconds: null);

void main() {
  late AppDatabase db;
  late WorkoutRepository repo;
  late DateTime now;
  final lastThu = DateTime(2026, 12, 10);
  final thu = DateTime(2026, 12, 17);
  final nextThu = DateTime(2026, 12, 24);

  setUp(() async {
    now = DateTime(2026, 12, 17, 18);
    db = AppDatabase(NativeDatabase.memory());
    repo = WorkoutRepository(db, now: () => now);
    await repo.setRest(4, false);
    await repo.setDayName(4, 'Спина');
    await repo.addToPlan(4, [1, 4]);
  });
  tearDown(() => db.close());

  Future<List<int>> idsOn(DateTime date) async =>
      [for (final e in (await repo.loadDay(date)).exercises) e.exercise.id];

  group('повтор и разовые правки', () {
    test('по умолчанию все недели одинаковые', () async {
      await repo.addToPlan(4, [2]);
      expect(await idsOn(thu), [1, 4, 2]);
      expect(await idsOn(nextThu), [1, 4, 2]);
      expect(await idsOn(DateTime(2027, 3, 4)), [1, 4, 2]);
    });

    test('«только эту» не задевает другие недели', () async {
      await repo.removeFromPlan(4, 1, only: thu);
      await repo.addToPlan(4, [2], only: thu);
      expect(await idsOn(thu), [4, 2]);
      expect(await idsOn(nextThu), [1, 4]);
    });

    test('«только следующую» не задевает текущую', () async {
      await repo.setRest(4, true, only: nextThu);
      expect(await idsOn(nextThu), isEmpty);
      expect(await idsOn(thu), [1, 4]);
      expect(await idsOn(DateTime(2026, 12, 31)), [1, 4]);
    });

    test('разовая правка главнее поздней правки шаблона', () async {
      await repo.removeFromPlan(4, 1, only: thu);
      await repo.addToPlan(4, [2]);
      expect(await idsOn(thu), [4]);
      expect(await idsOn(nextThu), [1, 4, 2]);
    });

    test('«вернуть как обычно»', () async {
      await repo.setRest(4, true, only: thu);
      await repo.resetDay(thu);
      expect(await idsOn(thu), [1, 4]);
    });

    test('название, цели, порядок и группы тоже бывают разовыми', () async {
      await repo.setDayName(4, 'Лёгкая', only: thu);
      await repo.setTargets(4, 1, 2, 15, 20, only: thu);
      await repo.reorderPlan(4, [4, 1], only: thu);
      await repo.toggleDayGroup(4, MuscleGroup.back, only: thu);
      final week = await repo.watchPlanWeek(DateTime(2026, 12, 14)).first;
      final only = week[3].only!, every = week[3].every;
      expect(only.day.name, 'Лёгкая');
      expect(only.exercises.map((e) => e.exercise.id), [4, 1]);
      expect(only.exercises.last.entry.targetSets, 2);
      expect(only.groups, {MuscleGroup.back});
      expect(every.day.name, 'Спина');
      expect(every.exercises.map((e) => e.exercise.id), [1, 4]);
      expect(every.exercises.first.entry.targetSets, isNull);
      expect(every.groups, isEmpty);
    });

    test('в неделе помечен только изменённый день', () async {
      await repo.setRest(4, true, only: thu);
      final week = await repo.watchWeek(DateTime(2026, 12, 14)).first;
      expect(week.map((d) => d.changed), [false, false, false, true, false, false, false]);
    });
  });

  group('прошлое', () {
    setUp(() => repo.addSet(DateTime(2026, 12, 1), 1, set));

    test('правка шаблона не меняет прошедшие дни', () async {
      await repo.addToPlan(4, [2]);
      await repo.setDayName(4, 'Новая');
      expect(await idsOn(lastThu), [1, 4]);
      expect((await repo.loadDay(lastThu)).name, 'Спина');
      expect(await idsOn(thu), [1, 4, 2]);
    });

    test('несколько поколений плана', () async {
      await repo.addToPlan(4, [2]);
      now = DateTime(2026, 12, 31, 10);
      await repo.removeFromPlan(4, 1);
      expect(await idsOn(lastThu), [1, 4]);
      expect(await idsOn(nextThu), [1, 4, 2]);
      expect(await idsOn(DateTime(2026, 12, 31)), [4, 2]);
    });

    test('пока нет ни одной прошлой тренировки, замораживать нечего', () async {
      await db.delete(db.sessions).go();
      await repo.addToPlan(4, [2]);
      expect(await db.select(db.planSnapshots).get(), isEmpty);
    });
  });

  group('начатая сегодня тренировка', () {
    setUp(() => repo.addSet(thu, 1, set));

    test('получает добавленное в план', () async {
      await repo.addToPlan(4, [2]);
      expect(await idsOn(thu), [1, 4, 2]);
    });

    test('теряет убранное, если по нему нет подходов', () async {
      await repo.removeFromPlan(4, 4);
      expect(await idsOn(thu), [1]);
    });

    test('не теряет упражнение с подходами', () async {
      await repo.removeFromPlan(4, 1);
      expect(await idsOn(thu), [1, 4]);
      expect((await repo.loadDay(thu)).setCount, 1);
    });

    test('не трогает добавленное вручную', () async {
      await repo.addExercisesToDay(thu, [3]);
      await repo.addToPlan(4, [2]);
      expect(await idsOn(thu), [1, 4, 3, 2]);
    });

    test('разовый отдых оставляет только записанное', () async {
      await repo.setRest(4, true, only: thu);
      expect(await idsOn(thu), [1]);
    });

    test('правка следующей недели её не касается', () async {
      await repo.setRest(4, true, only: nextThu);
      expect(await idsOn(thu), [1, 4]);
    });

    test('переименование дня доходит до неё', () async {
      await repo.setDayName(4, 'Тяжёлая');
      expect((await repo.loadDay(thu)).name, 'Тяжёлая');
    });

    test('чужую тренировку, взятую из другого дня, не трогает', () async {
      await db.delete(db.workoutSets).go();
      await repo.setRest(2, false);
      await repo.addToPlan(2, [5]);
      expect(await repo.useTemplate(thu, 2), isTrue);
      await repo.addToPlan(4, [2]);
      expect(await idsOn(thu), [5]);
    });
  });

  test('без подходов и упражнений начатая тренировка исчезает при разовом отдыхе', () async {
    final id = await repo.addSet(thu, 1, set);
    await repo.deleteSet(id);
    await repo.setRest(4, true, only: thu);
    expect(await db.select(db.sessions).get(), isEmpty);
  });

  group('бэкап', () {
    test('разовые правки и снимки попадают в копию', () async {
      await repo.addSet(lastThu, 1, set);
      await repo.addToPlan(4, [2]);
      await repo.setRest(4, true, only: nextThu);
      final bytes = await createBackup(db);
      final fresh = AppDatabase(NativeDatabase.memory());
      addTearDown(fresh.close);
      await restoreBackup(fresh, bytes);
      expect(await fresh.select(fresh.dayOverrides).get(), hasLength(1));
      expect(await fresh.select(fresh.planSnapshots).get(), hasLength(1));
      expect(utf8.decode(await createBackup(fresh)), utf8.decode(bytes));
    });

    test('копия из прошлой версии открывается', () async {
      final json = jsonDecode(utf8.decode(await createBackup(db))) as Map<String, dynamic>
        ..['format'] = 1
        ..remove('dayOverrides')
        ..remove('planSnapshots');
      await repo.setRest(4, true, only: nextThu);
      await restoreBackup(db, utf8.encode(jsonEncode(json)));
      expect(await idsOn(nextThu), [1, 4]);
    });

    test('битая разовая правка отклоняется целиком', () async {
      await repo.setRest(4, true, only: nextThu);
      final json = jsonDecode(utf8.decode(await createBackup(db))) as Map<String, dynamic>;
      (json['dayOverrides'] as List).first['data'] = '{}';
      await expectLater(
        restoreBackup(db, utf8.encode(jsonEncode(json))),
        throwsA(isA<BackupException>()),
      );
      expect(await idsOn(thu), [1, 4]);
    });
  });

  test('база первой версии обновляется без потери данных', () async {
    final dir = Directory.systemTemp.createTempSync('gymgress-migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/test.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    final oldRepo = WorkoutRepository(old, now: () => now);
    await oldRepo.addSet(lastThu, 1, set);
    await old.customStatement('DROP TABLE day_overrides');
    await old.customStatement('DROP TABLE plan_snapshots');
    await old.customStatement('ALTER TABLE exercises DROP COLUMN "key"');
    await old.customStatement('ALTER TABLE exercises DROP COLUMN use_weight');
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    expect(await upgraded.select(upgraded.workoutSets).get(), hasLength(1));
    expect(await upgraded.select(upgraded.dayOverrides).get(), isEmpty);
    expect(await upgraded.select(upgraded.planSnapshots).get(), isEmpty);
  });

  group('статусы дней на главном', () {
    Future<DayStatus> statusOn(DateTime date) async {
      final monday = DateTime(date.year, date.month, date.day - date.weekday + 1);
      return (await repo.watchWeek(monday).first)[date.weekday - 1].status;
    }

    test('без единой записи пропусков нет', () async {
      expect(await statusOn(lastThu), DayStatus.none);
    });

    test('тренировочный день без подходов после первой записи — пропущен', () async {
      await repo.addSet(DateTime(2026, 12, 3), 1, set);
      expect(await statusOn(lastThu), DayStatus.missed);
    });

    test('до первой записи, в день отдыха, сегодня и в будущем — не пропущен', () async {
      await repo.addSet(lastThu, 1, set);
      expect(await statusOn(DateTime(2026, 12, 3)), DayStatus.none);
      expect(await statusOn(DateTime(2026, 12, 15)), DayStatus.none);
      expect(await statusOn(thu), DayStatus.none);
      expect(await statusOn(nextThu), DayStatus.none);
    });

    test('сегодня: начата, после «Завершить» — готова', () async {
      await repo.addSet(thu, 1, set);
      expect(await statusOn(thu), DayStatus.started);
      await repo.finish((await repo.loadDay(thu)).session!.id);
      expect(await statusOn(thu), DayStatus.done);
    });

    test('прошедший день с подходами готов и без «Завершить»', () async {
      await repo.addSet(lastThu, 1, set);
      expect(await statusOn(lastThu), DayStatus.done);
    });
  });

  group('пустое приложение', () {
    test('план есть — не пустое', () async {
      expect(await repo.watchIsFresh().first, false);
    });

    test('ни плана, ни записей — пустое, запись это меняет', () async {
      await repo.setRest(4, true);
      expect(await repo.watchIsFresh().first, true);
      await repo.addSet(thu, 1, set);
      expect(await repo.watchIsFresh().first, false);
    });
  });

}
