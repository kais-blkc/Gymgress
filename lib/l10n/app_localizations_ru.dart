// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get back => 'Назад';

  @override
  String get done => 'Готово';

  @override
  String get workout => 'Тренировка';

  @override
  String get rest => 'Отдых';

  @override
  String get settings => 'Настройки';

  @override
  String get progress => 'Прогресс';

  @override
  String get exportToAi => 'Экспорт в ИИ';

  @override
  String get addExercise => 'Добавить упражнение';

  @override
  String get decimalSeparator => ',';

  @override
  String get unitKg => 'кг';

  @override
  String get unitReps => 'повт.';

  @override
  String get unitSec => 'с';

  @override
  String get unitTon => 'т';

  @override
  String get weekdaysShort => 'Пн,Вт,Ср,Чт,Пт,Сб,Вс';

  @override
  String get weekdaysFull =>
      'Понедельник,Вторник,Среда,Четверг,Пятница,Суббота,Воскресенье';

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n упражнений',
      few: '$n упражнения',
      one: '$n упражнение',
    );
    return '$_temp0';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n подходов',
      few: '$n подхода',
      one: '$n подход',
    );
    return '$_temp0';
  }

  @override
  String get groupBack => 'Спина';

  @override
  String get groupChest => 'Грудь';

  @override
  String get groupLegs => 'Ноги';

  @override
  String get groupArms => 'Руки';

  @override
  String get groupShoulders => 'Плечи';

  @override
  String get groupAbs => 'Пресс';

  @override
  String get equipMachine => 'Тренажёр';

  @override
  String get equipDumbbell => 'Гантели';

  @override
  String get equipBarbell => 'Штанга';

  @override
  String get equipBodyweight => 'Свой вес';

  @override
  String get trackWeightReps => 'Вес × повт.';

  @override
  String get trackReps => 'Повторы';

  @override
  String get trackTime => 'Время';

  @override
  String howTo(String name) {
    return 'Как делать: $name';
  }

  @override
  String get close => 'Закрыть';

  @override
  String get thisWeek => 'Эта неделя';

  @override
  String get lastWeek => 'Прошлая';

  @override
  String get nextWeek => 'Следующая';

  @override
  String get week => 'Неделя';

  @override
  String get editWeekPlan => 'Редактировать план недели';

  @override
  String get previousWeekTooltip => 'Предыдущая неделя';

  @override
  String get nextWeekTooltip => 'Следующая неделя';

  @override
  String get backToThisWeek => 'К этой неделе';

  @override
  String get startWorkout => 'Начать тренировку';

  @override
  String get continueWorkout => 'Продолжить тренировку';

  @override
  String dbOpenError(String error) {
    return 'Не удалось открыть базу: $error';
  }

  @override
  String get onlyThisWeekLabel => 'только эта неделя';

  @override
  String get onlyNextWeekLabel => 'только следующая';

  @override
  String get emptyTitle => 'Составь план';

  @override
  String get emptyText =>
      'Выбери дни, в которые тренируешься, и упражнения на каждый. Дальше план будет повторяться сам.';

  @override
  String get createPlan => 'Составить план';

  @override
  String get logWithoutPlan => 'Записать без плана';

  @override
  String get today => 'Сегодня';

  @override
  String get missed => 'Пропущено';

  @override
  String get workoutLogged => 'Тренировка записана';

  @override
  String get workoutStarted => 'Тренировка начата';

  @override
  String get weekPlan => 'План недели';

  @override
  String planLoadError(String error) {
    return 'Не удалось загрузить план: $error';
  }

  @override
  String get changedThisDateOnly => 'изменён только на эту дату';

  @override
  String dayLoadError(String error) {
    return 'Не удалось загрузить день: $error';
  }

  @override
  String hintOnlyDate(String date) {
    return 'Изменения только на $date. Остальные недели останутся как были.';
  }

  @override
  String hintDateOverridden(String date) {
    return 'На $date этот день изменён отдельно, правки отсюда туда не попадут.';
  }

  @override
  String get everyWeek => 'Каждую неделю';

  @override
  String get onlyNext => 'Только следующую';

  @override
  String get onlyThis => 'Только эту';

  @override
  String get resetDay => 'Вернуть как обычно';

  @override
  String get restDay => 'День отдыха';

  @override
  String get turnOffToPlan =>
      'Выключи переключатель,\nчтобы назначить тренировку';

  @override
  String get workoutName => 'Название тренировки';

  @override
  String get workoutNameHint => 'Например, спина + бицепс';

  @override
  String get noExercisesYet => 'Упражнений пока нет';

  @override
  String get drag => 'Перетащить';

  @override
  String get setTargets => 'Задать подходы и повторы';

  @override
  String get removeExercise => 'Убрать упражнение';

  @override
  String get fieldSets => 'Подходов';

  @override
  String get fieldRepsFrom => 'Повторов от';

  @override
  String get fieldRepsTo => 'до';

  @override
  String get save => 'Сохранить';

  @override
  String get customExercise => 'Своё упражнение';

  @override
  String get fieldName => 'Название';

  @override
  String get fieldNameHint => 'Например, тяга Т-грифа';

  @override
  String get muscleGroup => 'Группа мышц';

  @override
  String get equipment => 'Снаряд';

  @override
  String get whatToLog => 'Что записываем';

  @override
  String get saveExercise => 'Сохранить упражнение';

  @override
  String exercisesLoadError(String error) {
    return 'Не удалось загрузить упражнения: $error';
  }

  @override
  String get searchHint => 'Поиск: жим, тяга, выпады…';

  @override
  String get all => 'Все';

  @override
  String get createCustomExercise => 'Создать своё упражнение';

  @override
  String get pickExercises => 'Выбери упражнения';

  @override
  String addCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Добавить $n упражнений',
      few: 'Добавить $n упражнения',
      one: 'Добавить $n упражнение',
    );
    return '$_temp0';
  }

  @override
  String get setDeleted => 'Подход удалён';

  @override
  String get undo => 'Отменить';

  @override
  String get whichWorkout => 'Какую тренировку делаем?';

  @override
  String get noTrainingDays => 'В плане пока нет тренировочных дней';

  @override
  String get futureDay =>
      'Этот день ещё не наступил. Записать подходы можно будет в сам день.';

  @override
  String get doAnotherWorkout => 'Сделать другую тренировку';

  @override
  String get finishWorkout => 'Завершить тренировку';

  @override
  String get workoutSummary => 'Итог тренировки';

  @override
  String get firstTime => 'первый раз';

  @override
  String lastTime(String sets) {
    return 'в прошлый раз $sets';
  }

  @override
  String addSetTo(String name) {
    return 'Добавить подход: $name';
  }

  @override
  String lessOf(String what) {
    return 'Меньше: $what';
  }

  @override
  String moreOf(String what) {
    return 'Больше: $what';
  }

  @override
  String get whatWeight => 'вес';

  @override
  String get whatReps => 'повторы';

  @override
  String get whatTime => 'время';

  @override
  String get weight => 'Вес';

  @override
  String get reps => 'Повторы';

  @override
  String get time => 'Время';

  @override
  String get deleteSet => 'Удалить подход';

  @override
  String get removeWeight => 'Убрать вес';

  @override
  String get addWeight => 'Добавить вес';

  @override
  String get extraWeight => 'Доп. вес';

  @override
  String get firstTimeNote => 'Первый раз, сравнивать пока не с чем';

  @override
  String get stopwatch => 'Секундомер';

  @override
  String get logSet => 'Записать подход';

  @override
  String get start => 'Старт';

  @override
  String get stop => 'Стоп';

  @override
  String get restOver => 'Отдых закончился';

  @override
  String get next => 'Дальше';

  @override
  String get workoutFinished => 'Тренировка завершена';

  @override
  String summaryLoadError(String error) {
    return 'Не удалось загрузить итог: $error';
  }

  @override
  String get statTonnage => 'Тоннаж';

  @override
  String get statSets => 'Подходы';

  @override
  String get statImprovements => 'Улучшения';

  @override
  String get betterThanLast => 'Лучше, чем в прошлый раз';

  @override
  String get allExercises => 'Все упражнения';

  @override
  String minutesShort(int m) {
    return '$m мин';
  }

  @override
  String hoursMinutes(int h, int m) {
    return '$h ч $m мин';
  }

  @override
  String get exercise => 'Упражнение';

  @override
  String loadError(String error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get noRecordsYet => 'Записей пока нет';

  @override
  String get bestSet => 'Лучший подход';

  @override
  String get in3Months => 'За 3 месяца';

  @override
  String get workingWeight => 'Рабочий вес';

  @override
  String get repsInBest => 'Повторы в лучшем подходе';

  @override
  String get timeOfBest => 'Время лучшего подхода';

  @override
  String get noRecords3Months => 'За последние 3 месяца записей нет';

  @override
  String get chartAfterSecond =>
      'График появится после второй тренировки с этим упражнением';

  @override
  String get history => 'История';

  @override
  String get month => 'Месяц';

  @override
  String get months3 => '3 месяца';

  @override
  String get year => 'Год';

  @override
  String progressLoadError(String error) {
    return 'Не удалось загрузить прогресс: $error';
  }

  @override
  String get progressEmpty =>
      'Запиши первую тренировку,\nи прогресс появится здесь';

  @override
  String kpiWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'тренировок',
      few: 'тренировки',
      one: 'тренировка',
    );
    return '$_temp0';
  }

  @override
  String get kpiTonnage => 'тоннаж';

  @override
  String kpiRecords(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'рекордов',
      few: 'рекорда',
      one: 'рекорд',
    );
    return '$_temp0';
  }

  @override
  String get tonnageByMonths => 'Тоннаж по месяцам';

  @override
  String get tonnageByWeeks => 'Тоннаж по неделям';

  @override
  String vsPrevious(String change) {
    return '$change% к прошлому периоду';
  }

  @override
  String tonnageSemantics(String values) {
    return 'Тоннаж: $values';
  }

  @override
  String get personalRecords => 'Личные рекорды';

  @override
  String get noRecordsInPeriod => 'За этот период записей нет';

  @override
  String get theme => 'Тема';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeSystem => 'Системная';

  @override
  String get language => 'Язык';

  @override
  String get languageSystem => 'Системный';

  @override
  String get tips => 'Советы';

  @override
  String get tipsOn => 'Включены';

  @override
  String get tipsOff => 'Выключены';

  @override
  String get tipsNote =>
      'Подскажут, когда добавить вес, а когда сделать полегче. Например: «Пора добавить вес: попробуй 52,5 кг»';

  @override
  String get tipsNext => 'В следующий раз';

  @override
  String get tipsHint => 'Советы можно выключить в настройках';

  @override
  String get tipsDisable => 'Выключить советы';

  @override
  String get tipsAbout =>
      'Совет посчитан по твоим записям, прямо в телефоне. Это подсказка, а не замена тренера. Если что-то болит, вес не добавляй.';

  @override
  String tipComeback(String from, String to) {
    return 'Был перерыв. Начни полегче: $to вместо $from';
  }

  @override
  String get tipComebackEasy => 'Был перерыв. Начни полегче, чем в прошлый раз';

  @override
  String tipDrop(String from, String to) {
    return 'Два раза подряд слабее, чем раньше. Попробуй $to вместо $from';
  }

  @override
  String get tipDropEasy =>
      'Два раза подряд слабее, чем раньше. Сделай полегче';

  @override
  String tipAddWeight(String to) {
    return 'Пора добавить вес: попробуй $to';
  }

  @override
  String tipAddExtra(String to) {
    return 'Пора добавить вес: попробуй ещё $to к своему';
  }

  @override
  String tipMoreReps(int reps) {
    return 'Цель выполнена 2 раза подряд. Попробуй по $reps повт.';
  }

  @override
  String tipPlateau(String set) {
    return '3 раза без роста. Попробуй $set';
  }

  @override
  String tipFillSets(int reps) {
    return '3 раза без роста. Дотяни все подходы до $reps повт.';
  }

  @override
  String get tipSetGoal =>
      'Поставь в плане цель по повторам, например 3 × 8–12. Тогда подскажу, когда добавить вес';

  @override
  String get weightStep => 'Шаг веса, кг';

  @override
  String get restBetweenSets => 'Отдых между подходами';

  @override
  String get attribution =>
      'Иллюстрации упражнений: Everkinetic и wger.de, лицензии CC BY-SA 4.0 и 3.0 (creativecommons.org/licenses/by-sa), обработаны. Часть иллюстраций создана ИИ.';

  @override
  String get accentColor => 'Цвет акцента';

  @override
  String get bgDark => 'Цвет фона в тёмной теме';

  @override
  String get bgLight => 'Цвет фона в светлой теме';

  @override
  String get customColor => 'Свой цвет';

  @override
  String get hue => 'Оттенок';

  @override
  String get saturation => 'Насыщенность';

  @override
  String get lightness => 'Яркость';

  @override
  String get colorBlue => 'Синий';

  @override
  String get colorPurple => 'Фиолетовый';

  @override
  String get colorPink => 'Розовый';

  @override
  String get colorRed => 'Красный';

  @override
  String get colorOrange => 'Оранжевый';

  @override
  String get colorYellow => 'Жёлтый';

  @override
  String get colorGreen => 'Зелёный';

  @override
  String get colorGraphite => 'Графит';

  @override
  String get colorBlack => 'Чёрный';

  @override
  String get colorNight => 'Ночь';

  @override
  String get colorPine => 'Хвоя';

  @override
  String get colorPlum => 'Слива';

  @override
  String get colorWhite => 'Белый';

  @override
  String get colorWarm => 'Тёплый';

  @override
  String get colorCool => 'Холодный';

  @override
  String get colorMint => 'Мята';

  @override
  String get colorLavender => 'Лаванда';

  @override
  String get backupSaved => 'Копия сохранена';

  @override
  String get restoreTitle => 'Восстановить из копии?';

  @override
  String get restoreText =>
      'Все тренировки, план и настройки в приложении заменятся данными из файла. Отменить это будет нельзя.';

  @override
  String get cancel => 'Отмена';

  @override
  String get replace => 'Заменить';

  @override
  String get dataRestored => 'Данные восстановлены';

  @override
  String get saveBackup => 'Сохранить копию';

  @override
  String get saveBackupText => 'План, тренировки и настройки в один файл';

  @override
  String get saveBackupError => 'Не удалось сохранить копию';

  @override
  String get restoreBackup => 'Восстановить из копии';

  @override
  String get restoreBackupText => 'Заменит данные в приложении';

  @override
  String get readFileError => 'Не удалось прочитать файл';

  @override
  String get backupNotBackup => 'Это не файл копии Gymgress';

  @override
  String get backupNewer =>
      'Копия сделана в более новой версии. Обнови приложение';

  @override
  String get backupCorrupted => 'Файл копии повреждён. Данные не изменены';

  @override
  String get copied => 'Скопировано';

  @override
  String get copyError => 'Не удалось скопировать';

  @override
  String get shareError =>
      'Не удалось открыть «Поделиться». Попробуй скопировать';

  @override
  String get rangeLast => 'Последняя тренировка';

  @override
  String get rangeThis => 'Эта тренировка';

  @override
  String get exportSubtitle => 'Текст для ChatGPT, Claude или своего тренера';

  @override
  String get optSets => 'Подходы и веса';

  @override
  String get optCompare => 'Сравнение с прошлым';

  @override
  String get optAsk => 'Вопрос для ИИ';

  @override
  String get preview => 'Предпросмотр';

  @override
  String exportBuildError(String error) {
    return 'Не удалось собрать текст: $error';
  }

  @override
  String get exportEmpty => 'За этот период нет записанных подходов';

  @override
  String get copy => 'Скопировать';

  @override
  String get share => 'Поделиться';

  @override
  String get exMyWorkouts => '## Мои тренировки';

  @override
  String exPeriod(String from, String to, int count) {
    return 'Период: $from–$to, тренировок: $count';
  }

  @override
  String get exCompare => '## Сравнение лучших подходов';

  @override
  String exOnce(String name, String value) {
    return '- $name: делал один раз, $value';
  }

  @override
  String exWasNow(
    String name,
    String before,
    String beforeDate,
    String now,
    String nowDate,
  ) {
    return '- $name: было $before ($beforeDate), стало $now ($nowDate)';
  }

  @override
  String get exMyPlan => '## Мой план на неделю';

  @override
  String exPrompt(String step) {
    return 'Ты опытный тренер по силовым тренировкам. Ниже записи из моего дневника. Разбери их и помоги спланировать следующие тренировки.\n\nКак читать записи:\n- 50×12 значит 50 кг на 12 повторений, подходы идут в том порядке, в котором я их делал\n- просто число (15) значит повторения без веса, 1:30 значит время подхода\n- у гантелей обычно записан вес одной гантели\n- у упражнений со своим весом (подтягивания, отжимания) записан только дополнительный вес: 10×8 значит плюс 10 кг к весу тела\n\nОтветь по пунктам, коротко и с цифрами из записей:\n1. Что растёт.\n2. Где застой или откат, и какие у этого вероятные причины.\n3. Что делать на следующей тренировке: по каждому упражнению вес, подходы и повторения. Вес меняй шагом $step кг.\n4. Одна главная правка, которая даст больше всего.\n\nПравила:\n- Опирайся только на записи. Если данных мало для вывода, так и скажи.\n- Учитывай падение повторений от подхода к подходу: это признак усталости, а не обязательно регресса.\n- Ты не знаешь мой возраст, вес тела, сон, питание и травмы. Если от этого зависит совет, задай мне до трёх вопросов в конце.\n';
  }

  @override
  String get chooseLanguage => 'Выбери язык';

  @override
  String get chooseTheme => 'Выбери тему';

  @override
  String get changeLater => 'Потом можно поменять в настройках';

  @override
  String get getStarted => 'Начать';

  @override
  String get tipsTitle => 'Как пользоваться';

  @override
  String get tipsSubtitle => 'Всего три шага';

  @override
  String get tipPlanTitle => 'Составь план';

  @override
  String get tipPlanText =>
      'Нажми на карандаш сверху. Например: понедельник — грудь, среда — ноги';

  @override
  String get tipSetTitle => 'Записывай в зале';

  @override
  String get tipSetText => 'Открой день. Сделал подход — нажми плюс';

  @override
  String get tipProgressTitle => 'Смотри, как растёшь';

  @override
  String get tipProgressText =>
      'Кнопка «Прогресс» внизу. Например: было 40 кг, стало 50 кг';

  @override
  String get tipSettingsTitle => 'Настрой под себя';

  @override
  String get tipSettingsText =>
      'Нажми на шестерёнку сверху. Там можно поменять тему, цвета, язык, шаг веса и время отдыха, а ещё сохранить копию своих тренировок';

  @override
  String get appIcon => 'Иконка приложения';

  @override
  String get appIconHint =>
      'Иконка на рабочем столе поменяется через пару секунд. На некоторых телефонах приложение один раз закроется — это нормально';

  @override
  String get iconDumbbell => 'Гантель';

  @override
  String get iconKettlebell => 'Гиря';

  @override
  String get iconShaker => 'Шейкер';

  @override
  String get iconProgress => 'Прогресс';

  @override
  String get iconChecklist => 'Чек-лист';

  @override
  String get iconAthlete => 'Атлет';
}
