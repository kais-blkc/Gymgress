import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/providers.dart';
import '../../l10n/l10n.dart';

/// Строка совета. По нажатию объясняет, откуда он, и даёт выключить советы.
class TipLine extends ConsumerWidget {
  const TipLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return InkWell(
      onTap: () => _about(context, ref),
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            Icon(Icons.lightbulb_outline, size: 18, color: c.accentText),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: TextStyle(fontSize: 14, height: 1.3, color: c.accentText))),
          ],
        ),
      ),
    );
  }

  Future<void> _about(BuildContext context, WidgetRef ref) async {
    final db = ref.read(databaseProvider);
    final off = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.sheet,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Text(sheet.l10n.tipsAbout, style: TextStyle(fontSize: 15, height: 1.4, color: sheet.colors.mute)),
              const SizedBox(height: 20),
              PillButton(label: sheet.l10n.done, onPressed: () => Navigator.of(sheet).pop()),
              const SizedBox(height: 8),
              PillButton(
                label: sheet.l10n.tipsDisable,
                accent: false,
                onPressed: () => Navigator.of(sheet).pop(true),
              ),
              const SizedBox(height: 10),
              Text(
                sheet.l10n.tipsHint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: sheet.colors.mute),
              ),
            ],
          ),
        ),
      ),
    );
    if (off == true) await db.setSetting(tipsSettingKey, '0');
  }
}
