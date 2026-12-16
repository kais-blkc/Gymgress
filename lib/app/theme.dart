import 'package:material_ui/material_ui.dart';

/// Палитра из макетов. В виджетах брать через `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.sheet,
    required this.tile,
    required this.ink,
    required this.mute,
    required this.line,
    required this.good,
    required this.danger,
    required this.accent,
    required this.accentText,
  });

  final Color bg, sheet, tile, ink, mute, line, good, danger, accent, accentText;

  static const dark = AppColors(
    bg: Color(0xFF0E1014),
    sheet: Color(0xFF161A21),
    tile: Color(0xFF1D2129),
    ink: Color(0xFFF5F7FA),
    mute: Color(0xFF9CA5B4),
    line: Color(0xFF2C323D),
    good: Color(0xFF52D69A),
    danger: Color(0xFFFF8A80),
    accent: Color(0xFF2454E6),
    accentText: Color(0xFF8AA8FF),
  );

  static const light = AppColors(
    bg: Color(0xFFFFFFFF),
    sheet: Color(0xFFFFFFFF),
    tile: Color(0xFFEDF0F5),
    ink: Color(0xFF10141C),
    mute: Color(0xFF566070),
    line: Color(0xFFDCE1EA),
    good: Color(0xFF0F7A49),
    danger: Color(0xFFB3261E),
    accent: Color(0xFF2454E6),
    accentText: Color(0xFF2454E6),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      bg: l(bg, other.bg),
      sheet: l(sheet, other.sheet),
      tile: l(tile, other.tile),
      ink: l(ink, other.ink),
      mute: l(mute, other.mute),
      line: l(line, other.line),
      good: l(good, other.good),
      danger: l(danger, other.danger),
      accent: l(accent, other.accent),
      accentText: l(accentText, other.accentText),
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  return ThemeData(
    brightness: brightness,
    fontFamily: 'Onest',
    scaffoldBackgroundColor: c.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.accent,
      brightness: brightness,
    ).copyWith(
      primary: c.accent,
      onPrimary: Colors.white,
      surface: c.bg,
      onSurface: c.ink,
      error: c.danger,
      outline: c.line,
    ),
    dividerColor: c.line,
    extensions: [c],
  );
}
