import '../l10n/l10n.dart';
import 'db/database.dart';
import 'workout_repository.dart';

typedef Improvement = ({Exercise exercise, String delta});

String formatNumber(double v, AppLocalizations l) {
  final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  return s.replaceAll('.', l.decimalSeparator);
}

String formatSeconds(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

String formatSet(SetValues v, TrackingType t, AppLocalizations l) => switch (t) {
  TrackingType.weightReps => '${formatNumber(v.weightKg ?? 0, l)} ${l.unitKg} × ${v.reps ?? 0}',
  TrackingType.reps => '${v.reps ?? 0} ${l.unitReps}',
  TrackingType.time => formatSeconds(v.seconds ?? 0),
};

String formatSetShort(SetValues v, TrackingType t, AppLocalizations l) => switch (t) {
  TrackingType.weightReps => '${formatNumber(v.weightKg ?? 0, l)}×${v.reps ?? 0}',
  TrackingType.reps => '${v.reps ?? 0}',
  TrackingType.time => formatSeconds(v.seconds ?? 0),
};

/// Чем [now] лучше [before]; null, если не лучше.
/// Для веса: больше вес, либо тот же вес и больше повторов.
bool isBetter(SetValues now, SetValues before, TrackingType t) => switch (t) {
  TrackingType.weightReps =>
    (now.weightKg ?? 0) > (before.weightKg ?? 0) ||
        ((now.weightKg ?? 0) == (before.weightKg ?? 0) && (now.reps ?? 0) > (before.reps ?? 0)),
  TrackingType.reps => (now.reps ?? 0) > (before.reps ?? 0),
  TrackingType.time => (now.seconds ?? 0) > (before.seconds ?? 0),
};

String? improvementOf(SetValues now, SetValues before, TrackingType t, AppLocalizations l) {
  switch (t) {
    case TrackingType.weightReps:
      final dw = (now.weightKg ?? 0) - (before.weightKg ?? 0);
      final dr = (now.reps ?? 0) - (before.reps ?? 0);
      if (dw > 0) return '+${formatNumber(dw, l)} ${l.unitKg}';
      if (dw == 0 && dr > 0) return '+$dr ${l.unitReps}';
      return null;
    case TrackingType.reps:
      final dr = (now.reps ?? 0) - (before.reps ?? 0);
      return dr > 0 ? '+$dr ${l.unitReps}' : null;
    case TrackingType.time:
      final ds = (now.seconds ?? 0) - (before.seconds ?? 0);
      return ds > 0 ? '+$ds ${l.unitSec}' : null;
  }
}

SetValues? bestSet(Iterable<SetValues> sets, TrackingType t) {
  SetValues? best;
  for (final s in sets) {
    if (best == null || isBetter(s, best, t)) best = s;
  }
  return best;
}

List<Improvement> improvements(DayView view, AppLocalizations l) {
  final result = <Improvement>[];
  for (final e in view.exercises) {
    final t = e.exercise.tracking;
    final now = bestSet(e.sets.map(valuesOf), t);
    final before = bestSet(e.previous, t);
    if (now == null || before == null) continue;
    final delta = improvementOf(now, before, t, l);
    if (delta != null) result.add((exercise: e.exercise, delta: delta));
  }
  return result;
}

double tonnageKg(DayView view) => view.exercises
    .expand((e) => e.sets)
    .fold(0, (sum, s) => sum + (s.weightKg ?? 0) * (s.reps ?? 0));
