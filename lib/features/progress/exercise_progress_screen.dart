import '../../l10n/l10n.dart';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/db/database.dart';
import '../../data/progress.dart';
import '../../data/providers.dart';
import '../../data/summary.dart';
import '../../data/workout_repository.dart';
import 'progress_screen.dart';

double _valueOf(SetValues v, TrackingType t) => switch (t) {
  TrackingType.weightReps => v.weightKg ?? 0,
  TrackingType.reps => (v.reps ?? 0).toDouble(),
  TrackingType.time => (v.seconds ?? 0).toDouble(),
};

String _axisLabel(double v, TrackingType t, AppLocalizations l) => switch (t) {
  TrackingType.weightReps => '${formatNumber((v * 10).round() / 10, l)} ${l.unitKg}',
  TrackingType.reps => formatNumber((v * 10).round() / 10, l),
  TrackingType.time => formatSeconds(v.round()),
};

class ExerciseProgressScreen extends ConsumerWidget {
  const ExerciseProgressScreen({super.key, required this.exerciseId});

  final int exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(historyProvider);
    final h = async.value?.where((h) => h.exercise.id == exerciseId).firstOrNull;
    if (h == null) {
      return PageScaffold(
        title: context.l10n.exercise,
        child: async.isLoading
            ? const SizedBox.shrink()
            : Text(async.hasError ? context.l10n.loadError('${async.error}') : context.l10n.noRecordsYet),
      );
    }
    final t = h.tracking;
    final start = ProgressPeriod.quarter.buckets(DateTime.now()).first;
    final recent = h.days.where((d) => !d.day.isBefore(start)).toList();
    // Что рисуем на графике: вес, если он был, иначе повторы или время.
    final axis = recent.any((d) => d.sets.any((s) => (s.weightKg ?? 0) > 0))
        ? TrackingType.weightReps
        : t == TrackingType.time ? TrackingType.time : TrackingType.reps;
    final gain = h.gainSince(start, context.l10n);

    Widget card(String label, String value, IconData icon, {bool accent = false, Color? color}) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: accent ? c.accent : c.tile, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: accent ? c.onAccent : c.mute),
                const SizedBox(width: 6),
                Flexible(child: Text(label, style: TextStyle(fontSize: 13, color: accent ? c.onAccent : c.mute))),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 32,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: accent ? c.onAccent : color)),
              ),
            ),
          ],
        ),
      ),
    );

    return PageScaffold(
      title: h.exercise.title(context.l10n),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Text('${h.exercise.muscleGroup.label(context.l10n)} · ${h.exercise.equipment.label(context.l10n)}',
              style: TextStyle(fontSize: 14, color: c.mute)),
          const SizedBox(height: 18),
          Row(
            children: [
              card(context.l10n.bestSet, formatSet(h.record!.set, t, context.l10n), Icons.emoji_events_outlined, accent: true),
              const SizedBox(width: 8),
              card(context.l10n.in3Months, gain ?? '—', Icons.arrow_upward, color: gain == null ? c.mute : c.good),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            switch (axis) {
              TrackingType.weightReps => context.l10n.workingWeight,
              TrackingType.reps => context.l10n.repsInBest,
              TrackingType.time => context.l10n.timeOfBest,
            },
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          if (recent.length < 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                recent.isEmpty
                    ? context.l10n.noRecords3Months
                    : context.l10n.chartAfterSecond,
                style: TextStyle(fontSize: 14, color: c.mute),
              ),
            )
          else ...[
            SizedBox(
              height: 160,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: motion(context, 700),
                curve: Curves.easeOutCubic,
                builder: (_, reveal, _) => CustomPaint(
                  painter: _LinePainter(
                    values: [for (final d in recent) _valueOf(h.bestOf(d), axis)],
                    tracking: axis,
                    colors: c,
                    l: context.l10n,
                    reveal: reveal,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(shortDate(recent.first.day, context.l10n), style: TextStyle(fontSize: 12, color: c.mute)),
                Text(shortDate(recent.last.day, context.l10n), style: TextStyle(fontSize: 12, color: c.mute)),
              ],
            ),
          ],
          const SizedBox(height: 20),
          Text(context.l10n.history, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.mute)),
          const SizedBox(height: 6),
          for (var i = h.days.length - 1; i >= 0; i--) _row(c, context.l10n, h, i),
        ],
      ),
    );
  }

  Widget _row(AppColors c, AppLocalizations l, ExerciseHistory h, int i) {
    final d = h.days[i];
    final delta = i == 0 ? null : improvementOf(h.bestOf(d), h.bestOf(h.days[i - 1]), h.tracking, l);
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
      child: Row(
        children: [
          SizedBox(width: 58, child: Text(shortDate(d.day, l), style: TextStyle(fontSize: 14, color: c.mute))),
          const SizedBox(width: 10),
          Expanded(
            child: Text(d.sets.map((s) => formatSetShort(s, h.tracking, l)).join(', '), style: const TextStyle(fontSize: 15)),
          ),
          if (delta != null) ...[
            const SizedBox(width: 8),
            Text(delta, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.good)),
          ],
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.values,
    required this.tracking,
    required this.colors,
    required this.reveal,
    required this.l,
  });

  final AppLocalizations l;

  /// Доля графика, уже показанная анимацией появления: 0..1.
  final double reveal;

  final List<double> values;
  final TrackingType tracking;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    var low = values.reduce(min), high = values.reduce(max);
    if (low == high) {
      low -= 1;
      high += 1;
      if (low < 0) low = 0;
    }
    const top = 16.0, labelWidth = 52.0;
    final bottom = size.height - 8;
    final right = size.width - labelWidth;
    double y(double v) => bottom - (v - low) / (high - low) * (bottom - top);
    double x(int i) => 5 + i * (right - 10) / (values.length - 1);

    final grid = Paint()..color = colors.line;
    for (final v in [low, (low + high) / 2, high]) {
      canvas.drawLine(Offset(0, y(v)), Offset(right, y(v)), grid);
      final text = TextPainter(
        text: TextSpan(
          text: _axisLabel(v, tracking, l),
          style: TextStyle(fontFamily: 'Onest', fontSize: 11, color: colors.mute),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(size.width - text.width, y(v) - text.height / 2));
      text.dispose();
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(-8, -8, 8 + (right + 8) * reveal, size.height + 16));
    final path = Path()..moveTo(x(0), y(values[0]));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(x(i), y(values[i]));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = colors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    for (var i = 0; i < values.length; i++) {
      final p = Offset(x(i), y(values[i]));
      canvas.drawCircle(p, 3.5, Paint()..color = colors.bg);
      canvas.drawCircle(
        p,
        3.5,
        Paint()
          ..color = colors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.reveal != reveal || old.l != l || old.values.join(',') != values.join(',') || old.colors != colors || old.tracking != tracking;
}
