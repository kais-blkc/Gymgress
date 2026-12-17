import 'package:material_ui/material_ui.dart';

import '../data/db/database.dart';
import '../l10n/l10n.dart';

extension MuscleGroupLabel on MuscleGroup {
  String label(AppLocalizations l) => switch (this) {
    MuscleGroup.back => l.groupBack,
    MuscleGroup.chest => l.groupChest,
    MuscleGroup.legs => l.groupLegs,
    MuscleGroup.arms => l.groupArms,
    MuscleGroup.shoulders => l.groupShoulders,
    MuscleGroup.abs => l.groupAbs,
  };
}

extension EquipmentLabel on Equipment {
  String label(AppLocalizations l) => switch (this) {
    Equipment.machine => l.equipMachine,
    Equipment.dumbbell => l.equipDumbbell,
    Equipment.barbell => l.equipBarbell,
    Equipment.bodyweight => l.equipBodyweight,
  };

  IconData get icon => switch (this) {
    Equipment.machine => Icons.settings_input_component_outlined,
    Equipment.dumbbell => Icons.fitness_center,
    Equipment.barbell => Icons.line_weight,
    Equipment.bodyweight => Icons.accessibility_new,
  };
}

extension TrackingLabel on TrackingType {
  String label(AppLocalizations l) => switch (this) {
    TrackingType.weightReps => l.trackWeightReps,
    TrackingType.reps => l.trackReps,
    TrackingType.time => l.trackTime,
  };
}

String? targetLabel(ProgramExercise e, AppLocalizations l) {
  final reps = switch ((e.targetRepsMin, e.targetRepsMax)) {
    (null, null) => null,
    (final a?, null) => '$a',
    (null, final b?) => '$b',
    (final a?, final b?) => a == b ? '$a' : '$a–$b',
  };
  if (e.targetSets == null) return reps;
  return reps == null ? l.setsCount(e.targetSets!) : '${e.targetSets} × $reps';
}

/// Понедельник недели, в которую попадает [d]; [weeks] сдвигает на недели.
DateTime mondayOf(DateTime d, [int weeks = 0]) =>
    DateTime(d.year, d.month, d.day - (d.weekday - 1) + weeks * 7);
