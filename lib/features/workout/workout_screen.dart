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
import '../../data/tips.dart';
import '../../data/workout_repository.dart';
import 'rest_sheet.dart';
import 'set_sheets.dart';
import 'tip_views.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key, required this.day});

  /// Дата в формате yyyy-MM-dd.
  final String day;

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  /// Удалённые свайпом: прячем сразу, не дожидаясь базы.
  final _hidden = <int>{};
  bool _adding = false;

  late final DateTime _date = DateTime.parse(widget.day);
  WorkoutRepository get _repo => ref.read(repositoryProvider);

  Future<void> _addSet(DayExercise e) async {
    if (_adding) return;
    _adding = true;
    try {
      var values = e.suggestion;
      if (values == null) {
        final edit = await showSetEditor(context, exercise: e.exercise, weightStep: _weightStep);
        if (edit == null) return;
        await _saveUseWeight(e.exercise, edit);
        values = edit.values;
      }
      if (values != null) await _repo.addSet(_date, e.exercise.id, values);
    } finally {
      _adding = false;
    }
  }

  double get _weightStep => ref.read(weightStepProvider).value ?? 2.5;

  Future<void> _saveUseWeight(Exercise exercise, SetEdit edit) async {
    final useWeight = edit.useWeight;
    if (useWeight != null) await _repo.setUseWeight(exercise.id, useWeight);
  }

  Future<void> _editSet(Exercise exercise, WorkoutSet set) async {
    final edit = await showSetEditor(
      context,
      exercise: exercise,
      weightStep: _weightStep,
      initial: valuesOf(set),
    );
    if (edit == null || !mounted) return;
    final values = edit.values;
    if (values == null) return _delete(set);
    await _repo.updateSet(set.id, values);
    await _saveUseWeight(exercise, edit);
  }

  Future<void> _delete(WorkoutSet set) async {
    final repo = _repo;
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    setState(() => _hidden.add(set.id));
    await repo.deleteSet(set.id);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(l.setDeleted),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(28, 0, 28, 84),
        duration: const Duration(seconds: 4),
        persist: false,
        action: SnackBarAction(label: l.undo, onPressed: () {
          _hidden.remove(set.id);
          repo.restoreSet(set);
        }),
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
    // Советы нужны только сегодня: для прошлых дней они уже ни к чему.
    final history = widget.day == dayKey(today) && (ref.watch(tipsEnabledProvider).value ?? false)
        ? ref.watch(historyProvider).value
        : null;
    return ref.watch(dayProvider(widget.day)).when(
      loading: () => const Scaffold(body: SizedBox.shrink()),
      error: (e, _) => PageScaffold(title: context.l10n.workout, child: Text(context.l10n.dayLoadError('$e'))),
      data: (view) {
        final empty = view.exercises.isEmpty;
        final tips = history == null ? const <int, Tip>{} : tipsBefore(view, history, _date, _weightStep);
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
                    for (final e in view.exercises) _exercise(e, future, tips[e.exercise.id]),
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

  Widget _exercise(DayExercise e, bool future, Tip? tip) {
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
          if (tip != null)
            Padding(padding: const EdgeInsets.only(top: 6), child: TipLine(tip.text(t, context.l10n))),
          AnimatedSize(
            duration: motion(context),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, s) in e.sets.where((s) => !_hidden.contains(s.id)).indexed) _set(e, i, s),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _set(DayExercise e, int index, WorkoutSet s) {
    final c = context.colors;
    final l = context.l10n;
    final t = e.exercise.tracking;
    final v = valuesOf(s);
    final delta = index < e.previous.length ? improvementOf(v, e.previous[index], t, l) : null;
    return Dismissible(
      key: ValueKey(s.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _delete(s),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 14),
        child: Icon(Icons.delete_outline, color: c.danger),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: index == 0 ? 6 : 0),
        child: Pressable(
          scale: 0.98,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => _editSet(e.exercise, s),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(minHeight: 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    SizedBox(width: 20, child: Text('${index + 1}', style: TextStyle(fontSize: 14, color: c.mute))),
                    const SizedBox(width: 8),
                    Expanded(child: Text(formatSet(v, t, l), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: c.ink))),
                    if (delta != null) ...[
                      Icon(Icons.arrow_upward, size: 14, color: c.good),
                      const SizedBox(width: 4),
                      Text(delta, style: TextStyle(fontSize: 13, color: c.good)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
