import '../../l10n/l10n.dart';
import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import '../../data/summary.dart';

typedef RestTimer = ({DateTime end, int total});

/// Живёт вне шторки: закрыл и открыл снова, отсчёт продолжается.
class RestTimerNotifier extends Notifier<RestTimer?> {
  @override
  RestTimer? build() => null;

  void start(int seconds) =>
      state = (end: DateTime.now().add(Duration(seconds: seconds)), total: seconds);

  void shift(int seconds) {
    final s = state;
    if (s == null) return;
    state = (end: s.end.add(Duration(seconds: seconds)), total: max(1, s.total + seconds));
  }

  void clear() => state = null;
}

final restTimerProvider = NotifierProvider<RestTimerNotifier, RestTimer?>(RestTimerNotifier.new);

Future<void> showRest(BuildContext context, WidgetRef ref) {
  final current = ref.read(restTimerProvider);
  if (current == null || current.end.isBefore(DateTime.now())) {
    ref.read(restTimerProvider.notifier).start(ref.read(restSecondsProvider).value ?? 120);
  }
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: context.colors.sheet,
    isScrollControlled: true,
    builder: (_) => const _RestSheet(),
  );
}

class _RestSheet extends ConsumerStatefulWidget {
  const _RestSheet();

  @override
  ConsumerState<_RestSheet> createState() => _RestSheetState();
}

class _RestSheetState extends ConsumerState<_RestSheet> {
  Timer? _timer;
  bool _buzzed = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      final t = ref.read(restTimerProvider);
      final over = t != null && !t.end.isAfter(DateTime.now());
      if (over && !_buzzed) HapticFeedback.vibrate();
      _buzzed = over;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = ref.watch(restTimerProvider);
    final leftMs = t == null ? 0 : max(0, t.end.difference(DateTime.now()).inMilliseconds);
    final left = (leftMs / 1000).ceil();
    final total = t?.total ?? 1;
    final notifier = ref.read(restTimerProvider.notifier);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(left == 0 ? context.l10n.restOver : context.l10n.rest, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: c.mute)),
            const SizedBox(height: 16),
            SizedBox.square(
              dimension: 212,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: (leftMs / (total * 1000)).clamp(0, 1).toDouble(),
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    color: c.accent,
                    backgroundColor: c.tile,
                  ),
                  Center(
                    child: Text(formatSeconds(left), style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: PillButton(label: '−15 ${context.l10n.unitSec}', accent: false, onPressed: () => notifier.shift(-15))),
                const SizedBox(width: 8),
                Expanded(
                  child: PillButton(
                    label: '+30 ${context.l10n.unitSec}',
                    accent: false,
                    onPressed: () => left == 0 ? notifier.start(30) : notifier.shift(30),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PillButton(
                    label: context.l10n.next,
                    onPressed: () {
                      notifier.clear();
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
