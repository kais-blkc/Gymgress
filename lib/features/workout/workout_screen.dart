import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/exercise_art.dart';
import '../../app/labels.dart';
import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/summary.dart';
import '../../data/workout_repository.dart';
import '../plan/plan_screen.dart';
import 'rest_sheet.dart';
import 'set_sheets.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key, required this.day});

  /// Дата в формате yyyy-MM-dd.
  final String day;

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  int? _openSet;
  bool _adding = false;

  late final DateTime _date = DateTime.parse(widget.day);
  WorkoutRepository get _repo => ref.read(repositoryProvider);

  Future<void> _addSet(DayExercise e) async {
    if (_adding) return;
    _adding = true;
    try {
      final values = e.suggestion ??
          await showFirstSet(
            context,
            exercise: e.exercise,
            weightStep: ref.read(weightStepProvider).value ?? 2.5,
          );
      if (values == null) return;
      final id = await _repo.addSet(_date, e.exercise.id, values);
      if (mounted) setState(() => _openSet = id);
    } finally {
      _adding = false;
    }
  }

  Future<void> _delete(WorkoutSet set) async {
    final repo = _repo;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _openSet = null);
    await repo.deleteSet(set.id);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: const Text('Подход удалён'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(28, 0, 28, 84),
        duration: const Duration(seconds: 4),
        persist: false,
        action: SnackBarAction(label: 'Отменить', onPressed: () => repo.restoreSet(set)),
      ));
  }

  Future<void> _addExercises() async {
    final ids = await context.push<List<int>>('/exercises');
    if (ids != null && ids.isNotEmpty) await _repo.addExercisesToDay(_date, ids);
  }

  Future<void> _pickTemplate() async {
    final plan = await _repo.watchPlan().first;
    if (!mounted) return;
    final options = plan.where((d) => !d.day.isRest).toList();
    final weekday = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: context.colors.sheet,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(28, 4, 28, 8),
              child: Text('Какую тренировку делаем?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ),
            if (options.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 16),
                child: Text('В плане пока нет тренировочных дней', style: TextStyle(color: sheet.colors.mute)),
              ),
            for (final d in options)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 28),
                title: Text(d.day.name ?? 'Тренировка'),
                subtitle: Text('${weekdayFull[d.day.weekday - 1]} · ${exercisesCount(d.exercises.length)}'),
                onTap: () => Navigator.of(sheet).pop(d.day.weekday),
              ),
          ],
        ),
      ),
    );
    if (weekday == null) return;
    await _repo.useTemplate(_date, weekday);
  }

  Future<void> _finish(Session session) async {
    await _repo.finish(session.id);
    ref.read(restTimerProvider.notifier).clear();
    if (mounted) context.push('/day/${widget.day}/finish');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    ref.watch(weightStepProvider);
    ref.watch(restSecondsProvider);
    final today = DateTime.now();
    final future = _date.isAfter(DateTime(today.year, today.month, today.day));
    return ref.watch(dayProvider(widget.day)).when(
      loading: () => const Scaffold(body: SizedBox.shrink()),
      error: (e, _) => PageScaffold(title: 'Тренировка', child: Text('Не удалось загрузить день: $e')),
      data: (view) {
        final empty = view.exercises.isEmpty;
        final rest = view.session == null && view.sourceWeekday == null;
        return PageScaffold(
          title: rest ? 'Отдых' : (view.name ?? 'Тренировка'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat('EEEE, d MMMM', 'ru').format(_date),
                      style: TextStyle(fontSize: 15, color: c.mute),
                    ),
                  ),
                  if (!future && !empty)
                    TextButton.icon(
                      onPressed: () => showRest(context, ref),
                      icon: const Icon(Icons.timer_outlined, size: 20),
                      label: const Text('Отдых'),
                      style: TextButton.styleFrom(minimumSize: const Size(0, 44), foregroundColor: c.accentText),
                    ),
                ],
              ),
              if (future)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text('Этот день ещё не наступил. Записать подходы можно будет в сам день.',
                      style: TextStyle(fontSize: 14, color: c.mute)),
                ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final e in view.exercises) _exercise(e, future),
                    if (!future) ...[
                      PillButton(label: 'Добавить упражнение', icon: Icons.add, accent: false, onPressed: _addExercises),
                      if (view.setCount == 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TextButton(
                            onPressed: _pickTemplate,
                            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48), foregroundColor: c.accentText),
                            child: const Text('Сделать другую тренировку'),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              if (view.session != null && view.setCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 16),
                  child: PillButton(
                    label: view.session!.finishedAt == null ? 'Завершить тренировку' : 'Итог тренировки',
                    icon: Icons.check,
                    onPressed: () => _finish(view.session!),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _exercise(DayExercise e, bool future) {
    final c = context.colors;
    final t = e.exercise.tracking;
    final last = e.previous.isEmpty
        ? 'первый раз'
        : 'в прошлый раз ${e.previous.map((s) => formatSetShort(s, t)).join(', ')}';
    return Container(
      margin: const EdgeInsets.only(bottom: 22),
      padding: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExerciseTile(e.exercise),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.exercise.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                    Text('${e.exercise.equipment.label} · $last', style: TextStyle(fontSize: 13, color: c.mute)),
                  ],
                ),
              ),
              if (!future) ...[
                const SizedBox(width: 8),
                Pressable(
                  scale: 0.9,
                  child: IconButton(
                    onPressed: () => _addSet(e),
                    tooltip: 'Добавить подход: ${e.exercise.name}',
                    icon: const Icon(Icons.add, size: 24),
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(44),
                      backgroundColor: c.tile,
                      foregroundColor: c.accentText,
                    ),
                  ),
                ),
              ],
            ],
          ),
          AnimatedSize(
            duration: motion(context),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final (i, s) in e.sets.indexed) ..._set(e, i, s)],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _set(DayExercise e, int index, WorkoutSet s) {
    final c = context.colors;
    final t = e.exercise.tracking;
    final open = _openSet == s.id;
    final v = valuesOf(s);
    final delta = index < e.previous.length ? improvementOf(v, e.previous[index], t) : null;
    final fg = open ? c.onAccent : c.ink;
    final step = ref.read(weightStepProvider).value ?? 2.5;

    Widget stepper({required String value, required String name, required VoidCallback minus, required VoidCallback plus, required VoidCallback edit}) =>
        Expanded(
          child: Container(
            decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Pressable(scale: 0.88, child: IconButton(onPressed: minus, tooltip: 'Меньше: $name', icon: const Icon(Icons.remove, size: 20))),
                Expanded(
                  child: InkWell(
                    onTap: edit,
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, decoration: TextDecoration.underline)),
                        ),
                      ),
                    ),
                  ),
                ),
                Pressable(scale: 0.88, child: IconButton(onPressed: plus, tooltip: 'Больше: $name', icon: const Icon(Icons.add, size: 20))),
              ],
            ),
          ),
        );

    return [
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Pressable(scale: 0.98, child: AnimatedContainer(
          duration: motion(context, 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: open ? c.accent : c.accent.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(14),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
            onTap: () => setState(() => _openSet = open ? null : s.id),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  SizedBox(width: 20, child: Text('${index + 1}', style: TextStyle(fontSize: 14, color: open ? c.onAccent : c.mute))),
                  const SizedBox(width: 8),
                  Expanded(child: Text(formatSet(v, t), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: fg))),
                  if (delta != null) ...[
                    Icon(Icons.arrow_upward, size: 14, color: open ? c.onAccent : c.good),
                    const SizedBox(width: 4),
                    Text(delta, style: TextStyle(fontSize: 13, color: open ? c.onAccent : c.good)),
                  ],
                ],
              ),
            ),
          )),
        )),
      ),
      if (open) ...[
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              if (t == TrackingType.weightReps) ...[
                stepper(
                  value: '${formatNumber(s.weightKg ?? 0)} кг',
                  name: 'вес',
                  minus: () => _repo.nudgeSet(s.id, weight: -step),
                  plus: () => _repo.nudgeSet(s.id, weight: step),
                  edit: () async {
                    final n = await showKeypad(context, title: 'Вес', unit: 'кг', initial: s.weightKg ?? 0, decimal: true);
                    if (n != null) await _repo.updateSet(s.id, (weightKg: n, reps: s.reps, seconds: s.seconds));
                  },
                ),
                const SizedBox(width: 8),
              ],
              if (t != TrackingType.time)
                stepper(
                  value: '${s.reps ?? 0} повт.',
                  name: 'повторы',
                  minus: () => _repo.nudgeSet(s.id, reps: -1),
                  plus: () => _repo.nudgeSet(s.id, reps: 1),
                  edit: () async {
                    final n = await showKeypad(context, title: 'Повторы', unit: 'повт.', initial: (s.reps ?? 0).toDouble(), decimal: false);
                    if (n != null) await _repo.updateSet(s.id, (weightKg: s.weightKg, reps: n.round(), seconds: s.seconds));
                  },
                )
              else
                stepper(
                  value: formatSeconds(s.seconds ?? 0),
                  name: 'время',
                  minus: () => _repo.nudgeSet(s.id, seconds: -5),
                  plus: () => _repo.nudgeSet(s.id, seconds: 5),
                  edit: () async {
                    final n = await showStopwatch(context);
                    if (n != null) await _repo.updateSet(s.id, (weightKg: null, reps: null, seconds: n));
                  },
                ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: () => _delete(s),
          icon: const Icon(Icons.delete_outline, size: 18),
          label: const Text('Удалить подход'),
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(44), foregroundColor: c.danger),
        ),
      ],
    ];
  }
}
