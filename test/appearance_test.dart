import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/app/exercise_art.dart';
import 'package:gymgress/data/db/seed.dart';
import 'package:gymgress/data/db/seed_keys.dart';
import 'package:gymgress/app/motion.dart';
import 'package:gymgress/app/segmented.dart';
import 'package:gymgress/app/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('палитра', () {
    test('без настроек совпадает с макетом', () {
      expect(AppColors.of(Brightness.dark), same(AppColors.dark));
      expect(AppColors.of(Brightness.light), same(AppColors.light));
    });

    test('текст читается при любом акценте и фоне из разрешённого диапазона', () {
      for (final brightness in Brightness.values) {
        final dark = brightness == Brightness.dark;
        for (var hue = 0.0; hue < 360; hue += 30) {
          for (final lightness in dark ? [0.0, 0.06, 0.12] : [0.92, 0.96, 1.0]) {
            for (final accentLightness in [0.3, 0.5, 0.7]) {
              final c = AppColors.of(
                brightness,
                bg: HSLColor.fromAHSL(1, hue, 0.4, lightness).toColor(),
                accent: HSLColor.fromAHSL(1, hue, 0.9, accentLightness).toColor(),
              );
              for (final surface in [c.bg, c.tile]) {
                for (final text in [c.ink, c.mute, c.accentText, c.good, c.danger]) {
                  expect(contrastOf(text, surface), greaterThanOrEqualTo(4.4));
                }
              }
              expect(contrastOf(c.onAccent, c.accent), greaterThanOrEqualTo(3));
            }
          }
        }
      }
    });

    test('на жёлтом акценте текст тёмный, на синем белый', () {
      expect(AppColors.of(Brightness.dark, accent: const Color(0xFFF5C518)).onAccent, AppColors.light.ink);
      expect(AppColors.of(Brightness.dark, accent: const Color(0xFF7C3AED)).onAccent, Colors.white);
    });
  });

  group('переключатель', () {
    Widget app() {
      var value = 0;
      return MaterialApp(
        theme: buildTheme(Brightness.dark),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 308,
              child: StatefulBuilder(
                builder: (_, setState) => Segmented<int>(
                  options: const [(0, 'а'), (1, 'б'), (2, 'в')],
                  value: value,
                  onChanged: (v) => setState(() => value = v),
                ),
              ),
            ),
          ),
        ),
      );
    }

    double thumbX(WidgetTester t) => t
        .getTopLeft(find.descendant(
          of: find.byKey(const ValueKey('segmented-thumb')),
          matching: find.byType(DecoratedBox),
        ))
        .dx;

    testWidgets('плашка едет через промежуточные положения', (t) async {
      await t.pumpWidget(app());
      final start = thumbX(t);
      await t.tap(find.text('в'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 140));
      final middle = thumbX(t);
      await t.pumpAndSettle();
      final end = thumbX(t);
      expect(end - start, closeTo(200, 0.5));
      expect(middle, greaterThan(start + 40));
      expect(middle, lessThan(end - 40));
    });
  });

  testWidgets('нажатие уменьшает элемент и не мешает тапу', (t) async {
    var taps = 0;
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Pressable(
            child: FilledButton(onPressed: () => taps++, child: const Text('ок')),
          ),
        ),
      ),
    ));
    double scale() => t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
    final gesture = await t.startGesture(t.getCenter(find.text('ок')));
    await t.pump();
    expect(scale(), 0.96);
    await gesture.up();
    await t.pumpAndSettle();
    expect(scale(), 1);
    expect(taps, 1);
  });

  group('иллюстрации', () {
    test('каждая привязана к встроенному упражнению', () {
      final names = {for (final e in seedExercises) e.$1};
      expect(seedExerciseKeys.keys.toSet().difference(names), isEmpty);
    });

    test('есть у всех встроенных упражнений', () {
      final names = {for (final e in seedExercises) e.$1};
      expect(names.difference(seedExerciseKeys.keys.toSet()), isEmpty);
    });

    test('у каждой есть все фазы, лишних файлов нет', () {
      final expected = {
        for (final slug in seedExerciseKeys.values)
          for (var frame = 1; frame <= framesOf(slug); frame++) artAsset(slug, frame),
      };
      final actual = {
        for (final f in Directory('assets/exercises').listSync())
          if (f.path.endsWith('.webp')) f.path,
      };
      expect(actual, expected);
    });
  });

}
