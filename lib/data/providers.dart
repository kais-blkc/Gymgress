import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'db/database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final programDaysProvider = StreamProvider<List<ProgramDay>>(
  (ref) => ref.watch(databaseProvider).watchProgramDays(),
);

const themeSettingKey = 'theme';

final themeModeProvider = StreamProvider<ThemeMode>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(themeSettingKey)
      .map((v) => ThemeMode.values.asNameMap()[v] ?? ThemeMode.system),
);
