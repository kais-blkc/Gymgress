import 'package:material_ui/material_ui.dart';

import '../data/db/database.dart';

extension MuscleGroupLabel on MuscleGroup {
  String get label => switch (this) {
    MuscleGroup.back => 'Спина',
    MuscleGroup.chest => 'Грудь',
    MuscleGroup.legs => 'Ноги',
    MuscleGroup.arms => 'Руки',
    MuscleGroup.shoulders => 'Плечи',
    MuscleGroup.abs => 'Пресс',
  };
}

extension EquipmentLabel on Equipment {
  String get label => switch (this) {
    Equipment.machine => 'Тренажёр',
    Equipment.dumbbell => 'Гантели',
    Equipment.barbell => 'Штанга',
    Equipment.bodyweight => 'Свой вес',
  };

  IconData get icon => switch (this) {
    Equipment.machine => Icons.settings_input_component_outlined,
    Equipment.dumbbell => Icons.fitness_center,
    Equipment.barbell => Icons.line_weight,
    Equipment.bodyweight => Icons.accessibility_new,
  };
}

extension TrackingLabel on TrackingType {
  String get label => switch (this) {
    TrackingType.weightReps => 'Вес × повт.',
    TrackingType.reps => 'Повторы',
    TrackingType.time => 'Время',
  };
}

String plural(int n, String one, String few, String many) {
  final m10 = n % 10, m100 = n % 100;
  if (m10 == 1 && m100 != 11) return one;
  if (m10 >= 2 && m10 <= 4 && (m100 < 10 || m100 >= 20)) return few;
  return many;
}

String exercisesCount(int n) =>
    '$n ${plural(n, 'упражнение', 'упражнения', 'упражнений')}';
String setsCount(int n) => '$n ${plural(n, 'подход', 'подхода', 'подходов')}';
