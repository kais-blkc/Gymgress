import '../../l10n/l10n.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/motion.dart';
import '../../data/backup.dart';
import '../../data/providers.dart';
import '../../data/workout_repository.dart';

class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key});

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  bool _busy = false;

  Future<void> _run(Future<String?> Function() action, String failure) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    String? message;
    try {
      message = await action();
    } on BackupException catch (e) {
      message = switch (e.error) {
        BackupError.notBackup => l.backupNotBackup,
        BackupError.newerVersion => l.backupNewer,
        BackupError.corrupted => l.backupCorrupted,
      };
    } catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
      message = failure;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (message == null || !messenger.mounted) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ));
  }

  Future<String?> _save() async {
    final bytes = await createBackup(ref.read(databaseProvider));
    final saved = await FilePicker.saveFile(
      fileName: 'gymgress-${dayKey(DateTime.now())}.json',
      mimeType: 'application/json',
      bytes: bytes,
    );
    return saved == null || !mounted ? null : context.l10n.backupSaved;
  }

  Future<String?> _restore() async {
    final db = ref.read(databaseProvider);
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (!mounted) return null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(dialog.l10n.restoreTitle),
        content: Text(
          dialog.l10n.restoreText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(dialog.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            style: TextButton.styleFrom(foregroundColor: dialog.colors.danger),
            child: Text(dialog.l10n.replace),
          ),
        ],
      ),
    );
    if (ok != true) return null;
    await restoreBackup(db, bytes);
    return mounted ? context.l10n.dataRestored : null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget row(IconData icon, String title, String subtitle, VoidCallback onTap) => Pressable(scale: 0.98, child: InkWell(
      onTap: _busy ? null : onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
        child: Row(
          children: [
            Icon(icon, color: c.accentText),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16)),
                  Text(subtitle, style: TextStyle(fontSize: 13, color: c.mute)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: c.mute),
          ],
        ),
      ),
    ));
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      child: Column(
        children: [
          row(Icons.save_alt, context.l10n.saveBackup, context.l10n.saveBackupText,
              () => _run(_save, context.l10n.saveBackupError)),
          row(Icons.settings_backup_restore, context.l10n.restoreBackup, context.l10n.restoreBackupText,
              () => _run(_restore, context.l10n.readFileError)),
        ],
      ),
    );
  }
}
