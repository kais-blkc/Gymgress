import '../../l10n/l10n.dart';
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
    final l = context.l10n;
    setState(() => _openSet = null);
    await repo.deleteSet(set.id);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(l.setDeleted),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(28, 0, 28, 84),
        duration: const Duration(seconds: 4),
        persist: false,
        action: SnackBarAction(label: l.undo, onPressed: () => repo.restoreSet(set)),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 4, 28, 8),
              child: Text(sheet.l10n.whichWorkout, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ),
            if (options.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 16),
                child: Text(sheet.l10n.noTrainingDays, style: TextStyle(color: sheet.colors.mute)),
              ),
            for (final d in options)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 28),
                title: Text(d.day.name ?? sheet.l10n.workout),
                subtitle: Text('${sheet.l10n.weekdayFullNames[d.day.weekday - 1]} · ${sheet.l10n.exercisesCount(d.exercises.length)}'),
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
      error: (e, _) => PageScaffold(title: context.l10n.workout, child: Text(context.l10n.dayLoadError('$e'))),
      data: (view) {
        final empty = view.exercises.isEmpty;
        final rest = view.session == null && view.sourceWeekday == null;
        return PageScaffold(
          title: rest ? context.l10n.rest : (view.name ?? context.l10n.workout),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat('EEEE, d MMMM', context.l10n.localeName).format(_date),
                      style: TextStyle(fontSize: 15, color: c.mute),
                    ),
                  ),
                  if (!future && !empty)
                    TextButton.icon(
                      onPressed: () => showRest(context, ref),
                      icon: const Icon(Icons.timer_outlined, size: 20),
                      label: Text(context.l10n.rest),
                      style: TextButton.styleFrom(minimumSize: const Size(0, 44), foregroundColor: c.accentText),
                    ),
                ],
              ),
              if (future)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(context.l10n.futureDay,
                      style: TextStyle(fontSize: 14, color: c.mute)),
                ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 16),
                  children: [
                    for (final e in view.exercises) _exercise(e, future),
                    if (!future) ...[
                      PillButton(label: context.l10n.addExercise, icon: Icons.add, accent: false, onPressed: _addExercises),
                      if (view.setCount == 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TextButton(
                            onPressed: _pickTemplate,
                            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48), foregroundColor: c.accentText),
                            child: Text(context.l10n.doAnotherWorkout),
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
                    label: view.session!.finishedAt == null ? context.l10n.finishWorkout : context.l10n.workoutSummary,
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
        ? context.l10n.firstTime
        : context.l10n.lastTime(e.previous.map((s) => formatSetShort(s, t, context.l10n)).join(', '));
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
                    Text(e.exercise.title(context.l10n), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                    Text('${e.exercise.equipment.label(context.l10n)} · $last', style: TextStyle(fontSize: 13, color: c.mute)),
                  ],
                ),
              ),
              if (!future) ...[
                const SizedBox(width: 8),
                Pressable(
                  scale: 0.9,
                  child: IconButton(
                    onPressed: () => _addSet(e),
                    tooltip: context.l10n.addSetTo(e.exercise.title(context.l10n)),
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
    final delta = index < e.previous.length ? improvementOf(v, e.previous[index], t, context.l10n) : null;
    final fg = open ? c.onAccent : c.ink;
    final step = ref.read(weightStepProvider).value ?? 2.5;

    Widget stepper({required String value, required String name, required VoidCallback minus, required VoidCallback plus, required VoidCallback edit}) =>
        Expanded(
          child: Container(
            decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Pressable(scale: 0.88, child: IconButton(onPressed: minus, tooltip: context.l10n.lessOf(name), icon: const Icon(Icons.remove, size: 20))),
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
                Pressable(scale: 0.88, child: IconButton(onPressed: plus, tooltip: context.l10n.moreOf(name), icon: const Icon(Icons.add, size: 20))),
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
                  Expanded(child: Text(formatSet(v, t, context.l10n), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: fg))),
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
                  value: '${formatNumber(s.weightKg ?? 0, context.l10n)} ${context.l10n.unitKg}',
                  name: context.l10n.whatWeight,
                  minus: () => _repo.nudgeSet(s.id, weight: -step),
                  plus: () => _repo.nudgeSet(s.id, weight: step),
                  edit: () async {
                    final n = await showKeypad(context, title: context.l10n.weight, unit: context.l10n.unitKg, initial: s.weightKg ?? 0, decimal: true);
                    if (n != null) await _repo.updateSet(s.id, (weightKg: n, reps: s.reps, seconds: s.seconds));
                  },
                ),
                const SizedBox(width: 8),
              ],
              if (t != TrackingType.time)
                stepper(
                  value: '${s.reps ?? 0} ${context.l10n.unitReps}',
                  name: context.l10n.whatReps,
                  minus: () => _repo.nudgeSet(s.id, reps: -1),
                  plus: () => _repo.nudgeSet(s.id, reps: 1),
                  edit: () async {
                    final n = await showKeypad(context, title: context.l10n.reps, unit: context.l10n.unitReps, initial: (s.reps ?? 0).toDouble(), decimal: false);
                    if (n != null) await _repo.updateSet(s.id, (weightKg: s.weightKg, reps: n.round(), seconds: s.seconds));
                  },
                )
              else
                stepper(
                  value: formatSeconds(s.seconds ?? 0),
                  name: context.l10n.whatTime,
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
          label: Text(context.l10n.deleteSet),
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(44), foregroundColor: c.danger),
        ),
      ],
    ];
  }
}
