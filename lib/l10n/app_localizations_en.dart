// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get back => 'Back';

  @override
  String get done => 'Done';

  @override
  String get workout => 'Workout';

  @override
  String get rest => 'Rest';

  @override
  String get settings => 'Settings';

  @override
  String get progress => 'Progress';

  @override
  String get exportToAi => 'Export to AI';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get decimalSeparator => '.';

  @override
  String get unitKg => 'kg';

  @override
  String get unitReps => 'reps';

  @override
  String get unitSec => 's';

  @override
  String get unitTon => 't';

  @override
  String get weekdaysShort => 'Mon,Tue,Wed,Thu,Fri,Sat,Sun';

  @override
  String get weekdaysFull =>
      'Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday';

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n exercises',
      one: '$n exercise',
    );
    return '$_temp0';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sets',
      one: '$n set',
    );
    return '$_temp0';
  }

  @override
  String get groupBack => 'Back';

  @override
  String get groupChest => 'Chest';

  @override
  String get groupLegs => 'Legs';

  @override
  String get groupArms => 'Arms';

  @override
  String get groupShoulders => 'Shoulders';

  @override
  String get groupAbs => 'Abs';

  @override
  String get equipMachine => 'Machine';

  @override
  String get equipDumbbell => 'Dumbbells';

  @override
  String get equipBarbell => 'Barbell';

  @override
  String get equipBodyweight => 'Bodyweight';

  @override
  String get trackWeightReps => 'Weight × reps';

  @override
  String get trackReps => 'Reps';

  @override
  String get trackTime => 'Time';

  @override
  String howTo(String name) {
    return 'How to do: $name';
  }

  @override
  String get close => 'Close';

  @override
  String get thisWeek => 'This week';

  @override
  String get lastWeek => 'Last week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get week => 'Week';

  @override
  String get editWeekPlan => 'Edit week plan';

  @override
  String get previousWeekTooltip => 'Previous week';

  @override
  String get nextWeekTooltip => 'Next week';

  @override
  String get backToThisWeek => 'Back to this week';

  @override
  String get startWorkout => 'Start workout';

  @override
  String get continueWorkout => 'Continue workout';

  @override
  String dbOpenError(String error) {
    return 'Couldn\'t open the database: $error';
  }

  @override
  String get onlyThisWeekLabel => 'this week only';

  @override
  String get onlyNextWeekLabel => 'next week only';

  @override
  String get emptyTitle => 'Set up your plan';

  @override
  String get emptyText =>
      'Pick your training days and the exercises for each. The plan then repeats every week.';

  @override
  String get createPlan => 'Create plan';

  @override
  String get logWithoutPlan => 'Log without a plan';

  @override
  String get today => 'Today';

  @override
  String get missed => 'Missed';

  @override
  String get workoutLogged => 'Workout logged';

  @override
  String get workoutStarted => 'Workout started';

  @override
  String get weekPlan => 'Week plan';

  @override
  String planLoadError(String error) {
    return 'Couldn\'t load the plan: $error';
  }

  @override
  String get changedThisDateOnly => 'changed for this date only';

  @override
  String dayLoadError(String error) {
    return 'Couldn\'t load the day: $error';
  }

  @override
  String hintOnlyDate(String date) {
    return 'Changes apply to $date only. Other weeks stay as they are.';
  }

  @override
  String hintDateOverridden(String date) {
    return '$date has its own changes, so edits here won\'t affect it.';
  }

  @override
  String get everyWeek => 'Every week';

  @override
  String get onlyNext => 'Next week only';

  @override
  String get onlyThis => 'This week only';

  @override
  String get resetDay => 'Reset to usual';

  @override
  String get restDay => 'Rest day';

  @override
  String get turnOffToPlan => 'Turn the switch off\nto plan a workout';

  @override
  String get workoutName => 'Workout name';

  @override
  String get workoutNameHint => 'For example, back + biceps';

  @override
  String get noExercisesYet => 'No exercises yet';

  @override
  String get drag => 'Drag';

  @override
  String get setTargets => 'Set sets and reps';

  @override
  String get removeExercise => 'Remove exercise';

  @override
  String get fieldSets => 'Sets';

  @override
  String get fieldRepsFrom => 'Reps from';

  @override
  String get fieldRepsTo => 'to';

  @override
  String get save => 'Save';

  @override
  String get customExercise => 'Custom exercise';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldNameHint => 'For example, T-bar row';

  @override
  String get muscleGroup => 'Muscle group';

  @override
  String get equipment => 'Equipment';

  @override
  String get whatToLog => 'What to log';

  @override
  String get saveExercise => 'Save exercise';

  @override
  String exercisesLoadError(String error) {
    return 'Couldn\'t load exercises: $error';
  }

  @override
  String get searchHint => 'Search: press, row, lunge…';

  @override
  String get all => 'All';

  @override
  String get createCustomExercise => 'Create your own exercise';

  @override
  String get pickExercises => 'Pick exercises';

  @override
  String addCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Add $n exercises',
      one: 'Add $n exercise',
    );
    return '$_temp0';
  }

  @override
  String get setDeleted => 'Set deleted';

  @override
  String get undo => 'Undo';

  @override
  String get whichWorkout => 'Which workout are we doing?';

  @override
  String get noTrainingDays => 'No training days in the plan yet';

  @override
  String get futureDay =>
      'This day hasn\'t come yet. You can log sets on the day itself.';

  @override
  String get doAnotherWorkout => 'Do a different workout';

  @override
  String get finishWorkout => 'Finish workout';

  @override
  String get workoutSummary => 'Workout summary';

  @override
  String get firstTime => 'first time';

  @override
  String lastTime(String sets) {
    return 'last time $sets';
  }

  @override
  String addSetTo(String name) {
    return 'Add set: $name';
  }

  @override
  String lessOf(String what) {
    return 'Less: $what';
  }

  @override
  String moreOf(String what) {
    return 'More: $what';
  }

  @override
  String get whatWeight => 'weight';

  @override
  String get whatReps => 'reps';

  @override
  String get whatTime => 'time';

  @override
  String get weight => 'Weight';

  @override
  String get reps => 'Reps';

  @override
  String get time => 'Time';

  @override
  String get deleteSet => 'Delete set';

  @override
  String get removeWeight => 'Remove weight';

  @override
  String get addWeight => 'Add weight';

  @override
  String get extraWeight => 'Added weight';

  @override
  String get firstTimeNote => 'First time, nothing to compare with yet';

  @override
  String get stopwatch => 'Stopwatch';

  @override
  String get logSet => 'Log set';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get restOver => 'Rest is over';

  @override
  String get next => 'Continue';

  @override
  String get workoutFinished => 'Workout finished';

  @override
  String summaryLoadError(String error) {
    return 'Couldn\'t load the summary: $error';
  }

  @override
  String get statTonnage => 'Volume';

  @override
  String get statSets => 'Sets';

  @override
  String get statImprovements => 'Improvements';

  @override
  String get betterThanLast => 'Better than last time';

  @override
  String get allExercises => 'All exercises';

  @override
  String minutesShort(int m) {
    return '$m min';
  }

  @override
  String hoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get exercise => 'Exercise';

  @override
  String loadError(String error) {
    return 'Couldn\'t load: $error';
  }

  @override
  String get noRecordsYet => 'No records yet';

  @override
  String get bestSet => 'Best set';

  @override
  String get in3Months => 'Last 3 months';

  @override
  String get workingWeight => 'Working weight';

  @override
  String get repsInBest => 'Reps in best set';

  @override
  String get timeOfBest => 'Best set time';

  @override
  String get noRecords3Months => 'No records in the last 3 months';

  @override
  String get chartAfterSecond =>
      'The chart appears after your second workout with this exercise';

  @override
  String get history => 'History';

  @override
  String get month => 'Month';

  @override
  String get months3 => '3 months';

  @override
  String get year => 'Year';

  @override
  String progressLoadError(String error) {
    return 'Couldn\'t load progress: $error';
  }

  @override
  String get progressEmpty =>
      'Log your first workout\nand your progress will show up here';

  @override
  String kpiWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'workouts',
      one: 'workout',
    );
    return '$_temp0';
  }

  @override
  String get kpiTonnage => 'volume';

  @override
  String kpiRecords(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'records',
      one: 'record',
    );
    return '$_temp0';
  }

  @override
  String get tonnageByMonths => 'Volume by month';

  @override
  String get tonnageByWeeks => 'Volume by week';

  @override
  String vsPrevious(String change) {
    return '$change% vs previous period';
  }

  @override
  String tonnageSemantics(String values) {
    return 'Volume: $values';
  }

  @override
  String get personalRecords => 'Personal records';

  @override
  String get noRecordsInPeriod => 'No records for this period';

  @override
  String get theme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get tips => 'Tips';

  @override
  String get tipsOn => 'On';

  @override
  String get tipsOff => 'Off';

  @override
  String get tipsNote =>
      'They tell you when to add weight and when to go lighter. For example: “Time to add weight: try 52.5 kg”';

  @override
  String get tipsNext => 'Next time';

  @override
  String get tipsHint => 'You can turn tips off in settings';

  @override
  String get tipsDisable => 'Turn tips off';

  @override
  String get tipsAbout =>
      'This tip is worked out from your log, right on your phone. It is a hint, not a replacement for a coach. If something hurts, don\'t add weight.';

  @override
  String tipComeback(String from, String to) {
    return 'You had a break. Start lighter: $to instead of $from';
  }

  @override
  String get tipComebackEasy => 'You had a break. Start lighter than last time';

  @override
  String tipDrop(String from, String to) {
    return 'Weaker than before twice in a row. Try $to instead of $from';
  }

  @override
  String get tipDropEasy => 'Weaker than before twice in a row. Go lighter';

  @override
  String tipAddWeight(String to) {
    return 'Time to add weight: try $to';
  }

  @override
  String tipAddExtra(String to) {
    return 'Time to add weight: try an extra $to';
  }

  @override
  String tipMoreReps(int reps) {
    return 'Goal reached 2 times in a row. Try $reps reps per set';
  }

  @override
  String tipPlateau(String set) {
    return 'No growth 3 times in a row. Try $set';
  }

  @override
  String tipFillSets(int reps) {
    return 'No growth 3 times in a row. Bring every set up to $reps reps';
  }

  @override
  String get tipSetGoal =>
      'Set a rep goal in your plan, for example 3 × 8–12. Then I can tell you when to add weight';

  @override
  String get weightStep => 'Weight step, kg';

  @override
  String get restBetweenSets => 'Rest between sets';

  @override
  String get attribution =>
      'Exercise illustrations: Everkinetic and wger.de, CC BY-SA 4.0 and 3.0 (creativecommons.org/licenses/by-sa), modified. Some illustrations are AI-generated.';

  @override
  String get accentColor => 'Accent color';

  @override
  String get bgDark => 'Background in dark theme';

  @override
  String get bgLight => 'Background in light theme';

  @override
  String get customColor => 'Custom color';

  @override
  String get hue => 'Hue';

  @override
  String get saturation => 'Saturation';

  @override
  String get lightness => 'Lightness';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorRed => 'Red';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorGraphite => 'Graphite';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorNight => 'Night';

  @override
  String get colorPine => 'Pine';

  @override
  String get colorPlum => 'Plum';

  @override
  String get colorWhite => 'White';

  @override
  String get colorWarm => 'Warm';

  @override
  String get colorCool => 'Cool';

  @override
  String get colorMint => 'Mint';

  @override
  String get colorLavender => 'Lavender';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get restoreTitle => 'Restore from backup?';

  @override
  String get restoreText =>
      'All workouts, the plan and settings in the app will be replaced with data from the file. This can\'t be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get replace => 'Replace';

  @override
  String get dataRestored => 'Data restored';

  @override
  String get saveBackup => 'Save a backup';

  @override
  String get saveBackupText => 'Plan, workouts and settings in one file';

  @override
  String get saveBackupError => 'Couldn\'t save the backup';

  @override
  String get restoreBackup => 'Restore from backup';

  @override
  String get restoreBackupText => 'Replaces the data in the app';

  @override
  String get readFileError => 'Couldn\'t read the file';

  @override
  String get backupNotBackup => 'This isn\'t a Gymgress backup file';

  @override
  String get backupNewer =>
      'This backup was made in a newer version. Update the app';

  @override
  String get backupCorrupted =>
      'The backup file is damaged. Nothing was changed';

  @override
  String get copied => 'Copied';

  @override
  String get copyError => 'Couldn\'t copy';

  @override
  String get shareError => 'Couldn\'t open sharing. Try copying instead';

  @override
  String get rangeLast => 'Last workout';

  @override
  String get rangeThis => 'This workout';

  @override
  String get exportSubtitle => 'Text for ChatGPT, Claude or your coach';

  @override
  String get optSets => 'Sets and weights';

  @override
  String get optCompare => 'Comparison with before';

  @override
  String get optAsk => 'Prompt for the AI';

  @override
  String get preview => 'Preview';

  @override
  String exportBuildError(String error) {
    return 'Couldn\'t build the text: $error';
  }

  @override
  String get exportEmpty => 'No sets logged for this period';

  @override
  String get copy => 'Copy';

  @override
  String get share => 'Share';

  @override
  String get exMyWorkouts => '## My workouts';

  @override
  String exPeriod(String from, String to, int count) {
    return 'Period: $from–$to, workouts: $count';
  }

  @override
  String get exCompare => '## Best sets compared';

  @override
  String exOnce(String name, String value) {
    return '- $name: done once, $value';
  }

  @override
  String exWasNow(
    String name,
    String before,
    String beforeDate,
    String now,
    String nowDate,
  ) {
    return '- $name: was $before ($beforeDate), now $now ($nowDate)';
  }

  @override
  String get exMyPlan => '## My weekly plan';

  @override
  String exPrompt(String step) {
    return 'You are an experienced strength coach. Below are entries from my training log. Review them and help me plan my next workouts.\n\nHow to read the log:\n- 50×12 means 50 kg for 12 reps; sets are listed in the order I did them\n- a plain number (15) means reps without weight, 1:30 means the duration of a set\n- for dumbbells the weight is usually that of one dumbbell\n- for bodyweight exercises (pull-ups, push-ups) only the added weight is logged: 10×8 means 10 kg on top of body weight\n\nAnswer point by point, briefly and with numbers from the log:\n1. What is improving.\n2. Where I have stalled or slipped, and the likely reasons.\n3. What to do next workout: weight, sets and reps for each exercise. Change weight in steps of $step kg.\n4. The one change that would make the biggest difference.\n\nRules:\n- Rely only on the log. If there is too little data for a conclusion, say so.\n- Account for reps dropping from set to set: that is a sign of fatigue, not necessarily regression.\n- You don\'t know my age, body weight, sleep, diet or injuries. If your advice depends on them, ask me up to three questions at the end.\n';
  }

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get chooseTheme => 'Choose a theme';

  @override
  String get changeLater => 'You can change this later in settings';

  @override
  String get getStarted => 'Get started';

  @override
  String get tipsTitle => 'How it works';

  @override
  String get tipsSubtitle => 'Just three steps';

  @override
  String get tipPlanTitle => 'Make a plan';

  @override
  String get tipPlanText =>
      'Tap the pencil at the top. For example: Monday is chest, Wednesday is legs';

  @override
  String get tipSetTitle => 'Log at the gym';

  @override
  String get tipSetText => 'Open the day. Finished a set? Tap the plus';

  @override
  String get tipProgressTitle => 'Watch yourself grow';

  @override
  String get tipProgressText =>
      'The “Progress” button at the bottom. For example: it was 40 kg, now it’s 50 kg';

  @override
  String get tipSettingsTitle => 'Make it yours';

  @override
  String get tipSettingsText =>
      'Tap the gear at the top. There you can change the theme, colors, language, weight step and rest time, and save a backup of your workouts';

  @override
  String get appIcon => 'App icon';

  @override
  String get appIconHint =>
      'The icon on your home screen changes in a few seconds. On some phones the app may close once, that’s normal';

  @override
  String get iconDumbbell => 'Dumbbell';

  @override
  String get iconKettlebell => 'Kettlebell';

  @override
  String get iconShaker => 'Shaker';

  @override
  String get iconProgress => 'Progress';

  @override
  String get iconChecklist => 'Checklist';

  @override
  String get iconAthlete => 'Athlete';
}
