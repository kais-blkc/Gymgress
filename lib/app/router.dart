import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../features/onboarding/onboarding_screen.dart';

import '../features/exercises/new_exercise_screen.dart';
import '../features/exercises/picker_screen.dart';
import '../features/export/export_screen.dart';
import '../features/plan/plan_day_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/progress/exercise_progress_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/week/week_screen.dart';
import '../features/workout/finish_screen.dart';
import '../features/workout/workout_screen.dart';

GoRouter buildRouter() {
  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Consumer(
          builder: (context, ref, _) => ref.watch(onboardedProvider).when(
            loading: () => const Scaffold(),
            // Ошибку базы покажет главный экран.
            error: (_, _) => const WeekScreen(),
            data: (done) => done ? const WeekScreen() : const OnboardingScreen(),
          ),
        ),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/day/:date',
        builder: (_, s) => WorkoutScreen(day: s.pathParameters['date']!),
      ),
      GoRoute(
        path: '/day/:date/finish',
        builder: (_, s) => FinishScreen(day: s.pathParameters['date']!),
      ),
      GoRoute(path: '/plan', builder: (_, s) => PlanScreen(week: s.uri.queryParameters['week']),
      ),
      GoRoute(
        path: '/plan/:weekday',
        builder: (_, s) =>
            PlanDayScreen(
          weekday: int.parse(s.pathParameters['weekday']!),
          week: s.uri.queryParameters['week'],
        ),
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
      GoRoute(
        path: '/export',
        builder: (_, s) => ExportScreen(day: s.uri.queryParameters['day']),
      ),
    ],
  );
}
