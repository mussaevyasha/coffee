import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_kk.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @appName.
  ///
  /// In ru, this message translates to:
  /// **'brewclub'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In ru, this message translates to:
  /// **'COFFEE SUBSCRIPTION'**
  String get appTagline;

  /// No description provided for @actionNext.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get actionNext;

  /// No description provided for @actionStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get actionStart;

  /// No description provided for @actionSkip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get actionSkip;

  /// No description provided for @actionBack.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get actionBack;

  /// No description provided for @actionSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get actionRetry;

  /// No description provided for @actionConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get actionConfirm;

  /// No description provided for @actionClose.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get actionClose;

  /// No description provided for @actionDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get actionDelete;

  /// No description provided for @errorGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так. Попробуйте ещё раз.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Нет соединения с сервером'**
  String get errorNetwork;

  /// No description provided for @onb1Title.
  ///
  /// In ru, this message translates to:
  /// **'Кофе каждый день'**
  String get onb1Title;

  /// No description provided for @onb1Body.
  ///
  /// In ru, this message translates to:
  /// **'До 23 чашек в месяц в лучших кофейнях города — по одной подписке.'**
  String get onb1Body;

  /// No description provided for @onb2Title.
  ///
  /// In ru, this message translates to:
  /// **'Просто покажи QR'**
  String get onb2Title;

  /// No description provided for @onb2Body.
  ///
  /// In ru, this message translates to:
  /// **'Бариста сканирует ваш код — и кофе уже готовится. Без наличных.'**
  String get onb2Body;

  /// No description provided for @onb3Title.
  ///
  /// In ru, this message translates to:
  /// **'Кофейни рядом'**
  String get onb3Title;

  /// No description provided for @onb3Body.
  ///
  /// In ru, this message translates to:
  /// **'Карта ближайших партнёрских кофеен с режимом работы и отзывами.'**
  String get onb3Body;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Добро\nпожаловать'**
  String get authWelcomeTitle;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Кофе по подписке в Казахстане'**
  String get authWelcomeSubtitle;

  /// No description provided for @authLogin.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get authRegister;

  /// No description provided for @authTerms.
  ///
  /// In ru, this message translates to:
  /// **'Нажимая, вы соглашаетесь с условиями использования'**
  String get authTerms;

  /// No description provided for @phoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneTitle;

  /// No description provided for @phoneSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Отправим код подтверждения в WhatsApp'**
  String get phoneSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneLabel;

  /// No description provided for @phoneGetCode.
  ///
  /// In ru, this message translates to:
  /// **'Получить код в WhatsApp'**
  String get phoneGetCode;

  /// No description provided for @otpTitle.
  ///
  /// In ru, this message translates to:
  /// **'Код из WhatsApp'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Отправили 4-значный код на {phone}'**
  String otpSubtitle(String phone);

  /// No description provided for @otpResendIn.
  ///
  /// In ru, this message translates to:
  /// **'Отправить повторно через {seconds} сек'**
  String otpResendIn(int seconds);

  /// No description provided for @otpResend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код повторно'**
  String get otpResend;

  /// No description provided for @otpSent.
  ///
  /// In ru, this message translates to:
  /// **'Код отправлен'**
  String get otpSent;

  /// No description provided for @regTitle.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get regTitle;

  /// No description provided for @regSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Расскажите немного о себе'**
  String get regSubtitle;

  /// No description provided for @regNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get regNameLabel;

  /// No description provided for @regNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Ваше имя'**
  String get regNameHint;

  /// No description provided for @regGenderLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пол'**
  String get regGenderLabel;

  /// No description provided for @genderMale.
  ///
  /// In ru, this message translates to:
  /// **'Мужской'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In ru, this message translates to:
  /// **'Женский'**
  String get genderFemale;

  /// No description provided for @regCityLabel.
  ///
  /// In ru, this message translates to:
  /// **'Город'**
  String get regCityLabel;

  /// No description provided for @regCityHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите город'**
  String get regCityHint;

  /// No description provided for @regCityAuto.
  ///
  /// In ru, this message translates to:
  /// **'Определить автоматически'**
  String get regCityAuto;

  /// No description provided for @regLanguageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get regLanguageLabel;

  /// No description provided for @languageRussian.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageKazakh.
  ///
  /// In ru, this message translates to:
  /// **'Қазақша'**
  String get languageKazakh;

  /// No description provided for @regSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Создать аккаунт'**
  String get regSubmit;

  /// No description provided for @cityResolveFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось определить город'**
  String get cityResolveFailed;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к геолокации'**
  String get locationPermissionDenied;

  /// No description provided for @tabCafes.
  ///
  /// In ru, this message translates to:
  /// **'Кофейни'**
  String get tabCafes;

  /// No description provided for @tabSubscription.
  ///
  /// In ru, this message translates to:
  /// **'Подписка'**
  String get tabSubscription;

  /// No description provided for @tabQr.
  ///
  /// In ru, this message translates to:
  /// **'QR'**
  String get tabQr;

  /// No description provided for @tabCoffee.
  ///
  /// In ru, this message translates to:
  /// **'Кофе'**
  String get tabCoffee;

  /// No description provided for @tabProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get tabProfile;

  /// No description provided for @cafesOverline.
  ///
  /// In ru, this message translates to:
  /// **'КОФЕЙНИ РЯДОМ'**
  String get cafesOverline;

  /// No description provided for @searchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск кофеен'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get filterAll;

  /// No description provided for @filterOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыто'**
  String get filterOpen;

  /// No description provided for @filterTop.
  ///
  /// In ru, this message translates to:
  /// **'Топ 4.7+'**
  String get filterTop;

  /// No description provided for @filterFavorites.
  ///
  /// In ru, this message translates to:
  /// **'Избранные'**
  String get filterFavorites;

  /// No description provided for @open.
  ///
  /// In ru, this message translates to:
  /// **'Открыто'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In ru, this message translates to:
  /// **'Закрыто'**
  String get closed;

  /// No description provided for @reviewsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count} отзывов'**
  String reviewsCount(int count);

  /// No description provided for @distanceKm.
  ///
  /// In ru, this message translates to:
  /// **'{km} км'**
  String distanceKm(String km);

  /// No description provided for @emptyCafes.
  ///
  /// In ru, this message translates to:
  /// **'Кофейни не найдены'**
  String get emptyCafes;

  /// No description provided for @cafeMenu.
  ///
  /// In ru, this message translates to:
  /// **'Меню'**
  String get cafeMenu;

  /// No description provided for @cafeHours.
  ///
  /// In ru, this message translates to:
  /// **'Часы работы'**
  String get cafeHours;

  /// No description provided for @cafeReviews.
  ///
  /// In ru, this message translates to:
  /// **'Отзывы'**
  String get cafeReviews;

  /// No description provided for @leaveReview.
  ///
  /// In ru, this message translates to:
  /// **'Оставить отзыв'**
  String get leaveReview;

  /// No description provided for @yourReview.
  ///
  /// In ru, this message translates to:
  /// **'Ваш отзыв'**
  String get yourReview;

  /// No description provided for @reviewHint.
  ///
  /// In ru, this message translates to:
  /// **'Расскажите о кофейне'**
  String get reviewHint;

  /// No description provided for @reviewSend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get reviewSend;

  /// No description provided for @reviewSaved.
  ///
  /// In ru, this message translates to:
  /// **'Отзыв сохранён'**
  String get reviewSaved;

  /// No description provided for @noReviews.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет отзывов'**
  String get noReviews;

  /// No description provided for @menuEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Меню пусто'**
  String get menuEmpty;

  /// No description provided for @dayClosed.
  ///
  /// In ru, this message translates to:
  /// **'Выходной'**
  String get dayClosed;

  /// No description provided for @day1.
  ///
  /// In ru, this message translates to:
  /// **'Понедельник'**
  String get day1;

  /// No description provided for @day2.
  ///
  /// In ru, this message translates to:
  /// **'Вторник'**
  String get day2;

  /// No description provided for @day3.
  ///
  /// In ru, this message translates to:
  /// **'Среда'**
  String get day3;

  /// No description provided for @day4.
  ///
  /// In ru, this message translates to:
  /// **'Четверг'**
  String get day4;

  /// No description provided for @day5.
  ///
  /// In ru, this message translates to:
  /// **'Пятница'**
  String get day5;

  /// No description provided for @day6.
  ///
  /// In ru, this message translates to:
  /// **'Суббота'**
  String get day6;

  /// No description provided for @day7.
  ///
  /// In ru, this message translates to:
  /// **'Воскресенье'**
  String get day7;

  /// No description provided for @categoryCoffee.
  ///
  /// In ru, this message translates to:
  /// **'Кофе'**
  String get categoryCoffee;

  /// No description provided for @categoryTea.
  ///
  /// In ru, this message translates to:
  /// **'Чай'**
  String get categoryTea;

  /// No description provided for @categoryOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get categoryOther;

  /// No description provided for @extraCharge.
  ///
  /// In ru, this message translates to:
  /// **'+{amount} ₸'**
  String extraCharge(int amount);

  /// No description provided for @volumeMl.
  ///
  /// In ru, this message translates to:
  /// **'{ml} мл'**
  String volumeMl(int ml);

  /// No description provided for @includedInSubscription.
  ///
  /// In ru, this message translates to:
  /// **'По подписке'**
  String get includedInSubscription;

  /// No description provided for @subOverline.
  ///
  /// In ru, this message translates to:
  /// **'МОЯ ПОДПИСКА'**
  String get subOverline;

  /// No description provided for @subTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подписка'**
  String get subTitle;

  /// No description provided for @subActive.
  ///
  /// In ru, this message translates to:
  /// **'АКТИВНАЯ ПОДПИСКА'**
  String get subActive;

  /// No description provided for @subNoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нет активной подписки'**
  String get subNoneTitle;

  /// No description provided for @subNoneBody.
  ///
  /// In ru, this message translates to:
  /// **'Выберите план и получайте кофе каждый день в любимых кофейнях'**
  String get subNoneBody;

  /// No description provided for @coffeesPerMonth.
  ///
  /// In ru, this message translates to:
  /// **'{count} кофе в месяц'**
  String coffeesPerMonth(int count);

  /// No description provided for @pricePerMonth.
  ///
  /// In ru, this message translates to:
  /// **'в месяц'**
  String get pricePerMonth;

  /// No description provided for @subValidUntil.
  ///
  /// In ru, this message translates to:
  /// **'Действует до {date}'**
  String subValidUntil(String date);

  /// No description provided for @usedOfTotal.
  ///
  /// In ru, this message translates to:
  /// **'{used} из {total} использовано'**
  String usedOfTotal(int used, int total);

  /// No description provided for @subBuy.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить'**
  String get subBuy;

  /// No description provided for @subExtend.
  ///
  /// In ru, this message translates to:
  /// **'Продлить'**
  String get subExtend;

  /// No description provided for @subPlansTitle.
  ///
  /// In ru, this message translates to:
  /// **'Планы'**
  String get subPlansTitle;

  /// No description provided for @autoRenew.
  ///
  /// In ru, this message translates to:
  /// **'Автопродление'**
  String get autoRenew;

  /// No description provided for @autoRenewBody.
  ///
  /// In ru, this message translates to:
  /// **'Продлевать подписку автоматически'**
  String get autoRenewBody;

  /// No description provided for @checkoutTitle.
  ///
  /// In ru, this message translates to:
  /// **'Оплата'**
  String get checkoutTitle;

  /// No description provided for @checkoutMockNote.
  ///
  /// In ru, this message translates to:
  /// **'Демо-оплата: подписка активируется мгновенно'**
  String get checkoutMockNote;

  /// No description provided for @checkoutPay.
  ///
  /// In ru, this message translates to:
  /// **'Оплатить {price} ₸'**
  String checkoutPay(String price);

  /// No description provided for @checkoutSuccessTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подписка активна!'**
  String get checkoutSuccessTitle;

  /// No description provided for @checkoutSuccessBody.
  ///
  /// In ru, this message translates to:
  /// **'Приятного кофе ☕'**
  String get checkoutSuccessBody;

  /// No description provided for @paymentHistoryTodo.
  ///
  /// In ru, this message translates to:
  /// **'История платежей скоро появится'**
  String get paymentHistoryTodo;

  /// No description provided for @qrOverline.
  ///
  /// In ru, this message translates to:
  /// **'МОЙ QR-КОД'**
  String get qrOverline;

  /// No description provided for @qrTitle.
  ///
  /// In ru, this message translates to:
  /// **'Покажи бариста'**
  String get qrTitle;

  /// No description provided for @qrOneTime.
  ///
  /// In ru, this message translates to:
  /// **'РАЗОВЫЙ КОД'**
  String get qrOneTime;

  /// No description provided for @qrRefreshEvery.
  ///
  /// In ru, this message translates to:
  /// **'Обновляется каждые 30 секунд'**
  String get qrRefreshEvery;

  /// No description provided for @qrOneTimeCode.
  ///
  /// In ru, this message translates to:
  /// **'Код одноразовый'**
  String get qrOneTimeCode;

  /// No description provided for @qrRefreshIn.
  ///
  /// In ru, this message translates to:
  /// **'Обновится через {seconds} сек'**
  String qrRefreshIn(int seconds);

  /// No description provided for @qrHint.
  ///
  /// In ru, this message translates to:
  /// **'Бариста сканирует ваш QR через приложение. Один кофе — один скан.'**
  String get qrHint;

  /// No description provided for @qrLockedTitle.
  ///
  /// In ru, this message translates to:
  /// **'QR недоступен'**
  String get qrLockedTitle;

  /// No description provided for @qrLockedBody.
  ///
  /// In ru, this message translates to:
  /// **'Оформите подписку, чтобы получать кофе по QR-коду'**
  String get qrLockedBody;

  /// No description provided for @qrLockedCta.
  ///
  /// In ru, this message translates to:
  /// **'Оформить подписку'**
  String get qrLockedCta;

  /// No description provided for @coffeeRedeemed.
  ///
  /// In ru, this message translates to:
  /// **'Кофе засчитан ☕'**
  String get coffeeRedeemed;

  /// No description provided for @coffeeOverline.
  ///
  /// In ru, this message translates to:
  /// **'МОИ КОФЕ'**
  String get coffeeOverline;

  /// No description provided for @coffeeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Счётчик подписки'**
  String get coffeeTitle;

  /// No description provided for @ofTotalLeft.
  ///
  /// In ru, this message translates to:
  /// **'из {total} осталось'**
  String ofTotalLeft(int total);

  /// No description provided for @todayOverline.
  ///
  /// In ru, this message translates to:
  /// **'СЕГОДНЯ'**
  String get todayOverline;

  /// No description provided for @slotUsed.
  ///
  /// In ru, this message translates to:
  /// **'Использован'**
  String get slotUsed;

  /// No description provided for @slotAvailable.
  ///
  /// In ru, this message translates to:
  /// **'Доступен'**
  String get slotAvailable;

  /// No description provided for @dailyLimitNote.
  ///
  /// In ru, this message translates to:
  /// **'Лимит: 2 кофе в день в рабочие дни'**
  String get dailyLimitNote;

  /// No description provided for @notWorkday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня выходной — подписка действует в будни'**
  String get notWorkday;

  /// No description provided for @statUsed.
  ///
  /// In ru, this message translates to:
  /// **'Использовано'**
  String get statUsed;

  /// No description provided for @statLeft.
  ///
  /// In ru, this message translates to:
  /// **'Осталось'**
  String get statLeft;

  /// No description provided for @statDaysLeft.
  ///
  /// In ru, this message translates to:
  /// **'Дней до конца'**
  String get statDaysLeft;

  /// No description provided for @statCafesVisited.
  ///
  /// In ru, this message translates to:
  /// **'Кофеен посещено'**
  String get statCafesVisited;

  /// No description provided for @statStreak.
  ///
  /// In ru, this message translates to:
  /// **'Дней подряд'**
  String get statStreak;

  /// No description provided for @historyTitle.
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет списаний'**
  String get historyEmpty;

  /// No description provided for @profileOverline.
  ///
  /// In ru, this message translates to:
  /// **'ПРОФИЛЬ'**
  String get profileOverline;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Изменить данные'**
  String get editProfile;

  /// No description provided for @editProfileSub.
  ///
  /// In ru, this message translates to:
  /// **'Имя, пол, город'**
  String get editProfileSub;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @support.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка'**
  String get support;

  /// No description provided for @termsOfUse.
  ///
  /// In ru, this message translates to:
  /// **'Условия использования'**
  String get termsOfUse;

  /// No description provided for @privacyPolicy.
  ///
  /// In ru, this message translates to:
  /// **'Политика конфиденциальности'**
  String get privacyPolicy;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In ru, this message translates to:
  /// **'Вы сможете войти снова по номеру телефона'**
  String get logoutConfirmBody;

  /// No description provided for @deleteAccount.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт'**
  String get deleteAccount;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In ru, this message translates to:
  /// **'Все данные будут удалены безвозвратно'**
  String get deleteConfirmBody;

  /// No description provided for @deleteConfirmFinalTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вы уверены?'**
  String get deleteConfirmFinalTitle;

  /// No description provided for @deleteConfirmFinalBody.
  ///
  /// In ru, this message translates to:
  /// **'Это действие нельзя отменить'**
  String get deleteConfirmFinalBody;

  /// No description provided for @profileSaved.
  ///
  /// In ru, this message translates to:
  /// **'Данные сохранены'**
  String get profileSaved;

  /// No description provided for @errOtpInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Неверный код'**
  String get errOtpInvalid;

  /// No description provided for @errOtpExpired.
  ///
  /// In ru, this message translates to:
  /// **'Код истёк, запросите новый'**
  String get errOtpExpired;

  /// No description provided for @errOtpTooManyAttempts.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток, запросите новый код'**
  String get errOtpTooManyAttempts;

  /// No description provided for @errOtpResendCooldown.
  ///
  /// In ru, this message translates to:
  /// **'Подождите перед повторной отправкой'**
  String get errOtpResendCooldown;

  /// No description provided for @errNoSubscription.
  ///
  /// In ru, this message translates to:
  /// **'Нет активной подписки'**
  String get errNoSubscription;

  /// No description provided for @errSubscriptionExpired.
  ///
  /// In ru, this message translates to:
  /// **'Подписка истекла'**
  String get errSubscriptionExpired;

  /// No description provided for @errDailyLimitReached.
  ///
  /// In ru, this message translates to:
  /// **'Дневной лимит исчерпан'**
  String get errDailyLimitReached;

  /// No description provided for @errNotAWorkday.
  ///
  /// In ru, this message translates to:
  /// **'Подписка действует только в будни'**
  String get errNotAWorkday;

  /// No description provided for @errNoCoffeesLeft.
  ///
  /// In ru, this message translates to:
  /// **'Кофе в подписке закончились'**
  String get errNoCoffeesLeft;

  /// No description provided for @errQrExpired.
  ///
  /// In ru, this message translates to:
  /// **'QR-код истёк, обновите его'**
  String get errQrExpired;

  /// No description provided for @errQrAlreadyUsed.
  ///
  /// In ru, this message translates to:
  /// **'QR-код уже использован'**
  String get errQrAlreadyUsed;

  /// No description provided for @errUnauthorized.
  ///
  /// In ru, this message translates to:
  /// **'Сессия истекла, войдите заново'**
  String get errUnauthorized;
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
      <String>['kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'kk':
      return AppLocalizationsKk();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
