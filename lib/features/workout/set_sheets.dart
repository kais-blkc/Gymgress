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

/// Цифровая клавиатура. null = отменили.
Future<double?> showKeypad(
  BuildContext context, {
  required String title,
  required String unit,
  required double initial,
  required bool decimal,
}) => _sheet<double>(context, _Keypad(title: title, unit: unit, initial: initial, decimal: decimal));

class _Keypad extends StatefulWidget {
  const _Keypad({required this.title, required this.unit, required this.initial, required this.decimal});

  final String title, unit;
  final double initial;
  final bool decimal;

  @override
  State<_Keypad> createState() => _KeypadState();
}

class _KeypadState extends State<_Keypad> {
  late String _value = formatNumber(widget.initial, context.l10n).replaceAll('.', ',');
  bool _fresh = true;

  void _tap(String key) => setState(() {
    var v = _fresh ? '' : _value;
    if (key == '⌫') {
      if (v.isNotEmpty) v = v.substring(0, v.length - 1);
    } else if (key == ',') {
      if (!v.contains(',')) v = '${v.isEmpty ? '0' : v},';
    } else if (v.length < 6) {
      v = v == '0' ? key : '$v$key';
    }
    _value = v;
    _fresh = false;
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', widget.decimal ? ',' : '', '0', '⌫'];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: TextStyle(fontSize: 15, color: c.mute)),
        Text.rich(
          TextSpan(
            text: _value.isEmpty ? '0' : _value.replaceAll(',', context.l10n.decimalSeparator),
            children: [
              TextSpan(text: ' ${widget.unit}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: c.mute)),
            ],
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        for (var row = 0; row < 4; row++)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                for (var col = 0; col < 3; col++) ...[
                  if (col > 0) const SizedBox(width: 8),
                  Expanded(
                    child: keys[row * 3 + col].isEmpty
                        ? const SizedBox(height: 56)
                        : Pressable(scale: 0.93, child: TextButton(
                            onPressed: () => _tap(keys[row * 3 + col]),
                            style: TextButton.styleFrom(
                              minimumSize: const Size.fromHeight(56),
                              backgroundColor: c.tile,
                              foregroundColor: c.ink,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              textStyle: const TextStyle(fontFamily: 'Onest', fontSize: 24, fontWeight: FontWeight.w500),
                            ),
                            child: Text(keys[row * 3 + col] == ',' ? context.l10n.decimalSeparator : keys[row * 3 + col]),
                          )),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 12),
        PillButton(
          label: context.l10n.done,
          onPressed: () => Navigator.of(context).pop(double.tryParse(_value.replaceAll(',', '.'))),
        ),
      ],
    );
  }
}

/// Ввод первого подхода, когда подставлять нечего. null = отменили.
Future<SetValues?> showFirstSet(
  BuildContext context, {
  required Exercise exercise,
  required double weightStep,
}) => _sheet<SetValues>(context, _FirstSet(exercise: exercise, weightStep: weightStep));

class _FirstSet extends StatefulWidget {
  const _FirstSet({required this.exercise, required this.weightStep});

  final Exercise exercise;
  final double weightStep;

  @override
  State<_FirstSet> createState() => _FirstSetState();
}

class _FirstSetState extends State<_FirstSet> {
  double _weight = 20;
  int _reps = 10;
  int _seconds = 30;

  Widget _line({
    required String value,
    required String unit,
    required VoidCallback minus,
    required VoidCallback plus,
    required VoidCallback edit,
  }) {
    final c = context.colors;
    final style = IconButton.styleFrom(fixedSize: const Size.square(52), backgroundColor: c.tile, foregroundColor: c.ink);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Pressable(scale: 0.88, child: IconButton(onPressed: minus, tooltip: context.l10n.less, icon: const Icon(Icons.remove), style: style)),
          Expanded(
            child: InkWell(
              onTap: edit,
              borderRadius: BorderRadius.circular(16),
              child: Text.rich(
                TextSpan(
                  text: value,
                  children: [
                    TextSpan(text: unit.isEmpty ? '' : ' $unit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: c.mute)),
                  ],
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          Pressable(scale: 0.88, child: IconButton(onPressed: plus, tooltip: context.l10n.more, icon: const Icon(Icons.add), style: style)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.exercise.tracking;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.exercise.title(context.l10n), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(context.l10n.firstTimeNote, style: TextStyle(fontSize: 14, color: context.colors.mute)),
        if (t == TrackingType.weightReps)
          _line(
            value: formatNumber(_weight, context.l10n),
            unit: context.l10n.unitKg,
            minus: () => setState(() => _weight = (_weight - widget.weightStep).clamp(0, 9999).toDouble()),
            plus: () => setState(() => _weight += widget.weightStep),
            edit: () async {
              final v = await showKeypad(context, title: context.l10n.weight, unit: context.l10n.unitKg, initial: _weight, decimal: true);
              if (v != null && mounted) setState(() => _weight = v);
            },
          ),
        if (t != TrackingType.time)
          _line(
            value: '$_reps',
            unit: context.l10n.unitReps,
            minus: () => setState(() => _reps = (_reps - 1).clamp(1, 9999)),
            plus: () => setState(() => _reps++),
            edit: () async {
              final v = await showKeypad(context, title: context.l10n.reps, unit: context.l10n.unitReps, initial: _reps.toDouble(), decimal: false);
              if (v != null && mounted) setState(() => _reps = v.round());
            },
          ),
        if (t == TrackingType.time) ...[
          _line(
            value: formatSeconds(_seconds),
            unit: '',
            minus: () => setState(() => _seconds = (_seconds - 5).clamp(5, 86400)),
            plus: () => setState(() => _seconds += 5),
            edit: () async {
              final v = await showKeypad(context, title: context.l10n.time, unit: context.l10n.unitSec, initial: _seconds.toDouble(), decimal: false);
              if (v != null && mounted) setState(() => _seconds = v.round());
            },
          ),
          const SizedBox(height: 12),
          PillButton(
            label: context.l10n.stopwatch,
            icon: Icons.timer_outlined,
            accent: false,
            onPressed: () async {
              final s = await showStopwatch(context);
              if (s != null && mounted) setState(() => _seconds = s);
            },
          ),
        ],
        const SizedBox(height: 18),
        PillButton(
          label: context.l10n.logSet,
          onPressed: () => Navigator.of(context).pop<SetValues>((
            weightKg: t == TrackingType.weightReps ? _weight : null,
            reps: t == TrackingType.time ? null : _reps,
            seconds: t == TrackingType.time ? _seconds : null,
          )),
        ),
      ],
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
