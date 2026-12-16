import 'package:go_router/go_router.dart';

import '../features/placeholder/placeholder_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/week/week_screen.dart';

GoRouter buildRouter() {
  GoRoute stub(String path, String title, int stage) => GoRoute(
    path: path,
    builder: (_, _) => PlaceholderScreen(title: title, stage: stage),
  );

  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WeekScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      stub('/day/:date', 'Тренировка', 3),
      stub('/day/:date/finish', 'Итог тренировки', 3),
      stub('/plan', 'План недели', 3),
      stub('/plan/:weekday', 'День программы', 3),
      stub('/exercises', 'Добавить упражнение', 3),
      stub('/exercises/new', 'Своё упражнение', 3),
      stub('/progress', 'Прогресс', 4),
      stub('/progress/:exerciseId', 'Прогресс упражнения', 4),
      stub('/export', 'Экспорт в ИИ', 5),
    ],
  );
}
