import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';

typedef _Preset = (String Function(AppLocalizations), Color);

final _accents = <_Preset>[
  ((l) => l.colorBlue, AppColors.defaultAccent),
  ((l) => l.colorPurple, Color(0xFF7C3AED)),
  ((l) => l.colorPink, Color(0xFFDB2777)),
  ((l) => l.colorRed, Color(0xFFDC2626)),
  ((l) => l.colorOrange, Color(0xFFF97316)),
  ((l) => l.colorYellow, Color(0xFFF5C518)),
  ((l) => l.colorGreen, Color(0xFF16A34A)),
];

final _darkBackgrounds = <_Preset>[
  ((l) => l.colorGraphite, AppColors.dark.bg),
  ((l) => l.colorBlack, const Color(0xFF000000)),
  ((l) => l.colorNight, const Color(0xFF0A1022)),
  ((l) => l.colorPine, const Color(0xFF0A130F)),
  ((l) => l.colorPlum, const Color(0xFF140D18)),
];

final _lightBackgrounds = <_Preset>[
  ((l) => l.colorWhite, AppColors.light.bg),
  ((l) => l.colorWarm, const Color(0xFFFCF9F3)),
  ((l) => l.colorCool, const Color(0xFFF4F8FF)),
  ((l) => l.colorMint, const Color(0xFFF3FAF6)),
  ((l) => l.colorLavender, const Color(0xFFF9F6FE)),
];

class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bgKey = dark ? darkBgSettingKey : lightBgSettingKey;
    final backgrounds = dark ? _darkBackgrounds : _lightBackgrounds;
    void save(String key, Color color) => ref
        .read(databaseProvider)
        .setSetting(key, color.toARGB32().toRadixString(16));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Swatches(
          title: context.l10n.accentColor,
          presets: _accents,
          current: ref.watch(colorSettingProvider(accentSettingKey)).value ??
              AppColors.defaultAccent,
          minLightness: 0.28,
          maxLightness: 0.72,
          onPick: (color) => save(accentSettingKey, color),
        ),
        _Swatches(
          title: dark ? context.l10n.bgDark : context.l10n.bgLight,
          presets: backgrounds,
          current: ref.watch(colorSettingProvider(bgKey)).value ?? backgrounds.first.$2,
          minLightness: dark ? 0 : 0.92,
          maxLightness: dark ? 0.12 : 1,
          onPick: (color) => save(bgKey, color),
        ),
      ],
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.title,
    required this.presets,
    required this.current,
    required this.minLightness,
    required this.maxLightness,
    required this.onPick,
  });

  final String title;
  final List<_Preset> presets;
  final Color current;
  final double minLightness, maxLightness;
  final void Function(Color) onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final custom = !presets.any((p) => p.$2 == current);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 14, color: c.mute)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (name, color) in presets)
                _Swatch(label: name(context.l10n), color: color, selected: color == current, onTap: () => onPick(color)),
              _Swatch(
                label: context.l10n.customColor,
                color: custom ? current : c.tile,
                icon: Icons.colorize,
                selected: custom,
                onTap: () async {
                  final picked = await showModalBottomSheet<Color>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: c.sheet,
                    builder: (_) => _ColorSheet(
                      title: title,
                      initial: current,
                      minLightness: minLightness,
                      maxLightness: maxLightness,
                    ),
                  );
                  if (picked != null) onPick(picked);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final mark = contrastOf(color, Colors.white) >= 3 ? Colors.white : AppColors.light.ink;
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      child: Pressable(
        scale: 0.9,
        child: AnimatedContainer(
          duration: motion(context),
          curve: Curves.easeOutCubic,
          width: 44,
          height: 44,
          padding: EdgeInsets.all(selected ? 3 : 0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: selected ? c.ink : c.ink.withValues(alpha: 0), width: 2),
          ),
          child: Material(
            color: color,
            shape: CircleBorder(side: BorderSide(color: c.line)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: AnimatedSwitcher(
                duration: motion(context, 200),
                child: icon != null
                    ? Icon(icon, key: const ValueKey('icon'), size: 18, color: color == c.tile ? c.ink : mark)
                    : selected
                        ? Icon(Icons.check, key: const ValueKey('check'), size: 18, color: mark)
                        : const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorSheet extends StatefulWidget {
  const _ColorSheet({
    required this.title,
    required this.initial,
    required this.minLightness,
    required this.maxLightness,
  });

  final String title;
  final Color initial;
  final double minLightness, maxLightness;

  @override
  State<_ColorSheet> createState() => _ColorSheetState();
}

class _ColorSheetState extends State<_ColorSheet> {
  late var _hsl = () {
    final hsl = HSLColor.fromColor(widget.initial);
    return hsl.withLightness(hsl.lightness.clamp(widget.minLightness, widget.maxLightness));
  }();

  Widget _slider(String label, double value, double min, double max, HSLColor Function(double) set) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 10),
      Text(label, style: TextStyle(fontSize: 13, color: context.colors.mute)),
      Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        label: label,
        padding: const EdgeInsets.symmetric(vertical: 10),
        onChanged: (v) => setState(() => _hsl = set(v)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Container(
              height: 64,
              decoration: BoxDecoration(
                color: _hsl.toColor(),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.colors.line),
              ),
            ),
            _slider(context.l10n.hue, _hsl.hue, 0, 360, _hsl.withHue),
            _slider(context.l10n.saturation, _hsl.saturation, 0, 1, _hsl.withSaturation),
            _slider(context.l10n.lightness, _hsl.lightness, widget.minLightness, widget.maxLightness, _hsl.withLightness),
            const SizedBox(height: 14),
            PillButton(label: context.l10n.done, onPressed: () => Navigator.of(context).pop(_hsl.toColor())),
          ],
        ),
      ),
    );
  }
}
