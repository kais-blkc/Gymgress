import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import 'backup_section.dart';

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
          const BackupSection(),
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
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: c.tile,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              children: [
                for (final (value, label) in options)
                  Expanded(
                    child: Semantics(
                      selected: value == current,
                      child: TextButton(
                        onPressed: () => onPick(value),
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          padding: EdgeInsets.zero,
                          backgroundColor: value == current ? c.bg : Colors.transparent,
                          foregroundColor: value == current ? c.ink : c.mute,
                          textStyle: const TextStyle(
                            fontFamily: 'Onest',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        child: Text(label),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
