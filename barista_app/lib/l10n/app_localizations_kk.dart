// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get appTitle => 'brewclub staff';

  @override
  String get loginTitle => 'Бариста кірісі';

  @override
  String get loginSubtitle => 'Жазылым бойынша тапсырыс қабылдау үшін кіріңіз';

  @override
  String get phoneLabel => 'Телефон нөмірі';

  @override
  String get passwordLabel => 'Құпиясөз';

  @override
  String get loginButton => 'Кіру';

  @override
  String get loginFailed => 'Нөмір немесе құпиясөз қате';

  @override
  String get fieldRequired => 'Өрісті толтырыңыз';

  @override
  String get tabShift => 'Ауысым';

  @override
  String get tabScan => 'Скан';

  @override
  String get tabMenu => 'Мәзір';

  @override
  String get shiftTitle => 'Ауысым';

  @override
  String get todayCount => 'Бүгін берілді';

  @override
  String get shiftEmpty => 'Бүгін әзірге кофе берілген жоқ';

  @override
  String get shiftEmptyHint =>
      'Алғашқы кофені беру үшін клиенттің QR-кодын сканерлеңіз';

  @override
  String get statusConfirmed => 'Расталды';

  @override
  String get statusPending => 'Күтуде';

  @override
  String get statusCancelled => 'Бас тартылды';

  @override
  String get statusExpired => 'Мерзімі өтті';

  @override
  String get scanHint => 'Камераны клиенттің QR-кодына бағыттаңыз';

  @override
  String get scanProcessing => 'QR-код тексерілуде…';

  @override
  String allowanceToday(int used, int limit) {
    return 'Бүгін $used / $limit';
  }

  @override
  String coffeesLeft(int count) {
    return 'Қалғаны: $count';
  }

  @override
  String get chooseDrink => 'Сусынды таңдаңыз';

  @override
  String get confirmButton => 'Растау';

  @override
  String get cancelButton => 'Бас тарту';

  @override
  String extraChargeValue(int amount) {
    return '+$amount ₸';
  }

  @override
  String volumeMlValue(int volume) {
    return '$volume мл';
  }

  @override
  String get successTitle => 'Кофе есептелді';

  @override
  String get scanAgain => 'Тағы сканерлеу';

  @override
  String get errorTitle => 'Сәтсіз аяқталды';

  @override
  String get retryButton => 'Қайталау';

  @override
  String get closeButton => 'Жабу';

  @override
  String get errQrExpired =>
      'QR-код мерзімі өтті. Клиенттен экрандағы кодты жаңартуын сұраңыз.';

  @override
  String get errQrAlreadyUsed =>
      'Бұл QR-код бұрын қолданылған. Клиенттен кодты жаңартуын сұраңыз.';

  @override
  String get errNoSubscription => 'Клиенттің белсенді жазылымы жоқ.';

  @override
  String get errSubscriptionExpired => 'Клиенттің жазылым мерзімі аяқталған.';

  @override
  String get errDailyLimitReached => 'Күндік лимит таусылды: күніне 2 кофе.';

  @override
  String get errNotAWorkday => 'Жазылым тек жұмыс күндері жарамды.';

  @override
  String get errNoCoffeesLeft => 'Жазылымда кофе қалмаған.';

  @override
  String get errQrInvalid => 'QR-кодты тану мүмкін болмады.';

  @override
  String get errNetwork => 'Сервермен байланыс жоқ. Интернетті тексеріңіз.';

  @override
  String get errUnknown => 'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get menuTitle => 'Мәзір';

  @override
  String get cafeSection => 'Кофехана';

  @override
  String get menuSection => 'Мәзір позициялары';

  @override
  String get menuEmpty => 'Мәзір бос. Алғашқы позицияны қосыңыз.';

  @override
  String get addMenuItem => 'Позиция қосу';

  @override
  String get editMenuItem => 'Позицияны өзгерту';

  @override
  String get nameRuLabel => 'Атауы (орысша)';

  @override
  String get nameKkLabel => 'Атауы (қазақша)';

  @override
  String get categoryLabel => 'Санат';

  @override
  String get categoryCoffee => 'Кофе';

  @override
  String get categoryTea => 'Шай';

  @override
  String get categoryOther => 'Басқа';

  @override
  String get volumeLabel => 'Көлемі, мл';

  @override
  String get extraChargeLabel => 'Қосымша ақы, ₸';

  @override
  String get saveButton => 'Сақтау';

  @override
  String get deleteButton => 'Жою';

  @override
  String get deleteConfirmTitle => 'Позицияны жою керек пе?';

  @override
  String deleteConfirmBody(String name) {
    return '«$name» мәзірден біржола жойылады.';
  }

  @override
  String get languageLabel => 'Тіл';

  @override
  String get languageRu => 'Русский';

  @override
  String get languageKk => 'Қазақша';

  @override
  String get logoutButton => 'Шығу';

  @override
  String get logoutConfirmTitle => 'Аккаунттан шығу керек пе?';

  @override
  String get logoutConfirmBody =>
      'Қайта кіру үшін нөмір мен құпиясөз қажет болады.';
}
