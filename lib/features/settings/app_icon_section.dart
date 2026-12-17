import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../l10n/l10n.dart';

const _channel = MethodChannel('gymgress/app_icon');

typedef _Icon = (String key, String asset, String Function(AppLocalizations) name);

/// Ключи совпадают с activity-alias в AndroidManifest и списком в MainActivity.kt.
final _icons = <_Icon>[
  ('Classic', 'classic', (l) => l.iconClassic),
  ('Dumbbell', 'dumbbell', (l) => l.iconDumbbell),
  ('Kettlebell', 'kettlebell', (l) => l.iconKettlebell),
  ('ShakerBottle', 'shaker_bottle', (l) => l.iconShaker),
  ('ProgressChart', 'progress_chart', (l) => l.iconProgress),
  ('Checklist', 'checklist', (l) => l.iconChecklist),
  ('Athlete', 'athlete', (l) => l.iconAthlete),
];

/// Выбор иконки приложения на рабочем столе. Состояние хранит сам Android
/// (какой алиас включён), поэтому в базе и в бэкапе его нет.
class AppIconSection extends StatefulWidget {
  const AppIconSection({super.key});

  @override
  State<AppIconSection> createState() => _AppIconSectionState();
}

class _AppIconSectionState extends State<AppIconSection> {
  String _current = _icons.first.$1;

  @override
  void initState() {
    super.initState();
    _channel.invokeMethod<String>('get').then((key) {
      if (mounted && key != null) setState(() => _current = key);
    }, onError: (_) {});
  }

  Future<void> _pick(String key) async {
    setState(() => _current = key);
    try {
      await _channel.invokeMethod<void>('set', key);
    } catch (_) {
      final real = await _channel.invokeMethod<String>('get').catchError((_) => null);
      if (mounted && real != null) setState(() => _current = real);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.appIcon, style: TextStyle(fontSize: 14, color: c.mute)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (key, asset, name) in _icons)
                _IconTile(
                  label: name(context.l10n),
                  asset: 'assets/app_icons/$asset.webp',
                  selected: key == _current,
                  onTap: () => _pick(key),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(context.l10n.appIconHint, style: TextStyle(fontSize: 12, height: 1.4, color: c.mute)),
        ],
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.label, required this.asset, required this.selected, required this.onTap});

  final String label, asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      child: Pressable(
        scale: 0.94,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: SizedBox(
            width: 76,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: motion(context),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: selected ? c.ink : c.ink.withValues(alpha: 0), width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(17),
                    child: Image.asset(asset, width: 64, height: 64, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, height: 1.2, color: selected ? c.ink : c.mute),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
