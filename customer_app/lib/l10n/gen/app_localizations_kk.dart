// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get appName => 'brewclub';

  @override
  String get appTagline => 'COFFEE SUBSCRIPTION';

  @override
  String get actionNext => 'Келесі';

  @override
  String get actionStart => 'Бастау';

  @override
  String get actionSkip => 'Өткізіп жіберу';

  @override
  String get actionBack => 'Артқа';

  @override
  String get actionSave => 'Сақтау';

  @override
  String get actionCancel => 'Болдырмау';

  @override
  String get actionRetry => 'Қайталау';

  @override
  String get actionConfirm => 'Растау';

  @override
  String get actionClose => 'Жабу';

  @override
  String get actionDelete => 'Жою';

  @override
  String get errorGeneric => 'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get errorNetwork => 'Сервермен байланыс жоқ';

  @override
  String get onb1Title => 'Күн сайын кофе';

  @override
  String get onb1Body =>
      'Бір жазылыммен қаланың үздік кофеханаларында айына 23 шыныаяққа дейін.';

  @override
  String get onb2Title => 'Тек QR көрсетіңіз';

  @override
  String get onb2Body =>
      'Бариста кодыңызды сканерлейді — кофеңіз дайындала бастайды. Қолма-қол ақшасыз.';

  @override
  String get onb3Title => 'Жақын жердегі кофеханалар';

  @override
  String get onb3Body =>
      'Жұмыс кестесі мен пікірлері бар серіктес кофеханалардың картасы.';

  @override
  String get authWelcomeTitle => 'Қош\nкелдіңіз';

  @override
  String get authWelcomeSubtitle => 'Қазақстандағы жазылым бойынша кофе';

  @override
  String get authLogin => 'Кіру';

  @override
  String get authRegister => 'Тіркелу';

  @override
  String get authTerms =>
      'Жалғастыра отырып, сіз қолдану шарттарымен келісесіз';

  @override
  String get phoneTitle => 'Телефон нөмірі';

  @override
  String get phoneSubtitle => 'Растау кодын WhatsApp-қа жібереміз';

  @override
  String get phoneLabel => 'Телефон нөмірі';

  @override
  String get phoneGetCode => 'WhatsApp арқылы код алу';

  @override
  String get otpTitle => 'WhatsApp-тағы код';

  @override
  String otpSubtitle(String phone) {
    return '$phone нөміріне 4 таңбалы код жіберілді';
  }

  @override
  String otpResendIn(int seconds) {
    return '$seconds секундтан кейін қайта жіберу';
  }

  @override
  String get otpResend => 'Кодты қайта жіберу';

  @override
  String get otpSent => 'Код жіберілді';

  @override
  String get regTitle => 'Тіркелу';

  @override
  String get regSubtitle => 'Өзіңіз туралы аздап айтып беріңіз';

  @override
  String get regNameLabel => 'Аты';

  @override
  String get regNameHint => 'Атыңыз';

  @override
  String get regGenderLabel => 'Жынысы';

  @override
  String get genderMale => 'Ер';

  @override
  String get genderFemale => 'Әйел';

  @override
  String get regCityLabel => 'Қала';

  @override
  String get regCityHint => 'Қаланы таңдаңыз';

  @override
  String get regCityAuto => 'Автоматты түрде анықтау';

  @override
  String get regLanguageLabel => 'Тіл';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageKazakh => 'Қазақша';

  @override
  String get regSubmit => 'Аккаунт құру';

  @override
  String get cityResolveFailed => 'Қаланы анықтау мүмкін болмады';

  @override
  String get locationPermissionDenied => 'Геолокацияға рұқсат жоқ';

  @override
  String get tabCafes => 'Кофеханалар';

  @override
  String get tabSubscription => 'Жазылым';

  @override
  String get tabQr => 'QR';

  @override
  String get tabCoffee => 'Кофе';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get cafesOverline => 'ЖАҚЫН ЖЕРДЕГІ КОФЕХАНАЛАР';

  @override
  String get searchHint => 'Кофеханаларды іздеу';

  @override
  String get filterAll => 'Барлығы';

  @override
  String get filterOpen => 'Ашық';

  @override
  String get filterTop => 'Топ 4.7+';

  @override
  String get filterFavorites => 'Таңдаулылар';

  @override
  String get open => 'Ашық';

  @override
  String get closed => 'Жабық';

  @override
  String reviewsCount(int count) {
    return '$count пікір';
  }

  @override
  String distanceKm(String km) {
    return '$km км';
  }

  @override
  String get emptyCafes => 'Кофеханалар табылмады';

  @override
  String get cafeMenu => 'Мәзір';

  @override
  String get cafeHours => 'Жұмыс уақыты';

  @override
  String get cafeReviews => 'Пікірлер';

  @override
  String get leaveReview => 'Пікір қалдыру';

  @override
  String get yourReview => 'Сіздің пікіріңіз';

  @override
  String get reviewHint => 'Кофехана туралы айтып беріңіз';

  @override
  String get reviewSend => 'Жіберу';

  @override
  String get reviewSaved => 'Пікір сақталды';

  @override
  String get noReviews => 'Әзірге пікір жоқ';

  @override
  String get menuEmpty => 'Мәзір бос';

  @override
  String get dayClosed => 'Демалыс';

  @override
  String get day1 => 'Дүйсенбі';

  @override
  String get day2 => 'Сейсенбі';

  @override
  String get day3 => 'Сәрсенбі';

  @override
  String get day4 => 'Бейсенбі';

  @override
  String get day5 => 'Жұма';

  @override
  String get day6 => 'Сенбі';

  @override
  String get day7 => 'Жексенбі';

  @override
  String get categoryCoffee => 'Кофе';

  @override
  String get categoryTea => 'Шай';

  @override
  String get categoryOther => 'Басқа';

  @override
  String extraCharge(int amount) {
    return '+$amount ₸';
  }

  @override
  String volumeMl(int ml) {
    return '$ml мл';
  }

  @override
  String get includedInSubscription => 'Жазылым бойынша';

  @override
  String get subOverline => 'МЕНІҢ ЖАЗЫЛЫМЫМ';

  @override
  String get subTitle => 'Жазылым';

  @override
  String get subActive => 'БЕЛСЕНДІ ЖАЗЫЛЫМ';

  @override
  String get subNoneTitle => 'Белсенді жазылым жоқ';

  @override
  String get subNoneBody =>
      'Жоспарды таңдап, сүйікті кофеханаларыңызда күн сайын кофе алыңыз';

  @override
  String coffeesPerMonth(int count) {
    return 'айына $count кофе';
  }

  @override
  String get pricePerMonth => 'айына';

  @override
  String subValidUntil(String date) {
    return '$date дейін жарамды';
  }

  @override
  String usedOfTotal(int used, int total) {
    return '$total ішінен $used пайдаланылды';
  }

  @override
  String get subBuy => 'Төлеу';

  @override
  String get subExtend => 'Ұзарту';

  @override
  String get subPlansTitle => 'Жоспарлар';

  @override
  String get autoRenew => 'Автоұзарту';

  @override
  String get autoRenewBody => 'Жазылымды автоматты түрде ұзарту';

  @override
  String get checkoutTitle => 'Төлем';

  @override
  String get checkoutMockNote => 'Демо-төлем: жазылым бірден іске қосылады';

  @override
  String checkoutPay(String price) {
    return '$price ₸ төлеу';
  }

  @override
  String get checkoutSuccessTitle => 'Жазылым белсенді!';

  @override
  String get checkoutSuccessBody => 'Кофеңіз дәмді болсын ☕';

  @override
  String get paymentHistoryTodo => 'Төлемдер тарихы жақында пайда болады';

  @override
  String get qrOverline => 'МЕНІҢ QR-КОДЫМ';

  @override
  String get qrTitle => 'Баристаға көрсетіңіз';

  @override
  String get qrOneTime => 'БІР РЕТТІК КОД';

  @override
  String get qrRefreshEvery => 'Әр 30 секунд сайын жаңарады';

  @override
  String get qrOneTimeCode => 'Код бір реттік';

  @override
  String qrRefreshIn(int seconds) {
    return '$seconds секундтан кейін жаңарады';
  }

  @override
  String get qrHint =>
      'Бариста QR-кодыңызды қолданба арқылы сканерлейді. Бір кофе — бір скан.';

  @override
  String get qrLockedTitle => 'QR қолжетімсіз';

  @override
  String get qrLockedBody => 'QR-код арқылы кофе алу үшін жазылым рәсімдеңіз';

  @override
  String get qrLockedCta => 'Жазылым рәсімдеу';

  @override
  String get coffeeRedeemed => 'Кофе есептелді ☕';

  @override
  String get coffeeOverline => 'МЕНІҢ КОФЕМ';

  @override
  String get coffeeTitle => 'Жазылым есептегіші';

  @override
  String ofTotalLeft(int total) {
    return '$total ішінен қалды';
  }

  @override
  String get todayOverline => 'БҮГІН';

  @override
  String get slotUsed => 'Пайдаланылды';

  @override
  String get slotAvailable => 'Қолжетімді';

  @override
  String get dailyLimitNote => 'Лимит: жұмыс күндері күніне 2 кофе';

  @override
  String get notWorkday => 'Бүгін демалыс — жазылым жұмыс күндері жарамды';

  @override
  String get statUsed => 'Пайдаланылды';

  @override
  String get statLeft => 'Қалды';

  @override
  String get statDaysLeft => 'Аяқталуға дейінгі күндер';

  @override
  String get statCafesVisited => 'Барған кофеханалар';

  @override
  String get statStreak => 'Қатарынан күндер';

  @override
  String get historyTitle => 'Тарих';

  @override
  String get historyEmpty => 'Әзірге жазбалар жоқ';

  @override
  String get profileOverline => 'ПРОФИЛЬ';

  @override
  String get editProfile => 'Деректерді өзгерту';

  @override
  String get editProfileSub => 'Аты, жынысы, қала';

  @override
  String get language => 'Тіл';

  @override
  String get support => 'Қолдау қызметі';

  @override
  String get termsOfUse => 'Қолдану шарттары';

  @override
  String get privacyPolicy => 'Құпиялылық саясаты';

  @override
  String get logout => 'Шығу';

  @override
  String get logoutConfirmTitle => 'Аккаунттан шығу керек пе?';

  @override
  String get logoutConfirmBody => 'Телефон нөмірі арқылы қайта кіре аласыз';

  @override
  String get deleteAccount => 'Аккаунтты жою';

  @override
  String get deleteConfirmTitle => 'Аккаунтты жою керек пе?';

  @override
  String get deleteConfirmBody => 'Барлық деректер қайтарымсыз жойылады';

  @override
  String get deleteConfirmFinalTitle => 'Сенімдісіз бе?';

  @override
  String get deleteConfirmFinalBody => 'Бұл әрекетті болдырмау мүмкін емес';

  @override
  String get profileSaved => 'Деректер сақталды';

  @override
  String get errOtpInvalid => 'Код қате';

  @override
  String get errOtpExpired => 'Кодтың мерзімі өтті, жаңасын сұраңыз';

  @override
  String get errOtpTooManyAttempts => 'Әрекеттер тым көп, жаңа код сұраңыз';

  @override
  String get errOtpResendCooldown => 'Қайта жіберу алдында сәл күтіңіз';

  @override
  String get errNoSubscription => 'Белсенді жазылым жоқ';

  @override
  String get errSubscriptionExpired => 'Жазылым мерзімі өтті';

  @override
  String get errDailyLimitReached => 'Күндік лимит таусылды';

  @override
  String get errNotAWorkday => 'Жазылым тек жұмыс күндері жарамды';

  @override
  String get errNoCoffeesLeft => 'Жазылымдағы кофе таусылды';

  @override
  String get errQrExpired => 'QR-кодтың мерзімі өтті, оны жаңартыңыз';

  @override
  String get errQrAlreadyUsed => 'QR-код қолданылып қойған';

  @override
  String get errUnauthorized => 'Сессия мерзімі өтті, қайта кіріңіз';
}
