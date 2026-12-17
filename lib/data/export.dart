import 'package:intl/intl.dart';

import '../app/labels.dart';
import '../l10n/l10n.dart';
import 'summary.dart';
import 'workout_repository.dart';

enum ExportRange { last, week, month }

typedef ExportOptions = ({bool sets, bool compare, bool ask});

String _date(DateTime d, AppLocalizations l) => l.localeName == 'en'
    ? DateFormat.MMMd('en').format(d)
    : '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';

/// Текст для ИИ. null = за выбранный период нет ни одного подхода.
///
/// [log] отсортирован по возрастанию даты. [until] ограничивает данные сверху:
/// сегодня, либо день тренировки, из итога которой открыли экспорт.
String? buildExport({
  required List<LoggedDay> log,
  required List<PlanDay> plan,
  required ExportRange range,
  required ExportOptions options,
  required DateTime until,
  required double weightStep,
  required AppLocalizations l,
}) {
  final end = DateTime(until.year, until.month, until.day);
  final past = log.where((d) => !d.day.isAfter(end)).toList();
  if (past.isEmpty) return null;

  final monday = end.day - (end.weekday - 1);
  final start = switch (range) {
    ExportRange.last => past.last.day,
    ExportRange.week => DateTime(end.year, end.month, monday),
    ExportRange.month => DateTime(end.year, end.month, monday - 21),
  };
  final days = past.where((d) => !d.day.isBefore(start)).toList();
  if (days.isEmpty) return null;

  final out = StringBuffer();
  if (options.ask) out.writeln(_prompt(weightStep, plan, l));

  out.writeln(l.exMyWorkouts);
  if (range != ExportRange.last) {
    out.writeln(l.exPeriod(_date(start, l), _date(end, l), days.length));
  }
  for (final d in days) {
    out
      ..writeln()
      ..writeln('${_date(d.day, l)}, ${d.name ?? l.workout}');
    if (options.sets) {
      for (final e in d.exercises) {
        final t = e.exercise.tracking;
        out.writeln(
          '- ${e.exercise.title(l)} (${e.exercise.equipment.label(l).toLowerCase()}): '
          '${e.sets.map((s) => formatSetShort(s, t, l)).join(', ')}',
        );
      }
    } else {
      final count = d.exercises.fold(0, (n, e) => n + e.sets.length);
      out.writeln('- ${l.exercisesCount(d.exercises.length)}, ${l.setsCount(count)}');
    }
  }

  if (options.compare) {
    out
      ..writeln()
      ..writeln(l.exCompare);
    final seen = <int>{};
    for (final d in days.reversed) {
      for (final e in d.exercises) {
        if (!seen.add(e.exercise.id)) continue;
        final t = e.exercise.tracking;
        final times = [
          for (final p in past)
            for (final x in p.exercises)
              if (x.exercise.id == e.exercise.id) (day: p.day, best: bestSet(x.sets, t)!),
        ];
        final now = times.last;
        final before = times.where((x) => x.day.isBefore(start)).lastOrNull ??
            (times.length > 1 ? times.first : null);
        out.writeln(
          before == null
              ? l.exOnce(e.exercise.title(l), formatSet(now.best, t, l))
              : l.exWasNow(
                  e.exercise.title(l),
                  formatSet(before.best, t, l),
                  _date(before.day, l),
                  formatSet(now.best, t, l),
                  _date(now.day, l),
                ),
        );
      }
    }
  }
  return out.toString().trimRight();
}

String _prompt(double weightStep, List<PlanDay> plan, AppLocalizations l) {
  final out = StringBuffer(l.exPrompt(formatNumber(weightStep, l)));
  final training = plan.where((d) => !d.day.isRest && d.exercises.isNotEmpty);
  if (training.isNotEmpty) {
    out.writeln('\n${l.exMyPlan}');
    final names = l.weekdayShortNames;
    for (final d in training) {
      final items = [
        for (final e in d.exercises)
          [e.exercise.title(l), ?targetLabel(e.entry, l)].join(' '),
      ];
      out.writeln('- ${names[d.day.weekday - 1]}, ${d.day.name ?? l.workout}: ${items.join('; ')}');
    }
  }
  return out.toString();
}
