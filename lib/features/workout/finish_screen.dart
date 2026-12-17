import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import '../../data/summary.dart';
import '../../data/workout_repository.dart';

class FinishScreen extends ConsumerWidget {
  const FinishScreen({super.key, required this.day});

  final String day;

  String _duration(DayView view) {
    final s = view.session;
    final end = s?.finishedAt;
    // Тренировку, записанную задним числом, по часам не измерить.
    if (s == null || end == null || dayKey(s.startedAt) != day) return '—';
    final minutes = end.difference(s.startedAt).inMinutes;
    return minutes < 60 ? '$minutes мин' : '${minutes ~/ 60} ч ${minutes % 60} мин';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return PageScaffold(
      title: 'Тренировка завершена',
      child: ref.watch(dayProvider(day)).when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text('Не удалось загрузить итог: $e'),
        data: (view) {
          final better = improvements(view);
          final stats = [
            ('Время', _duration(view)),
            ('Тоннаж', '${formatNumber(tonnageKg(view))} кг'),
            ('Подходы', '${view.setCount}'),
            ('Улучшения', '${better.length}'),
          ];
          Widget stat((String, String) s) => Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(18)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.$1, style: TextStyle(fontSize: 13, color: c.mute)),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(s.$2, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          );
          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Row(children: [stat(stats[0]), const SizedBox(width: 8), stat(stats[1])]),
                    const SizedBox(height: 8),
                    Row(children: [stat(stats[2]), const SizedBox(width: 8), stat(stats[3])]),
                    if (better.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text('Лучше, чем в прошлый раз', style: TextStyle(fontSize: 14, color: c.mute)),
                      for (final b in better)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.emoji_events_outlined, color: c.good),
                          title: Text(b.exercise.name),
                          trailing: Text(b.delta, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.good)),
                        ),
                    ],
                    const SizedBox(height: 24),
                    Text('Все упражнения', style: TextStyle(fontSize: 14, color: c.mute)),
                    for (final e in view.exercises.where((e) => e.sets.isNotEmpty))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(e.exercise.name),
                        subtitle: Text(e.sets.map((s) => formatSetShort(valuesOf(s), e.exercise.tracking)).join(',  ')),
                        trailing: Text(setsCount(e.sets.length), style: TextStyle(fontSize: 13, color: c.mute)),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    Expanded(child: PillButton(label: 'Готово', accent: false, onPressed: () => context.go('/'))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PillButton(
                        label: 'Экспорт в ИИ',
                        icon: Icons.auto_awesome_outlined,
                        onPressed: () => context.push('/export?day=$day'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
