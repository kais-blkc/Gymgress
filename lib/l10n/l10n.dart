import 'package:material_ui/material_ui.dart';

import '../data/db/database.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension L10nLists on AppLocalizations {
  List<String> get weekdayShortNames => weekdaysShort.split(',');
  List<String> get weekdayFullNames => weekdaysFull.split(',');
}

/// Переводы названий встроенных упражнений: ключ → (английский, турецкий).
/// Русское название лежит в базе.
const exerciseTranslations = <String, (String, String)>{
  'lat_pulldown': ('Lat pulldown', 'Lat pulldown'),
  'seated_row': ('Seated cable row', 'Oturarak kablo row'),
  'lever_row': ('Lever row (Hammer)', 'Makine row (Hammer)'),
  'dumbbell_row': ('One-arm dumbbell row', 'Tek kol dambıl row'),
  'dumbbell_shrug': ('Dumbbell shrug', 'Dambıl shrug'),
  'dumbbell_pullover': ('Dumbbell pullover', 'Dambıl pullover'),
  'barbell_row': ('Bent-over barbell row', 'Eğilerek halter row'),
  'deadlift': ('Deadlift', 'Deadlift'),
  'pull_up': ('Pull-up', 'Barfiks'),
  'hyperextension': ('Back extension', 'Hiperekstansiyon'),
  'inverted_row': ('Inverted row', 'Ters barfiks'),
  'machine_chest_press': ('Seated chest press machine', 'Makinede göğüs press'),
  'butterfly': ('Pec deck', 'Pec deck'),
  'cable_crossover': ('Cable crossover', 'Cable crossover'),
  'dumbbell_bench_press': ('Dumbbell bench press', 'Dambıl bench press'),
  'incline_dumbbell_press': ('Incline dumbbell press', 'Eğimli dambıl press'),
  'dumbbell_fly': ('Dumbbell fly', 'Dambıl fly'),
  'bench_press': ('Barbell bench press', 'Bench press'),
  'incline_bench_press': ('Incline barbell press', 'Eğimli bench press'),
  'push_up': ('Push-up', 'Şınav'),
  'dip': ('Dips', 'Dips'),
  'leg_press': ('Leg press', 'Leg press'),
  'leg_extension': ('Leg extension', 'Leg extension'),
  'leg_curl': ('Lying leg curl', 'Yatarak leg curl'),
  'hack_squat': ('Hack squat', 'Hack squat'),
  'machine_hip_thrust': ('Hip thrust machine (glute bridge)', 'Makinede hip thrust'),
  'barbell_hip_thrust': ('Barbell hip thrust (glute bridge)', 'Halterle hip thrust'),
  'dumbbell_lunge': ('Dumbbell lunge', 'Dambıl lunge'),
  'romanian_deadlift': ('Dumbbell Romanian deadlift', 'Dambıl Romanian deadlift'),
  'goblet_squat': ('Goblet squat', 'Goblet squat'),
  'squat': ('Barbell squat', 'Halterle squat'),
  'bodyweight_squat': ('Bodyweight squat', 'Squat'),
  'bulgarian_split_squat': ('Bulgarian split squat', 'Bulgar split squat'),
  'calf_raise': ('Calf raise', 'Calf raise'),
  'triceps_pushdown': ('Triceps pushdown', 'Triceps pushdown'),
  'cable_curl': ('Cable curl', 'Kablo curl'),
  'machine_preacher_curl': ('Preacher curl machine', 'Makinede preacher curl'),
  'dumbbell_curl': ('Dumbbell curl', 'Dambıl curl'),
  'hammer_curl': ('Hammer curl', 'Hammer curl'),
  'french_press': ('Dumbbell overhead extension', 'Dambıl French press'),
  'barbell_curl': ('Barbell curl', 'Halter curl'),
  'bench_dip': ('Bench dip', 'Sehpada dips'),
  'close_push_up': ('Close-grip push-up', 'Dar tutuş şınav'),
  'machine_shoulder_press': ('Shoulder press machine', 'Makinede omuz press'),
  'reverse_pec_deck': ('Reverse pec deck', 'Ters pec deck'),
  'dumbbell_shoulder_press': ('Seated dumbbell press', 'Oturarak dambıl omuz press'),
  'lateral_raise': ('Lateral raise', 'Lateral raise'),
  'military_press': ('Overhead press', 'Military press'),
  'cable_front_raise': ('Cable front raise', 'Kablo front raise'),
  'dumbbell_front_raise': ('Dumbbell front raise', 'Dambıl front raise'),
  'rear_delt_raise': ('Bent-over rear delt raise', 'Eğilerek arka omuz açışı'),
  'upright_row': ('Barbell upright row', 'Halterle upright row'),
  'barbell_front_raise': ('Barbell front raise', 'Halterle front raise'),
  'cable_crunch': ('Cable crunch', 'Kablo crunch'),
  'crunch': ('Crunch', 'Mekik'),
  'hanging_leg_raise': ('Hanging leg raise', 'Asılarak bacak kaldırma'),
  'plank': ('Plank', 'Plank'),
};

extension LocalizedExercise on Exercise {
  /// Название для показа. У своих упражнений — как ввёл пользователь.
  String title(AppLocalizations l) {
    final names = exerciseTranslations[key];
    if (isCustom || names == null) return name;
    return switch (l.localeName) {
      'ru' => name,
      'tr' => names.$2,
      _ => names.$1,
    };
  }

  /// Подходит ли упражнение под поисковый запрос. Ищет сразу по всем языкам.
  bool matches(String query) {
    final names = isCustom ? null : exerciseTranslations[key];
    final q = _fold(query);
    return [name, ?names?.$1, ?names?.$2].any((n) => _fold(n).contains(q));
  }
}

// Турецкие I/ı и İ/i не сводятся обычным toLowerCase, а буквы с диакритикой
// часто набирают без неё.
String _fold(String s) {
  s = s.replaceAll('İ', 'i').toLowerCase();
  const from = 'ёıçşğöüâ', to = 'еicsgoua';
  for (var i = 0; i < from.length; i++) {
    s = s.replaceAll(from[i], to[i]);
  }
  return s;
}
