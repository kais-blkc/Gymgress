import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/progress.dart';
import '../../data/providers.dart';
import '../../data/summary.dart';

String shortDate(DateTime d) => DateFormat('d MMM', 'ru').format(d).replaceAll('.', '');

String _tonnage(double kg) => kg < 1000
    ? '${formatNumber(kg.roundToDouble())} кг'
    : '${formatNumber((kg / 100).round() / 10)} т';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  var _period = ProgressPeriod.month;

  static const _labels = {
    ProgressPeriod.month: 'Месяц',
    ProgressPeriod.quarter: '3 месяца',
    ProgressPeriod.year: 'Год',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return PageScaffold(
      title: 'Прогресс',
      child: ref.watch(historyProvider).when(
        loading: () => const SizedBox.shrink(),
        error: (e, _) => Text('Не удалось загрузить прогресс: $e'),
        data: (history) {
          if (history.isEmpty) {
            return Center(
              child: Text(
                'Запиши первую тренировку,\nи прогресс появится здесь',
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
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(24)),
                child: Row(
                  children: [
                    for (final p in ProgressPeriod.values)
                      Expanded(
                        child: Semantics(
                          selected: p == _period,
                          child: TextButton(
                            onPressed: () => setState(() => _period = p),
                            style: TextButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              padding: EdgeInsets.zero,
                              backgroundColor: p == _period ? c.bg : Colors.transparent,
                              foregroundColor: p == _period ? c.ink : c.mute,
                              textStyle: const TextStyle(fontFamily: 'Onest', fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                            child: Text(_labels[p]!),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _Kpi(Icons.calendar_today_outlined, '${s.workouts}', plural(s.workouts, 'тренировка', 'тренировки', 'тренировок')),
                  const SizedBox(width: 8),
                  _Kpi(Icons.fitness_center, _tonnage(s.tonnageKg), 'тоннаж'),
                  const SizedBox(width: 8),
                  _Kpi(Icons.emoji_events_outlined, '${s.records}', plural(s.records, 'рекорд', 'рекорда', 'рекордов')),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                _period == ProgressPeriod.year ? 'Тоннаж по месяцам' : 'Тоннаж по неделям',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              if (change != null)
                Text(
                  '${change > 0 ? '+' : change < 0 ? '−' : ''}${change.abs()}% к прошлому периоду',
                  style: TextStyle(fontSize: 13, color: change > 0 ? c.good : c.mute),
                ),
              const SizedBox(height: 14),
              Semantics(
                label: 'Тоннаж: ${s.bars.map(_tonnage).join(', ')}',
                child: SizedBox(
                  height: 140,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (i, v) in s.bars.indexed)
                        Expanded(
                          child: Container(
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
                  Text(shortDate(start), style: TextStyle(fontSize: 12, color: c.mute)),
                  Text(shortDate(DateTime.now()), style: TextStyle(fontSize: 12, color: c.mute)),
                ],
              ),
              const SizedBox(height: 22),
              Text('Личные рекорды', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.mute)),
              const SizedBox(height: 6),
              if (s.exercises.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text('За этот период записей нет', style: TextStyle(fontSize: 15, color: c.mute)),
                ),
              for (final h in s.exercises)
                InkWell(
                  onTap: () => context.push('/progress/${h.exercise.id}'),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 64),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
                    child: Row(
                      children: [
                        IconTile(h.exercise.equipment.icon),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(h.exercise.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                              Text(DateFormat('d MMMM', 'ru').format(h.record!.day), style: TextStyle(fontSize: 13, color: c.mute)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formatSet(h.record!.set, h.tracking), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            if (h.gainSince(start) case final gain?)
                              Text(gain, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.good)),
                          ],
                        ),
                        Icon(Icons.chevron_right, color: c.mute),
                      ],
                    ),
                  ),
                ),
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
