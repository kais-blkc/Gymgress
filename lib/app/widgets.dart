import '../l10n/l10n.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'theme.dart';

/// Круглая кнопка 44×44 из макетов.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(scale: 0.9, child: IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon, size: 22),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        backgroundColor: filled ? c.tile : Colors.transparent,
        foregroundColor: filled ? c.ink : c.accentText,
      ),
    ));
  }
}

/// Общий каркас внутреннего экрана: «назад», заголовок, контент.
class PageScaffold extends StatelessWidget {
  const PageScaffold({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 16, 28, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RoundIconButton(
                icon: Icons.chevron_left,
                label: context.l10n.back,
                onPressed: () => context.canPop() ? context.pop() : context.go('/'),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Широкая кнопка-пилюля из макетов.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.accent = true,
    this.accentText = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool accent;
  final bool accentText;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(scale: 0.97, enabled: onPressed != null, child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        backgroundColor: accent ? c.accent : c.tile,
        foregroundColor: accent ? c.onAccent : (accentText ? c.accentText : c.ink),
        disabledBackgroundColor: c.tile,
        disabledForegroundColor: c.mute,
        textStyle: const TextStyle(
          fontFamily: 'Onest',
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ],
      ),
    ));
  }
}

/// Выбираемая пилюля: группы мышц, снаряды.
class SelectChip extends StatelessWidget {
  const SelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      child: Pressable(scale: 0.94, child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          backgroundColor: selected ? c.accent : c.tile,
          foregroundColor: selected ? c.onAccent : c.ink,
          textStyle: const TextStyle(
            fontFamily: 'Onest',
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        child: Text(label),
      )),
    );
  }
}

/// Квадрат с иконкой снаряда слева от названия упражнения.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 52,
    height: 52,
    decoration: BoxDecoration(
      color: context.colors.tile,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, size: 24, color: context.colors.accentText),
  );
}
