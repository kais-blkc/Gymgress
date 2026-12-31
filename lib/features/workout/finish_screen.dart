import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import '../../data/summary.dart';
import '../../data/tips.dart';
import '../../data/workout_repository.dart';
import 'tip_views.dart';

class FinishScreen extends ConsumerWidget {
  const FinishScreen({super.key, required this.day});

  final String day;

  String _duration(DayView view, AppLocalizations l) {
    final s = view.session;
    final end = s?.finishedAt;
    // Тренировку, записанную задним числом, по часам не измерить.
    if (s == null || end == null || dayKey(s.startedAt) != day) return '—';
    final minutes = end.difference(s.startedAt).inMinutes;
    return minutes < 60 ? l.minutesShort(minutes) : l.hoursMinutes(minutes ~/ 60, minutes % 60);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final weightStep = ref.watch(weightStepProvider).value ?? 2.5;
    final history = (ref.watch(tipsEnabledProvider).value ?? false) ? ref.watch(historyProvider).value : null;
    return PageScaffold(
      title: context.l10n.workoutFinished,
      child: ref.watch(dayProvider(day)).when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text(context.l10n.summaryLoadError('$e')),
        data: (view) {
          final better = improvements(view, context.l10n);
          final next = history == null
              ? null
              : tipsAfter(view, history, DateTime.parse(day), weightStep);
          final stats = [
            (context.l10n.time, _duration(view, context.l10n)),
            (context.l10n.statTonnage, '${formatNumber(tonnageKg(view), context.l10n)} ${context.l10n.unitKg}'),
            (context.l10n.statSets, '${view.setCount}'),
            (context.l10n.statImprovements, '${better.length}'),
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
                      Text(context.l10n.betterThanLast, style: TextStyle(fontSize: 14, color: c.mute)),
                      for (final b in better)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.emoji_events_outlined, color: c.good),
                          title: Text(b.exercise.title(context.l10n)),
                          trailing: Text(b.delta, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.good)),
                        ),
                    ],
                    if (next != null && (next.tips.isNotEmpty || next.askGoal)) ...[
                      const SizedBox(height: 24),
                      Text(context.l10n.tipsNext, style: TextStyle(fontSize: 14, color: c.mute)),
                      for (final n in next.tips)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(n.exercise.title(context.l10n), style: const TextStyle(fontSize: 16)),
                              TipLine(n.tip.text(n.exercise.tracking, context.l10n)),
                            ],
                          ),
                        ),
                      if (next.askGoal)
                        Padding(padding: const EdgeInsets.only(top: 8), child: TipLine(context.l10n.tipSetGoal)),
                      const SizedBox(height: 6),
                      Text(context.l10n.tipsHint, style: TextStyle(fontSize: 13, color: c.mute)),
                    ],
                    const SizedBox(height: 24),
                    Text(context.l10n.allExercises, style: TextStyle(fontSize: 14, color: c.mute)),
                    for (final e in view.exercises.where((e) => e.sets.isNotEmpty))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(e.exercise.title(context.l10n)),
                        subtitle: Text(e.sets.map((s) => formatSetShort(valuesOf(s), e.exercise.tracking, context.l10n)).join(',  ')),
                        trailing: Text(context.l10n.setsCount(e.sets.length), style: TextStyle(fontSize: 13, color: c.mute)),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    Expanded(child: PillButton(label: context.l10n.done, accent: false, onPressed: () => context.go('/'))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PillButton(
                        label: context.l10n.exportToAi,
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
