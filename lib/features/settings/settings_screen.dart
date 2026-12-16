import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';

/// Пока только тема. Единицы, шаг веса, отдых и бэкап добавятся на своих этапах.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _options = [
    (ThemeMode.dark, 'Тёмная'),
    (ThemeMode.light, 'Светлая'),
    (ThemeMode.system, 'Системная'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final current = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    return PageScaffold(
      title: 'Настройки',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Тема', style: TextStyle(fontSize: 14, color: c.mute)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: c.tile,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              children: [
                for (final (mode, label) in _options)
                  Expanded(
                    child: Semantics(
                      selected: mode == current,
                      child: TextButton(
                        onPressed: () => ref
                            .read(databaseProvider)
                            .setSetting(themeSettingKey, mode.name),
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          padding: EdgeInsets.zero,
                          backgroundColor: mode == current ? c.bg : Colors.transparent,
                          foregroundColor: mode == current ? c.ink : c.mute,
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
