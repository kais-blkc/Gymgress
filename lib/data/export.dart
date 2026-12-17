import '../app/labels.dart';
import 'summary.dart';
import 'workout_repository.dart';

enum ExportRange { last, week, month }

typedef ExportOptions = ({bool sets, bool compare, bool ask});

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';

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
  if (options.ask) out.writeln(_prompt(weightStep, plan));

  out.writeln('## Мои тренировки');
  if (range != ExportRange.last) {
    out.writeln('Период: ${_date(start)}–${_date(end)}, тренировок: ${days.length}');
  }
  for (final d in days) {
    out
      ..writeln()
      ..writeln('${_date(d.day)}, ${d.name ?? 'Тренировка'}');
    if (options.sets) {
      for (final e in d.exercises) {
        final t = e.exercise.tracking;
        out.writeln(
          '- ${e.exercise.name} (${e.exercise.equipment.label.toLowerCase()}): '
          '${e.sets.map((s) => formatSetShort(s, t)).join(', ')}',
        );
      }
    } else {
      final count = d.exercises.fold(0, (n, e) => n + e.sets.length);
      out.writeln('- ${exercisesCount(d.exercises.length)}, ${setsCount(count)}');
    }
  }

  if (options.compare) {
    out
      ..writeln()
      ..writeln('## Сравнение лучших подходов');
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
              ? '- ${e.exercise.name}: делал один раз, ${formatSet(now.best, t)}'
              : '- ${e.exercise.name}: было ${formatSet(before.best, t)} (${_date(before.day)}), '
                    'стало ${formatSet(now.best, t)} (${_date(now.day)})',
        );
      }
    }
  }
  return out.toString().trimRight();
}

String _prompt(double weightStep, List<PlanDay> plan) {
  final out = StringBuffer('''
Ты опытный тренер по силовым тренировкам. Ниже записи из моего дневника. Разбери их и помоги спланировать следующие тренировки.

Как читать записи:
- 50×12 значит 50 кг на 12 повторений, подходы идут в том порядке, в котором я их делал
- просто число (15) значит повторения без веса, 1:30 значит время подхода
- у гантелей обычно записан вес одной гантели

Ответь по пунктам, коротко и с цифрами из записей:
1. Что растёт.
2. Где застой или откат, и какие у этого вероятные причины.
3. Что делать на следующей тренировке: по каждому упражнению вес, подходы и повторения. Вес меняй шагом ${formatNumber(weightStep)} кг.
4. Одна главная правка, которая даст больше всего.

Правила:
- Опирайся только на записи. Если данных мало для вывода, так и скажи.
- Учитывай падение повторений от подхода к подходу: это признак усталости, а не обязательно регресса.
- Ты не знаешь мой возраст, вес тела, сон, питание и травмы. Если от этого зависит совет, задай мне до трёх вопросов в конце.
''');
  final training = plan.where((d) => !d.day.isRest && d.exercises.isNotEmpty);
  if (training.isNotEmpty) {
    out.writeln('\n## Мой план на неделю');
    const names = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    for (final d in training) {
      final items = [
        for (final e in d.exercises)
          [e.exercise.name, ?targetLabel(e.entry)].join(' '),
      ];
      out.writeln('- ${names[d.day.weekday - 1]}, ${d.day.name ?? 'Тренировка'}: ${items.join('; ')}');
    }
  }
  return out.toString();
}
