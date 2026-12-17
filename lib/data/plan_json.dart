import 'dart:convert';

import 'db/database.dart';
import 'workout_repository.dart';

/// День плана в JSON: для разовых правок и снимков прошлого.
String encodePlanDay(PlanDay d) => jsonEncode({
  'name': d.day.name,
  'isRest': d.day.isRest,
  'groups': [for (final g in d.groups) g.name],
  'exercises': [
    for (final e in d.exercises)
      {
        'id': e.exercise.id,
        'sets': e.entry.targetSets,
        'min': e.entry.targetRepsMin,
        'max': e.entry.targetRepsMax,
      },
  ],
});

/// Бросает исключение, если [data] не похоже на результат [encodePlanDay].
PlanDay decodePlanDay(int weekday, String data, Map<int, Exercise> exercises) {
  final json = jsonDecode(data) as Map<String, dynamic>;
  final planned = <PlannedExercise>[];
  for (final raw in json['exercises'] as List) {
    final e = raw as Map<String, dynamic>;
    final exercise = exercises[e['id'] as int];
    if (exercise == null) continue;
    planned.add(
      PlannedExercise(
        ProgramExercise(
          id: 0,
          weekday: weekday,
          exerciseId: exercise.id,
          position: planned.length,
          targetSets: e['sets'] as int?,
          targetRepsMin: e['min'] as int?,
          targetRepsMax: e['max'] as int?,
        ),
        exercise,
      ),
    );
  }
  final groups = MuscleGroup.values.asNameMap();
  return PlanDay(
    ProgramDay(
      weekday: weekday,
      name: json['name'] as String?,
      isRest: json['isRest'] as bool,
    ),
    {for (final g in json['groups'] as List) ?groups[g as String]},
    planned,
  );
}
