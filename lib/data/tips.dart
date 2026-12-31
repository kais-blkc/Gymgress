import '../l10n/l10n.dart';
import 'db/database.dart';
import 'progress.dart';
import 'summary.dart';
import 'workout_repository.dart';

enum TipKind {
  /// Долгий перерыв: начать полегче.
  comeback,

  /// Две тренировки подряд слабее прежнего.
  drop,

  /// Цель выполнена две тренировки подряд.
  addWeight,

  /// То же, но шаг веса слишком большой: сначала повторы.
  moreReps,

  /// Три тренировки без роста.
  plateau,

  /// Без роста, лучший подход уже на цели, а остальные нет.
  fillSets,
}

/// Совет по упражнению. Какие поля заполнены, зависит от [kind].
class Tip {
  const Tip(this.kind, {this.from, this.to, this.reps, this.next});

  final TipKind kind;

  /// Вес, кг: с какого и на какой. null = про вес сказать нечего.
  final double? from, to;
  final int? reps;

  /// Подход, который стоит попробовать.
  final SetValues? next;

  String text(TrackingType t, AppLocalizations l) {
    String kg(double v) => '${formatNumber(v, l)} ${l.unitKg}';
    return switch (kind) {
      TipKind.comeback => to == null ? l.tipComebackEasy : l.tipComeback(kg(from!), kg(to!)),
      TipKind.drop => to == null ? l.tipDropEasy : l.tipDrop(kg(from!), kg(to!)),
      TipKind.addWeight => from == 0 ? l.tipAddExtra(kg(to!)) : l.tipAddWeight(kg(to!)),
      TipKind.moreReps => l.tipMoreReps(reps!),
      TipKind.plateau => l.tipPlateau(formatSet(next!, t, l)),
      TipKind.fillSets => l.tipFillSets(reps!),
    };
  }
}

/// Столько тренировок нужно, чтобы что-то советовать.
const _enough = 3;

/// Перерыв, после которого сила заметно падает.
const _breakDays = 21;

/// Прибавка больше этой доли веса слишком резкая.
const _maxJump = 0.1;

/// Сколько повторов набрать сверх цели, если шаг веса слишком большой.
const _extraReps = 3;

int _daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day)
    .difference(DateTime.utc(a.year, a.month, a.day))
    .inDays;

double _weight(SetValues v) => v.weightKg ?? 0;

/// Примерно на 10% меньше, кратно шагу. null, если шаг для такого веса слишком крупный.
double? _lighter(double from, double step) {
  final to = (from * 0.9 / step).roundToDouble() * step;
  return to < from && to >= from * 0.8 ? to : null;
}

/// Один, самый важный совет на [today] или null.
///
/// [days] по возрастанию даты, не позже [today]. [target] — цель из плана.
Tip? tipFor({
  required Exercise exercise,
  required List<ExerciseDay> days,
  required ProgramExercise? target,
  required double weightStep,
  required DateTime today,
}) {
  if (days.length < _enough) return null;
  final t = exercise.tracking;
  SetValues best(ExerciseDay d) => bestSet(d.sets, t)!;

  if (_daysBetween(days.last.day, today) >= _breakDays) {
    final from = _weight(best(days.last));
    return Tip(TipKind.comeback, from: from, to: _lighter(from, weightStep));
  }

  // До перерыва был другой уровень: сравниваем только то, что после него.
  var first = days.length - 1;
  while (first > 0 && _daysBetween(days[first - 1].day, days[first].day) < _breakDays) {
    first--;
  }
  final recent = days.sublist(first);
  if (recent.length < _enough) return null;
  final [a, b, c] = recent.sublist(recent.length - 3);
  final before = best(a), last = best(c);

  if (isBetter(before, best(b), t) && isBetter(before, last, t)) {
    final from = _weight(before);
    final to = _lighter(from, weightStep);
    if (to == null) return const Tip(TipKind.drop);
    // Вес уже сбавили: второй раз не просим.
    return to < _weight(last) ? Tip(TipKind.drop, from: from, to: to) : null;
  }

  final goal = t == TrackingType.time ? null : target?.targetRepsMax ?? target?.targetRepsMin;
  if (goal != null) {
    bool reached(ExerciseDay d, int reps) =>
        d.sets.length >= (target?.targetSets ?? 1) && d.sets.every((s) => (s.reps ?? 0) >= reps);
    final weight = _weight(last);
    if (reached(b, goal) && reached(c, goal) && weight >= _weight(best(b))) {
      final smooth = weight > 0 && weightStep <= weight * _maxJump;
      if (!smooth && !reached(c, goal + _extraReps)) {
        return Tip(TipKind.moreReps, reps: goal + _extraReps);
      }
      return exercise.useWeight
          ? Tip(TipKind.addWeight, from: weight, to: weight + weightStep)
          : null;
    }
  }

  if (!isBetter(best(b), before, t) && !isBetter(last, before, t)) {
    if (goal != null && (last.reps ?? 0) >= goal) {
      return c.sets.any((s) => (s.reps ?? 0) < goal) ? Tip(TipKind.fillSets, reps: goal) : null;
    }
    return Tip(
      TipKind.plateau,
      next: (
        weightKg: last.weightKg,
        reps: t == TrackingType.time ? null : (last.reps ?? 0) + 1,
        seconds: t == TrackingType.time ? (last.seconds ?? 0) + 5 : null,
      ),
    );
  }
  return null;
}

/// Советы перед тренировкой [date]: id упражнения → совет.
Map<int, Tip> tipsBefore(DayView view, List<ExerciseHistory> history, DateTime date, double weightStep) {
  final byId = {for (final h in history) h.exercise.id: h.days};
  return {
    for (final e in view.exercises)
      e.exercise.id: ?tipFor(
        exercise: e.exercise,
        days: [...?byId[e.exercise.id]?.where((d) => d.day.isBefore(date))],
        target: e.target,
        weightStep: weightStep,
        today: date,
      ),
  };
}

typedef NextTips = ({List<({Exercise exercise, Tip tip})> tips, bool askGoal});

/// Что сделать в следующий раз, по итогам тренировки [date].
/// Если упражнение с тех пор уже делали, совет устарел и не показывается.
/// askGoal = истории хватает, но ни у одного упражнения нет цели по повторам.
NextTips tipsAfter(DayView view, List<ExerciseHistory> history, DateTime date, double weightStep) {
  final byId = {for (final h in history) h.exercise.id: h.days};
  final tips = <({Exercise exercise, Tip tip})>[];
  var withGoal = false, withoutGoal = false;
  for (final e in view.exercises) {
    final days = byId[e.exercise.id];
    if (e.sets.isEmpty || days == null || days.last.day != date) continue;
    final tip = tipFor(
      exercise: e.exercise,
      days: days,
      target: e.target,
      weightStep: weightStep,
      today: date,
    );
    if (tip != null) tips.add((exercise: e.exercise, tip: tip));
    final target = e.target;
    if (target == null || e.exercise.tracking == TrackingType.time) continue;
    if (target.targetRepsMax != null || target.targetRepsMin != null) {
      withGoal = true;
    } else if (days.length >= _enough) {
      withoutGoal = true;
    }
  }
  return (tips: tips, askGoal: withoutGoal && !withGoal);
}
