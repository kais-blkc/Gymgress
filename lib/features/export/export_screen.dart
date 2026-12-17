import '../../l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/export.dart';
import '../../data/providers.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key, this.day});

  /// Дата yyyy-MM-dd, если экспорт открыт из итога конкретной тренировки.
  final String? day;

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  var _range = ExportRange.last;
  var _sets = true, _compare = true, _ask = true;

  void _say(String message) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(28, 0, 28, 84),
      duration: const Duration(seconds: 2),
    ));

  Future<void> _copy(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) _say(context.l10n.copied);
    } on PlatformException {
      if (mounted) _say(context.l10n.copyError);
    }
  }

  Future<void> _share(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } on PlatformException {
      if (mounted) _say(context.l10n.shareError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final log = ref.watch(logProvider);
    final plan = ref.watch(planProvider);
    final step = ref.watch(weightStepProvider);
    final error = log.error ?? plan.error ?? step.error;
    final ready = log.hasValue && plan.hasValue && step.hasValue;
    final text = ready
        ? buildExport(
            log: log.requireValue,
            plan: plan.requireValue,
            range: _range,
            options: (sets: _sets, compare: _compare, ask: _ask),
            until: widget.day == null ? DateTime.now() : DateTime.parse(widget.day!),
            weightStep: step.requireValue,
            l: context.l10n,
          )
        : null;

    final ranges = {
      ExportRange.last: widget.day == null ? context.l10n.rangeLast : context.l10n.rangeThis,
      ExportRange.week: context.l10n.week,
      ExportRange.month: context.l10n.month,
    };
    Widget option(String label, bool value, void Function(bool) set) => SwitchListTile(
      title: Text(label, style: const TextStyle(fontSize: 15)),
      value: value,
      onChanged: (v) => setState(() => set(v)),
    );

    return PageScaffold(
      title: context.l10n.exportToAi,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.exportSubtitle, style: TextStyle(fontSize: 15, color: c.mute)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            children: [
              for (final r in ExportRange.values)
                SelectChip(label: ranges[r]!, selected: r == _range, onTap: () => setState(() => _range = r)),
            ],
          ),
          const SizedBox(height: 10),
          Material(
            color: c.tile,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                option(context.l10n.optSets, _sets, (v) => _sets = v),
                option(context.l10n.optCompare, _compare, (v) => _compare = v),
                option(context.l10n.optAsk, _ask, (v) => _ask = v),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(context.l10n.preview, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.mute)),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: c.line, width: 1.5),
                borderRadius: BorderRadius.circular(18),
              ),
              child: SingleChildScrollView(
                key: ValueKey(_range),
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    error != null
                        ? context.l10n.exportBuildError('$error')
                        : !ready
                            ? ''
                            : text ?? context.l10n.exportEmpty,
                    style: TextStyle(
                      fontFamily: text == null ? 'Onest' : 'monospace',
                      fontSize: 12.5,
                      height: 1.5,
                      color: text == null ? c.mute : c.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: PillButton(
                    label: context.l10n.copy,
                    icon: Icons.copy_outlined,
                    accent: false,
                    onPressed: text == null ? null : () => _copy(text),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PillButton(
                    label: context.l10n.share,
                    icon: Icons.ios_share,
                    onPressed: text == null ? null : () => _share(text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
