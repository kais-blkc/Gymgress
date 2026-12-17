import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/motion.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import '../../data/workout_repository.dart';

class WeekScreen extends ConsumerStatefulWidget {
  const WeekScreen({super.key});

  @override
  ConsumerState<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends ConsumerState<WeekScreen> {
  /// 0 = текущая неделя, -1 = прошлая, 1 = следующая (дальше не листаем).
  int _offset = 0;

  /// Куда листали в последний раз: 1 = вперёд, -1 = назад.
  int _direction = 1;

  /// Последняя загруженная неделя: держим её на экране, пока грузится следующая.
  ({String monday, int offset, List<WeekDaySummary> days})? _shown;

  void _go(int offset) {
    if (offset > 1 || offset == _offset) return;
    setState(() {
      _direction = offset > _offset ? 1 : -1;
      _offset = offset;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final now = DateTime.now();
    // Арифметика по полям даты, а не через Duration: переход на летнее время.
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1) + _offset * 7);
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    final dayMonth = DateFormat('d MMMM', context.l10n.localeName);
    final range = monday.month == sunday.month
        ? '${monday.day}–${dayMonth.format(sunday)}'
        : '${dayMonth.format(monday)} – ${dayMonth.format(sunday)}';

    final async = ref.watch(weekProvider(dayKey(monday)));
    final loaded = async.value;
    if (loaded != null) _shown = (monday: dayKey(monday), offset: _offset, days: loaded);
    final fresh = ref.watch(isFreshProvider).value ?? false;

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
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          switch (_offset) {
                            0 => context.l10n.thisWeek,
                            -1 => context.l10n.lastWeek,
                            1 => context.l10n.nextWeek,
                            _ => context.l10n.week,
                          },
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    RoundIconButton(
                      icon: Icons.edit_outlined,
                      label: context.l10n.editWeekPlan,
                      onPressed: () => context.push(
                        '/plan?week=${dayKey(mondayOf(now, _offset == 1 ? 1 : 0))}',
                      ),
                    ),
                    const SizedBox(width: 8),
                    RoundIconButton(
                      icon: Icons.settings_outlined,
                      label: context.l10n.settings,
                      onPressed: () => context.push('/settings'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    tooltip: context.l10n.previousWeekTooltip,
                    icon: const Icon(Icons.chevron_left),
                    color: c.accentText,
                    onPressed: () => _go(_offset - 1),
                  ),
                  Expanded(
                    child: Text(
                      range,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: c.mute),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.nextWeekTooltip,
                    icon: const Icon(Icons.chevron_right),
                    color: c.accentText,
                    disabledColor: c.line,
                    onPressed: _offset < 1 ? () => _go(_offset + 1) : null,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (velocity.abs() < 250) return;
                    _go(_offset + (velocity < 0 ? 1 : -1));
                  },
                  child: _week(async, now, fresh),
                ),
              ),
              AnimatedSize(
                duration: motion(context),
                curve: Curves.easeOutCubic,
                alignment: Alignment.bottomCenter,
                child: _mainAction(now, fresh),
              ),
              Row(
                children: [
                  Expanded(
                    child: _BottomButton(
                      icon: Icons.trending_up,
                      label: context.l10n.progress,
                      onPressed: () => context.push('/progress'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BottomButton(
                      icon: Icons.auto_awesome_outlined,
                      label: context.l10n.exportToAi,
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

  /// Кнопка над «Прогрессом»: вернуться к текущей неделе или начать тренировку.
  Widget _mainAction(DateTime now, bool fresh) {
    final Widget button;
    if (_offset != 0) {
      button = _BottomButton(
        icon: Icons.today_outlined,
        label: context.l10n.backToThisWeek,
        onPressed: () => _go(0),
      );
    } else {
      final shown = _shown;
      if (fresh || shown == null || shown.offset != 0) return const SizedBox(width: double.infinity);
      final today = shown.days[now.weekday - 1];
      final started = today.status == DayStatus.started;
      final ready = today.status == DayStatus.none && !today.isRest && today.plannedCount > 0;
      if (!started && !ready) return const SizedBox(width: double.infinity);
      button = _BottomButton(
        icon: Icons.play_arrow_rounded,
        label: started ? context.l10n.continueWorkout : context.l10n.startWorkout,
        accent: true,
        onPressed: () => context.push('/day/${dayKey(today.date)}'),
      );
    }
    return Padding(padding: const EdgeInsets.only(top: 8, bottom: 10), child: button);
  }

  Widget _week(AsyncValue<List<WeekDaySummary>> async, DateTime now, bool fresh) {
    if (async.hasError) {
      return Center(child: Text(context.l10n.dbOpenError('${async.error}')));
    }
    final shown = _shown;
    if (shown == null) return const SizedBox.shrink();
    if (fresh && shown.offset == 0) return _EmptyPlan(now: now);
    final key = ValueKey(shown.monday);
    bool isToday(WeekDaySummary day) => shown.offset == 0 && day.date.weekday == now.weekday;
    return AnimatedSwitcher(
      duration: motion(context),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        // Новая неделя въезжает с той стороны, куда листали, старая уходит в обратную.
        final side = (child.key == key ? 1 : -1) * _direction;
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(begin: Offset(0.08 * side, 0), end: Offset.zero).animate(animation),
            child: child,
          ),
        );
      },
      child: ListView(
        key: key,
        children: [
          for (final (i, day) in shown.days.indexed) ...[
            if (i > 0)
              // У плашки «сегодня» свои границы: линии над и под ней не нужны.
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: isToday(day) || isToday(shown.days[i - 1])
                    ? Colors.transparent
                    : context.colors.line,
              ),
            _DayRow(
              day: day,
              isToday: isToday(day),
              changedLabel: !day.changed
                  ? null
                  : switch (shown.offset) {
                      0 => context.l10n.onlyThisWeekLabel,
                      1 => context.l10n.onlyNextWeekLabel,
                      _ => null,
                    },
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyPlan extends StatelessWidget {
  const _EmptyPlan({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(24)),
              child: Icon(Icons.calendar_month_outlined, size: 32, color: c.accentText),
            ),
            const SizedBox(height: 20),
            Text(context.l10n.emptyTitle, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              context.l10n.emptyText,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.4, color: c.mute),
            ),
            const SizedBox(height: 24),
            PillButton(
              label: context.l10n.createPlan,
              onPressed: () => context.push('/plan?week=${dayKey(mondayOf(now))}'),
            ),
            const SizedBox(height: 8),
            PillButton(
              label: context.l10n.logWithoutPlan,
              accent: false,
              onPressed: () => context.push('/day/${dayKey(now)}'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.isToday, this.changedLabel});

  final String? changedLabel;

  final WeekDaySummary day;
  final bool isToday;


  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final sub = [
      if (isToday) context.l10n.today,
      if (day.status == DayStatus.missed)
        context.l10n.missed
      else if (day.setCount > 0)
        context.l10n.setsCount(day.setCount)
      else if (!day.isRest)
        context.l10n.exercisesCount(day.plannedCount),
    ].join(', ');
    return Pressable(
      scale: 0.98,
      child: Material(
        color: isToday ? c.tile : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/day/${dayKey(day.date)}'),
          child: Container(
            constraints: BoxConstraints(minHeight: day.isRest ? 50 : 66),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 58,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${context.l10n.weekdayShortNames[day.date.weekday - 1]} ${day.date.day}',
                      style: TextStyle(
                        fontSize: 15,
                        color: c.mute,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        day.isRest ? context.l10n.rest : (day.name ?? context.l10n.workout),
                        style: TextStyle(
                          fontSize: day.isRest ? 16 : 18,
                          fontWeight: day.isRest ? FontWeight.w400 : FontWeight.w500,
                          color: day.isRest ? c.mute : c.ink,
                        ),
                      ),
                      if (sub.isNotEmpty)
                        Text(sub, style: TextStyle(fontSize: 13, color: c.mute)),
                      if (changedLabel != null)
                        Text(changedLabel!, style: TextStyle(fontSize: 13, color: c.accentText)),
                    ],
                  ),
                ),
                switch (day.status) {
                  DayStatus.done =>
                    Icon(Icons.check_circle, size: 20, color: c.good, semanticLabel: context.l10n.workoutLogged),
                  DayStatus.started =>
                    Icon(Icons.circle_outlined, size: 20, color: c.accentText, semanticLabel: context.l10n.workoutStarted),
                  DayStatus.missed || DayStatus.none => const SizedBox.shrink(),
                },
              ],
            ),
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
    required this.onPressed,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final bool accent;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      scale: 0.97,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: accent ? 24 : 20),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          backgroundColor: accent ? c.accent : c.tile,
          foregroundColor: accent ? c.onAccent : c.ink,
          textStyle: const TextStyle(
            fontFamily: 'Onest',
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
