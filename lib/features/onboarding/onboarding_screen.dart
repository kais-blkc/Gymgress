import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';

/// Первый запуск: язык, тема, затем подсказки. Выбор применяется сразу.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _steps = 3;
  var _step = 0;

  void _save(String key, String value) =>
      ref.read(databaseProvider).setSetting(key, value);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final first = _step == 0;
    final last = _step == _steps - 1;
    return PopScope(
      canPop: first,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (!first)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: RoundIconButton(
                            icon: Icons.chevron_left,
                            label: l.back,
                            onPressed: () => setState(() => _step--),
                          ),
                        ),
                      ExcludeSemantics(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < _steps; i++)
                              AnimatedContainer(
                                duration: motion(context),
                                curve: Curves.easeInOutCubic,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: i == _step ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i == _step ? c.accent : c.line,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: motion(context),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: SingleChildScrollView(
                      key: ValueKey(_step),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 28),
                          Text(
                            [l.chooseLanguage, l.chooseTheme, l.tipsTitle][_step],
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(last ? l.tipsSubtitle : l.changeLater, style: TextStyle(fontSize: 15, color: c.mute)),
                          const SizedBox(height: 28),
                          ...switch (_step) {
                            0 => _languages(l),
                            1 => _themes(l),
                            _ => _tips(l),
                          },
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                PillButton(
                  label: last ? l.getStarted : l.next,
                  onPressed: last
                      ? () => _save(onboardedSettingKey, '1')
                      : () => setState(() => _step++),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _languages(AppLocalizations l) => [
    // Подсвечен язык, на котором приложение сейчас: выбранный или системный.
    for (final (code, name) in const [('ru', 'Русский'), ('en', 'English'), ('tr', 'Türkçe')])
      _Option(
        label: name,
        selected: l.localeName == code,
        onTap: () => _save(languageSettingKey, code),
      ),
  ];

  List<Widget> _tips(AppLocalizations l) => [
    _Tip(Icons.edit_outlined, '1. ${l.tipPlanTitle}', l.tipPlanText),
    _Tip(Icons.add, '2. ${l.tipSetTitle}', l.tipSetText),
    _Tip(Icons.trending_up, '3. ${l.tipProgressTitle}', l.tipProgressText),
    Divider(height: 1, color: context.colors.line),
    const SizedBox(height: 22),
    _Tip(Icons.settings_outlined, l.tipSettingsTitle, l.tipSettingsText),
  ];

  List<Widget> _themes(AppLocalizations l) {
    final current = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final accent = ref.watch(colorSettingProvider(accentSettingKey)).value;
    AppColors of(Brightness b) => AppColors.of(b, accent: accent);
    final dark = of(Brightness.dark), light = of(Brightness.light);
    return [
      for (final (mode, name, colors) in [
        (ThemeMode.system, l.themeSystem, [light, dark]),
        (ThemeMode.light, l.themeLight, [light]),
        (ThemeMode.dark, l.themeDark, [dark]),
      ])
        _Option(
          label: name,
          selected: current == mode,
          leading: _Preview(colors),
          onTap: () => _save(themeSettingKey, mode.name),
        ),
    ];
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.label, required this.selected, required this.onTap, this.leading});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(22);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        selected: selected,
        button: true,
        child: Pressable(
          scale: 0.98,
          child: AnimatedContainer(
            duration: motion(context),
            curve: Curves.easeInOutCubic,
            decoration: BoxDecoration(
              color: c.tile,
              borderRadius: radius,
              border: Border.all(color: selected ? c.accent : c.tile, width: 2),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: radius,
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 68),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(leading == null ? 20 : 12, 12, 16, 12),
                    child: Row(
                      children: [
                        if (leading != null) ...[leading!, const SizedBox(width: 16)],
                        Expanded(
                          child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                        ),
                        AnimatedScale(
                          scale: selected ? 1 : 0,
                          duration: motion(context),
                          curve: Curves.easeOutBack,
                          child: Icon(Icons.check_circle, color: c.accent),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.icon, this.title, this.text);

  final IconData icon;
  final String title, text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                const SizedBox(height: 3),
                Text(text, style: TextStyle(fontSize: 14, height: 1.35, color: c.mute)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Миниатюра экрана приложения; две палитры = левая и правая половины.
class _Preview extends StatelessWidget {
  const _Preview(this.palettes);

  final List<AppColors> palettes;

  Widget _screen(AppColors c) {
    Widget bar(double width, double height, Color color) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
    );
    return Container(
      color: c.bg,
      padding: const EdgeInsets.all(9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(34, 6, c.ink),
          const SizedBox(height: 9),
          bar(58, 16, c.tile),
          const SizedBox(height: 5),
          bar(58, 16, c.tile),
          const Spacer(),
          bar(58, 14, c.accent),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 76,
      height: 110,
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _screen(palettes.first),
          if (palettes.length > 1) ClipRect(clipper: _RightHalf(), child: _screen(palettes.last)),
        ],
      ),
    ),
  );
}

class _RightHalf extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) => Rect.fromLTRB(size.width / 2, 0, size.width, size.height);

  @override
  bool shouldReclip(_RightHalf old) => false;
}
