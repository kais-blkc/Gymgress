import '../../l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/exercise_art.dart';
import '../../app/labels.dart';
import '../../app/motion.dart';
import '../../app/segmented.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/workout_repository.dart';

class PlanDayScreen extends ConsumerStatefulWidget {
  const PlanDayScreen({super.key, required this.weekday, this.week});

  final int weekday;

  /// Понедельник yyyy-MM-dd; null = текущая неделя.
  final String? week;

  @override
  ConsumerState<PlanDayScreen> createState() => _PlanDayScreenState();
}

class _PlanDayScreenState extends ConsumerState<PlanDayScreen> {
  /// Ключ сохраняет переключатель при смене разметки, иначе плашка не доедет.
  final _scopeKey = GlobalKey();

  /// null = пользователь ещё не трогал переключатель.
  bool? _onlyPicked;

  /// Меняется после «Вернуть как обычно», чтобы поле названия перечитало значение.
  int _resets = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repo = ref.watch(repositoryProvider);
    final w = widget.weekday;
    final monday = widget.week == null ? mondayOf(DateTime.now()) : DateTime.parse(widget.week!);
    final isNextWeek = monday.isAfter(mondayOf(DateTime.now()));
    return PageScaffold(
      title: context.l10n.weekdayFullNames[w - 1],
      child: ref.watch(planWeekProvider(dayKey(monday))).when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text(context.l10n.dayLoadError('$e')),
        data: (days) {
          final entry = days[w - 1];
          final onlyMode = _onlyPicked ?? entry.only != null;
          final only = onlyMode ? entry.date : null;
          final d = onlyMode ? (entry.only ?? entry.every) : entry.every;
          final date = DateFormat('d MMMM', context.l10n.localeName).format(entry.date);
          final hint = onlyMode
              ? context.l10n.hintOnlyDate(date)
              : entry.only != null
                  ? context.l10n.hintDateOverridden(date)
                  : null;
          final scope = Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Segmented<bool>(
                  key: _scopeKey,
                  accent: true,
                  height: 44,
                  options: [
                    (false, context.l10n.everyWeek),
                    (true, isNextWeek ? context.l10n.onlyNext : context.l10n.onlyThis),
                  ],
                  value: onlyMode,
                  onChanged: (v) {
                    FocusManager.instance.primaryFocus?.unfocus();
                    setState(() => _onlyPicked = v);
                  },
                ),
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(hint, style: TextStyle(fontSize: 13, color: c.mute)),
                  ),
                if (onlyMode && entry.only != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        await repo.resetDay(entry.date);
                        if (mounted) {
                          setState(() {
                            _onlyPicked = false;
                            _resets++;
                          });
                        }
                      },
                      icon: const Icon(Icons.undo, size: 18),
                      label: Text(context.l10n.resetDay),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: EdgeInsets.zero,
                        foregroundColor: c.accentText,
                      ),
                    ),
                  ),
              ],
            ),
          );
          final rest = Container(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            decoration: BoxDecoration(
              color: c.tile,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(context.l10n.restDay, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                ),
                Switch(value: d.day.isRest, onChanged: (v) => repo.setRest(w, v, only: only)),
              ],
            ),
          );
          if (d.day.isRest) {
            return Column(
              children: [
                scope,
                rest,
                Expanded(
                  child: Center(
                    child: Text(
                      context.l10n.turnOffToPlan,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: c.mute),
                    ),
                  ),
                ),
              ],
            );
          }
          return ReorderableListView.builder(
            buildDefaultDragHandles: false,
            padding: const EdgeInsets.only(bottom: 24),
            header: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                scope,
                rest,
                const SizedBox(height: 18),
                TextFormField(
                  key: ValueKey((onlyMode, _resets)),
                  initialValue: d.day.name ?? '',
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (v) => repo.setDayName(w, v, only: only),
                  decoration: InputDecoration(
                    labelText: context.l10n.workoutName,
                    hintText: context.l10n.workoutNameHint,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final g in MuscleGroup.values)
                      SelectChip(
                        label: g.label(context.l10n),
                        selected: d.groups.contains(g),
                        onTap: () => repo.toggleDayGroup(w, g, only: only),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  d.exercises.isEmpty ? context.l10n.noExercisesYet : context.l10n.exercisesCount(d.exercises.length),
                  style: TextStyle(fontSize: 13, color: c.mute),
                ),
                const SizedBox(height: 4),
              ],
            ),
            footer: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: PillButton(
                label: context.l10n.addExercise,
                icon: Icons.add,
                accent: false,
                onPressed: () async {
                  final ids = await context.push<List<int>>('/exercises');
                  if (ids != null && ids.isNotEmpty) await repo.addToPlan(w, ids, only: only);
                },
              ),
            ),
            itemCount: d.exercises.length,
            onReorderItem: (from, to) {
              final ids = [for (final e in d.exercises) e.exercise.id];
              ids.insert(to, ids.removeAt(from));
              repo.reorderPlan(w, ids, only: only);
            },
            itemBuilder: (context, i) => _Row(
              key: ValueKey(d.exercises[i].exercise.id),
              index: i,
              item: d.exercises[i],
              only: only,
            ),
          );
        },
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({super.key, required this.index, required this.item, required this.only});

  final int index;
  final PlannedExercise item;
  final DateTime? only;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final target = targetLabel(item.entry, context.l10n);
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: SizedBox(
              width: 36,
              height: 48,
              child: Icon(Icons.drag_indicator, color: c.mute, semanticLabel: context.l10n.drag),
            ),
          ),
          ExerciseTile(item.exercise),
          const SizedBox(width: 12),
          Expanded(
            child: Pressable(scale: 0.98, child: InkWell(
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: c.sheet,
                builder: (_) => _TargetSheet(item: item, only: only),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.exercise.title(context.l10n), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                    Text(
                      target ?? context.l10n.setTargets,
                      style: TextStyle(fontSize: 13, color: target == null ? c.accentText : c.mute),
                    ),
                  ],
                ),
              ),
            )),
          ),
          IconButton(
            tooltip: context.l10n.removeExercise,
            icon: Icon(Icons.close, size: 20, color: c.mute),
            onPressed: () => ref
                .read(repositoryProvider)
                .removeFromPlan(item.entry.weekday, item.exercise.id, only: only),
          ),
        ],
      ),
    );
  }
}

class _TargetSheet extends ConsumerStatefulWidget {
  const _TargetSheet({required this.item, required this.only});

  final PlannedExercise item;
  final DateTime? only;

  @override
  ConsumerState<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends ConsumerState<_TargetSheet> {
  late final _sets = TextEditingController(text: widget.item.entry.targetSets?.toString() ?? '');
  late final _min = TextEditingController(text: widget.item.entry.targetRepsMin?.toString() ?? '');
  late final _max = TextEditingController(text: widget.item.entry.targetRepsMax?.toString() ?? '');

  @override
  void dispose() {
    _sets.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController controller, String label) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(3),
    ],
    decoration: InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final withReps = widget.item.exercise.tracking != TrackingType.time;
    return Padding(
      padding: EdgeInsets.fromLTRB(28, 24, 28, 28 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.item.exercise.title(context.l10n), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 18),
            _field(_sets, context.l10n.fieldSets),
            if (withReps) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field(_min, context.l10n.fieldRepsFrom)),
                  const SizedBox(width: 10),
                  Expanded(child: _field(_max, context.l10n.fieldRepsTo)),
                ],
              ),
            ],
            const SizedBox(height: 18),
            PillButton(
              label: context.l10n.save,
              onPressed: () async {
                var min = int.tryParse(_min.text), max = int.tryParse(_max.text);
                if (min != null && max != null && min > max) (min, max) = (max, min);
                await ref.read(repositoryProvider)
                    .setTargets(widget.item.entry.weekday, widget.item.exercise.id,
                        int.tryParse(_sets.text), min, max, only: widget.only);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
