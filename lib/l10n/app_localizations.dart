import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('tr'),
  ];

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @workout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get workout;

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @exportToAi.
  ///
  /// In en, this message translates to:
  /// **'Export to AI'**
  String get exportToAi;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get addExercise;

  /// No description provided for @decimalSeparator.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get decimalSeparator;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitReps.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get unitReps;

  /// No description provided for @unitSec.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get unitSec;

  /// No description provided for @unitTon.
  ///
  /// In en, this message translates to:
  /// **'t'**
  String get unitTon;

  /// No description provided for @weekdaysShort.
  ///
  /// In en, this message translates to:
  /// **'Mon,Tue,Wed,Thu,Fri,Sat,Sun'**
  String get weekdaysShort;

  /// No description provided for @weekdaysFull.
  ///
  /// In en, this message translates to:
  /// **'Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday'**
  String get weekdaysFull;

  /// No description provided for @exercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} exercise} other{{n} exercises}}'**
  String exercisesCount(int n);

  /// No description provided for @setsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} set} other{{n} sets}}'**
  String setsCount(int n);

  /// No description provided for @groupBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get groupBack;

  /// No description provided for @groupChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get groupChest;

  /// No description provided for @groupLegs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get groupLegs;

  /// No description provided for @groupArms.
  ///
  /// In en, this message translates to:
  /// **'Arms'**
  String get groupArms;

  /// No description provided for @groupShoulders.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get groupShoulders;

  /// No description provided for @groupAbs.
  ///
  /// In en, this message translates to:
  /// **'Abs'**
  String get groupAbs;

  /// No description provided for @equipMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get equipMachine;

  /// No description provided for @equipDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbells'**
  String get equipDumbbell;

  /// No description provided for @equipBarbell.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get equipBarbell;

  /// No description provided for @equipBodyweight.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight'**
  String get equipBodyweight;

  /// No description provided for @trackWeightReps.
  ///
  /// In en, this message translates to:
  /// **'Weight × reps'**
  String get trackWeightReps;

  /// No description provided for @trackReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get trackReps;

  /// No description provided for @trackTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get trackTime;

  /// No description provided for @howTo.
  ///
  /// In en, this message translates to:
  /// **'How to do: {name}'**
  String howTo(String name);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get lastWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @editWeekPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit week plan'**
  String get editWeekPlan;

  /// No description provided for @previousWeekTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeekTooltip;

  /// No description provided for @nextWeekTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeekTooltip;

  /// No description provided for @backToThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Back to this week'**
  String get backToThisWeek;

  /// No description provided for @startWorkout.
  ///
  /// In en, this message translates to:
  /// **'Start workout'**
  String get startWorkout;

  /// No description provided for @continueWorkout.
  ///
  /// In en, this message translates to:
  /// **'Continue workout'**
  String get continueWorkout;

  /// No description provided for @dbOpenError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the database: {error}'**
  String dbOpenError(String error);

  /// No description provided for @onlyThisWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'this week only'**
  String get onlyThisWeekLabel;

  /// No description provided for @onlyNextWeekLabel.
  ///
  /// In en, this message translates to:
  /// **'next week only'**
  String get onlyNextWeekLabel;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your plan'**
  String get emptyTitle;

  /// No description provided for @emptyText.
  ///
  /// In en, this message translates to:
  /// **'Pick your training days and the exercises for each. The plan then repeats every week.'**
  String get emptyText;

  /// No description provided for @createPlan.
  ///
  /// In en, this message translates to:
  /// **'Create plan'**
  String get createPlan;

  /// No description provided for @logWithoutPlan.
  ///
  /// In en, this message translates to:
  /// **'Log without a plan'**
  String get logWithoutPlan;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get missed;

  /// No description provided for @workoutLogged.
  ///
  /// In en, this message translates to:
  /// **'Workout logged'**
  String get workoutLogged;

  /// No description provided for @workoutStarted.
  ///
  /// In en, this message translates to:
  /// **'Workout started'**
  String get workoutStarted;

  /// No description provided for @weekPlan.
  ///
  /// In en, this message translates to:
  /// **'Week plan'**
  String get weekPlan;

  /// No description provided for @planLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the plan: {error}'**
  String planLoadError(String error);

  /// No description provided for @changedThisDateOnly.
  ///
  /// In en, this message translates to:
  /// **'changed for this date only'**
  String get changedThisDateOnly;

  /// No description provided for @dayLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the day: {error}'**
  String dayLoadError(String error);

  /// No description provided for @hintOnlyDate.
  ///
  /// In en, this message translates to:
  /// **'Changes apply to {date} only. Other weeks stay as they are.'**
  String hintOnlyDate(String date);

  /// No description provided for @hintDateOverridden.
  ///
  /// In en, this message translates to:
  /// **'{date} has its own changes, so edits here won\'t affect it.'**
  String hintDateOverridden(String date);

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @onlyNext.
  ///
  /// In en, this message translates to:
  /// **'Next week only'**
  String get onlyNext;

  /// No description provided for @onlyThis.
  ///
  /// In en, this message translates to:
  /// **'This week only'**
  String get onlyThis;

  /// No description provided for @resetDay.
  ///
  /// In en, this message translates to:
  /// **'Reset to usual'**
  String get resetDay;

  /// No description provided for @restDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get restDay;

  /// No description provided for @turnOffToPlan.
  ///
  /// In en, this message translates to:
  /// **'Turn the switch off\nto plan a workout'**
  String get turnOffToPlan;

  /// No description provided for @workoutName.
  ///
  /// In en, this message translates to:
  /// **'Workout name'**
  String get workoutName;

  /// No description provided for @workoutNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, back + biceps'**
  String get workoutNameHint;

  /// No description provided for @noExercisesYet.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet'**
  String get noExercisesYet;

  /// No description provided for @drag.
  ///
  /// In en, this message translates to:
  /// **'Drag'**
  String get drag;

  /// No description provided for @setTargets.
  ///
  /// In en, this message translates to:
  /// **'Set sets and reps'**
  String get setTargets;

  /// No description provided for @removeExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove exercise'**
  String get removeExercise;

  /// No description provided for @fieldSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get fieldSets;

  /// No description provided for @fieldRepsFrom.
  ///
  /// In en, this message translates to:
  /// **'Reps from'**
  String get fieldRepsFrom;

  /// No description provided for @fieldRepsTo.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get fieldRepsTo;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @customExercise.
  ///
  /// In en, this message translates to:
  /// **'Custom exercise'**
  String get customExercise;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, T-bar row'**
  String get fieldNameHint;

  /// No description provided for @muscleGroup.
  ///
  /// In en, this message translates to:
  /// **'Muscle group'**
  String get muscleGroup;

  /// No description provided for @equipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// No description provided for @whatToLog.
  ///
  /// In en, this message translates to:
  /// **'What to log'**
  String get whatToLog;

  /// No description provided for @saveExercise.
  ///
  /// In en, this message translates to:
  /// **'Save exercise'**
  String get saveExercise;

  /// No description provided for @exercisesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load exercises: {error}'**
  String exercisesLoadError(String error);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search: press, row, lunge…'**
  String get searchHint;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @createCustomExercise.
  ///
  /// In en, this message translates to:
  /// **'Create your own exercise'**
  String get createCustomExercise;

  /// No description provided for @pickExercises.
  ///
  /// In en, this message translates to:
  /// **'Pick exercises'**
  String get pickExercises;

  /// No description provided for @addCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Add {n} exercise} other{Add {n} exercises}}'**
  String addCount(int n);

  /// No description provided for @setDeleted.
  ///
  /// In en, this message translates to:
  /// **'Set deleted'**
  String get setDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @whichWorkout.
  ///
  /// In en, this message translates to:
  /// **'Which workout are we doing?'**
  String get whichWorkout;

  /// No description provided for @noTrainingDays.
  ///
  /// In en, this message translates to:
  /// **'No training days in the plan yet'**
  String get noTrainingDays;

  /// No description provided for @futureDay.
  ///
  /// In en, this message translates to:
  /// **'This day hasn\'t come yet. You can log sets on the day itself.'**
  String get futureDay;

  /// No description provided for @doAnotherWorkout.
  ///
  /// In en, this message translates to:
  /// **'Do a different workout'**
  String get doAnotherWorkout;

  /// No description provided for @finishWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish workout'**
  String get finishWorkout;

  /// No description provided for @workoutSummary.
  ///
  /// In en, this message translates to:
  /// **'Workout summary'**
  String get workoutSummary;

  /// No description provided for @firstTime.
  ///
  /// In en, this message translates to:
  /// **'first time'**
  String get firstTime;

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'last time {sets}'**
  String lastTime(String sets);

  /// No description provided for @addSetTo.
  ///
  /// In en, this message translates to:
  /// **'Add set: {name}'**
  String addSetTo(String name);

  /// No description provided for @lessOf.
  ///
  /// In en, this message translates to:
  /// **'Less: {what}'**
  String lessOf(String what);

  /// No description provided for @moreOf.
  ///
  /// In en, this message translates to:
  /// **'More: {what}'**
  String moreOf(String what);

  /// No description provided for @whatWeight.
  ///
  /// In en, this message translates to:
  /// **'weight'**
  String get whatWeight;

  /// No description provided for @whatReps.
  ///
  /// In en, this message translates to:
  /// **'reps'**
  String get whatReps;

  /// No description provided for @whatTime.
  ///
  /// In en, this message translates to:
  /// **'time'**
  String get whatTime;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @deleteSet.
  ///
  /// In en, this message translates to:
  /// **'Delete set'**
  String get deleteSet;

  /// No description provided for @removeWeight.
  ///
  /// In en, this message translates to:
  /// **'Remove weight'**
  String get removeWeight;

  /// No description provided for @addWeight.
  ///
  /// In en, this message translates to:
  /// **'Add weight'**
  String get addWeight;

  /// No description provided for @extraWeight.
  ///
  /// In en, this message translates to:
  /// **'Added weight'**
  String get extraWeight;

  /// No description provided for @firstTimeNote.
  ///
  /// In en, this message translates to:
  /// **'First time, nothing to compare with yet'**
  String get firstTimeNote;

  /// No description provided for @stopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get stopwatch;

  /// No description provided for @logSet.
  ///
  /// In en, this message translates to:
  /// **'Log set'**
  String get logSet;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @restOver.
  ///
  /// In en, this message translates to:
  /// **'Rest is over'**
  String get restOver;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get next;

  /// No description provided for @workoutFinished.
  ///
  /// In en, this message translates to:
  /// **'Workout finished'**
  String get workoutFinished;

  /// No description provided for @summaryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the summary: {error}'**
  String summaryLoadError(String error);

  /// No description provided for @statTonnage.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get statTonnage;

  /// No description provided for @statSets.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get statSets;

  /// No description provided for @statImprovements.
  ///
  /// In en, this message translates to:
  /// **'Improvements'**
  String get statImprovements;

  /// No description provided for @betterThanLast.
  ///
  /// In en, this message translates to:
  /// **'Better than last time'**
  String get betterThanLast;

  /// No description provided for @allExercises.
  ///
  /// In en, this message translates to:
  /// **'All exercises'**
  String get allExercises;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String minutesShort(int m);

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String hoursMinutes(int h, int m);

  /// No description provided for @exercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exercise;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load: {error}'**
  String loadError(String error);

  /// No description provided for @noRecordsYet.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get noRecordsYet;

  /// No description provided for @bestSet.
  ///
  /// In en, this message translates to:
  /// **'Best set'**
  String get bestSet;

  /// No description provided for @in3Months.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get in3Months;

  /// No description provided for @workingWeight.
  ///
  /// In en, this message translates to:
  /// **'Working weight'**
  String get workingWeight;

  /// No description provided for @repsInBest.
  ///
  /// In en, this message translates to:
  /// **'Reps in best set'**
  String get repsInBest;

  /// No description provided for @timeOfBest.
  ///
  /// In en, this message translates to:
  /// **'Best set time'**
  String get timeOfBest;

  /// No description provided for @noRecords3Months.
  ///
  /// In en, this message translates to:
  /// **'No records in the last 3 months'**
  String get noRecords3Months;

  /// No description provided for @chartAfterSecond.
  ///
  /// In en, this message translates to:
  /// **'The chart appears after your second workout with this exercise'**
  String get chartAfterSecond;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @months3.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get months3;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @progressLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load progress: {error}'**
  String progressLoadError(String error);

  /// No description provided for @progressEmpty.
  ///
  /// In en, this message translates to:
  /// **'Log your first workout\nand your progress will show up here'**
  String get progressEmpty;

  /// No description provided for @kpiWorkouts.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{workout} other{workouts}}'**
  String kpiWorkouts(int n);

  /// No description provided for @kpiTonnage.
  ///
  /// In en, this message translates to:
  /// **'volume'**
  String get kpiTonnage;

  /// No description provided for @kpiRecords.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{record} other{records}}'**
  String kpiRecords(int n);

  /// No description provided for @tonnageByMonths.
  ///
  /// In en, this message translates to:
  /// **'Volume by month'**
  String get tonnageByMonths;

  /// No description provided for @tonnageByWeeks.
  ///
  /// In en, this message translates to:
  /// **'Volume by week'**
  String get tonnageByWeeks;

  /// No description provided for @vsPrevious.
  ///
  /// In en, this message translates to:
  /// **'{change}% vs previous period'**
  String vsPrevious(String change);

  /// No description provided for @tonnageSemantics.
  ///
  /// In en, this message translates to:
  /// **'Volume: {values}'**
  String tonnageSemantics(String values);

  /// No description provided for @personalRecords.
  ///
  /// In en, this message translates to:
  /// **'Personal records'**
  String get personalRecords;

  /// No description provided for @noRecordsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No records for this period'**
  String get noRecordsInPeriod;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get tips;

  /// No description provided for @tipsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get tipsOn;

  /// No description provided for @tipsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get tipsOff;

  /// No description provided for @tipsNote.
  ///
  /// In en, this message translates to:
  /// **'They tell you when to add weight and when to go lighter. For example: “Time to add weight: try 52.5 kg”'**
  String get tipsNote;

  /// No description provided for @tipsNext.
  ///
  /// In en, this message translates to:
  /// **'Next time'**
  String get tipsNext;

  /// No description provided for @tipsHint.
  ///
  /// In en, this message translates to:
  /// **'You can turn tips off in settings'**
  String get tipsHint;

  /// No description provided for @tipsDisable.
  ///
  /// In en, this message translates to:
  /// **'Turn tips off'**
  String get tipsDisable;

  /// No description provided for @tipsAbout.
  ///
  /// In en, this message translates to:
  /// **'This tip is worked out from your log, right on your phone. It is a hint, not a replacement for a coach. If something hurts, don\'t add weight.'**
  String get tipsAbout;

  /// No description provided for @tipComeback.
  ///
  /// In en, this message translates to:
  /// **'You had a break. Start lighter: {to} instead of {from}'**
  String tipComeback(String from, String to);

  /// No description provided for @tipComebackEasy.
  ///
  /// In en, this message translates to:
  /// **'You had a break. Start lighter than last time'**
  String get tipComebackEasy;

  /// No description provided for @tipDrop.
  ///
  /// In en, this message translates to:
  /// **'Weaker than before twice in a row. Try {to} instead of {from}'**
  String tipDrop(String from, String to);

  /// No description provided for @tipDropEasy.
  ///
  /// In en, this message translates to:
  /// **'Weaker than before twice in a row. Go lighter'**
  String get tipDropEasy;

  /// No description provided for @tipAddWeight.
  ///
  /// In en, this message translates to:
  /// **'Time to add weight: try {to}'**
  String tipAddWeight(String to);

  /// No description provided for @tipAddExtra.
  ///
  /// In en, this message translates to:
  /// **'Time to add weight: try an extra {to}'**
  String tipAddExtra(String to);

  /// No description provided for @tipMoreReps.
  ///
  /// In en, this message translates to:
  /// **'Goal reached 2 times in a row. Try {reps} reps per set'**
  String tipMoreReps(int reps);

  /// No description provided for @tipPlateau.
  ///
  /// In en, this message translates to:
  /// **'No growth 3 times in a row. Try {set}'**
  String tipPlateau(String set);

  /// No description provided for @tipFillSets.
  ///
  /// In en, this message translates to:
  /// **'No growth 3 times in a row. Bring every set up to {reps} reps'**
  String tipFillSets(int reps);

  /// No description provided for @tipSetGoal.
  ///
  /// In en, this message translates to:
  /// **'Set a rep goal in your plan, for example 3 × 8–12. Then I can tell you when to add weight'**
  String get tipSetGoal;

  /// No description provided for @weightStep.
  ///
  /// In en, this message translates to:
  /// **'Weight step, kg'**
  String get weightStep;

  /// No description provided for @restBetweenSets.
  ///
  /// In en, this message translates to:
  /// **'Rest between sets'**
  String get restBetweenSets;

  /// No description provided for @attribution.
  ///
  /// In en, this message translates to:
  /// **'Exercise illustrations: Everkinetic and wger.de, CC BY-SA 4.0 and 3.0 (creativecommons.org/licenses/by-sa), modified. Some illustrations are AI-generated.'**
  String get attribution;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @bgDark.
  ///
  /// In en, this message translates to:
  /// **'Background in dark theme'**
  String get bgDark;

  /// No description provided for @bgLight.
  ///
  /// In en, this message translates to:
  /// **'Background in light theme'**
  String get bgLight;

  /// No description provided for @customColor.
  ///
  /// In en, this message translates to:
  /// **'Custom color'**
  String get customColor;

  /// No description provided for @hue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get hue;

  /// No description provided for @saturation.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get saturation;

  /// No description provided for @lightness.
  ///
  /// In en, this message translates to:
  /// **'Lightness'**
  String get lightness;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get colorGraphite;

  /// No description provided for @colorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorBlack;

  /// No description provided for @colorNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get colorNight;

  /// No description provided for @colorPine.
  ///
  /// In en, this message translates to:
  /// **'Pine'**
  String get colorPine;

  /// No description provided for @colorPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get colorPlum;

  /// No description provided for @colorWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorWhite;

  /// No description provided for @colorWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get colorWarm;

  /// No description provided for @colorCool.
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get colorCool;

  /// No description provided for @colorMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get colorMint;

  /// No description provided for @colorLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get colorLavender;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup?'**
  String get restoreTitle;

  /// No description provided for @restoreText.
  ///
  /// In en, this message translates to:
  /// **'All workouts, the plan and settings in the app will be replaced with data from the file. This can\'t be undone.'**
  String get restoreText;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @dataRestored.
  ///
  /// In en, this message translates to:
  /// **'Data restored'**
  String get dataRestored;

  /// No description provided for @saveBackup.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get saveBackup;

  /// No description provided for @saveBackupText.
  ///
  /// In en, this message translates to:
  /// **'Plan, workouts and settings in one file'**
  String get saveBackupText;

  /// No description provided for @saveBackupError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the backup'**
  String get saveBackupError;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restoreBackup;

  /// No description provided for @restoreBackupText.
  ///
  /// In en, this message translates to:
  /// **'Replaces the data in the app'**
  String get restoreBackupText;

  /// No description provided for @readFileError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the file'**
  String get readFileError;

  /// No description provided for @backupNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a Gymgress backup file'**
  String get backupNotBackup;

  /// No description provided for @backupNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made in a newer version. Update the app'**
  String get backupNewer;

  /// No description provided for @backupCorrupted.
  ///
  /// In en, this message translates to:
  /// **'The backup file is damaged. Nothing was changed'**
  String get backupCorrupted;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @copyError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy'**
  String get copyError;

  /// No description provided for @shareError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open sharing. Try copying instead'**
  String get shareError;

  /// No description provided for @rangeLast.
  ///
  /// In en, this message translates to:
  /// **'Last workout'**
  String get rangeLast;

  /// No description provided for @rangeThis.
  ///
  /// In en, this message translates to:
  /// **'This workout'**
  String get rangeThis;

  /// No description provided for @exportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Text for ChatGPT, Claude or your coach'**
  String get exportSubtitle;

  /// No description provided for @optSets.
  ///
  /// In en, this message translates to:
  /// **'Sets and weights'**
  String get optSets;

  /// No description provided for @optCompare.
  ///
  /// In en, this message translates to:
  /// **'Comparison with before'**
  String get optCompare;

  /// No description provided for @optAsk.
  ///
  /// In en, this message translates to:
  /// **'Prompt for the AI'**
  String get optAsk;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @exportBuildError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t build the text: {error}'**
  String exportBuildError(String error);

  /// No description provided for @exportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sets logged for this period'**
  String get exportEmpty;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @exMyWorkouts.
  ///
  /// In en, this message translates to:
  /// **'## My workouts'**
  String get exMyWorkouts;

  /// No description provided for @exPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period: {from}–{to}, workouts: {count}'**
  String exPeriod(String from, String to, int count);

  /// No description provided for @exCompare.
  ///
  /// In en, this message translates to:
  /// **'## Best sets compared'**
  String get exCompare;

  /// No description provided for @exOnce.
  ///
  /// In en, this message translates to:
  /// **'- {name}: done once, {value}'**
  String exOnce(String name, String value);

  /// No description provided for @exWasNow.
  ///
  /// In en, this message translates to:
  /// **'- {name}: was {before} ({beforeDate}), now {now} ({nowDate})'**
  String exWasNow(
    String name,
    String before,
    String beforeDate,
    String now,
    String nowDate,
  );

  /// No description provided for @exMyPlan.
  ///
  /// In en, this message translates to:
  /// **'## My weekly plan'**
  String get exMyPlan;

  /// No description provided for @exPrompt.
  ///
  /// In en, this message translates to:
  /// **'You are an experienced strength coach. Below are entries from my training log. Review them and help me plan my next workouts.\n\nHow to read the log:\n- 50×12 means 50 kg for 12 reps; sets are listed in the order I did them\n- a plain number (15) means reps without weight, 1:30 means the duration of a set\n- for dumbbells the weight is usually that of one dumbbell\n- for bodyweight exercises (pull-ups, push-ups) only the added weight is logged: 10×8 means 10 kg on top of body weight\n\nAnswer point by point, briefly and with numbers from the log:\n1. What is improving.\n2. Where I have stalled or slipped, and the likely reasons.\n3. What to do next workout: weight, sets and reps for each exercise. Change weight in steps of {step} kg.\n4. The one change that would make the biggest difference.\n\nRules:\n- Rely only on the log. If there is too little data for a conclusion, say so.\n- Account for reps dropping from set to set: that is a sign of fatigue, not necessarily regression.\n- You don\'t know my age, body weight, sleep, diet or injuries. If your advice depends on them, ask me up to three questions at the end.\n'**
  String exPrompt(String step);

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @chooseTheme.
  ///
  /// In en, this message translates to:
  /// **'Choose a theme'**
  String get chooseTheme;

  /// No description provided for @changeLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in settings'**
  String get changeLater;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @tipsTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get tipsTitle;

  /// No description provided for @tipsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Just three steps'**
  String get tipsSubtitle;

  /// No description provided for @tipPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Make a plan'**
  String get tipPlanTitle;

  /// No description provided for @tipPlanText.
  ///
  /// In en, this message translates to:
  /// **'Tap the pencil at the top. For example: Monday is chest, Wednesday is legs'**
  String get tipPlanText;

  /// No description provided for @tipSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Log at the gym'**
  String get tipSetTitle;

  /// No description provided for @tipSetText.
  ///
  /// In en, this message translates to:
  /// **'Open the day. Finished a set? Tap the plus'**
  String get tipSetText;

  /// No description provided for @tipProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch yourself grow'**
  String get tipProgressTitle;

  /// No description provided for @tipProgressText.
  ///
  /// In en, this message translates to:
  /// **'The “Progress” button at the bottom. For example: it was 40 kg, now it’s 50 kg'**
  String get tipProgressText;

  /// No description provided for @tipSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get tipSettingsTitle;

  /// No description provided for @tipSettingsText.
  ///
  /// In en, this message translates to:
  /// **'Tap the gear at the top. There you can change the theme, colors, language, weight step and rest time, and save a backup of your workouts'**
  String get tipSettingsText;

  /// No description provided for @appIcon.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get appIcon;

  /// No description provided for @appIconHint.
  ///
  /// In en, this message translates to:
  /// **'The icon on your home screen changes in a few seconds. On some phones the app may close once, that’s normal'**
  String get appIconHint;

  /// No description provided for @iconDumbbell.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell'**
  String get iconDumbbell;

  /// No description provided for @iconKettlebell.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell'**
  String get iconKettlebell;

  /// No description provided for @iconShaker.
  ///
  /// In en, this message translates to:
  /// **'Shaker'**
  String get iconShaker;

  /// No description provided for @iconProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get iconProgress;

  /// No description provided for @iconChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get iconChecklist;

  /// No description provided for @iconAthlete.
  ///
  /// In en, this message translates to:
  /// **'Athlete'**
  String get iconAthlete;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
