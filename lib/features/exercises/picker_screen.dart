import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/exercise_art.dart';
import '../../app/labels.dart';
import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';

/// Возвращает через pop список id выбранных упражнений.
class PickerScreen extends ConsumerStatefulWidget {
  const PickerScreen({super.key});

  @override
  ConsumerState<PickerScreen> createState() => _PickerScreenState();
}

class _PickerScreenState extends ConsumerState<PickerScreen> {
  final _picked = <int>[];
  MuscleGroup? _group;
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static String _normalize(String s) => s.toLowerCase().replaceAll('ё', 'е');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PageScaffold(
      title: 'Добавить упражнение',
      child: ref.watch(exercisesProvider).when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text('Не удалось загрузить упражнения: $e'),
        data: (all) {
          final q = _normalize(_query.trim());
          // Поиск идёт по всем группам, фильтр по группе действует без запроса.
          final shown = all.where((e) => q.isNotEmpty
              ? _normalize(e.name).contains(q)
              : _group == null || e.muscleGroup == _group).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _search,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Поиск: жим, тяга, выпады…',
                  prefixIcon: Icon(Icons.search, color: c.mute),
                  filled: true,
                  fillColor: c.tile,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    SelectChip(label: 'Все', selected: _group == null, onTap: () => setState(() => _group = null)),
                    for (final g in MuscleGroup.values)
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: SelectChip(label: g.label, selected: _group == g, onTap: () => setState(() => _group = g)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView(
                  children: [
                    for (final e in shown)
                      _ExerciseRow(
                        exercise: e,
                        selected: _picked.contains(e.id),
                        onTap: () => setState(() {
                          _picked.contains(e.id) ? _picked.remove(e.id) : _picked.add(e.id);
                        }),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: TextButton.icon(
                        onPressed: () async {
                          final id = await context.push<int>('/exercises/new');
                          if (id == null || !mounted) return;
                          _search.clear();
                          setState(() {
                            _query = '';
                            _group = null;
                            _picked.add(id);
                          });
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Создать своё упражнение'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: c.accentText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: PillButton(
                  label: _picked.isEmpty ? 'Выбери упражнения' : 'Добавить ${exercisesCount(_picked.length)}',
                  icon: _picked.isEmpty ? null : Icons.add,
                  onPressed: _picked.isEmpty ? null : () => context.pop(List<int>.of(_picked)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.exercise, required this.selected, required this.onTap});

  final Exercise exercise;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Pressable(scale: 0.98, child: AnimatedContainer(
        duration: motion(context, 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? c.tile : c.tile.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                ExerciseTile(exercise),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(exercise.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      Text('${exercise.muscleGroup.label} · ${exercise.equipment.label}',
                          style: TextStyle(fontSize: 13, color: c.mute)),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: motion(context, 220),
                  transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                  child: Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    key: ValueKey(selected),
                    color: selected ? c.accent : c.line,
                  ),
                ),
              ],
            ),
          ),
        )),
      )),
    );
  }
}
