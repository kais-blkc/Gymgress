import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import '../../data/workout_repository.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key, this.week});

  /// Понедельник yyyy-MM-dd; null = текущая неделя.
  final String? week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final monday = week == null ? mondayOf(DateTime.now()) : DateTime.parse(week!);
    final key = dayKey(monday);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    final dayMonth = DateFormat('d MMMM', context.l10n.localeName);
    return PageScaffold(
      title: context.l10n.weekPlan,
      child: ref.watch(planWeekProvider(key)).when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text(context.l10n.planLoadError('$e')),
        data: (days) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${dayMonth.format(monday)} – ${dayMonth.format(sunday)}',
                style: TextStyle(fontSize: 15, color: c.mute),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final (d, changed) in [for (final x in days) (x.only ?? x.every, x.only != null)])
                    Pressable(scale: 0.98, child: InkWell(
                      onTap: () => context.push('/plan/${d.day.weekday}?week=$key'),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 64),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: c.line)),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 44,
                              child: Text(
                                context.l10n.weekdayShortNames[d.day.weekday - 1],
                                style: TextStyle(fontSize: 15, color: c.mute),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    d.day.isRest ? context.l10n.rest : (d.day.name ?? context.l10n.workout),
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: d.day.isRest ? FontWeight.w400 : FontWeight.w500,
                                      color: d.day.isRest ? c.mute : c.ink,
                                    ),
                                  ),
                                  if (!d.day.isRest)
                                    Text(
                                      [
                                        context.l10n.exercisesCount(d.exercises.length),
                                        if (d.groups.isNotEmpty)
                                          d.groups.map((g) => g.label(context.l10n).toLowerCase()).join(', '),
                                      ].join(' · '),
                                      style: TextStyle(fontSize: 13, color: c.mute),
                                    ),
                                  if (changed)
                                    Text(
                                      context.l10n.changedThisDateOnly,
                                      style: TextStyle(fontSize: 13, color: c.accentText),
                                    ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: c.mute),
                          ],
                        ),
                      ),
                    )),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: PillButton(
                label: context.l10n.done,
                icon: Icons.check,
                onPressed: () => context.pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
