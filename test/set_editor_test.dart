import 'package:flutter_test/flutter_test.dart';
import 'package:gymgress/app/theme.dart';
import 'package:gymgress/data/db/database.dart';
import 'package:gymgress/data/workout_repository.dart';
import 'package:gymgress/features/workout/set_sheets.dart';
import 'package:gymgress/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Exercise ex(TrackingType t, {bool useWeight = true}) => Exercise(
    id: 1,
    name: 'Тест',
    muscleGroup: MuscleGroup.abs,
    equipment: t == TrackingType.weightReps ? Equipment.barbell : Equipment.bodyweight,
    tracking: t,
    useWeight: useWeight,
    isCustom: true,
    archived: false,
  );

  /// Открывает окно на узком экране и возвращает функцию, отдающую результат.
  Future<SetEdit? Function()> open(WidgetTester t, Exercise e, {SetValues? initial, String lang = 'ru'}) async {
    t.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SetEdit? result;
    await t.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.dark),
      locale: Locale(lang),
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showSetEditor(context, exercise: e, weightStep: 2.5, initial: initial),
          child: const Text('открыть'),
        ),
      ),
    ));
    await t.pumpAndSettle();
    await t.tap(find.text('открыть'));
    await t.pumpAndSettle();
    return () => result;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> keys(WidgetTester t, String s) async {
    for (final k in s.split('')) {
      await tap(t, find.widgetWithText(TextButton, k));
    }
  }

  testWidgets('вес с дробью, потом повторы, потом шаг', (t) async {
    final result = await open(t, ex(TrackingType.weightReps), initial: (weightKg: 50, reps: 10, seconds: null));
    await keys(t, '47,5');
    await tap(t, find.byIcon(Icons.add));
    await tap(t, find.byKey(const ValueKey('set-editor-reps')));
    await keys(t, '12');
    await tap(t, find.text('Готово'));
    expect(result(), (values: (weightKg: 50.0, reps: 12, seconds: null), useWeight: null));
  });

  testWidgets('свой вес: доп. вес 0, можно убрать', (t) async {
    final result = await open(t, ex(TrackingType.reps));
    expect(find.text('Доп. вес'), findsOneWidget);
    await tap(t, find.text('Убрать вес'));
    expect(find.text('Доп. вес'), findsNothing);
    await tap(t, find.text('Записать подход'));
    expect(result(), (values: (weightKg: null, reps: 10, seconds: null), useWeight: false));
  });

  testWidgets('вес можно вернуть', (t) async {
    final result = await open(t, ex(TrackingType.reps, useWeight: false), initial: (weightKg: null, reps: 8, seconds: null));
    await tap(t, find.text('Добавить вес'));
    await keys(t, '10');
    await tap(t, find.text('Готово'));
    expect(result(), (values: (weightKg: 10.0, reps: 8, seconds: null), useWeight: true));
  });

  testWidgets('время набирается как в таймере: 130 это 1:30', (t) async {
    final result = await open(t, ex(TrackingType.time), initial: (weightKg: null, reps: null, seconds: 45));
    await keys(t, '130');
    expect(find.text('1:30'), findsOneWidget);
    await tap(t, find.text('Готово'));
    expect(result()!.values!.seconds, 90);
  });

  testWidgets('удаление; турецкий помещается', (t) async {
    final result = await open(t, ex(TrackingType.time), initial: (weightKg: 10, reps: null, seconds: 45), lang: 'tr');
    await tap(t, find.text('Seti sil'));
    expect(result(), (values: null, useWeight: null));
  });
}
