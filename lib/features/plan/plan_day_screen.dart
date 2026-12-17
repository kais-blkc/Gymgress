import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/workout_repository.dart';
import 'plan_screen.dart';

String? targetLabel(ProgramExercise e) {
  final reps = switch ((e.targetRepsMin, e.targetRepsMax)) {
    (null, null) => null,
    (final a?, null) => '$a',
    (null, final b?) => '$b',
    (final a?, final b?) => a == b ? '$a' : '$a–$b',
  };
  if (e.targetSets == null) return reps;
  return reps == null ? setsCount(e.targetSets!) : '${e.targetSets} × $reps';
}

class PlanDayScreen extends ConsumerStatefulWidget {
  const PlanDayScreen({super.key, required this.weekday});

  final int weekday;

  @override
  ConsumerState<PlanDayScreen> createState() => _PlanDayScreenState();
}

class _PlanDayScreenState extends ConsumerState<PlanDayScreen> {
  TextEditingController? _name;

  @override
  void dispose() {
    _name?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repo = ref.watch(repositoryProvider);
    final w = widget.weekday;
    return PageScaffold(
      title: weekdayFull[w - 1],
      child: ref.watch(planProvider).when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text('Не удалось загрузить день: $e'),
        data: (days) {
          final d = days[w - 1];
          _name ??= TextEditingController(text: d.day.name ?? '');
          final rest = Container(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            decoration: BoxDecoration(
              color: c.tile,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text('День отдыха', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                ),
                Switch(value: d.day.isRest, onChanged: (v) => repo.setRest(w, v)),
              ],
            ),
          );
          if (d.day.isRest) {
            return Column(
              children: [
                rest,
                Expanded(
                  child: Center(
                    child: Text(
                      'Выключи переключатель,\nчтобы назначить тренировку',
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
                rest,
                const SizedBox(height: 18),
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (v) => repo.setDayName(w, v),
                  decoration: InputDecoration(
                    labelText: 'Название тренировки',
                    hintText: 'Например, спина + бицепс',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final g in MuscleGroup.values)
                      SelectChip(
                        label: g.label,
                        selected: d.groups.contains(g),
                        onTap: () => repo.toggleDayGroup(w, g),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  d.exercises.isEmpty ? 'Упражнений пока нет' : exercisesCount(d.exercises.length),
                  style: TextStyle(fontSize: 13, color: c.mute),
                ),
                const SizedBox(height: 4),
              ],
            ),
            footer: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: PillButton(
                label: 'Добавить упражнение',
                icon: Icons.add,
                accent: false,
                onPressed: () async {
                  final ids = await context.push<List<int>>('/exercises');
                  if (ids != null && ids.isNotEmpty) await repo.addToPlan(w, ids);
                },
              ),
            ),
            itemCount: d.exercises.length,
            onReorderItem: (from, to) {
              final ids = [for (final e in d.exercises) e.entry.id];
              ids.insert(to, ids.removeAt(from));
              repo.reorderPlan(ids);
            },
            itemBuilder: (context, i) => _Row(
              key: ValueKey(d.exercises[i].entry.id),
              index: i,
              item: d.exercises[i],
            ),
          );
        },
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({super.key, required this.index, required this.item});

  final int index;
  final PlannedExercise item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final target = targetLabel(item.entry);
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
              child: Icon(Icons.drag_indicator, color: c.mute, semanticLabel: 'Перетащить'),
            ),
          ),
          IconTile(item.exercise.equipment.icon),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: c.sheet,
                builder: (_) => _TargetSheet(item: item),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.exercise.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                    Text(
                      target ?? 'Задать подходы и повторы',
                      style: TextStyle(fontSize: 13, color: target == null ? c.accentText : c.mute),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Убрать упражнение',
            icon: Icon(Icons.close, size: 20, color: c.mute),
            onPressed: () => ref.read(repositoryProvider).removeFromPlan(item.entry.id),
          ),
        ],
      ),
    );
  }
}

class _TargetSheet extends ConsumerStatefulWidget {
  const _TargetSheet({required this.item});

  final PlannedExercise item;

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
            Text(widget.item.exercise.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            const SizedBox(height: 18),
            _field(_sets, 'Подходов'),
            if (withReps) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _field(_min, 'Повторов от')),
                  const SizedBox(width: 10),
                  Expanded(child: _field(_max, 'до')),
                ],
              ),
            ],
            const SizedBox(height: 18),
            PillButton(
              label: 'Сохранить',
              onPressed: () async {
                var min = int.tryParse(_min.text), max = int.tryParse(_max.text);
                if (min != null && max != null && min > max) (min, max) = (max, min);
                await ref.read(repositoryProvider)
                    .setTargets(widget.item.entry.id, int.tryParse(_sets.text), min, max);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
