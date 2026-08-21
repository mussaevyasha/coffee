// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'brewclub';

  @override
  String get appTagline => 'COFFEE SUBSCRIPTION';

  @override
  String get actionNext => 'Далее';

  @override
  String get actionStart => 'Начать';

  @override
  String get actionSkip => 'Пропустить';

  @override
  String get actionBack => 'Назад';

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionRetry => 'Повторить';

  @override
  String get actionConfirm => 'Подтвердить';

  @override
  String get actionClose => 'Закрыть';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get errorGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get errorNetwork => 'Нет соединения с сервером';

  @override
  String get onb1Title => 'Кофе каждый день';

  @override
  String get onb1Body =>
      'До 23 чашек в месяц в лучших кофейнях города — по одной подписке.';

  @override
  String get onb2Title => 'Просто покажи QR';

  @override
  String get onb2Body =>
      'Бариста сканирует ваш код — и кофе уже готовится. Без наличных.';

  @override
  String get onb3Title => 'Кофейни рядом';

  @override
  String get onb3Body =>
      'Карта ближайших партнёрских кофеен с режимом работы и отзывами.';

  @override
  String get authWelcomeTitle => 'Добро\nпожаловать';

  @override
  String get authWelcomeSubtitle => 'Кофе по подписке в Казахстане';

  @override
  String get authLogin => 'Войти';

  @override
  String get authRegister => 'Зарегистрироваться';

  @override
  String get authTerms => 'Нажимая, вы соглашаетесь с условиями использования';

  @override
  String get phoneTitle => 'Номер телефона';

  @override
  String get phoneSubtitle => 'Отправим код подтверждения в WhatsApp';

  @override
  String get phoneLabel => 'Номер телефона';

  @override
  String get phoneGetCode => 'Получить код в WhatsApp';

  @override
  String get otpTitle => 'Код из WhatsApp';

  @override
  String otpSubtitle(String phone) {
    return 'Отправили 4-значный код на $phone';
  }

  @override
  String otpResendIn(int seconds) {
    return 'Отправить повторно через $seconds сек';
  }

  @override
  String get otpResend => 'Отправить код повторно';

  @override
  String get otpSent => 'Код отправлен';

  @override
  String get regTitle => 'Регистрация';

  @override
  String get regSubtitle => 'Расскажите немного о себе';

  @override
  String get regNameLabel => 'Имя';

  @override
  String get regNameHint => 'Ваше имя';

  @override
  String get regGenderLabel => 'Пол';

  @override
  String get genderMale => 'Мужской';

  @override
  String get genderFemale => 'Женский';

  @override
  String get regCityLabel => 'Город';

  @override
  String get regCityHint => 'Выберите город';

  @override
  String get regCityAuto => 'Определить автоматически';

  @override
  String get regLanguageLabel => 'Язык';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageKazakh => 'Қазақша';

  @override
  String get regSubmit => 'Создать аккаунт';

  @override
  String get cityResolveFailed => 'Не удалось определить город';

  @override
  String get locationPermissionDenied => 'Нет доступа к геолокации';

  @override
  String get tabCafes => 'Кофейни';

  @override
  String get tabSubscription => 'Подписка';

  @override
  String get tabQr => 'QR';

  @override
  String get tabCoffee => 'Кофе';

  @override
  String get tabProfile => 'Профиль';

  @override
  String get cafesOverline => 'КОФЕЙНИ РЯДОМ';

  @override
  String get searchHint => 'Поиск кофеен';

  @override
  String get filterAll => 'Все';

  @override
  String get filterOpen => 'Открыто';

  @override
  String get filterTop => 'Топ 4.7+';

  @override
  String get filterFavorites => 'Избранные';

  @override
  String get open => 'Открыто';

  @override
  String get closed => 'Закрыто';

  @override
  String reviewsCount(int count) {
    return '$count отзывов';
  }

  @override
  String distanceKm(String km) {
    return '$km км';
  }

  @override
  String get emptyCafes => 'Кофейни не найдены';

  @override
  String get cafeMenu => 'Меню';

  @override
  String get cafeHours => 'Часы работы';

  @override
  String get cafeReviews => 'Отзывы';

  @override
  String get leaveReview => 'Оставить отзыв';

  @override
  String get yourReview => 'Ваш отзыв';

  @override
  String get reviewHint => 'Расскажите о кофейне';

  @override
  String get reviewSend => 'Отправить';

  @override
  String get reviewSaved => 'Отзыв сохранён';

  @override
  String get noReviews => 'Пока нет отзывов';

  @override
  String get menuEmpty => 'Меню пусто';

  @override
  String get dayClosed => 'Выходной';

  @override
  String get day1 => 'Понедельник';

  @override
  String get day2 => 'Вторник';

  @override
  String get day3 => 'Среда';

  @override
  String get day4 => 'Четверг';

  @override
  String get day5 => 'Пятница';

  @override
  String get day6 => 'Суббота';

  @override
  String get day7 => 'Воскресенье';

  @override
  String get categoryCoffee => 'Кофе';

  @override
  String get categoryTea => 'Чай';

  @override
  String get categoryOther => 'Другое';

  @override
  String extraCharge(int amount) {
    return '+$amount ₸';
  }

  @override
  String volumeMl(int ml) {
    return '$ml мл';
  }

  @override
  String get includedInSubscription => 'По подписке';

  @override
  String get subOverline => 'МОЯ ПОДПИСКА';

  @override
  String get subTitle => 'Подписка';

  @override
  String get subActive => 'АКТИВНАЯ ПОДПИСКА';

  @override
  String get subNoneTitle => 'Нет активной подписки';

  @override
  String get subNoneBody =>
      'Выберите план и получайте кофе каждый день в любимых кофейнях';

  @override
  String coffeesPerMonth(int count) {
    return '$count кофе в месяц';
  }

  @override
  String get pricePerMonth => 'в месяц';

  @override
  String subValidUntil(String date) {
    return 'Действует до $date';
  }

  @override
  String usedOfTotal(int used, int total) {
    return '$used из $total использовано';
  }

  @override
  String get subBuy => 'Оплатить';

  @override
  String get subExtend => 'Продлить';

  @override
  String get subPlansTitle => 'Планы';

  @override
  String get autoRenew => 'Автопродление';

  @override
  String get autoRenewBody => 'Продлевать подписку автоматически';

  @override
  String get checkoutTitle => 'Оплата';

  @override
  String get checkoutMockNote => 'Демо-оплата: подписка активируется мгновенно';

  @override
  String checkoutPay(String price) {
    return 'Оплатить $price ₸';
  }

  @override
  String get checkoutSuccessTitle => 'Подписка активна!';

  @override
  String get checkoutSuccessBody => 'Приятного кофе ☕';

  @override
  String get paymentHistoryTodo => 'История платежей скоро появится';

  @override
  String get qrOverline => 'МОЙ QR-КОД';

  @override
  String get qrTitle => 'Покажи бариста';

  @override
  String get qrOneTime => 'РАЗОВЫЙ КОД';

  @override
  String get qrRefreshEvery => 'Обновляется каждые 30 секунд';

  @override
  String get qrOneTimeCode => 'Код одноразовый';

  @override
  String qrRefreshIn(int seconds) {
    return 'Обновится через $seconds сек';
  }

  @override
  String get qrHint =>
      'Бариста сканирует ваш QR через приложение. Один кофе — один скан.';

  @override
  String get qrLockedTitle => 'QR недоступен';

  @override
  String get qrLockedBody =>
      'Оформите подписку, чтобы получать кофе по QR-коду';

  @override
  String get qrLockedCta => 'Оформить подписку';

  @override
  String get coffeeRedeemed => 'Кофе засчитан ☕';

  @override
  String get coffeeOverline => 'МОИ КОФЕ';

  @override
  String get coffeeTitle => 'Счётчик подписки';

  @override
  String ofTotalLeft(int total) {
    return 'из $total осталось';
  }

  @override
  String get todayOverline => 'СЕГОДНЯ';

  @override
  String get slotUsed => 'Использован';

  @override
  String get slotAvailable => 'Доступен';

  @override
  String get dailyLimitNote => 'Лимит: 2 кофе в день в рабочие дни';

  @override
  String get notWorkday => 'Сегодня выходной — подписка действует в будни';

  @override
  String get statUsed => 'Использовано';

  @override
  String get statLeft => 'Осталось';

  @override
  String get statDaysLeft => 'Дней до конца';

  @override
  String get statCafesVisited => 'Кофеен посещено';

  @override
  String get statStreak => 'Дней подряд';

  @override
  String get historyTitle => 'История';

  @override
  String get historyEmpty => 'Пока нет списаний';

  @override
  String get profileOverline => 'ПРОФИЛЬ';

  @override
  String get editProfile => 'Изменить данные';

  @override
  String get editProfileSub => 'Имя, пол, город';

  @override
  String get language => 'Язык';

  @override
  String get support => 'Поддержка';

  @override
  String get termsOfUse => 'Условия использования';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get logout => 'Выйти';

  @override
  String get logoutConfirmTitle => 'Выйти из аккаунта?';

  @override
  String get logoutConfirmBody => 'Вы сможете войти снова по номеру телефона';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteConfirmTitle => 'Удалить аккаунт?';

  @override
  String get deleteConfirmBody => 'Все данные будут удалены безвозвратно';

  @override
  String get deleteConfirmFinalTitle => 'Вы уверены?';

  @override
  String get deleteConfirmFinalBody => 'Это действие нельзя отменить';

  @override
  String get profileSaved => 'Данные сохранены';

  @override
  String get errOtpInvalid => 'Неверный код';

  @override
  String get errOtpExpired => 'Код истёк, запросите новый';

  @override
  String get errOtpTooManyAttempts =>
      'Слишком много попыток, запросите новый код';

  @override
  String get errOtpResendCooldown => 'Подождите перед повторной отправкой';

  @override
  String get errNoSubscription => 'Нет активной подписки';

  @override
  String get errSubscriptionExpired => 'Подписка истекла';

  @override
  String get errDailyLimitReached => 'Дневной лимит исчерпан';

  @override
  String get errNotAWorkday => 'Подписка действует только в будни';

  @override
  String get errNoCoffeesLeft => 'Кофе в подписке закончились';

  @override
  String get errQrExpired => 'QR-код истёк, обновите его';

  @override
  String get errQrAlreadyUsed => 'QR-код уже использован';

  @override
  String get errUnauthorized => 'Сессия истекла, войдите заново';
}
