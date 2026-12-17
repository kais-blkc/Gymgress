import 'package:go_router/go_router.dart';

import '../features/exercises/new_exercise_screen.dart';
import '../features/exercises/picker_screen.dart';
import '../features/placeholder/placeholder_screen.dart';
import '../features/plan/plan_day_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/progress/exercise_progress_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/week/week_screen.dart';
import '../features/workout/finish_screen.dart';
import '../features/workout/workout_screen.dart';

GoRouter buildRouter() {
  GoRoute stub(String path, String title, int stage) => GoRoute(
    path: path,
    builder: (_, _) => PlaceholderScreen(title: title, stage: stage),
  );

  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WeekScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/day/:date',
        builder: (_, s) => WorkoutScreen(day: s.pathParameters['date']!),
      ),
      GoRoute(
        path: '/day/:date/finish',
        builder: (_, s) => FinishScreen(day: s.pathParameters['date']!),
      ),
      GoRoute(path: '/plan', builder: (_, _) => const PlanScreen()),
      GoRoute(
        path: '/plan/:weekday',
        builder: (_, s) =>
            PlanDayScreen(weekday: int.parse(s.pathParameters['weekday']!)),
      ),
      GoRoute(path: '/exercises', builder: (_, _) => const PickerScreen()),
      GoRoute(path: '/exercises/new', builder: (_, _) => const NewExerciseScreen()),
      GoRoute(path: '/progress', builder: (_, _) => const ProgressScreen()),
      GoRoute(
        path: '/progress/:exerciseId',
        builder: (_, s) => ExerciseProgressScreen(
          exerciseId: int.parse(s.pathParameters['exerciseId']!),
        ),
      ),
      stub('/export', 'Экспорт в ИИ', 5),
    ],
  );
}
