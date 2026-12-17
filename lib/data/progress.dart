import '../l10n/l10n.dart';
import 'db/database.dart';
import 'summary.dart';
import 'workout_repository.dart';

/// Все подходы упражнения за один день.
typedef ExerciseDay = ({DateTime day, List<SetValues> sets});

class ExerciseHistory {
  const ExerciseHistory(this.exercise, this.days);

  final Exercise exercise;

  /// По возрастанию даты, дни без подходов не входят.
  final List<ExerciseDay> days;

  TrackingType get tracking => exercise.tracking;

  SetValues bestOf(ExerciseDay d) => bestSet(d.sets, tracking)!;

  /// Лучший подход за всё время и день, когда он сделан впервые.
  ({SetValues set, DateTime day})? get record {
    ({SetValues set, DateTime day})? best;
    for (final d in days) {
      final b = bestOf(d);
      if (best == null || isBetter(b, best.set, tracking)) {
        best = (set: b, day: d.day);
      }
    }
    return best;
  }

  /// Прирост за период: лучший подход в периоде против лучшего до него,
  /// а если до него упражнение не делали, против первого дня в периоде.
  String? gainSince(DateTime start, AppLocalizations l) {
    final inside = days.where((d) => !d.day.isBefore(start)).toList();
    if (inside.isEmpty) return null;
    final before = days.where((d) => d.day.isBefore(start)).toList();
    final base = before.isEmpty
        ? bestOf(inside.first)
        : bestSet(before.map(bestOf), tracking)!;
    return improvementOf(bestSet(inside.map(bestOf), tracking)!, base, tracking, l);
  }

  /// Сколько дней начиная со [start] рекорд был побит. Первый раз не рекорд.
  int recordsSince(DateTime start) {
    var count = 0;
    SetValues? best;
    for (final d in days) {
      final b = bestOf(d);
      if (best == null) {
        best = b;
      } else if (isBetter(b, best, tracking)) {
        best = b;
        if (!d.day.isBefore(start)) count++;
      }
    }
    return count;
  }
}

enum ProgressPeriod {
  month,
  quarter,
  year;

  /// Начала столбиков графика: 4 недели, 12 недель или 12 месяцев,
  /// последний содержит [today].
  List<DateTime> buckets(DateTime today) {
    if (this == year) {
      return [for (var i = 11; i >= 0; i--) DateTime(today.year, today.month - i)];
    }
    final count = this == month ? 4 : 12;
    final monday = today.day - (today.weekday - 1);
    return [
      for (var i = count - 1; i >= 0; i--)
        DateTime(today.year, today.month, monday - i * 7),
    ];
  }
}

class ProgressSummary {
  const ProgressSummary({
    required this.workouts,
    required this.tonnageKg,
    required this.records,
    required this.buckets,
    required this.bars,
    required this.changePercent,
    required this.exercises,
  });

  final int workouts;
  final double tonnageKg;
  final int records;
  final List<DateTime> buckets;

  /// Тоннаж по столбикам, кг.
  final List<double> bars;

  /// К такому же по длине отрезку прошлого периода; null, если сравнить не с чем.
  final int? changePercent;

  /// Упражнения, которые делали в периоде; сначала недавние.
  final List<ExerciseHistory> exercises;
}

double _tonnage(ExerciseDay d) =>
    d.sets.fold(0, (sum, s) => sum + (s.weightKg ?? 0) * (s.reps ?? 0));

ProgressSummary summarize(
  List<ExerciseHistory> history,
  ProgressPeriod period,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  final buckets = period.buckets(today);
  final start = buckets.first;
  final prevStart = period == ProgressPeriod.year
      ? DateTime(start.year - 1, start.month)
      : DateTime(start.year, start.month, start.day - buckets.length * 7);
  // Текущая неделя или месяц ещё не закончились, поэтому прошлый период
  // обрезаем до той же длины.
  final elapsed = DateTime.utc(today.year, today.month, today.day)
      .difference(DateTime.utc(start.year, start.month, start.day))
      .inDays;
  final prevEnd = DateTime(prevStart.year, prevStart.month, prevStart.day + elapsed);

  final bars = List<double>.filled(buckets.length, 0);
  final workoutDays = <DateTime>{};
  var total = 0.0, previous = 0.0, records = 0;
  final exercises = <ExerciseHistory>[];
  for (final full in history) {
    final days = full.days.where((d) => !d.day.isAfter(today)).toList();
    if (days.isEmpty) continue;
    final h = ExerciseHistory(full.exercise, days);
    records += h.recordsSince(start);
    if (!days.last.day.isBefore(start)) exercises.add(h);
    for (final d in days) {
      final t = _tonnage(d);
      if (!d.day.isBefore(start)) {
        workoutDays.add(d.day);
        total += t;
        bars[buckets.lastIndexWhere((b) => !b.isAfter(d.day))] += t;
      } else if (!d.day.isBefore(prevStart) && !d.day.isAfter(prevEnd)) {
        previous += t;
      }
    }
  }
  exercises.sort((a, b) => b.days.last.day.compareTo(a.days.last.day));
  return ProgressSummary(
    workouts: workoutDays.length,
    tonnageKg: total,
    records: records,
    buckets: buckets,
    bars: bars,
    changePercent: previous > 0 ? ((total / previous - 1) * 100).round() : null,
    exercises: exercises,
  );
}
