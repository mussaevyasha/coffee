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
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'brewclub staff'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход для бариста'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы принимать заказы по подписке'**
  String get loginSubtitle;

  /// No description provided for @phoneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get phoneLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get loginButton;

  /// No description provided for @loginFailed.
  ///
  /// In ru, this message translates to:
  /// **'Неверный номер или пароль'**
  String get loginFailed;

  /// No description provided for @fieldRequired.
  ///
  /// In ru, this message translates to:
  /// **'Заполните поле'**
  String get fieldRequired;

  /// No description provided for @tabShift.
  ///
  /// In ru, this message translates to:
  /// **'Смена'**
  String get tabShift;

  /// No description provided for @tabScan.
  ///
  /// In ru, this message translates to:
  /// **'Скан'**
  String get tabScan;

  /// No description provided for @tabMenu.
  ///
  /// In ru, this message translates to:
  /// **'Меню'**
  String get tabMenu;

  /// No description provided for @shiftTitle.
  ///
  /// In ru, this message translates to:
  /// **'Смена'**
  String get shiftTitle;

  /// No description provided for @todayCount.
  ///
  /// In ru, this message translates to:
  /// **'Выдано сегодня'**
  String get todayCount;

  /// No description provided for @shiftEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня ещё нет выдач'**
  String get shiftEmpty;

  /// No description provided for @shiftEmptyHint.
  ///
  /// In ru, this message translates to:
  /// **'Отсканируйте QR-код клиента, чтобы выдать первый кофе'**
  String get shiftEmptyHint;

  /// No description provided for @statusConfirmed.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждено'**
  String get statusConfirmed;

  /// No description provided for @statusPending.
  ///
  /// In ru, this message translates to:
  /// **'Ожидает'**
  String get statusPending;

  /// No description provided for @statusCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Отменено'**
  String get statusCancelled;

  /// No description provided for @statusExpired.
  ///
  /// In ru, this message translates to:
  /// **'Истекло'**
  String get statusExpired;

  /// No description provided for @scanHint.
  ///
  /// In ru, this message translates to:
  /// **'Наведите камеру на QR-код клиента'**
  String get scanHint;

  /// No description provided for @scanProcessing.
  ///
  /// In ru, this message translates to:
  /// **'Проверяем QR-код…'**
  String get scanProcessing;

  /// No description provided for @allowanceToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня {used} из {limit}'**
  String allowanceToday(int used, int limit);

  /// No description provided for @coffeesLeft.
  ///
  /// In ru, this message translates to:
  /// **'Осталось {count}'**
  String coffeesLeft(int count);

  /// No description provided for @chooseDrink.
  ///
  /// In ru, this message translates to:
  /// **'Выберите напиток'**
  String get chooseDrink;

  /// No description provided for @confirmButton.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get confirmButton;

  /// No description provided for @cancelButton.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancelButton;

  /// No description provided for @extraChargeValue.
  ///
  /// In ru, this message translates to:
  /// **'+{amount} ₸'**
  String extraChargeValue(int amount);

  /// No description provided for @volumeMlValue.
  ///
  /// In ru, this message translates to:
  /// **'{volume} мл'**
  String volumeMlValue(int volume);

  /// No description provided for @successTitle.
  ///
  /// In ru, this message translates to:
  /// **'Кофе засчитан'**
  String get successTitle;

  /// No description provided for @scanAgain.
  ///
  /// In ru, this message translates to:
  /// **'Сканировать ещё'**
  String get scanAgain;

  /// No description provided for @errorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не получилось'**
  String get errorTitle;

  /// No description provided for @retryButton.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retryButton;

  /// No description provided for @closeButton.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get closeButton;

  /// No description provided for @errQrExpired.
  ///
  /// In ru, this message translates to:
  /// **'QR-код истёк. Попросите клиента обновить код на экране.'**
  String get errQrExpired;

  /// No description provided for @errQrAlreadyUsed.
  ///
  /// In ru, this message translates to:
  /// **'QR-код уже использован. Попросите клиента обновить код.'**
  String get errQrAlreadyUsed;

  /// No description provided for @errNoSubscription.
  ///
  /// In ru, this message translates to:
  /// **'У клиента нет активной подписки.'**
  String get errNoSubscription;

  /// No description provided for @errSubscriptionExpired.
  ///
  /// In ru, this message translates to:
  /// **'Подписка клиента истекла.'**
  String get errSubscriptionExpired;

  /// No description provided for @errDailyLimitReached.
  ///
  /// In ru, this message translates to:
  /// **'Дневной лимит исчерпан: 2 кофе в день.'**
  String get errDailyLimitReached;

  /// No description provided for @errNotAWorkday.
  ///
  /// In ru, this message translates to:
  /// **'Подписка действует только в будние дни.'**
  String get errNotAWorkday;

  /// No description provided for @errNoCoffeesLeft.
  ///
  /// In ru, this message translates to:
  /// **'В подписке не осталось кофе.'**
  String get errNoCoffeesLeft;

  /// No description provided for @errQrInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось распознать QR-код.'**
  String get errQrInvalid;

  /// No description provided for @errNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Нет соединения с сервером. Проверьте интернет.'**
  String get errNetwork;

  /// No description provided for @errUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так. Попробуйте ещё раз.'**
  String get errUnknown;

  /// No description provided for @menuTitle.
  ///
  /// In ru, this message translates to:
  /// **'Меню'**
  String get menuTitle;

  /// No description provided for @cafeSection.
  ///
  /// In ru, this message translates to:
  /// **'Кофейня'**
  String get cafeSection;

  /// No description provided for @menuSection.
  ///
  /// In ru, this message translates to:
  /// **'Позиции меню'**
  String get menuSection;

  /// No description provided for @menuEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Меню пусто. Добавьте первую позицию.'**
  String get menuEmpty;

  /// No description provided for @addMenuItem.
  ///
  /// In ru, this message translates to:
  /// **'Добавить позицию'**
  String get addMenuItem;

  /// No description provided for @editMenuItem.
  ///
  /// In ru, this message translates to:
  /// **'Изменить позицию'**
  String get editMenuItem;

  /// No description provided for @nameRuLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название (рус)'**
  String get nameRuLabel;

  /// No description provided for @nameKkLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название (каз)'**
  String get nameKkLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get categoryLabel;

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

  /// No description provided for @volumeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Объём, мл'**
  String get volumeLabel;

  /// No description provided for @extraChargeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Доплата, ₸'**
  String get extraChargeLabel;

  /// No description provided for @saveButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get saveButton;

  /// No description provided for @deleteButton.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get deleteButton;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить позицию?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In ru, this message translates to:
  /// **'«{name}» будет удалена из меню без возможности восстановления.'**
  String deleteConfirmBody(String name);

  /// No description provided for @languageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get languageLabel;

  /// No description provided for @languageRu.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get languageRu;

  /// No description provided for @languageKk.
  ///
  /// In ru, this message translates to:
  /// **'Қазақша'**
  String get languageKk;

  /// No description provided for @logoutButton.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logoutButton;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In ru, this message translates to:
  /// **'Для входа снова понадобятся номер и пароль.'**
  String get logoutConfirmBody;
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
