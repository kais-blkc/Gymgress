import '../../l10n/l10n.dart';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/exercise_art.dart';
import '../../app/motion.dart';
import '../../app/segmented.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/progress.dart';
import '../../data/providers.dart';
import '../../data/summary.dart';

String shortDate(DateTime d, AppLocalizations l) => DateFormat('d MMM', l.localeName).format(d).replaceAll('.', '');

String _tonnage(double kg, AppLocalizations l) => kg < 1000
    ? '${formatNumber(kg.roundToDouble(), l)} ${l.unitKg}'
    : '${formatNumber((kg / 100).round() / 10, l)} ${l.unitTon}';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  var _period = ProgressPeriod.month;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PageScaffold(
      title: context.l10n.progress,
      child: ref.watch(historyProvider).when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text(context.l10n.progressLoadError('$e')),
        data: (history) {
          if (history.isEmpty) {
            return Center(
              child: Text(
                context.l10n.progressEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: c.mute),
              ),
            );
          }
          final s = summarize(history, _period, DateTime.now());
          final top = s.bars.fold(0.0, max);
          final change = s.changePercent;
          final start = s.buckets.first;
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Segmented<ProgressPeriod>(
                options: [for (final p in ProgressPeriod.values) (p, switch (p) {
                  ProgressPeriod.month => context.l10n.month,
                  ProgressPeriod.quarter => context.l10n.months3,
                  ProgressPeriod.year => context.l10n.year,
                })],
                value: _period,
                onChanged: (p) => setState(() => _period = p),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _Kpi(Icons.calendar_today_outlined, '${s.workouts}', context.l10n.kpiWorkouts(s.workouts)),
                  const SizedBox(width: 8),
                  _Kpi(Icons.fitness_center, _tonnage(s.tonnageKg, context.l10n), context.l10n.kpiTonnage),
                  const SizedBox(width: 8),
                  _Kpi(Icons.emoji_events_outlined, '${s.records}', context.l10n.kpiRecords(s.records)),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                _period == ProgressPeriod.year ? context.l10n.tonnageByMonths : context.l10n.tonnageByWeeks,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              if (change != null)
                Text(
                  context.l10n.vsPrevious('${change > 0 ? '+' : change < 0 ? '−' : ''}${change.abs()}'),
                  style: TextStyle(fontSize: 13, color: change > 0 ? c.good : c.mute),
                ),
              const SizedBox(height: 14),
              Semantics(
                label: context.l10n.tonnageSemantics(s.bars.map((v) => _tonnage(v, context.l10n)).join(', ')),
                child: SizedBox(
                  height: 140,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (i, v) in s.bars.indexed)
                        Expanded(
                          child: AnimatedContainer(
                            duration: motion(context, 420),
                            curve: Curves.easeOutCubic,
                            margin: EdgeInsets.only(left: i == 0 ? 0 : (s.bars.length > 4 ? 6 : 14)),
                            height: top == 0 ? 4 : max(4, v / top * 140),
                            decoration: BoxDecoration(
                              color: i == s.bars.length - 1 ? c.accent : c.tile,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(shortDate(start, context.l10n), style: TextStyle(fontSize: 12, color: c.mute)),
                  Text(shortDate(DateTime.now(), context.l10n), style: TextStyle(fontSize: 12, color: c.mute)),
                ],
              ),
              const SizedBox(height: 22),
              Text(context.l10n.personalRecords, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.mute)),
              const SizedBox(height: 6),
              if (s.exercises.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(context.l10n.noRecordsInPeriod, style: TextStyle(fontSize: 15, color: c.mute)),
                ),
              for (final h in s.exercises)
                Pressable(scale: 0.98, child: InkWell(
                  onTap: () => context.push('/progress/${h.exercise.id}'),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 64),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
                    child: Row(
                      children: [
                        ExerciseTile(h.exercise),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(h.exercise.title(context.l10n), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                              Text(DateFormat('d MMMM', context.l10n.localeName).format(h.record!.day), style: TextStyle(fontSize: 13, color: c.mute)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formatSet(h.record!.set, h.tracking, context.l10n), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            if (h.gainSince(start, context.l10n) case final gain?)
                              Text(gain, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.good)),
                          ],
                        ),
                        Icon(Icons.chevron_right, color: c.mute),
                      ],
                    ),
                  ),
                )),
            ],
          );
        },
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(this.icon, this.value, this.label);

  final IconData icon;
  final String value, label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: c.accentText),
            const SizedBox(height: 8),
            SizedBox(
              height: 28,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
              ),
            ),
            SizedBox(
              height: 18,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: TextStyle(fontSize: 12, color: c.mute)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
