import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'db/database.dart';
import 'progress.dart';
import 'workout_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final repositoryProvider = Provider(
  (ref) => WorkoutRepository(ref.watch(databaseProvider)),
);

final planProvider = StreamProvider<List<PlanDay>>(
  (ref) => ref.watch(repositoryProvider).watchPlan(),
);

/// Ключ: дата понедельника в формате yyyy-MM-dd.
final planWeekProvider = StreamProvider.autoDispose
    .family<List<PlanWeekDay>, String>(
      (ref, monday) =>
          ref.watch(repositoryProvider).watchPlanWeek(DateTime.parse(monday)),
    );

final exercisesProvider = StreamProvider<List<Exercise>>(
  (ref) => ref.watch(repositoryProvider).watchExercises(),
);

/// Ключ: дата в формате yyyy-MM-dd.
final dayProvider = StreamProvider.autoDispose.family<DayView, String>(
  (ref, day) => ref.watch(repositoryProvider).watchDay(DateTime.parse(day)),
);

/// Ключ: дата понедельника в формате yyyy-MM-dd.
final weekProvider = StreamProvider.autoDispose
    .family<List<WeekDaySummary>, String>(
      (ref, monday) =>
          ref.watch(repositoryProvider).watchWeek(DateTime.parse(monday)),
    );

final historyProvider = StreamProvider.autoDispose<List<ExerciseHistory>>(
  (ref) => ref.watch(repositoryProvider).watchHistory(),
);

final logProvider = StreamProvider.autoDispose<List<LoggedDay>>(
  (ref) => ref.watch(repositoryProvider).watchLog(),
);

const themeSettingKey = 'theme';
const weightStepSettingKey = 'weight_step';
const restSettingKey = 'rest_seconds';
const accentSettingKey = 'accent';
const darkBgSettingKey = 'bg_dark';
const lightBgSettingKey = 'bg_light';

/// Цвет из настроек в виде ARGB hex; null = цвет по умолчанию.
final colorSettingProvider = StreamProvider.family<Color?, String>(
  (ref, key) => ref.watch(databaseProvider).watchSetting(key).map((v) {
    final argb = int.tryParse(v ?? '', radix: 16);
    return argb == null ? null : Color(argb);
  }),
);

final themeModeProvider = StreamProvider<ThemeMode>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(themeSettingKey)
      .map((v) => ThemeMode.values.asNameMap()[v] ?? ThemeMode.system),
);

final weightStepProvider = StreamProvider<double>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(weightStepSettingKey)
      .map((v) => double.tryParse(v ?? '') ?? 2.5),
);

final restSecondsProvider = StreamProvider<int>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(restSettingKey)
      .map((v) => int.tryParse(v ?? '') ?? 120),
);

const tipsSettingKey = 'tips';

/// Показывать ли советы. По умолчанию да.
final tipsEnabledProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(tipsSettingKey)
      .map((v) => v != '0'),
);

final isFreshProvider = StreamProvider<bool>(
  (ref) => ref.watch(repositoryProvider).watchIsFresh(),
);

const languageSettingKey = 'language';
const onboardedSettingKey = 'onboarded';

/// Пройден ли экран первого запуска.
final onboardedProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(onboardedSettingKey)
      .map((v) => v != null),
);

/// Выбранный язык; null = как в системе.
final languageProvider = StreamProvider<String?>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(languageSettingKey)
      .map((v) => v == null || v == 'system' ? null : v),
);
