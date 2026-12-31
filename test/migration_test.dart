import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/data/backup.dart';
import 'package:gymgress/data/db/database.dart';
import 'package:gymgress/data/db/seed_keys.dart';
import 'package:gymgress/data/workout_repository.dart';

void main() {
  Future<String?> language(AppDatabase db) => db.watchSetting('language').first;
  Future<String?> onboarded(AppDatabase db) => db.watchSetting('onboarded').first;

  test('новая база: у всех упражнений есть ключ, язык не навязан', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final all = await db.select(db.exercises).get();
    expect({for (final e in all) e.key}, seedExerciseKeys.values.toSet());
    expect(await language(db), isNull);
    expect(await onboarded(db), isNull);
  });

  test('база от 1.3.0: ключи проставлены, данные целы, язык русский', () async {
    final dir = Directory.systemTemp.createTempSync('gymgress_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    // Делаем базу версии 2: текущая схема без колонки key.
    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement(
      "INSERT INTO exercises (name, muscle_group, equipment, tracking, is_custom) "
      "VALUES ('Планка', 'abs', 'bodyweight', 'time', 1)",
    );
    final before = await db.customSelect(
      'SELECT id, name, muscle_group, equipment, tracking, is_custom, archived FROM exercises ORDER BY id',
    ).get();
    await db.customStatement('ALTER TABLE exercises DROP COLUMN "key"');
    await db.customStatement('ALTER TABLE exercises DROP COLUMN use_weight');
    await db.customStatement('PRAGMA user_version = 2');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final after = await db.select(db.exercises).get();
    expect(after.length, before.length);
    expect([for (final e in after) (e.id, e.name)],
        [for (final r in before) (r.read<int>('id'), r.read<String>('name'))]);
    for (final e in after) {
      expect(e.key, e.isCustom ? isNull : seedExerciseKeys[e.name], reason: e.name);
    }
    // Своё упражнение с именем как у встроенного ключ не получает.
    expect(after.last.name, 'Планка');
    expect(after.last.key, isNull);
    expect(await language(db), 'ru');
    expect(await onboarded(db), '1');
  });

  test('база без новых упражнений получает их при обновлении, один раз', () async {
    final dir = Directory.systemTemp.createTempSync('gymgress_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');
    const added = {'machine_hip_thrust', 'barbell_hip_thrust'};

    var db = AppDatabase(NativeDatabase(file));
    await (db.delete(db.exercises)..where((t) => t.key.isIn(added))).go();
    await db.customStatement('ALTER TABLE exercises DROP COLUMN use_weight');
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    Future<List<String?>> keys() async =>
        [for (final e in await db.select(db.exercises).get()) e.key];
    expect((await keys())..sort(), seedExerciseKeys.values.toList()..sort());
    await db.addMissingSeedExercises();
    expect((await keys()).length, seedExerciseKeys.length);
  });

  test('база от 1.5: вес появляется у всех, подходы целы', () async {
    final dir = Directory.systemTemp.createTempSync('gymgress_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    var db = AppDatabase(NativeDatabase(file));
    await WorkoutRepository(db).addSet(DateTime(2026, 12, 16), 9, (weightKg: null, reps: 8, seconds: null));
    final sets = await db.select(db.workoutSets).get();
    await db.customStatement('ALTER TABLE exercises DROP COLUMN use_weight');
    await db.customStatement('PRAGMA user_version = 4');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect((await db.select(db.exercises).get()).every((e) => e.useWeight), isTrue);
    expect(await db.select(db.workoutSets).get(), sets);
  });

  group('копия от 1.3.0', () {
    Future<void> restoreOld(AppDatabase db) async {
      final json = jsonDecode(utf8.decode(await createBackup(db))) as Map<String, dynamic>;
      (json['exercises'] as List).removeWhere(
        (e) => ((e as Map)['key'] as String).endsWith('_hip_thrust'),
      );
      for (final e in json['exercises'] as List) {
        (e as Map)
          ..remove('key')
          ..remove('useWeight');
      }
      json['settings'] = [];
      await restoreBackup(db, utf8.encode(jsonEncode(json)));
    }

    test('получает ключи', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await restoreOld(db);
      final all = await db.select(db.exercises).get();
      expect({for (final e in all) e.key}, seedExerciseKeys.values.toSet());
      expect(all.every((e) => e.useWeight), isTrue);
    });

    test('не сбрасывает выбранный язык', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.setSetting('language', 'tr');
      await db.setSetting('onboarded', '1');
      await restoreOld(db);
      expect(await language(db), 'tr');
      expect(await onboarded(db), '1');
    });
  });
}
