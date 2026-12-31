import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/segmented.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import 'backup_section.dart';
import 'app_icon_section.dart';
import 'appearance_section.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// Названия языков даны на них самих, чтобы свой можно было найти в любой локали.
  static const _languages = [('ru', 'Русский'), ('en', 'English'), ('tr', 'Türkçe')];
  static const _steps = [(1.25, '1,25'), (2.5, '2,5'), (5.0, '5')];
  static const _rests = [(60, '1:00'), (90, '1:30'), (120, '2:00'), (180, '3:00')];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void save(String key, String value) =>
        ref.read(databaseProvider).setSetting(key, value);
    return PageScaffold(
      title: context.l10n.settings,
      child: ListView(
        children: [
          _Segments<ThemeMode>(
            title: context.l10n.theme,
            options: [
              (ThemeMode.dark, context.l10n.themeDark),
              (ThemeMode.light, context.l10n.themeLight),
              (ThemeMode.system, context.l10n.themeSystem),
            ],
            current: ref.watch(themeModeProvider).value ?? ThemeMode.system,
            onPick: (v) => save(themeSettingKey, v.name),
          ),
          _Segments<double>(
            title: context.l10n.weightStep,
            options: [for (final (v, label) in _steps) (v, label.replaceAll(',', context.l10n.decimalSeparator))],
            current: ref.watch(weightStepProvider).value ?? 2.5,
            onPick: (v) => save(weightStepSettingKey, '$v'),
          ),
          _Segments<int>(
            title: context.l10n.restBetweenSets,
            options: _rests,
            current: ref.watch(restSecondsProvider).value ?? 120,
            onPick: (v) => save(restSettingKey, '$v'),
          ),
          _Segments<bool>(
            title: context.l10n.tips,
            note: context.l10n.tipsNote,
            options: [(true, context.l10n.tipsOn), (false, context.l10n.tipsOff)],
            current: ref.watch(tipsEnabledProvider).value ?? true,
            onPick: (v) => save(tipsSettingKey, v ? '1' : '0'),
          ),
          Text(context.l10n.language, style: TextStyle(fontSize: 14, color: context.colors.mute)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (code, name) in [(null, context.l10n.languageSystem), ..._languages])
                SelectChip(
                  label: name,
                  selected: ref.watch(languageProvider).value == code,
                  onTap: () => save(languageSettingKey, code ?? 'system'),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const AppearanceSection(),
          const AppIconSection(),
          const BackupSection(),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 20, 0, 28),
            child: Text(
              context.l10n.attribution,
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
    this.note,
  });

  final String title;
  final String? note;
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
          if (note != null) ...[
            const SizedBox(height: 8),
            Text(note!, style: TextStyle(fontSize: 13, height: 1.4, color: c.mute)),
          ],
        ],
      ),
    );
  }
}
