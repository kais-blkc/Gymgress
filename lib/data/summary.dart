import 'db/database.dart';
import 'workout_repository.dart';

typedef Improvement = ({Exercise exercise, String delta});

String formatNumber(double v) {
  final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  return s.replaceAll('.', ',');
}

String formatSeconds(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

String formatSet(SetValues v, TrackingType t) => switch (t) {
  TrackingType.weightReps => '${formatNumber(v.weightKg ?? 0)} кг × ${v.reps ?? 0}',
  TrackingType.reps => '${v.reps ?? 0} повт.',
  TrackingType.time => formatSeconds(v.seconds ?? 0),
};

String formatSetShort(SetValues v, TrackingType t) => switch (t) {
  TrackingType.weightReps => '${formatNumber(v.weightKg ?? 0)}×${v.reps ?? 0}',
  TrackingType.reps => '${v.reps ?? 0}',
  TrackingType.time => formatSeconds(v.seconds ?? 0),
};

/// Чем [now] лучше [before]; null, если не лучше.
/// Для веса: больше вес, либо тот же вес и больше повторов.
String? improvementOf(SetValues now, SetValues before, TrackingType t) {
  switch (t) {
    case TrackingType.weightReps:
      final dw = (now.weightKg ?? 0) - (before.weightKg ?? 0);
      final dr = (now.reps ?? 0) - (before.reps ?? 0);
      if (dw > 0) return '+${formatNumber(dw)} кг';
      if (dw == 0 && dr > 0) return '+$dr повт.';
      return null;
    case TrackingType.reps:
      final dr = (now.reps ?? 0) - (before.reps ?? 0);
      return dr > 0 ? '+$dr повт.' : null;
    case TrackingType.time:
      final ds = (now.seconds ?? 0) - (before.seconds ?? 0);
      return ds > 0 ? '+$ds с' : null;
  }
}

SetValues? bestSet(Iterable<SetValues> sets, TrackingType t) {
  SetValues? best;
  for (final s in sets) {
    if (best == null || improvementOf(s, best, t) != null) best = s;
  }
  return best;
}

List<Improvement> improvements(DayView view) {
  final result = <Improvement>[];
  for (final e in view.exercises) {
    final t = e.exercise.tracking;
    final now = bestSet(e.sets.map(valuesOf), t);
    final before = bestSet(e.previous, t);
    if (now == null || before == null) continue;
    final delta = improvementOf(now, before, t);
    if (delta != null) result.add((exercise: e.exercise, delta: delta));
  }
  return result;
}

double tonnageKg(DayView view) => view.exercises
    .expand((e) => e.sets)
    .fold(0, (sum, s) => sum + (s.weightKg ?? 0) * (s.reps ?? 0));
