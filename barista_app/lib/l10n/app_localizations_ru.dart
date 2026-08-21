// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'brewclub staff';

  @override
  String get loginTitle => 'Вход для бариста';

  @override
  String get loginSubtitle => 'Войдите, чтобы принимать заказы по подписке';

  @override
  String get phoneLabel => 'Номер телефона';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get loginButton => 'Войти';

  @override
  String get loginFailed => 'Неверный номер или пароль';

  @override
  String get fieldRequired => 'Заполните поле';

  @override
  String get tabShift => 'Смена';

  @override
  String get tabScan => 'Скан';

  @override
  String get tabMenu => 'Меню';

  @override
  String get shiftTitle => 'Смена';

  @override
  String get todayCount => 'Выдано сегодня';

  @override
  String get shiftEmpty => 'Сегодня ещё нет выдач';

  @override
  String get shiftEmptyHint =>
      'Отсканируйте QR-код клиента, чтобы выдать первый кофе';

  @override
  String get statusConfirmed => 'Подтверждено';

  @override
  String get statusPending => 'Ожидает';

  @override
  String get statusCancelled => 'Отменено';

  @override
  String get statusExpired => 'Истекло';

  @override
  String get scanHint => 'Наведите камеру на QR-код клиента';

  @override
  String get scanProcessing => 'Проверяем QR-код…';

  @override
  String allowanceToday(int used, int limit) {
    return 'Сегодня $used из $limit';
  }

  @override
  String coffeesLeft(int count) {
    return 'Осталось $count';
  }

  @override
  String get chooseDrink => 'Выберите напиток';

  @override
  String get confirmButton => 'Подтвердить';

  @override
  String get cancelButton => 'Отмена';

  @override
  String extraChargeValue(int amount) {
    return '+$amount ₸';
  }

  @override
  String volumeMlValue(int volume) {
    return '$volume мл';
  }

  @override
  String get successTitle => 'Кофе засчитан';

  @override
  String get scanAgain => 'Сканировать ещё';

  @override
  String get errorTitle => 'Не получилось';

  @override
  String get retryButton => 'Повторить';

  @override
  String get closeButton => 'Закрыть';

  @override
  String get errQrExpired =>
      'QR-код истёк. Попросите клиента обновить код на экране.';

  @override
  String get errQrAlreadyUsed =>
      'QR-код уже использован. Попросите клиента обновить код.';

  @override
  String get errNoSubscription => 'У клиента нет активной подписки.';

  @override
  String get errSubscriptionExpired => 'Подписка клиента истекла.';

  @override
  String get errDailyLimitReached => 'Дневной лимит исчерпан: 2 кофе в день.';

  @override
  String get errNotAWorkday => 'Подписка действует только в будние дни.';

  @override
  String get errNoCoffeesLeft => 'В подписке не осталось кофе.';

  @override
  String get errQrInvalid => 'Не удалось распознать QR-код.';

  @override
  String get errNetwork => 'Нет соединения с сервером. Проверьте интернет.';

  @override
  String get errUnknown => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get menuTitle => 'Меню';

  @override
  String get cafeSection => 'Кофейня';

  @override
  String get menuSection => 'Позиции меню';

  @override
  String get menuEmpty => 'Меню пусто. Добавьте первую позицию.';

  @override
  String get addMenuItem => 'Добавить позицию';

  @override
  String get editMenuItem => 'Изменить позицию';

  @override
  String get nameRuLabel => 'Название (рус)';

  @override
  String get nameKkLabel => 'Название (каз)';

  @override
  String get categoryLabel => 'Категория';

  @override
  String get categoryCoffee => 'Кофе';

  @override
  String get categoryTea => 'Чай';

  @override
  String get categoryOther => 'Другое';

  @override
  String get volumeLabel => 'Объём, мл';

  @override
  String get extraChargeLabel => 'Доплата, ₸';

  @override
  String get saveButton => 'Сохранить';

  @override
  String get deleteButton => 'Удалить';

  @override
  String get deleteConfirmTitle => 'Удалить позицию?';

  @override
  String deleteConfirmBody(String name) {
    return '«$name» будет удалена из меню без возможности восстановления.';
  }

  @override
  String get languageLabel => 'Язык';

  @override
  String get languageRu => 'Русский';

  @override
  String get languageKk => 'Қазақша';

  @override
  String get logoutButton => 'Выйти';

  @override
  String get logoutConfirmTitle => 'Выйти из аккаунта?';

  @override
  String get logoutConfirmBody => 'Для входа снова понадобятся номер и пароль.';
}
