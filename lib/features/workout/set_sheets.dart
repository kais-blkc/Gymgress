import '../../l10n/l10n.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/motion.dart';
import '../../app/widgets.dart';
import '../../data/db/database.dart';
import '../../data/summary.dart';
import '../../data/workout_repository.dart';

Future<T?> _sheet<T>(BuildContext context, Widget child) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  backgroundColor: context.colors.sheet,
  builder: (_) => SafeArea(
    child: Padding(padding: const EdgeInsets.fromLTRB(28, 20, 28, 20), child: child),
  ),
);

/// Поле подхода, которое сейчас вводят.
enum SetField { weight, reps, time }

/// Чем закончился ввод. [values] == null = удалить подход.
/// [useWeight] != null = вес у упражнения убрали или вернули.
typedef SetEdit = ({SetValues? values, bool? useWeight});

/// Ввод и правка подхода. [initial] == null = первый подход, подставлять нечего.
/// null = отменили.
Future<SetEdit?> showSetEditor(
  BuildContext context, {
  required Exercise exercise,
  required double weightStep,
  SetValues? initial,
}) => _sheet<SetEdit>(
  context,
  SetEditor(exercise: exercise, weightStep: weightStep, initial: initial),
);

class SetEditor extends StatefulWidget {
  const SetEditor({super.key, required this.exercise, required this.weightStep, this.initial});

  final Exercise exercise;
  final double weightStep;
  final SetValues? initial;

  @override
  State<SetEditor> createState() => _SetEditorState();
}

class _SetEditorState extends State<SetEditor> {
  late final TrackingType _tracking = widget.exercise.tracking;
  late final SetField _main = _tracking == TrackingType.time ? SetField.time : SetField.reps;

  late double _weight = widget.initial == null
      ? (_tracking == TrackingType.weightReps ? 20 : 0)
      : widget.initial!.weightKg ?? 0;
  late int _reps = widget.initial?.reps ?? (widget.initial == null ? 10 : 0);
  late int _seconds = widget.initial?.seconds ?? (widget.initial == null ? 30 : 0);

  // У старого подхода вес показываем, даже если потом его у упражнения убрали.
  late bool _withWeight = widget.exercise.useWeight || (widget.initial?.weightKg ?? 0) > 0;
  bool? _useWeight;

  late SetField _field = _withWeight && _tracking == TrackingType.weightReps ? SetField.weight : _main;

  /// Что набрали в активном поле. null = ещё не набирали, первая цифра заменит число.
  String? _typed;

  void _select(SetField field) => setState(() {
    _field = field;
    _typed = null;
  });

  /// Записывает набранное в значение активного поля.
  void _type(String v) {
    _typed = v;
    switch (_field) {
      case SetField.weight:
        _weight = double.tryParse(v) ?? 0;
      case SetField.reps:
        _reps = int.tryParse(v) ?? 0;
      case SetField.time:
        // Как в таймере телефона: 130 это 1:30.
        final n = int.tryParse(v) ?? 0;
        _seconds = n ~/ 100 * 60 + n % 100;
    }
  }

  void _tap(String key) => setState(() {
    var v = _typed ?? '';
    if (key == '⌫') {
      if (v.isNotEmpty) v = v.substring(0, v.length - 1);
    } else if (key == '.') {
      if (!v.contains('.')) v = '${v.isEmpty ? '0' : v}.';
    } else if (v.length < (_field == SetField.weight ? 6 : 4)) {
      v = v == '0' ? key : '$v$key';
    }
    _type(v);
  });

  void _step(int sign) => setState(() {
    _typed = null;
    switch (_field) {
      case SetField.weight:
        _weight = (_weight + sign * widget.weightStep).clamp(0, 9999).toDouble();
      case SetField.reps:
        _reps = (_reps + sign).clamp(0, 9999);
      case SetField.time:
        _seconds = (_seconds + sign * 5).clamp(0, 86400);
    }
  });

  void _toggleWeight() => setState(() {
    _withWeight = !_withWeight;
    _useWeight = _withWeight;
    _field = _withWeight ? SetField.weight : _main;
    _typed = null;
  });

  String _text(SetField field, AppLocalizations l) {
    final typed = field == _field ? _typed : null;
    if (typed != null) {
      if (field == SetField.time) {
        final n = int.tryParse(typed) ?? 0;
        return '${n ~/ 100}:${(n % 100).toString().padLeft(2, '0')}';
      }
      return typed.isEmpty ? '0' : typed.replaceAll('.', l.decimalSeparator);
    }
    return switch (field) {
      SetField.weight => formatNumber(_weight, l),
      SetField.reps => '$_reps',
      SetField.time => formatSeconds(_seconds),
    };
  }

  Widget _cell(SetField field) {
    final c = context.colors;
    final l = context.l10n;
    final active = field == _field;
    final (label, unit) = switch (field) {
      SetField.weight => (
        widget.exercise.equipment == Equipment.bodyweight ? l.extraWeight : l.weight,
        l.unitKg,
      ),
      SetField.reps => (l.reps, ''),
      SetField.time => (l.time, ''),
    };
    final mute = active ? c.onAccent : c.mute;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        child: Material(
          color: active ? c.accent : c.tile,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('set-editor-${field.name}'),
            onTap: () => _select(field),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, style: TextStyle(fontSize: 13, color: mute)),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        text: _text(field, l),
                        children: [
                          if (unit.isNotEmpty)
                            TextSpan(text: ' $unit', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: mute)),
                        ],
                      ),
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600, color: active ? c.onAccent : c.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    final isNew = widget.initial == null;
    final what = switch (_field) {
      SetField.weight => l.whatWeight,
      SetField.reps => l.whatReps,
      SetField.time => l.whatTime,
    };
    final stepStyle = IconButton.styleFrom(
      fixedSize: const Size.square(48),
      backgroundColor: c.tile,
      foregroundColor: c.ink,
    );
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', _field == SetField.weight ? '.' : '', '0', '⌫'];

    Widget action(IconData icon, String label, Color color, VoidCallback onPressed) => Expanded(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          foregroundColor: color,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)]),
        ),
      ),
    );

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.exercise.title(l), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          if (isNew) ...[
            const SizedBox(height: 4),
            Text(l.firstTimeNote, style: TextStyle(fontSize: 14, color: c.mute)),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Pressable(scale: 0.88, child: IconButton(onPressed: () => _step(-1), tooltip: l.lessOf(what), icon: const Icon(Icons.remove), style: stepStyle)),
              const SizedBox(width: 8),
              if (_withWeight) ...[_cell(SetField.weight), const SizedBox(width: 8)],
              _cell(_main),
              const SizedBox(width: 8),
              Pressable(scale: 0.88, child: IconButton(onPressed: () => _step(1), tooltip: l.moreOf(what), icon: const Icon(Icons.add), style: stepStyle)),
            ],
          ),
          const SizedBox(height: 6),
          for (var row = 0; row < 4; row++)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  for (final (col, key) in keys.sublist(row * 3, row * 3 + 3).indexed) ...[
                    if (col > 0) const SizedBox(width: 8),
                    Expanded(
                      child: key.isEmpty
                          ? const SizedBox(height: 52)
                          : Pressable(
                              scale: 0.93,
                              child: TextButton(
                                onPressed: () => _tap(key),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size.fromHeight(52),
                                  backgroundColor: c.tile,
                                  foregroundColor: c.ink,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  textStyle: const TextStyle(fontFamily: 'Onest', fontSize: 24, fontWeight: FontWeight.w500),
                                ),
                                child: Text(key == '.' ? l.decimalSeparator : key),
                              ),
                            ),
                    ),
                  ],
                ],
              ),
            ),
          if (_main == SetField.time) ...[
            const SizedBox(height: 12),
            PillButton(
              label: l.stopwatch,
              icon: Icons.timer_outlined,
              accent: false,
              onPressed: () async {
                final s = await showStopwatch(context);
                if (s == null || !mounted) return;
                setState(() {
                  _seconds = s;
                  _field = SetField.time;
                  _typed = null;
                });
              },
            ),
          ],
          const SizedBox(height: 12),
          PillButton(
            label: isNew ? l.logSet : l.done,
            onPressed: () => Navigator.of(context).pop<SetEdit>((
              values: (
                weightKg: _withWeight ? _weight : null,
                reps: _main == SetField.reps ? _reps : null,
                seconds: _main == SetField.time ? _seconds : null,
              ),
              useWeight: _useWeight == widget.exercise.useWeight ? null : _useWeight,
            )),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              action(
                _withWeight ? Icons.close : Icons.add,
                _withWeight ? l.removeWeight : l.addWeight,
                c.mute,
                _toggleWeight,
              ),
              if (!isNew)
                action(
                  Icons.delete_outline,
                  l.deleteSet,
                  c.danger,
                  () => Navigator.of(context).pop<SetEdit>((values: null, useWeight: null)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Секундомер. Возвращает намеренные секунды или null.
Future<int?> showStopwatch(BuildContext context) => _sheet<int>(context, const _StopwatchSheet());

class _StopwatchSheet extends StatefulWidget {
  const _StopwatchSheet();

  @override
  State<_StopwatchSheet> createState() => _StopwatchSheetState();
}

class _StopwatchSheetState extends State<_StopwatchSheet> {
  DateTime? _start;
  Timer? _timer;

  int get _seconds => _start == null ? 0 : DateTime.now().difference(_start!).inSeconds;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(formatSeconds(_seconds), textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w600)),
      const SizedBox(height: 16),
      PillButton(
        label: _start == null ? context.l10n.start : context.l10n.stop,
        icon: _start == null ? Icons.play_arrow : Icons.stop,
        onPressed: () {
          if (_start == null) {
            setState(() => _start = DateTime.now());
            _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => setState(() {}));
          } else {
            Navigator.of(context).pop(_seconds > 0 ? _seconds : null);
          }
        },
      ),
    ],
  );
}
