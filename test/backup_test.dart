import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/data/backup.dart';
import 'package:gymgress/data/db/database.dart';
import 'package:gymgress/data/workout_repository.dart';

void main() {
  late AppDatabase db;
  late WorkoutRepository repo;
  late Uint8List backup;
  final day = DateTime(2026, 12, 16);
  const SetValues set = (weightKg: 47.5, reps: 10, seconds: null);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = WorkoutRepository(db);
    await repo.setRest(3, false);
    await repo.setDayName(3, 'Спина');
    await repo.toggleDayGroup(3, MuscleGroup.back);
    await repo.addToPlan(3, [1, 4]);
    await repo.createExercise('Планка', MuscleGroup.abs, Equipment.bodyweight, TrackingType.time);
    await repo.addSet(day, 1, set);
    await db.setSetting('theme', 'dark');
    backup = await createBackup(db);
  });
  tearDown(() => db.close());

  Uint8List edited(void Function(Map<String, dynamic>) change) {
    final json = jsonDecode(utf8.decode(backup)) as Map<String, dynamic>;
    change(json);
    return utf8.encode(jsonEncode(json));
  }

  Future<void> expectRejectedAndUntouched(Uint8List bytes) async {
    final before = utf8.decode(await createBackup(db));
    await expectLater(restoreBackup(db, bytes), throwsA(isA<BackupException>()));
    expect(utf8.decode(await createBackup(db)), before);
  }

  test('копия восстанавливается в чистое приложение один в один', () async {
    final fresh = AppDatabase(NativeDatabase.memory());
    addTearDown(fresh.close);
    await restoreBackup(fresh, backup);
    expect(utf8.decode(await createBackup(fresh)), utf8.decode(backup));
    final view = await WorkoutRepository(fresh).loadDay(day);
    expect(view.name, 'Спина');
    expect(view.exercises.first.sets.map(valuesOf), [set]);
  });

  test('восстановление заменяет данные, а не смешивает', () async {
    await repo.addSet(day, 1, set);
    await repo.addSet(DateTime(2026, 12, 9), 4, set);
    await restoreBackup(db, backup);
    expect(await db.select(db.workoutSets).get(), hasLength(1));
    expect(await db.select(db.sessions).get(), hasLength(1));
  });

  test('после восстановления можно создавать новые записи', () async {
    await restoreBackup(db, backup);
    final id = await repo.createExercise('Ещё', MuscleGroup.abs, Equipment.machine, TrackingType.reps);
    await repo.addSet(DateTime(2026, 12, 23), id, set);
    expect(await db.select(db.workoutSets).get(), hasLength(2));
  });

  test('не JSON', () => expectRejectedAndUntouched(utf8.encode('привет')));
  test('бинарный файл', () => expectRejectedAndUntouched(Uint8List.fromList([255, 216, 255])));
  test('чужой JSON', () => expectRejectedAndUntouched(utf8.encode('{"a":1}')));
  test('более новый формат', () => expectRejectedAndUntouched(edited((j) => j['format'] = 99)));
  test('нет таблицы', () => expectRejectedAndUntouched(edited((j) => j.remove('workoutSets'))));
  test('битая строка', () => expectRejectedAndUntouched(edited((j) => (j['sessions'] as List).add({'id': 'x'}))));
  test('битая дата', () => expectRejectedAndUntouched(edited((j) => (j['sessions'] as List).first['day'] = 'вчера')));
  test('неполная неделя', () => expectRejectedAndUntouched(edited((j) => (j['programDays'] as List).removeLast())));
  test(
    'ошибка уже во время записи откатывает удаление',
    () => expectRejectedAndUntouched(edited((j) => (j['workoutSets'] as List).first['sessionExerciseId'] = 9999)),
  );
}
