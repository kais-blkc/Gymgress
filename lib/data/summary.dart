import '../l10n/l10n.dart';
import 'db/database.dart';
import 'workout_repository.dart';

typedef Improvement = ({Exercise exercise, String delta});

String formatNumber(double v, AppLocalizations l) {
  final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  return s.replaceAll('.', l.decimalSeparator);
}

String formatSeconds(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

/// Нулевой вес не пишем: «12 повт.», а не «0 кг × 12».
String formatSet(SetValues v, TrackingType t, AppLocalizations l) {
  final weight = v.weightKg ?? 0;
  final main = t == TrackingType.time ? formatSeconds(v.seconds ?? 0) : '${v.reps ?? 0}';
  if (weight > 0) return '${formatNumber(weight, l)} ${l.unitKg} × $main';
  return t == TrackingType.time ? main : '$main ${l.unitReps}';
}

String formatSetShort(SetValues v, TrackingType t, AppLocalizations l) {
  final weight = v.weightKg ?? 0;
  final main = t == TrackingType.time ? formatSeconds(v.seconds ?? 0) : '${v.reps ?? 0}';
  return weight > 0 ? '${formatNumber(weight, l)}×$main' : main;
}

int _mainOf(SetValues v, TrackingType t) => (t == TrackingType.time ? v.seconds : v.reps) ?? 0;

/// Лучше тот подход, где больше вес, а при равном весе больше повторов или времени.
bool isBetter(SetValues now, SetValues before, TrackingType t) {
  final dw = (now.weightKg ?? 0) - (before.weightKg ?? 0);
  return dw > 0 || (dw == 0 && _mainOf(now, t) > _mainOf(before, t));
}

/// Чем [now] лучше [before]; null, если не лучше.
String? improvementOf(SetValues now, SetValues before, TrackingType t, AppLocalizations l) {
  if (!isBetter(now, before, t)) return null;
  final dw = (now.weightKg ?? 0) - (before.weightKg ?? 0);
  if (dw > 0) return '+${formatNumber(dw, l)} ${l.unitKg}';
  final unit = t == TrackingType.time ? l.unitSec : l.unitReps;
  return '+${_mainOf(now, t) - _mainOf(before, t)} $unit';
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
