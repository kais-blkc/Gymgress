import 'package:drift/drift.dart';

// Значения enum хранятся в базе по имени: переименование требует миграции.
enum MuscleGroup { back, chest, legs, arms, shoulders, abs }

enum Equipment { machine, dumbbell, barbell, bodyweight }

enum TrackingType { weightReps, reps, time }

/// Справочник упражнений: встроенные и свои.
class Exercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();

  /// Ключ встроенного упражнения: по нему перевод названия и иллюстрация. У своих null.
  TextColumn get key => text().nullable()();
  TextColumn get muscleGroup => textEnum<MuscleGroup>()();
  TextColumn get equipment => textEnum<Equipment>()();
  TextColumn get tracking => textEnum<TrackingType>()();

  /// Показывать ли поле веса. У упражнений со своим весом это дополнительный вес.
  BoolColumn get useWeight => boolean().withDefault(const Constant(true))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  /// Упражнение с историей не удаляем, а прячем.
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
}

/// Шаблон недели: ровно 7 строк, по одной на день.
class ProgramDays extends Table {
  /// 1 = понедельник ... 7 = воскресенье, как в DateTime.weekday.
  // ignore: recursive_getters
  IntColumn get weekday => integer().check(weekday.isBetweenValues(1, 7))();
  TextColumn get name => text().nullable()();
  BoolColumn get isRest => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {weekday};
}

class ProgramDayGroups extends Table {
  IntColumn get weekday => integer()
      .references(ProgramDays, #weekday, onDelete: KeyAction.cascade)();
  TextColumn get muscleGroup => textEnum<MuscleGroup>()();

  @override
  Set<Column> get primaryKey => {weekday, muscleGroup};
}

class ProgramExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get weekday => integer()
      .references(ProgramDays, #weekday, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().references(Exercises, #id)();
  IntColumn get position => integer()();
  IntColumn get targetSets => integer().nullable()();
  IntColumn get targetRepsMin => integer().nullable()();
  IntColumn get targetRepsMax => integer().nullable()();
}

/// Конкретная тренировка в конкретную дату.
/// Не ссылается на программу жёстко: правка программы не меняет историю.
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Локальная дата в формате yyyy-MM-dd, чтобы часовой пояс её не сдвигал.
  TextColumn get day => text().withLength(min: 10, max: 10)();

  /// Название на момент тренировки.
  TextColumn get name => text().nullable()();

  /// Из какого дня программы взята (может отличаться от дня недели даты).
  IntColumn get sourceWeekday => integer().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
}

class SessionExercises extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(Sessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get exerciseId => integer().references(Exercises, #id)();
  IntColumn get position => integer()();
}

@DataClassName('WorkoutSet')
class WorkoutSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionExerciseId => integer()
      .references(SessionExercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  /// Всегда в килограммах, фунты только при отображении.
  RealColumn get weightKg => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get seconds => integer().nullable()();
}

/// День плана, изменённый только на одну дату. Перекрывает шаблон.
class DayOverrides extends Table {
  TextColumn get day => text().withLength(min: 10, max: 10)();
  TextColumn get data => text()();

  @override
  Set<Column> get primaryKey => {day};
}

/// Каким был день шаблона по [untilDay] включительно.
/// Нужен, чтобы правка плана не меняла прошлые недели.
@DataClassName('PlanSnapshot')
class PlanSnapshots extends Table {
  IntColumn get weekday => integer()();
  TextColumn get untilDay => text().withLength(min: 10, max: 10)();
  TextColumn get data => text()();

  @override
  Set<Column> get primaryKey => {weekday, untilDay};
}

/// Настройки в виде ключ-значение: попадут в бэкап вместе с базой.
class SettingEntries extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
