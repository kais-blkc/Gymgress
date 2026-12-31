// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get back => 'Geri';

  @override
  String get done => 'Tamam';

  @override
  String get workout => 'Antrenman';

  @override
  String get rest => 'Dinlenme';

  @override
  String get settings => 'Ayarlar';

  @override
  String get progress => 'İlerleme';

  @override
  String get exportToAi => 'Dışa aktar';

  @override
  String get addExercise => 'Egzersiz ekle';

  @override
  String get decimalSeparator => ',';

  @override
  String get unitKg => 'kg';

  @override
  String get unitReps => 'tekrar';

  @override
  String get unitSec => 'sn';

  @override
  String get unitTon => 't';

  @override
  String get weekdaysShort => 'Pzt,Sal,Çar,Per,Cum,Cmt,Paz';

  @override
  String get weekdaysFull =>
      'Pazartesi,Salı,Çarşamba,Perşembe,Cuma,Cumartesi,Pazar';

  @override
  String exercisesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n egzersiz',
    );
    return '$_temp0';
  }

  @override
  String setsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n set',
    );
    return '$_temp0';
  }

  @override
  String get groupBack => 'Sırt';

  @override
  String get groupChest => 'Göğüs';

  @override
  String get groupLegs => 'Bacak';

  @override
  String get groupArms => 'Kol';

  @override
  String get groupShoulders => 'Omuz';

  @override
  String get groupAbs => 'Karın';

  @override
  String get equipMachine => 'Makine';

  @override
  String get equipDumbbell => 'Dambıl';

  @override
  String get equipBarbell => 'Halter';

  @override
  String get equipBodyweight => 'Vücut ağırlığı';

  @override
  String get trackWeightReps => 'Ağırlık × tekrar';

  @override
  String get trackReps => 'Tekrar';

  @override
  String get trackTime => 'Süre';

  @override
  String howTo(String name) {
    return 'Nasıl yapılır: $name';
  }

  @override
  String get close => 'Kapat';

  @override
  String get thisWeek => 'Bu hafta';

  @override
  String get lastWeek => 'Geçen hafta';

  @override
  String get nextWeek => 'Gelecek hafta';

  @override
  String get week => 'Hafta';

  @override
  String get editWeekPlan => 'Haftalık planı düzenle';

  @override
  String get previousWeekTooltip => 'Önceki hafta';

  @override
  String get nextWeekTooltip => 'Sonraki hafta';

  @override
  String get backToThisWeek => 'Bu haftaya dön';

  @override
  String get startWorkout => 'Antrenmana başla';

  @override
  String get continueWorkout => 'Antrenmana devam et';

  @override
  String dbOpenError(String error) {
    return 'Veritabanı açılamadı: $error';
  }

  @override
  String get onlyThisWeekLabel => 'sadece bu hafta';

  @override
  String get onlyNextWeekLabel => 'sadece gelecek hafta';

  @override
  String get emptyTitle => 'Planını oluştur';

  @override
  String get emptyText =>
      'Antrenman günlerini ve her günün egzersizlerini seç. Plan her hafta kendiliğinden tekrarlanır.';

  @override
  String get createPlan => 'Plan oluştur';

  @override
  String get logWithoutPlan => 'Plansız kaydet';

  @override
  String get today => 'Bugün';

  @override
  String get missed => 'Kaçırıldı';

  @override
  String get workoutLogged => 'Antrenman kaydedildi';

  @override
  String get workoutStarted => 'Antrenman başladı';

  @override
  String get weekPlan => 'Haftalık plan';

  @override
  String planLoadError(String error) {
    return 'Plan yüklenemedi: $error';
  }

  @override
  String get changedThisDateOnly => 'sadece bu tarih için değiştirildi';

  @override
  String dayLoadError(String error) {
    return 'Gün yüklenemedi: $error';
  }

  @override
  String hintOnlyDate(String date) {
    return 'Değişiklikler sadece $date için. Diğer haftalar aynı kalır.';
  }

  @override
  String hintDateOverridden(String date) {
    return '$date ayrıca değiştirildi, buradaki düzenlemeler o günü etkilemez.';
  }

  @override
  String get everyWeek => 'Her hafta';

  @override
  String get onlyNext => 'Gelecek hafta';

  @override
  String get onlyThis => 'Sadece bu hafta';

  @override
  String get resetDay => 'Normale döndür';

  @override
  String get restDay => 'Dinlenme günü';

  @override
  String get turnOffToPlan => 'Antrenman eklemek için\nanahtarı kapat';

  @override
  String get workoutName => 'Antrenman adı';

  @override
  String get workoutNameHint => 'Örneğin, sırt + biceps';

  @override
  String get noExercisesYet => 'Henüz egzersiz yok';

  @override
  String get drag => 'Sürükle';

  @override
  String get setTargets => 'Set ve tekrar belirle';

  @override
  String get removeExercise => 'Egzersizi kaldır';

  @override
  String get fieldSets => 'Set';

  @override
  String get fieldRepsFrom => 'Tekrar, en az';

  @override
  String get fieldRepsTo => 'en çok';

  @override
  String get save => 'Kaydet';

  @override
  String get customExercise => 'Özel egzersiz';

  @override
  String get fieldName => 'Ad';

  @override
  String get fieldNameHint => 'Örneğin, T-bar row';

  @override
  String get muscleGroup => 'Kas grubu';

  @override
  String get equipment => 'Ekipman';

  @override
  String get whatToLog => 'Ne kaydedilecek';

  @override
  String get saveExercise => 'Egzersizi kaydet';

  @override
  String exercisesLoadError(String error) {
    return 'Egzersizler yüklenemedi: $error';
  }

  @override
  String get searchHint => 'Ara: press, row, lunge…';

  @override
  String get all => 'Tümü';

  @override
  String get createCustomExercise => 'Kendi egzersizini oluştur';

  @override
  String get pickExercises => 'Egzersiz seç';

  @override
  String addCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n egzersiz ekle',
    );
    return '$_temp0';
  }

  @override
  String get setDeleted => 'Set silindi';

  @override
  String get undo => 'Geri al';

  @override
  String get whichWorkout => 'Hangi antrenmanı yapıyoruz?';

  @override
  String get noTrainingDays => 'Planda henüz antrenman günü yok';

  @override
  String get futureDay =>
      'Bu gün henüz gelmedi. Setleri o gün kaydedebilirsin.';

  @override
  String get doAnotherWorkout => 'Başka bir antrenman yap';

  @override
  String get finishWorkout => 'Antrenmanı bitir';

  @override
  String get workoutSummary => 'Antrenman özeti';

  @override
  String get firstTime => 'ilk kez';

  @override
  String lastTime(String sets) {
    return 'geçen sefer $sets';
  }

  @override
  String addSetTo(String name) {
    return 'Set ekle: $name';
  }

  @override
  String lessOf(String what) {
    return 'Azalt: $what';
  }

  @override
  String moreOf(String what) {
    return 'Artır: $what';
  }

  @override
  String get whatWeight => 'ağırlık';

  @override
  String get whatReps => 'tekrar';

  @override
  String get whatTime => 'süre';

  @override
  String get weight => 'Ağırlık';

  @override
  String get reps => 'Tekrar';

  @override
  String get time => 'Süre';

  @override
  String get deleteSet => 'Seti sil';

  @override
  String get removeWeight => 'Ağırlığı kaldır';

  @override
  String get addWeight => 'Ağırlık ekle';

  @override
  String get extraWeight => 'Ek ağırlık';

  @override
  String get firstTimeNote => 'İlk kez, henüz karşılaştıracak bir şey yok';

  @override
  String get stopwatch => 'Kronometre';

  @override
  String get logSet => 'Seti kaydet';

  @override
  String get start => 'Başlat';

  @override
  String get stop => 'Durdur';

  @override
  String get restOver => 'Dinlenme bitti';

  @override
  String get next => 'Devam';

  @override
  String get workoutFinished => 'Antrenman tamamlandı';

  @override
  String summaryLoadError(String error) {
    return 'Özet yüklenemedi: $error';
  }

  @override
  String get statTonnage => 'Hacim';

  @override
  String get statSets => 'Set';

  @override
  String get statImprovements => 'Gelişme';

  @override
  String get betterThanLast => 'Geçen seferden daha iyi';

  @override
  String get allExercises => 'Tüm egzersizler';

  @override
  String minutesShort(int m) {
    return '$m dk';
  }

  @override
  String hoursMinutes(int h, int m) {
    return '$h sa $m dk';
  }

  @override
  String get exercise => 'Egzersiz';

  @override
  String loadError(String error) {
    return 'Yüklenemedi: $error';
  }

  @override
  String get noRecordsYet => 'Henüz kayıt yok';

  @override
  String get bestSet => 'En iyi set';

  @override
  String get in3Months => 'Son 3 ay';

  @override
  String get workingWeight => 'Çalışma ağırlığı';

  @override
  String get repsInBest => 'En iyi setteki tekrar';

  @override
  String get timeOfBest => 'En iyi setin süresi';

  @override
  String get noRecords3Months => 'Son 3 ayda kayıt yok';

  @override
  String get chartAfterSecond =>
      'Grafik, bu egzersizle ikinci antrenmanından sonra görünür';

  @override
  String get history => 'Geçmiş';

  @override
  String get month => 'Ay';

  @override
  String get months3 => '3 ay';

  @override
  String get year => 'Yıl';

  @override
  String progressLoadError(String error) {
    return 'İlerleme yüklenemedi: $error';
  }

  @override
  String get progressEmpty =>
      'İlk antrenmanını kaydet,\nilerlemen burada görünecek';

  @override
  String kpiWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'antrenman',
    );
    return '$_temp0';
  }

  @override
  String get kpiTonnage => 'hacim';

  @override
  String kpiRecords(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'rekor',
    );
    return '$_temp0';
  }

  @override
  String get tonnageByMonths => 'Aylık hacim';

  @override
  String get tonnageByWeeks => 'Haftalık hacim';

  @override
  String vsPrevious(String change) {
    return 'Önceki döneme göre %$change';
  }

  @override
  String tonnageSemantics(String values) {
    return 'Hacim: $values';
  }

  @override
  String get personalRecords => 'Kişisel rekorlar';

  @override
  String get noRecordsInPeriod => 'Bu dönemde kayıt yok';

  @override
  String get theme => 'Tema';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get language => 'Dil';

  @override
  String get languageSystem => 'Sistem';

  @override
  String get tips => 'İpuçları';

  @override
  String get tipsOn => 'Açık';

  @override
  String get tipsOff => 'Kapalı';

  @override
  String get tipsNote =>
      'Ne zaman ağırlık ekleyeceğini, ne zaman hafifleteceğini söyler. Örneğin: “Ağırlık ekleme zamanı: 52,5 kg dene”';

  @override
  String get tipsNext => 'Bir dahaki sefere';

  @override
  String get tipsHint => 'İpuçlarını ayarlardan kapatabilirsin';

  @override
  String get tipsDisable => 'İpuçlarını kapat';

  @override
  String get tipsAbout =>
      'Bu ipucu kayıtlarından, doğrudan telefonunda hesaplandı. Sadece bir öneri, antrenörün yerini tutmaz. Bir yerin ağrıyorsa ağırlık ekleme.';

  @override
  String tipComeback(String from, String to) {
    return 'Ara verdin. Daha hafif başla: $from yerine $to';
  }

  @override
  String get tipComebackEasy => 'Ara verdin. Geçen seferden daha hafif başla';

  @override
  String tipDrop(String from, String to) {
    return 'Üst üste iki kez öncekinden zayıf. $from yerine $to dene';
  }

  @override
  String get tipDropEasy => 'Üst üste iki kez öncekinden zayıf. Daha hafif yap';

  @override
  String tipAddWeight(String to) {
    return 'Ağırlık ekleme zamanı: $to dene';
  }

  @override
  String tipAddExtra(String to) {
    return 'Ağırlık ekleme zamanı: $to ek ağırlık dene';
  }

  @override
  String tipMoreReps(int reps) {
    return 'Hedefe üst üste 2 kez ulaştın. Set başına $reps tekrar dene';
  }

  @override
  String tipPlateau(String set) {
    return '3 kezdir gelişme yok. $set dene';
  }

  @override
  String tipFillSets(int reps) {
    return '3 kezdir gelişme yok. Tüm setleri $reps tekrara çıkar';
  }

  @override
  String get tipSetGoal =>
      'Planda tekrar hedefi koy, örneğin 3 × 8–12. O zaman ne zaman ağırlık ekleyeceğini söyleyebilirim';

  @override
  String get weightStep => 'Ağırlık adımı, kg';

  @override
  String get restBetweenSets => 'Setler arası dinlenme';

  @override
  String get attribution =>
      'Egzersiz çizimleri: Everkinetic ve wger.de, CC BY-SA 4.0 ve 3.0 (creativecommons.org/licenses/by-sa), düzenlenmiştir. Bazı çizimler yapay zekâ ile üretilmiştir.';

  @override
  String get accentColor => 'Vurgu rengi';

  @override
  String get bgDark => 'Koyu temada arka plan';

  @override
  String get bgLight => 'Açık temada arka plan';

  @override
  String get customColor => 'Özel renk';

  @override
  String get hue => 'Ton';

  @override
  String get saturation => 'Doygunluk';

  @override
  String get lightness => 'Parlaklık';

  @override
  String get colorBlue => 'Mavi';

  @override
  String get colorPurple => 'Mor';

  @override
  String get colorPink => 'Pembe';

  @override
  String get colorRed => 'Kırmızı';

  @override
  String get colorOrange => 'Turuncu';

  @override
  String get colorYellow => 'Sarı';

  @override
  String get colorGreen => 'Yeşil';

  @override
  String get colorGraphite => 'Grafit';

  @override
  String get colorBlack => 'Siyah';

  @override
  String get colorNight => 'Gece';

  @override
  String get colorPine => 'Çam';

  @override
  String get colorPlum => 'Erik';

  @override
  String get colorWhite => 'Beyaz';

  @override
  String get colorWarm => 'Sıcak';

  @override
  String get colorCool => 'Soğuk';

  @override
  String get colorMint => 'Nane';

  @override
  String get colorLavender => 'Lavanta';

  @override
  String get backupSaved => 'Yedek kaydedildi';

  @override
  String get restoreTitle => 'Yedekten geri yüklensin mi?';

  @override
  String get restoreText =>
      'Uygulamadaki tüm antrenmanlar, plan ve ayarlar dosyadaki verilerle değiştirilecek. Bu işlem geri alınamaz.';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get replace => 'Değiştir';

  @override
  String get dataRestored => 'Veriler geri yüklendi';

  @override
  String get saveBackup => 'Yedek al';

  @override
  String get saveBackupText => 'Plan, antrenmanlar ve ayarlar tek dosyada';

  @override
  String get saveBackupError => 'Yedek kaydedilemedi';

  @override
  String get restoreBackup => 'Yedekten geri yükle';

  @override
  String get restoreBackupText => 'Uygulamadaki verilerin yerine geçer';

  @override
  String get readFileError => 'Dosya okunamadı';

  @override
  String get backupNotBackup => 'Bu bir Gymgress yedek dosyası değil';

  @override
  String get backupNewer =>
      'Bu yedek daha yeni bir sürümde alınmış. Uygulamayı güncelle';

  @override
  String get backupCorrupted =>
      'Yedek dosyası bozuk. Hiçbir veri değiştirilmedi';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get copyError => 'Kopyalanamadı';

  @override
  String get shareError => 'Paylaşım açılamadı. Kopyalamayı dene';

  @override
  String get rangeLast => 'Son antrenman';

  @override
  String get rangeThis => 'Bu antrenman';

  @override
  String get exportSubtitle => 'ChatGPT, Claude veya antrenörün için metin';

  @override
  String get optSets => 'Setler ve ağırlıklar';

  @override
  String get optCompare => 'Öncekiyle karşılaştırma';

  @override
  String get optAsk => 'Yapay zekâ için soru';

  @override
  String get preview => 'Önizleme';

  @override
  String exportBuildError(String error) {
    return 'Metin oluşturulamadı: $error';
  }

  @override
  String get exportEmpty => 'Bu dönemde kaydedilmiş set yok';

  @override
  String get copy => 'Kopyala';

  @override
  String get share => 'Paylaş';

  @override
  String get exMyWorkouts => '## Antrenmanlarım';

  @override
  String exPeriod(String from, String to, int count) {
    return 'Dönem: $from–$to, antrenman sayısı: $count';
  }

  @override
  String get exCompare => '## En iyi setlerin karşılaştırması';

  @override
  String exOnce(String name, String value) {
    return '- $name: bir kez yaptım, $value';
  }

  @override
  String exWasNow(
    String name,
    String before,
    String beforeDate,
    String now,
    String nowDate,
  ) {
    return '- $name: önce $before ($beforeDate), şimdi $now ($nowDate)';
  }

  @override
  String get exMyPlan => '## Haftalık planım';

  @override
  String exPrompt(String step) {
    return 'Sen deneyimli bir kuvvet antrenörüsün. Aşağıda antrenman günlüğümden kayıtlar var. Bunları incele ve sonraki antrenmanlarımı planlamama yardım et.\n\nKayıtlar nasıl okunur:\n- 50×12, 50 kg ile 12 tekrar demek; setler yaptığım sırayla yazılı\n- tek bir sayı (15) ağırlıksız tekrar demek, 1:30 ise setin süresi\n- dambıllarda genelde tek dambılın ağırlığı yazılı\n- vücut ağırlığı egzersizlerinde (barfiks, şınav) sadece ek ağırlık yazılı: 10×8, vücut ağırlığına ek 10 kg demek\n\nMadde madde, kısa ve kayıtlardaki sayılarla cevap ver:\n1. Neler gelişiyor.\n2. Nerede takıldım veya geriledim, olası nedenleri neler.\n3. Sonraki antrenmanda ne yapmalıyım: her egzersiz için ağırlık, set ve tekrar. Ağırlığı $step kg adımlarla değiştir.\n4. En çok fark yaratacak tek değişiklik.\n\nKurallar:\n- Sadece kayıtlara dayan. Sonuç çıkarmak için veri azsa bunu söyle.\n- Setten sete tekrarların düşmesini hesaba kat: bu yorgunluk belirtisidir, mutlaka gerileme değildir.\n- Yaşımı, kilomu, uykumu, beslenmemi ve sakatlıklarımı bilmiyorsun. Tavsiyen bunlara bağlıysa sonunda bana en fazla üç soru sor.\n';
  }

  @override
  String get chooseLanguage => 'Dilini seç';

  @override
  String get chooseTheme => 'Temanı seç';

  @override
  String get changeLater => 'Bunu sonra ayarlardan değiştirebilirsin';

  @override
  String get getStarted => 'Başla';

  @override
  String get tipsTitle => 'Nasıl kullanılır';

  @override
  String get tipsSubtitle => 'Sadece üç adım';

  @override
  String get tipPlanTitle => 'Plan yap';

  @override
  String get tipPlanText =>
      'Üstteki kaleme dokun. Örneğin: pazartesi göğüs, çarşamba bacak';

  @override
  String get tipSetTitle => 'Salonda kaydet';

  @override
  String get tipSetText => 'Günü aç. Seti bitirdin mi? Artıya dokun';

  @override
  String get tipProgressTitle => 'Gelişimini izle';

  @override
  String get tipProgressText =>
      'Alttaki “İlerleme” düğmesi. Örneğin: 40 kg’dı, şimdi 50 kg';

  @override
  String get tipSettingsTitle => 'Kendine göre ayarla';

  @override
  String get tipSettingsText =>
      'Üstteki dişliye dokun. Temayı, renkleri, dili, ağırlık adımını ve dinlenme süresini değiştirebilir, antrenmanlarının yedeğini alabilirsin';

  @override
  String get appIcon => 'Uygulama simgesi';

  @override
  String get appIconHint =>
      'Ana ekrandaki simge birkaç saniye içinde değişir. Bazı telefonlarda uygulama bir kez kapanabilir, bu normaldir';

  @override
  String get iconDumbbell => 'Dambıl';

  @override
  String get iconKettlebell => 'Kettlebell';

  @override
  String get iconShaker => 'Shaker';

  @override
  String get iconProgress => 'İlerleme';

  @override
  String get iconChecklist => 'Kontrol listesi';

  @override
  String get iconAthlete => 'Atlet';
}
