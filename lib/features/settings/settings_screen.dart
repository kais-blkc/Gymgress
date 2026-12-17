import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/segmented.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import 'backup_section.dart';
import 'appearance_section.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _themes = [
    (ThemeMode.dark, 'Тёмная'),
    (ThemeMode.light, 'Светлая'),
    (ThemeMode.system, 'Системная'),
  ];
  static const _steps = [(1.25, '1,25'), (2.5, '2,5'), (5.0, '5')];
  static const _rests = [(60, '1:00'), (90, '1:30'), (120, '2:00'), (180, '3:00')];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void save(String key, String value) =>
        ref.read(databaseProvider).setSetting(key, value);
    return PageScaffold(
      title: 'Настройки',
      child: ListView(
        children: [
          _Segments<ThemeMode>(
            title: 'Тема',
            options: _themes,
            current: ref.watch(themeModeProvider).value ?? ThemeMode.system,
            onPick: (v) => save(themeSettingKey, v.name),
          ),
          _Segments<double>(
            title: 'Шаг веса, кг',
            options: _steps,
            current: ref.watch(weightStepProvider).value ?? 2.5,
            onPick: (v) => save(weightStepSettingKey, '$v'),
          ),
          _Segments<int>(
            title: 'Отдых между подходами',
            options: _rests,
            current: ref.watch(restSecondsProvider).value ?? 120,
            onPick: (v) => save(restSettingKey, '$v'),
          ),
          const AppearanceSection(),
          const BackupSection(),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 28),
            child: Text(
              'Иллюстрации упражнений: Everkinetic и wger.de, лицензии CC BY-SA 4.0 и 3.0 '
              '(creativecommons.org/licenses/by-sa), обработаны. Часть иллюстраций создана ИИ.',
              style: TextStyle(fontSize: 12, height: 1.4, color: context.colors.mute),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segments<T> extends StatelessWidget {
  const _Segments({
    required this.title,
    required this.options,
    required this.current,
    required this.onPick,
  });

  final String title;
  final List<(T, String)> options;
  final T current;
  final void Function(T) onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: TextStyle(fontSize: 14, color: c.mute)),
          const SizedBox(height: 8),
          Segmented<T>(options: options, value: current, onChanged: onPick),
        ],
      ),
    );
  }
}
