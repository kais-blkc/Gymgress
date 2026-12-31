import 'package:drift/drift.dart';

import 'db/database.dart';
import 'plan_json.dart';
import 'progress.dart';

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Значения одного подхода. Какие поля заполнены, зависит от типа упражнения.
typedef SetValues = ({double? weightKg, int? reps, int? seconds});

SetValues valuesOf(WorkoutSet s) =>
    (weightKg: s.weightKg, reps: s.reps, seconds: s.seconds);

class DayExercise {
  const DayExercise({
    required this.exercise,
    required this.sets,
    required this.previous,
    this.target,
  });

  final Exercise exercise;
  final List<WorkoutSet> sets;

  /// Подходы из прошлой тренировки с этим упражнением.
  final List<SetValues> previous;

  /// Цель из плана. null = упражнения в плане этого дня нет.
  final ProgramExercise? target;

  /// Что подставить в следующий подход. null = подставлять нечего, первый раз.
  SetValues? get suggestion {
    final SetValues v;
    if (sets.length < previous.length) {
      v = previous[sets.length];
    } else if (sets.isNotEmpty) {
      v = valuesOf(sets.last);
    } else {
      return null;
    }
    return exercise.useWeight ? v : (weightKg: null, reps: v.reps, seconds: v.seconds);
  }
}

class DayView {
  const DayView({
    required this.name,
    required this.sourceWeekday,
    required this.session,
    required this.exercises,
  });

  final String? name;
  final int? sourceWeekday;

  /// null = тренировка ещё не начата, показываем план.
  final Session? session;
  final List<DayExercise> exercises;

  int get setCount => exercises.fold(0, (n, e) => n + e.sets.length);
}

class PlannedExercise {
  const PlannedExercise(this.entry, this.exercise);
  final ProgramExercise entry;
  final Exercise exercise;
}

class PlanDay {
  const PlanDay(this.day, this.groups, this.exercises);
  final ProgramDay day;
  final Set<MuscleGroup> groups;
  final List<PlannedExercise> exercises;

  PlanDay copyWith({
    ProgramDay? day,
    Set<MuscleGroup>? groups,
    List<PlannedExercise>? exercises,
  }) => PlanDay(day ?? this.day, groups ?? this.groups, exercises ?? this.exercises);
}

/// День конкретной недели в редакторе плана.
class PlanWeekDay {
  const PlanWeekDay(this.date, this.every, this.only);
  final DateTime date;

  /// Как этот день идёт каждую неделю.
  final PlanDay every;

  /// Разовая правка на [date], если есть.
  final PlanDay? only;
}

/// Записанная тренировка: только упражнения, в которых есть подходы.
typedef LoggedDay = ({
  DateTime day,
  String? name,
  List<({Exercise exercise, List<SetValues> sets})> exercises,
});

enum DayStatus {
  none,

  /// Сегодня: подходы есть, «Завершить» ещё не нажато.
  started,

  /// Есть подходы: день прошёл или тренировка завершена.
  done,

  /// Тренировочный день прошёл без единого подхода.
  missed,
}

class WeekDaySummary {
  const WeekDaySummary({
    required this.status,
    required this.date,
    required this.name,
    required this.isRest,
    required this.plannedCount,
    required this.setCount,
    required this.changed,
  });

  final DayStatus status;

  /// День изменён только на эту дату.
  final bool changed;

  final DateTime date;
  /// Название тренировки, если пользователь его задал.
  final String? name;
  final bool isRest;
  final int plannedCount;
  final int setCount;
}

class WorkoutRepository {
  WorkoutRepository(this.db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase db;
  final DateTime Function() _now;

  Stream<T> _watch<T>(Future<T> Function() load) => db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          db.exercises,
          db.programDays,
          db.programDayGroups,
          db.programExercises,
          db.sessions,
          db.sessionExercises,
          db.workoutSets,
          db.dayOverrides,
          db.planSnapshots,
        },
      )
      .watch()
      .asyncMap((_) => db.transaction(load));

  // ── План ────────────────────────────────────────────────────────────────

  Stream<List<PlanDay>> watchPlan() => _watch(() async {
    return [for (var d = 1; d <= 7; d++) await _planDay(d)];
  });

  Future<PlanDay> _planDay(int weekday) async {
    final day = await (db.select(
      db.programDays,
    )..where((t) => t.weekday.equals(weekday))).getSingle();
    final groups = await (db.select(
      db.programDayGroups,
    )..where((t) => t.weekday.equals(weekday))).get();
    final rows =
        await (db.select(db.programExercises).join([
                innerJoin(
                  db.exercises,
                  db.exercises.id.equalsExp(db.programExercises.exerciseId),
                ),
              ])
              ..where(db.programExercises.weekday.equals(weekday))
              ..orderBy([
                OrderingTerm.asc(db.programExercises.position),
                OrderingTerm.asc(db.programExercises.id),
              ]))
            .get();
    return PlanDay(day, {for (final g in groups) g.muscleGroup}, [
      for (final r in rows)
        PlannedExercise(
          r.readTable(db.programExercises),
          r.readTable(db.exercises),
        ),
    ]);
  }

  Stream<List<PlanWeekDay>> watchPlanWeek(DateTime monday) => _watch(() async {
    final result = <PlanWeekDay>[];
    for (var i = 0; i < 7; i++) {
      final date = DateTime(monday.year, monday.month, monday.day + i);
      result.add(
        PlanWeekDay(date, await _planDay(date.weekday), await _overrideOn(date)),
      );
    }
    return result;
  });

  DateTime get _today {
    final n = _now();
    return DateTime(n.year, n.month, n.day);
  }

  Future<Map<int, Exercise>> _exercisesById() async => {
    for (final e in await db.select(db.exercises).get()) e.id: e,
  };

  Future<PlanDay?> _overrideOn(DateTime date) async {
    final row = await (db.select(
      db.dayOverrides,
    )..where((t) => t.day.equals(dayKey(date)))).getSingleOrNull();
    if (row == null) return null;
    return decodePlanDay(date.weekday, row.data, await _exercisesById());
  }

  /// План, который действует в конкретную дату: разовая правка,
  /// для прошлого — снимок, иначе шаблон.
  Future<PlanDay> _planFor(DateTime date) async {
    final only = await _overrideOn(date);
    if (only != null) return only;
    if (date.isBefore(_today)) {
      final snapshot =
          await (db.select(db.planSnapshots)
                ..where(
                  (t) =>
                      t.weekday.equals(date.weekday) &
                      t.untilDay.isBiggerOrEqualValue(dayKey(date)),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.untilDay)])
                ..limit(1))
              .getSingleOrNull();
      if (snapshot != null) {
        return decodePlanDay(date.weekday, snapshot.data, await _exercisesById());
      }
    }
    return _planDay(date.weekday);
  }

  /// Единая точка правки плана. [only] = дата разовой правки, null = каждую неделю.
  Future<void> _editPlan(
    int weekday,
    DateTime? only,
    Future<PlanDay> Function(PlanDay) change,
  ) => db.transaction(() async {
    assert(only == null || only.weekday == weekday);
    final today = _today;
    final before = await _planFor(today);
    if (only != null) {
      final next = await change(await _overrideOn(only) ?? await _planDay(weekday));
      await db.into(db.dayOverrides).insertOnConflictUpdate(
        DayOverride(day: dayKey(only), data: encodePlanDay(next)),
      );
    } else {
      final current = await _planDay(weekday);
      final hasPast =
          await (db.select(db.sessions)
                ..where((t) => t.day.isSmallerThanValue(dayKey(today)))
                ..limit(1))
              .getSingleOrNull() !=
          null;
      if (hasPast) {
        // Первая правка за день сохраняет, как было до сегодня; остальные не трогают.
        await db.into(db.planSnapshots).insert(
          PlanSnapshot(
            weekday: weekday,
            untilDay: dayKey(DateTime(today.year, today.month, today.day - 1)),
            data: encodePlanDay(current),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
      await _writeTemplate(await change(current));
    }
    await _syncSession(today, before, await _planFor(today));
  });

  Future<void> _writeTemplate(PlanDay plan) async {
    final weekday = plan.day.weekday;
    await (db.update(db.programDays)..where((t) => t.weekday.equals(weekday)))
        .write(ProgramDaysCompanion(name: Value(plan.day.name), isRest: Value(plan.day.isRest)));
    await (db.delete(db.programDayGroups)..where((t) => t.weekday.equals(weekday))).go();
    await (db.delete(db.programExercises)..where((t) => t.weekday.equals(weekday))).go();
    await db.batch((b) {
      b.insertAll(db.programDayGroups, [
        for (final g in plan.groups)
          ProgramDayGroupsCompanion.insert(weekday: weekday, muscleGroup: g),
      ]);
      b.insertAll(db.programExercises, [
        for (final (i, e) in plan.exercises.indexed)
          ProgramExercisesCompanion.insert(
            weekday: weekday,
            exerciseId: e.exercise.id,
            position: i,
            targetSets: Value(e.entry.targetSets),
            targetRepsMin: Value(e.entry.targetRepsMin),
            targetRepsMax: Value(e.entry.targetRepsMax),
          ),
      ]);
    });
  }

  /// Переносит изменение плана в уже начатую сегодняшнюю тренировку.
  /// Упражнения с подходами и добавленные вручную не трогаются.
  Future<void> _syncSession(DateTime today, PlanDay before, PlanDay after) async {
    final session = await _sessionOn(dayKey(today));
    if (session == null) return;
    if (session.sourceWeekday != null && session.sourceWeekday != today.weekday) return;
    Set<int> ids(PlanDay p) => p.day.isRest ? {} : {for (final e in p.exercises) e.exercise.id};
    String? name(PlanDay p) => p.day.isRest ? null : p.day.name;
    final was = ids(before), now = ids(after);
    final removed = was.difference(now);
    for (final id in now.difference(was)) {
      await _sessionExerciseId(session.id, id);
    }
    final rows = await (db.select(
      db.sessionExercises,
    )..where((t) => t.sessionId.equals(session.id))).get();
    var left = rows.length;
    for (final row in rows) {
      if (!removed.contains(row.exerciseId) || (await _setsOf(row.id)).isNotEmpty) continue;
      await (db.delete(db.sessionExercises)..where((t) => t.id.equals(row.id))).go();
      left--;
    }
    final q = db.update(db.sessions)..where((t) => t.id.equals(session.id));
    if (left == 0) {
      await (db.delete(db.sessions)..where((t) => t.id.equals(session.id))).go();
    } else if (session.name == name(before) && name(before) != name(after) && !after.day.isRest) {
      await q.write(SessionsCompanion(name: Value(name(after))));
    }
  }

  Future<void> resetDay(DateTime date) => db.transaction(() async {
    final today = _today;
    final before = await _planFor(today);
    await (db.delete(db.dayOverrides)..where((t) => t.day.equals(dayKey(date)))).go();
    await _syncSession(today, before, await _planFor(today));
  });

  Future<void> setRest(int weekday, bool rest, {DateTime? only}) => _editPlan(
    weekday,
    only,
    (p) async => p.copyWith(day: p.day.copyWith(isRest: rest)),
  );

  Future<void> setDayName(int weekday, String name, {DateTime? only}) => _editPlan(
    weekday,
    only,
    (p) async => p.copyWith(
      day: p.day.copyWith(name: Value(name.trim().isEmpty ? null : name.trim())),
    ),
  );

  Future<void> toggleDayGroup(int weekday, MuscleGroup group, {DateTime? only}) => _editPlan(
    weekday,
    only,
    (p) async => p.copyWith(
      groups: p.groups.contains(group) ? ({...p.groups}..remove(group)) : {...p.groups, group},
    ),
  );

  Future<void> addToPlan(int weekday, List<int> exerciseIds, {DateTime? only}) =>
      _editPlan(weekday, only, (p) async {
        final all = await _exercisesById();
        final list = [...p.exercises];
        for (final id in exerciseIds) {
          if (list.any((e) => e.exercise.id == id)) continue;
          list.add(
            PlannedExercise(
              ProgramExercise(id: 0, weekday: weekday, exerciseId: id, position: list.length),
              all[id]!,
            ),
          );
        }
        return p.copyWith(exercises: list);
      });

  Future<void> removeFromPlan(int weekday, int exerciseId, {DateTime? only}) => _editPlan(
    weekday,
    only,
    (p) async => p.copyWith(
      exercises: [for (final e in p.exercises) if (e.exercise.id != exerciseId) e],
    ),
  );

  Future<void> reorderPlan(int weekday, List<int> exerciseIds, {DateTime? only}) => _editPlan(
    weekday,
    only,
    (p) async => p.copyWith(
      exercises: [...p.exercises]..sort(
        (a, b) => exerciseIds.indexOf(a.exercise.id).compareTo(exerciseIds.indexOf(b.exercise.id)),
      ),
    ),
  );

  Future<void> setTargets(int weekday, int exerciseId, int? sets, int? min, int? max, {DateTime? only}) =>
      _editPlan(
        weekday,
        only,
        (p) async => p.copyWith(
          exercises: [
            for (final e in p.exercises)
              e.exercise.id == exerciseId
                  ? PlannedExercise(
                      e.entry.copyWith(
                        targetSets: Value(sets),
                        targetRepsMin: Value(min),
                        targetRepsMax: Value(max),
                      ),
                      e.exercise,
                    )
                  : e,
          ],
        ),
      );

  // ── Справочник ──────────────────────────────────────────────────────────

  Stream<List<Exercise>> watchExercises() =>
      (db.select(db.exercises)
            ..where((t) => t.archived.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .watch();

  Future<int> createExercise(
    String name,
    MuscleGroup group,
    Equipment equipment,
    TrackingType tracking,
  ) => db
      .into(db.exercises)
      .insert(
        ExercisesCompanion.insert(
          name: name.trim(),
          muscleGroup: group,
          equipment: equipment,
          tracking: tracking,
          // Выбрали «только повторы» или «время»: вес не навязываем.
          useWeight: Value(tracking == TrackingType.weightReps),
          isCustom: const Value(true),
        ),
      );

  /// Показывать ли поле веса у упражнения. Записанные подходы не меняются.
  Future<void> setUseWeight(int exerciseId, bool value) =>
      (db.update(db.exercises)..where((t) => t.id.equals(exerciseId)))
          .write(ExercisesCompanion(useWeight: Value(value)));

  // ── Тренировка ──────────────────────────────────────────────────────────

  Future<Session?> _sessionOn(String day) =>
      (db.select(db.sessions)
            ..where((t) => t.day.equals(day))
            ..orderBy([(t) => OrderingTerm.asc(t.id)])
            ..limit(1))
          .getSingleOrNull();

  Stream<DayView> watchDay(DateTime date) => _watch(() => loadDay(date));

  Future<DayView> loadDay(DateTime date) async {
    final key = dayKey(date);
    final session = await _sessionOn(key);
    if (session == null) {
      final plan = await _planFor(date);
      final planned = plan.day.isRest ? <PlannedExercise>[] : plan.exercises;
      return DayView(
        name: plan.day.isRest ? null : plan.day.name,
        sourceWeekday: plan.day.isRest ? null : date.weekday,
        session: null,
        exercises: [
          for (final p in planned)
            DayExercise(
              exercise: p.exercise,
              sets: const [],
              previous: await _previous(p.exercise.id, key),
              target: p.entry,
            ),
        ],
      );
    }
    final rows =
        await (db.select(db.sessionExercises).join([
                innerJoin(
                  db.exercises,
                  db.exercises.id.equalsExp(db.sessionExercises.exerciseId),
                ),
              ])
              ..where(db.sessionExercises.sessionId.equals(session.id))
              ..orderBy([
                OrderingTerm.asc(db.sessionExercises.position),
                OrderingTerm.asc(db.sessionExercises.id),
              ]))
            .get();
    final source = session.sourceWeekday;
    final plan = source == null || source == date.weekday
        ? await _planFor(date)
        : await _planDay(source);
    final targets = {for (final p in plan.exercises) p.exercise.id: p.entry};
    final exercises = <DayExercise>[];
    for (final r in rows) {
      final se = r.readTable(db.sessionExercises);
      final exercise = r.readTable(db.exercises);
      exercises.add(
        DayExercise(
          exercise: exercise,
          sets: await _setsOf(se.id),
          previous: await _previous(exercise.id, key),
          target: targets[exercise.id],
        ),
      );
    }
    return DayView(
      name: session.name,
      sourceWeekday: session.sourceWeekday,
      session: session,
      exercises: exercises,
    );
  }

  Future<List<WorkoutSet>> _setsOf(int sessionExerciseId) =>
      (db.select(db.workoutSets)
            ..where((t) => t.sessionExerciseId.equals(sessionExerciseId))
            ..orderBy([
              (t) => OrderingTerm.asc(t.position),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .get();

  /// Подходы из последней тренировки строго до [day], где упражнение делали.
  Future<List<SetValues>> _previous(int exerciseId, String day) async {
    final row = await db
        .customSelect(
          '''
          SELECT se.id AS id FROM session_exercises se
          JOIN sessions s ON s.id = se.session_id
          WHERE se.exercise_id = ? AND s.day < ?
            AND EXISTS (SELECT 1 FROM workout_sets w WHERE w.session_exercise_id = se.id)
          ORDER BY s.day DESC, s.id DESC LIMIT 1
          ''',
          variables: [Variable.withInt(exerciseId), Variable.withString(day)],
        )
        .getSingleOrNull();
    if (row == null) return const [];
    return [for (final s in await _setsOf(row.read<int>('id'))) valuesOf(s)];
  }

  /// Тренировка на дату; при первой записи создаётся из плана.
  Future<Session> _ensureSession(DateTime date) async {
    final existing = await _sessionOn(dayKey(date));
    if (existing != null) return existing;
    final plan = await _planFor(date);
    return _createSession(date, plan.day.isRest ? null : plan);
  }

  Future<Session> _createSession(DateTime date, PlanDay? plan) async {
    final session = await db
        .into(db.sessions)
        .insertReturning(
          SessionsCompanion.insert(
            day: dayKey(date),
            name: Value(plan?.day.name),
            sourceWeekday: Value(plan?.day.weekday),
            startedAt: _now(),
          ),
        );
    for (final (i, p) in (plan?.exercises ?? <PlannedExercise>[]).indexed) {
      await db
          .into(db.sessionExercises)
          .insert(
            SessionExercisesCompanion.insert(
              sessionId: session.id,
              exerciseId: p.exercise.id,
              position: i,
            ),
          );
    }
    return session;
  }

  Future<int> _sessionExerciseId(int sessionId, int exerciseId) async {
    final rows =
        await (db.select(db.sessionExercises)
              ..where((t) => t.sessionId.equals(sessionId))
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    for (final r in rows) {
      if (r.exerciseId == exerciseId) return r.id;
    }
    return db
        .into(db.sessionExercises)
        .insert(
          SessionExercisesCompanion.insert(
            sessionId: sessionId,
            exerciseId: exerciseId,
            position: rows.isEmpty ? 0 : rows.last.position + 1,
          ),
        );
  }

  Future<int> addSet(DateTime date, int exerciseId, SetValues v) =>
      db.transaction(() async {
        final session = await _ensureSession(date);
        final seId = await _sessionExerciseId(session.id, exerciseId);
        final sets = await _setsOf(seId);
        return db
            .into(db.workoutSets)
            .insert(
              WorkoutSetsCompanion.insert(
                sessionExerciseId: seId,
                position: sets.isEmpty ? 0 : sets.last.position + 1,
                weightKg: Value(v.weightKg),
                reps: Value(v.reps),
                seconds: Value(v.seconds),
              ),
            );
      });

  Future<void> addExercisesToDay(DateTime date, List<int> exerciseIds) =>
      db.transaction(() async {
        final session = await _ensureSession(date);
        for (final id in exerciseIds) {
          await _sessionExerciseId(session.id, id);
        }
      });

  Future<void> updateSet(int setId, SetValues v) =>
      (db.update(db.workoutSets)..where((t) => t.id.equals(setId))).write(
        WorkoutSetsCompanion(
          weightKg: Value(v.weightKg),
          reps: Value(v.reps),
          seconds: Value(v.seconds),
        ),
      );

  Future<void> deleteSet(int setId) =>
      (db.delete(db.workoutSets)..where((t) => t.id.equals(setId))).go();

  Future<void> restoreSet(WorkoutSet set) => db.into(db.workoutSets).insert(set);

  /// Взять на [date] тренировку другого дня плана.
  /// Возвращает false, если на эту дату уже записаны подходы.
  Future<bool> useTemplate(DateTime date, int weekday) =>
      db.transaction(() async {
        final view = await loadDay(date);
        if (view.setCount > 0) return false;
        if (view.session != null) {
          await (db.delete(
            db.sessions,
          )..where((t) => t.id.equals(view.session!.id))).go();
        }
        await _createSession(date, await _planDay(weekday));
        return true;
      });

  Future<void> finish(int sessionId) =>
      (db.update(db.sessions)
            ..where((t) => t.id.equals(sessionId) & t.finishedAt.isNull()))
          .write(SessionsCompanion(finishedAt: Value(_now())));

  // ── Прогресс ────────────────────────────────────────────────────────────

  Stream<List<ExerciseHistory>> watchHistory() => _watch(() async {
    final rows =
        await (db.select(db.workoutSets).join([
                innerJoin(
                  db.sessionExercises,
                  db.sessionExercises.id.equalsExp(db.workoutSets.sessionExerciseId),
                ),
                innerJoin(
                  db.sessions,
                  db.sessions.id.equalsExp(db.sessionExercises.sessionId),
                ),
                innerJoin(
                  db.exercises,
                  db.exercises.id.equalsExp(db.sessionExercises.exerciseId),
                ),
              ])
              ..orderBy([
                OrderingTerm.asc(db.sessions.day),
                OrderingTerm.asc(db.workoutSets.position),
                OrderingTerm.asc(db.workoutSets.id),
              ]))
            .get();
    final byExercise = <int, ExerciseHistory>{};
    for (final r in rows) {
      final exercise = r.readTable(db.exercises);
      final day = DateTime.parse(r.readTable(db.sessions).day);
      final days = byExercise
          .putIfAbsent(exercise.id, () => ExerciseHistory(exercise, []))
          .days;
      if (days.isEmpty || days.last.day != day) {
        days.add((day: day, sets: <SetValues>[]));
      }
      days.last.sets.add(valuesOf(r.readTable(db.workoutSets)));
    }
    return byExercise.values.toList();
  });

  /// Все тренировки с подходами, по возрастанию даты, упражнения в порядке тренировки.
  Stream<List<LoggedDay>> watchLog() => _watch(() async {
    final rows =
        await (db.select(db.workoutSets).join([
                innerJoin(
                  db.sessionExercises,
                  db.sessionExercises.id.equalsExp(db.workoutSets.sessionExerciseId),
                ),
                innerJoin(
                  db.sessions,
                  db.sessions.id.equalsExp(db.sessionExercises.sessionId),
                ),
                innerJoin(
                  db.exercises,
                  db.exercises.id.equalsExp(db.sessionExercises.exerciseId),
                ),
              ])
              ..orderBy([
                OrderingTerm.asc(db.sessions.day),
                OrderingTerm.asc(db.sessionExercises.position),
                OrderingTerm.asc(db.sessionExercises.id),
                OrderingTerm.asc(db.workoutSets.position),
                OrderingTerm.asc(db.workoutSets.id),
              ]))
            .get();
    final log = <LoggedDay>[];
    for (final r in rows) {
      final session = r.readTable(db.sessions);
      final exercise = r.readTable(db.exercises);
      final day = DateTime.parse(session.day);
      if (log.isEmpty || log.last.day != day) {
        log.add((day: day, name: session.name, exercises: []));
      }
      final list = log.last.exercises;
      if (list.isEmpty || list.last.exercise.id != exercise.id) {
        list.add((exercise: exercise, sets: <SetValues>[]));
      }
      list.last.sets.add(valuesOf(r.readTable(db.workoutSets)));
    }
    return log;
  });

  // ── Неделя ──────────────────────────────────────────────────────────────

  Stream<List<WeekDaySummary>> watchWeek(DateTime monday) => _watch(() async {
    final result = <WeekDaySummary>[];
    final today = _today;
    // Пропуски считаем только с первой записанной тренировки.
    final first = (await db.customSelect('''
      SELECT MIN(s.day) AS day FROM sessions s
      JOIN session_exercises se ON se.session_id = s.id
      JOIN workout_sets w ON w.session_exercise_id = se.id
      ''').getSingle()).read<String?>('day');
    for (var i = 0; i < 7; i++) {
      final date = DateTime(monday.year, monday.month, monday.day + i);
      final view = await loadDay(date);
      final rest = view.session == null && view.sourceWeekday == null;
      final DayStatus status;
      if (view.setCount > 0) {
        status = date == today && view.session?.finishedAt == null
            ? DayStatus.started
            : DayStatus.done;
      } else if (!rest &&
          date.isBefore(today) &&
          first != null &&
          dayKey(date).compareTo(first) > 0) {
        status = DayStatus.missed;
      } else {
        status = DayStatus.none;
      }
      result.add(
        WeekDaySummary(
          status: status,
          date: date,
          name: rest ? null : view.name,
          isRest: rest,
          plannedCount: view.exercises.length,
          setCount: view.setCount,
          changed: await _overrideOn(date) != null,
        ),
      );
    }
    return result;
  });

  /// true = в приложении ещё ничего нет: ни плана, ни записей.
  Stream<bool> watchIsFresh() => _watch(() async {
    final row = await db.customSelect('''
      SELECT EXISTS (SELECT 1 FROM program_days WHERE is_rest = 0)
          OR EXISTS (SELECT 1 FROM day_overrides)
          OR EXISTS (SELECT 1 FROM sessions) AS used
      ''').getSingle();
    return !row.read<bool>('used');
  });
}
