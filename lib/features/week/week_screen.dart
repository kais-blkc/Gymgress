import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';

class WeekScreen extends ConsumerWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final now = DateTime.now();
    // Арифметика по полям даты, а не через Duration: переход на летнее время.
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    DateTime dateOf(int weekday) =>
        DateTime(monday.year, monday.month, monday.day + weekday - 1);
    final sunday = dateOf(7);
    final dayMonth = DateFormat('d MMMM', 'ru');
    final range = monday.month == sunday.month
        ? '${monday.day}–${dayMonth.format(sunday)}'
        : '${dayMonth.format(monday)} – ${dayMonth.format(sunday)}';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Flexible(
                                child: Text(
                                  'Эта неделя',
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.6,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              RoundIconButton(
                                icon: Icons.edit_outlined,
                                label: 'Редактировать план недели',
                                filled: false,
                                onPressed: () => context.push('/plan'),
                              ),
                            ],
                          ),
                          Text(range, style: TextStyle(fontSize: 15, color: c.mute)),
                        ],
                      ),
                    ),
                    RoundIconButton(
                      icon: Icons.settings_outlined,
                      label: 'Настройки',
                      onPressed: () => context.push('/settings'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: ref.watch(programDaysProvider).when(
                  data: (days) => ListView(
                    children: [
                      for (final day in days)
                        _DayRow(
                          day: day,
                          date: dateOf(day.weekday),
                          isToday: day.weekday == now.weekday,
                        ),
                    ],
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (e, _) => Center(child: Text('Не удалось открыть базу: $e')),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _BottomButton(
                      icon: Icons.trending_up,
                      label: 'Прогресс',
                      background: c.tile,
                      foreground: c.ink,
                      onPressed: () => context.push('/progress'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BottomButton(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Экспорт в ИИ',
                      background: c.accent,
                      foreground: Colors.white,
                      onPressed: () => context.push('/export'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.date, required this.isToday});

  final ProgramDay day;
  final DateTime date;
  final bool isToday;

  static const _short = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final title = day.isRest ? 'Отдых' : (day.name ?? 'Тренировка');
    return Material(
      color: isToday ? c.tile : Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/day/${DateFormat('yyyy-MM-dd').format(date)}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 66),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: isToday || day.weekday == 1
                ? null
                : Border(top: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                child: Text(
                  _short[day.weekday - 1],
                  style: TextStyle(fontSize: 15, color: c.mute),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: day.isRest ? FontWeight.w400 : FontWeight.w500,
                        color: day.isRest ? c.mute : c.ink,
                      ),
                    ),
                    if (isToday)
                      Text('Сегодня', style: TextStyle(fontSize: 13, color: c.mute)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color background, foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        backgroundColor: background,
        foregroundColor: foreground,
        textStyle: const TextStyle(
          fontFamily: 'Onest',
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
