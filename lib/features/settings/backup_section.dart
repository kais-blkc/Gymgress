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
    String? message;
    try {
      message = await action();
    } on BackupException catch (e) {
      message = e.message;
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
    return saved == null ? null : 'Копия сохранена';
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
        title: const Text('Восстановить из копии?'),
        content: const Text(
          'Все тренировки, план и настройки в приложении заменятся данными из файла. Отменить это будет нельзя.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            style: TextButton.styleFrom(foregroundColor: dialog.colors.danger),
            child: const Text('Заменить'),
          ),
        ],
      ),
    );
    if (ok != true) return null;
    await restoreBackup(db, bytes);
    return 'Данные восстановлены';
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
          row(Icons.save_alt, 'Сохранить копию', 'План, тренировки и настройки в один файл',
              () => _run(_save, 'Не удалось сохранить копию')),
          row(Icons.settings_backup_restore, 'Восстановить из копии', 'Заменит данные в приложении',
              () => _run(_restore, 'Не удалось прочитать файл')),
        ],
      ),
    );
  }
}
