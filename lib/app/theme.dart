import 'dart:math';

import 'package:material_ui/material_ui.dart';

double contrastOf(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// Сдвигает светлоту [color] в сторону от фона, пока текст не станет читаемым.
Color _readableOn(Color color, List<Color> backgrounds, Brightness brightness) {
  var hsl = HSLColor.fromColor(color);
  final step = brightness == Brightness.dark ? 0.02 : -0.02;
  var result = color;
  while (backgrounds.any((bg) => contrastOf(result, bg) < 4.5)) {
    final next = (hsl.lightness + step).clamp(0.0, 1.0);
    if (next == hsl.lightness) break;
    hsl = hsl.withLightness(next);
    result = hsl.toColor();
  }
  return result;
}

/// Палитра приложения. В виджетах брать через `context.colors`.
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
    required this.onAccent,
    required this.accentText,
  });

  final Color bg, sheet, tile, ink, mute, line, good, danger;

  /// Заливка акцентных элементов, текст на ней и акцентный текст на фоне.
  final Color accent, onAccent, accentText;

  static const defaultAccent = Color(0xFF2454E6);

  static const dark = AppColors(
    bg: Color(0xFF0E1014),
    sheet: Color(0xFF161A21),
    tile: Color(0xFF1D2129),
    ink: Color(0xFFF5F7FA),
    mute: Color(0xFF9CA5B4),
    line: Color(0xFF2C323D),
    good: Color(0xFF52D69A),
    danger: Color(0xFFFF8A80),
    accent: defaultAccent,
    onAccent: Colors.white,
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
    accent: defaultAccent,
    onAccent: Colors.white,
    accentText: defaultAccent,
  );

  /// Палитра с пользовательскими цветами; null = как в макетах.
  factory AppColors.of(Brightness brightness, {Color? accent, Color? bg}) {
    final isDark = brightness == Brightness.dark;
    final base = isDark ? dark : light;
    var result = base;
    if (bg != null && bg != base.bg) {
      Color mix(double t) => Color.lerp(bg, base.ink, t)!;
      final tile = mix(0.065);
      List<Color> on = [bg, tile];
      result = AppColors(
        bg: bg,
        sheet: isDark ? mix(0.035) : Color.lerp(bg, Colors.white, 0.6)!,
        tile: tile,
        ink: base.ink,
        mute: _readableOn(base.mute, on, brightness),
        line: mix(0.13),
        good: _readableOn(base.good, on, brightness),
        danger: _readableOn(base.danger, on, brightness),
        accent: base.accent,
        onAccent: base.onAccent,
        accentText: _readableOn(base.accentText, on, brightness),
      );
    }
    if (accent != null && accent != defaultAccent) {
      result = AppColors(
        bg: result.bg,
        sheet: result.sheet,
        tile: result.tile,
        ink: result.ink,
        mute: result.mute,
        line: result.line,
        good: result.good,
        danger: result.danger,
        accent: accent,
        onAccent: contrastOf(accent, Colors.white) >= 3 ? Colors.white : light.ink,
        accentText: _readableOn(accent, [result.bg, result.tile], brightness),
      );
    }
    return result;
  }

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
      onAccent: l(onAccent, other.onAccent),
      accentText: l(accentText, other.accentText),
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// Длительность анимации с учётом системной настройки «убрать анимации».
Duration motion(BuildContext context, [int ms = 260]) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : Duration(milliseconds: ms);

ThemeData buildTheme(Brightness brightness, {Color? accent, Color? bg}) {
  final c = AppColors.of(brightness, accent: accent, bg: bg);
  // Нажатие подсвечивает, фокус с клавиатуры даёт ещё и обводку.
  final overlay = WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.pressed)) return c.ink.withValues(alpha: 0.12);
    if (states.contains(WidgetState.focused)) return c.ink.withValues(alpha: 0.10);
    if (states.contains(WidgetState.hovered)) return c.ink.withValues(alpha: 0.06);
    return null;
  });
  final ring = WidgetStateProperty.resolveWith<BorderSide?>(
    (states) => states.contains(WidgetState.focused)
        ? BorderSide(color: c.accentText, width: 2)
        : null,
  );
  final button = ButtonStyle(
    overlayColor: overlay,
    side: ring,
    animationDuration: const Duration(milliseconds: 220),
  );
  return ThemeData(
    brightness: brightness,
    fontFamily: 'Onest',
    scaffoldBackgroundColor: c.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.accent,
      brightness: brightness,
    ).copyWith(
      primary: c.accent,
      onPrimary: c.onAccent,
      surface: c.bg,
      onSurface: c.ink,
      error: c.danger,
      outline: c.line,
    ),
    dividerColor: c.line,
    splashFactory: InkSparkle.splashFactory,
    focusColor: c.accentText.withValues(alpha: 0.18),
    highlightColor: c.ink.withValues(alpha: 0.06),
    textButtonTheme: TextButtonThemeData(style: button),
    filledButtonTheme: FilledButtonThemeData(style: button),
    iconButtonTheme: IconButtonThemeData(style: button),
    inputDecorationTheme: InputDecorationThemeData(
      floatingLabelStyle: TextStyle(color: c.accentText),
    ),
    extensions: [c],
  );
}
