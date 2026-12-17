import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/workout_repository.dart';
import 'plan_screen.dart';

class PlanDayScreen extends ConsumerStatefulWidget {
  const PlanDayScreen({super.key, required this.weekday, this.week});

  final int weekday;

  /// Понедельник yyyy-MM-dd; null = текущая неделя.
  final String? week;

  @override
  ConsumerState<PlanDayScreen> createState() => _PlanDayScreenState();
}

class _PlanDayScreenState extends ConsumerState<PlanDayScreen> {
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
      title: weekdayFull[w - 1],
      child: ref.watch(planWeekProvider(dayKey(monday))).when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text('Не удалось загрузить день: $e'),
        data: (days) {
          final entry = days[w - 1];
          final onlyMode = _onlyPicked ?? entry.only != null;
          final only = onlyMode ? entry.date : null;
          final d = onlyMode ? (entry.only ?? entry.every) : entry.every;
          final date = DateFormat('d MMMM', 'ru').format(entry.date);
          final hint = onlyMode
              ? 'Изменения только на $date. Остальные недели останутся как были.'
              : entry.only != null
                  ? 'На $date этот день изменён отдельно, правки отсюда туда не попадут.'
                  : null;
          Widget segment(bool value, String label) => Expanded(
            child: Semantics(
              selected: onlyMode == value,
              child: TextButton(
                onPressed: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => _onlyPicked = value);
                },
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  padding: EdgeInsets.zero,
                  backgroundColor: onlyMode == value ? c.accent : Colors.transparent,
                  foregroundColor: onlyMode == value ? Colors.white : c.mute,
                  textStyle: const TextStyle(fontFamily: 'Onest', fontSize: 14, fontWeight: FontWeight.w500),
                ),
                child: Text(label),
              ),
            ),
          );
          final scope = Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(24)),
                  child: Row(
                    children: [
                      segment(false, 'Каждую неделю'),
                      segment(true, isNextWeek ? 'Только следующую' : 'Только эту'),
                    ],
                  ),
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
                      label: const Text('Вернуть как обычно'),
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
                const Expanded(
                  child: Text('День отдыха', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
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
                scope,
                rest,
                const SizedBox(height: 18),
                TextFormField(
                  key: ValueKey((onlyMode, _resets)),
                  initialValue: d.day.name ?? '',
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (v) => repo.setDayName(w, v, only: only),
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
                        onTap: () => repo.toggleDayGroup(w, g, only: only),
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
                builder: (_) => _TargetSheet(item: item, only: only),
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
