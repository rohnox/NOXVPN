// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get navHome => 'Главная';

  @override
  String get navServers => 'Серверы';

  @override
  String get navStats => 'Статистика';

  @override
  String get navRouting => 'Маршруты';

  @override
  String get navSettings => 'Настройки';

  @override
  String get homeBuy => 'Купить подписку';

  @override
  String get homeAddConfig => 'Добавить конфиг';

  @override
  String get homeConnectLabel => 'Подключить';

  @override
  String get homeConnecting => 'Подключение…';

  @override
  String get homeVerifying => 'Проверяем соединение…';

  @override
  String get homeDisconnecting => 'Отключение…';

  @override
  String get homeFailed => 'Не удалось подключиться';

  @override
  String get homeDetails => 'Сведения о подключении';

  @override
  String get homeDisconnectLabel => 'Отключить';

  @override
  String get errNoProfile => 'Сначала добавьте конфиг.';

  @override
  String get errPermission => 'Разрешение на VPN не выдано.';

  @override
  String get errStart => 'Не удалось запустить подключение.';

  @override
  String get errNoResponse =>
      'Сервер не отвечает. Проверьте конфиг или попробуйте другой сервер.';

  @override
  String get addTitle => 'Добавить конфиг';

  @override
  String get addFromClipboard => 'Из буфера обмена';

  @override
  String get addSave => 'Сохранить';

  @override
  String get addSaved => 'Конфиг сохранён';

  @override
  String get addErrUuid => 'ID пользователя (UUID) в ссылке недействителен.';

  @override
  String get addErrHost => 'Адрес сервера в ссылке недействителен.';

  @override
  String get addErrPort => 'Порт в ссылке недействителен.';

  @override
  String addErrTransport(String transport) {
    return 'Транспорт \"$transport\" не поддерживается этим ядром.';
  }

  @override
  String addErrSecurity(String security) {
    return 'Тип защиты \"$security\" не поддерживается.';
  }

  @override
  String get addErrReality =>
      'В этой ссылке REALITY нет публичного ключа (pbk).';

  @override
  String addErrEncryption(String kind) {
    return 'Этот тип шифрования VLESS ($kind) не поддерживается.';
  }

  @override
  String get addServer => 'Сервер';

  @override
  String get addTabLink => 'Ссылка';

  @override
  String get addTabQr => 'QR';

  @override
  String get addTabFile => 'Файл';

  @override
  String get addLinkHint =>
      'Ссылка на подписку или ссылки на конфиги (по одной в строке)';

  @override
  String get addScanCamera => 'Сканировать камерой';

  @override
  String get addQrFromImage => 'QR с картинки';

  @override
  String get addPickFile => 'Выбрать файл';

  @override
  String addFound(int count) {
    return 'Найдено конфигов: $count';
  }

  @override
  String get addIsSubscription => 'Ссылка на подписку';

  @override
  String get addAdding => 'Добавляем…';

  @override
  String get addNothing => 'Ничего подходящего не найдено.';

  @override
  String get addErrUnknownScheme => 'Этот тип ссылки не распознан.';

  @override
  String addErrLater(String scheme) {
    return '$scheme появится в следующей версии.';
  }

  @override
  String addErrMethod(String method) {
    return 'Метод Shadowsocks \"$method\" не поддерживается.';
  }

  @override
  String addErrPlugin(String plugin) {
    return 'Плагин Shadowsocks \"$plugin\" не поддерживается.';
  }

  @override
  String get addErrBadLink => 'Ссылка повреждена.';

  @override
  String get addNoCamera => 'Не удалось открыть камеру.';

  @override
  String get fetchBadUrl => 'Это недействительная ссылка на подписку.';

  @override
  String fetchHttp(String code) {
    return 'Панель ответила ошибкой $code.';
  }

  @override
  String get fetchNetwork => 'Не удалось связаться с панелью.';

  @override
  String get fetchTimeout => 'Панель не ответила вовремя.';

  @override
  String get fetchEmpty => 'Подписка пуста.';

  @override
  String get importTitle => 'Добавить?';

  @override
  String get importFromOtherApp => 'Открыто из другого приложения.';

  @override
  String get importWarn =>
      'Добавляйте ссылки только из надёжных источников: конфиг определяет, куда идёт ваш трафик.';

  @override
  String get importAdd => 'Добавить';

  @override
  String get importCancel => 'Отмена';

  @override
  String get serversAuto => 'Автоматически (самый быстрый)';

  @override
  String get serversAutoHint =>
      'Выбирает самый быстрый рабочий сервер и переключается, только если другой заметно быстрее.';

  @override
  String get serversManualGroup => 'Мои конфиги';

  @override
  String get serversTestAll => 'Проверить все';

  @override
  String get serversTesting => 'Проверяем…';

  @override
  String get serversEmpty => 'Серверов пока нет. Добавьте подписку или конфиг.';

  @override
  String get serversNoAnswer => 'Нет ответа';

  @override
  String get serversNotTested => 'Не проверен';

  @override
  String serversMs(String ms) {
    return '$ms мс';
  }

  @override
  String get serversTcpLabel => 'TCP-пинг';

  @override
  String get serversDelayLabel => 'Реальная задержка';

  @override
  String get serversNeedDisconnect =>
      'Сначала отключитесь, чтобы проверить эту группу.';

  @override
  String serversSkipped(int count) {
    return 'Конфигов, которым нужна более новая версия приложения: $count';
  }

  @override
  String get serverDetailsTitle => 'Сведения о сервере';

  @override
  String get serverUse => 'Использовать этот сервер';

  @override
  String get serverInUse => 'Используется';

  @override
  String get serverFavorite => 'Избранное';

  @override
  String get serverDelete => 'Удалить';

  @override
  String get serverTestNow => 'Проверить этот сервер';

  @override
  String get speedTest => 'Тест скорости';

  @override
  String get speedRunning => 'Измеряем…';

  @override
  String get speedNeedConnect =>
      'Сначала подключитесь, чтобы измерить скорость.';

  @override
  String get speedDownload => 'Загрузка';

  @override
  String get speedUpload => 'Отдача';

  @override
  String speedMbps(String value) {
    return '$value Мбит/с';
  }

  @override
  String get speedFailed => 'Измерение не удалось.';

  @override
  String get subsTitle => 'Подписки';

  @override
  String subsUsedOf(String used, String total) {
    return '$used из $total';
  }

  @override
  String get subsUnlimited => 'Безлимит';

  @override
  String subsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Осталось $days дня',
      many: 'Осталось $days дней',
      few: 'Осталось $days дня',
      one: 'Остался $days день',
      zero: 'Заканчивается сегодня',
    );
    return '$_temp0';
  }

  @override
  String get subsExpired => 'Истекла';

  @override
  String get subsNoExpiry => 'Без срока действия';

  @override
  String subsExpires(String date) {
    return 'Истекает: $date';
  }

  @override
  String subsUpdated(String when) {
    return 'Обновлено: $when';
  }

  @override
  String get subsUpdateNow => 'Обновить сейчас';

  @override
  String get subsUpdateFailed =>
      'Последнее обновление не удалось. Прежний список серверов сохранён.';

  @override
  String get subsHistory => 'История обновлений';

  @override
  String subsHistoryOk(int count) {
    return 'Серверов: $count';
  }

  @override
  String get subsDelete => 'Удалить подписку';

  @override
  String get subsSupport => 'Поддержка';

  @override
  String subsServers(int count) {
    return 'Серверов: $count';
  }

  @override
  String get subsRunningOut =>
      'Почти закончилась: осталось меньше 3 дней или 10% трафика.';

  @override
  String get subsAdd => 'Добавить подписку или конфиг';

  @override
  String get subsAnnounce => 'Объявление';

  @override
  String get subsAutoUpdate => 'Автообновление';

  @override
  String subsIntervalPanel(int hours) {
    return 'Как задано в панели (каждые $hours ч)';
  }

  @override
  String subsInterval(int hours) {
    return 'Каждые $hours ч';
  }

  @override
  String subsNextUpdate(String when) {
    return 'Следующее обновление: $when';
  }

  @override
  String get subsAutoOff => 'Выкл. Обновление только кнопкой.';

  @override
  String get serversAllGroup => 'Все';

  @override
  String get serversUpdate => 'Обновить';

  @override
  String get serversUpdating => 'Обновляем…';

  @override
  String serversUpdated(int count) {
    return 'Обновлено · серверов: $count';
  }

  @override
  String serversAutoNow(String name) {
    return 'Сейчас: $name';
  }

  @override
  String serversAutoBest(String name) {
    return 'Самый быстрый в последней проверке: $name';
  }

  @override
  String homeAutoServer(String name) {
    return 'Автоматически · $name';
  }

  @override
  String get detailsState => 'Статус';

  @override
  String get detailsServer => 'Сервер';

  @override
  String get detailsProtocol => 'Протокол';

  @override
  String get detailsDuration => 'Подключено';

  @override
  String get detailsDownload => 'Получено';

  @override
  String get detailsUpload => 'Отправлено';

  @override
  String get detailsIpBefore => 'Публичный IP до подключения';

  @override
  String get detailsIpAfter => 'Публичный IP сейчас';

  @override
  String get detailsCountry => 'Страна';

  @override
  String get detailsUnknown => 'Неизвестно';

  @override
  String detailsSource(String source) {
    return 'Источник: $source';
  }

  @override
  String get detailsTrafficSource =>
      'Счётчики трафика берутся из ядра sing-box.';

  @override
  String get welcomeTitle => 'С чего начнём?';

  @override
  String get welcomeBuyTitle => 'Купить подписку';

  @override
  String get welcomeBuyBody =>
      'Выберите тариф и оплатите; подписка добавится в приложение, а продлить её можно прямо здесь.';

  @override
  String get welcomeBuyTagUsdt => 'USDT: мгновенно';

  @override
  String get welcomeBuyTagCard => 'Карта: после проверки';

  @override
  String get welcomeOwnTitle => 'У меня есть свой конфиг';

  @override
  String get welcomeOwnBody =>
      'Откуда угодно: ссылка на подписку, конфиг VLESS / VMess / Trojan / Hysteria, WireGuard или файл OpenVPN.';

  @override
  String get welcomeOpenVpn => 'Есть файл OpenVPN или WireGuard? Импортируйте';

  @override
  String get welcomeFooter =>
      'Без регистрации. Даже без покупки приложение — полноценный клиент.';

  @override
  String get welcomeSkip => 'Пропустить';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get settingsConnection => 'Подключение';

  @override
  String get settingsDns => 'DNS';

  @override
  String get settingsSecurity => 'Безопасность и конфиденциальность';

  @override
  String get settingsKillSwitch => 'Kill switch';

  @override
  String get settingsBackup => 'Резервная копия и восстановление';

  @override
  String get settingsAdvanced => 'Дополнительно';

  @override
  String get appearanceDigits => 'Цифры';

  @override
  String get appearanceDigitsLocal => 'Местные цифры';

  @override
  String get appearanceDigitsLatin => 'Латинские цифры (123)';

  @override
  String get appearanceCalendar => 'Календарь';

  @override
  String get appearanceCalendarJalali => 'Солнечная хиджра (джалали)';

  @override
  String get appearanceCalendarGregorian => 'Григорианский';

  @override
  String appearancePreview(String date) {
    return 'Сегодня: $date';
  }

  @override
  String get themeTitle => 'Тема';

  @override
  String get themeSoftPurple => 'Мягкий фиолетовый';

  @override
  String get themeIceBlue => 'Ледяной синий';

  @override
  String get themeAurora => 'Аврора';

  @override
  String get themeMinimalBlue => 'Минимал синий';

  @override
  String get themeMinimalYellow => 'Минимал жёлтый';

  @override
  String get themeMinimalPink => 'Минимал розовый';

  @override
  String get themeOled => 'Чистый чёрный';

  @override
  String get themeOledHint =>
      'Полностью чёрный фон · экономит заряд на OLED-экранах';

  @override
  String get themeSelected => 'Выбрано';

  @override
  String get languageTitle => 'Язык';

  @override
  String get languageSystem => 'Как в системе';

  @override
  String get languageNeedsTranslation => 'Перевод в работе';

  @override
  String get languageSearch => 'Поиск языка';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String aboutVersion(String version, String build) {
    return 'Версия $version ($build)';
  }

  @override
  String get aboutSupportEmail => 'Email поддержки';

  @override
  String get aboutSupportTelegram => 'Поддержка в Telegram';

  @override
  String get aboutWebsite => 'Сайт';

  @override
  String get aboutPrivacyTitle => 'Конфиденциальность';

  @override
  String get aboutPrivacyBody =>
      'Ваши настройки, конфигурации и подписки остаются на этом телефоне, журнал вашего трафика не ведётся. Приложение обращается к серверу магазина только когда вы пользуетесь магазином. Оно отправляет то, что вы вводите для входа или покупки (номер телефона или имя пользователя, контакт для нового заказа), ваши заказы и выбранное фото квитанции, случайный идентификатор установки и хешированный идентификатор устройства, а при входе «У меня уже есть подписка» — токен этой подписки. Оно никогда не читает ваши контакты и не отправляет ваш трафик. Экраны магазина хранят ваш вход в защищённом хранилище телефона до выхода из аккаунта.';

  @override
  String get aboutReportProblem => 'Сообщить о проблеме';

  @override
  String get aboutReportCopied =>
      'Отчёт скопирован. Отправьте его в поддержку. В нём нет ссылок и личных данных.';

  @override
  String get aboutLicense => 'Лицензия: GPL-3.0';

  @override
  String get aboutLicenses => 'Лицензии открытого ПО';

  @override
  String get storeTitle => 'Купить подписку';

  @override
  String storeRenewTitle(String name) {
    return 'Продлить $name';
  }

  @override
  String get storeRenewHint =>
      'Выберите тариф; его трафик и дни добавятся к этой же подписке.';

  @override
  String get storeNotSetUp => 'Магазин ещё не настроен.';

  @override
  String get storeClosed => 'Магазин сейчас закрыт. Загляните позже.';

  @override
  String get storeNoPlans => 'Сейчас нет тарифов в продаже.';

  @override
  String get storeRetry => 'Повторить';

  @override
  String get storeBuy => 'Купить';

  @override
  String get storeRenew => 'Продлить';

  @override
  String storeGb(String gb) {
    return '$gb ГБ';
  }

  @override
  String get storeUnlimitedData => 'Безлимитный трафик';

  @override
  String storeDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n дня',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return '$_temp0';
  }

  @override
  String get storeNoTimeLimit => 'Без ограничения по времени';

  @override
  String storeUsers(String n) {
    return 'Устройств: $n';
  }

  @override
  String storeToman(String amount) {
    return '$amount туманов';
  }

  @override
  String storeUsdt(String amount) {
    return '$amount USDT';
  }

  @override
  String get storePayWith => 'Как хотите оплатить?';

  @override
  String get storeMethodCard => 'С карты на карту';

  @override
  String get storeMethodCardHint =>
      'Отправьте фото чека; активация после быстрой проверки.';

  @override
  String get storeMethodUsdt => 'Tether (USDT · TRC20)';

  @override
  String get storeMethodUsdtHint =>
      'Активируется автоматически, как только придёт платёж.';

  @override
  String get storeMyOrders => 'Мои заказы';

  @override
  String get storeNoOrders => 'Заказов пока нет.';

  @override
  String storeOrderTitle(String id) {
    return 'Заказ $id';
  }

  @override
  String get storeOrderLabel => 'Код отслеживания';

  @override
  String get storeCardStep =>
      'Переведите ровно эту сумму на карту ниже, затем отправьте фото чека.';

  @override
  String get storeAmount => 'Сумма';

  @override
  String get storeCardNumber => 'Номер карты';

  @override
  String storeCardHolder(String name) {
    return 'Владелец: $name';
  }

  @override
  String storeCardBank(String bank) {
    return 'Банк: $bank';
  }

  @override
  String get storeCopy => 'Копировать';

  @override
  String get storeCopied => 'Скопировано';

  @override
  String get storeSendReceipt => 'Выбрать фото чека';

  @override
  String get storeSending => 'Отправляем…';

  @override
  String get storeCancel => 'Отменить заказ';

  @override
  String get storeUsdtStep =>
      'Отправьте ровно эту сумму USDT в сети TRON (TRC20) на адрес ниже. Другая сумма или сеть не будет распознана.';

  @override
  String get storeWallet => 'Адрес кошелька (TRC20)';

  @override
  String storeTimeLeft(String time) {
    return 'Осталось времени: $time';
  }

  @override
  String get storeWaitingPayment => 'Ждём ваш платёж…';

  @override
  String get storeReview =>
      'Чек получен. Он проверяется; страница обновится сама.';

  @override
  String get storePaid => 'Платёж подтверждён. Создаём вашу подписку…';

  @override
  String get storeFailed =>
      'Платёж подтверждён, но создать подписку не удалось. Поддержка уже в курсе и всё исправит; страница обновится сама.';

  @override
  String get storeDone => 'Ваша подписка активна!';

  @override
  String get storeDoneBody =>
      'Она добавлена в приложение и выбрана. Сохраните ссылку ниже в надёжном месте: это ваша подписка.';

  @override
  String get storeRenewDone => 'Продлено!';

  @override
  String get storeRenewDoneBody =>
      'Трафик и дни добавлены к вашей подписке; ссылка не изменилась.';

  @override
  String get storeNotAddedYet =>
      'Пока не удалось добавить её в приложение; попытка повторится автоматически.';

  @override
  String get storeYourLink => 'Ваша ссылка на подписку';

  @override
  String get storeGoHome => 'На главную';

  @override
  String storeRejected(String reason) {
    return 'Платёж не принят: $reason';
  }

  @override
  String get storeReasonReceipt => 'чек недействителен.';

  @override
  String get storeReasonAmount => 'сумма была неверной.';

  @override
  String get storeReasonOther => 'пожалуйста, обратитесь в поддержку.';

  @override
  String get storeExpired => 'Время на этот заказ истекло.';

  @override
  String get storeCanceled => 'Этот заказ отменён.';

  @override
  String get storeNewOrder => 'Новый заказ';

  @override
  String get storeSupport => 'Поддержка';

  @override
  String get storeStPending => 'Ожидает оплаты';

  @override
  String get storeStReview => 'На проверке';

  @override
  String get storeStPaid => 'Оплачен';

  @override
  String get storeStDone => 'Готово';

  @override
  String get storeStFailed => 'Исправляется';

  @override
  String get storeStRejected => 'Не принят';

  @override
  String get storeStCanceled => 'Отменён';

  @override
  String get storeStExpired => 'Истёк';

  @override
  String get storeErrNetwork =>
      'Не удалось связаться с магазином. Проверьте интернет и попробуйте снова.';

  @override
  String get storeErrSignature =>
      'Ответ магазина не удалось проверить, поэтому он проигнорирован.';

  @override
  String get storeErrTooMany =>
      'У вас слишком много открытых заказов. Сначала завершите или отмените один.';

  @override
  String get storeErrUnavailable =>
      'Этот тариф или способ оплаты больше недоступен.';

  @override
  String get storeErrReceipt => 'Выберите фото JPG или PNG размером до 5 МБ.';

  @override
  String get storeErrOrderClosed => 'Этот заказ уже закрыт.';

  @override
  String get storeErrBlocked =>
      'Покупка с этого устройства невозможна. Пожалуйста, обратитесь в поддержку.';

  @override
  String storeErrGeneric(String code) {
    return 'Что-то пошло не так ($code).';
  }

  @override
  String get errBlocked =>
      'Сервер перестал отвечать. Kill switch блокирует интернет, чтобы ничего не утекло; нажмите, чтобы отключиться.';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get netReconnectNeeded =>
      'Настройки изменены. Переподключитесь, чтобы применить их.';

  @override
  String get netReconnect => 'Переподключить';

  @override
  String get routingMode => 'Режим';

  @override
  String get routingGlobal => 'Глобальный';

  @override
  String get routingGlobalBody =>
      'Весь трафик идёт через VPN (кроме вашей локальной сети).';

  @override
  String get routingSmart => 'Умный (Иран напрямую)';

  @override
  String get routingSmartBody =>
      'Иранские сайты и IP идут напрямую, всё остальное — через VPN.';

  @override
  String get routingDirect => 'Напрямую';

  @override
  String get routingDirectBody =>
      'Всё идёт напрямую; VPN используют только ваши правила \"VPN\".';

  @override
  String get routingProfile => 'Профиль';

  @override
  String get routingDefaultProfile => 'По умолчанию';

  @override
  String get routingNewProfile => 'Новый профиль';

  @override
  String get routingProfileName => 'Название профиля';

  @override
  String get routingRename => 'Переименовать';

  @override
  String get routingDeleteProfile => 'Удалить профиль';

  @override
  String get routingBlockAds => 'Блокировать рекламу';

  @override
  String get routingBlockAdsBody =>
      'Известные рекламные и трекерные домены блокируются.';

  @override
  String get routingRules => 'Правила (сверху = первые)';

  @override
  String get routingNoRules =>
      'Правил пока нет. Правила срабатывают раньше режима; решает первое подходящее правило.';

  @override
  String get routingWhy => 'Почему? (проверить адрес)';

  @override
  String get ruleAdd => 'Добавить правило';

  @override
  String get ruleEdit => 'Изменить правило';

  @override
  String get ruleType => 'Тип';

  @override
  String get ruleActionLabel => 'Куда отправлять';

  @override
  String get ruleSave => 'Сохранить';

  @override
  String get ruleDelete => 'Удалить правило';

  @override
  String get ruleValueInvalid =>
      'Это значение не подходит для выбранного типа.';

  @override
  String get ruleProxy => 'VPN';

  @override
  String get ruleDirect => 'Напрямую';

  @override
  String get ruleBlock => 'Блокировать';

  @override
  String get ruleTypeDomain => 'Точный домен';

  @override
  String get ruleTypeSuffix => 'Домен + поддомены';

  @override
  String get ruleTypeKeyword => 'Ключевое слово в домене';

  @override
  String get ruleTypeCidr => 'IP / диапазон';

  @override
  String get ruleTypeIran => 'Иранские сайты и IP (список)';

  @override
  String get ruleTypeAds => 'Реклама (список)';

  @override
  String get whyHint => 'например, digikala.com или 8.8.8.8';

  @override
  String get whyCheck => 'Проверить';

  @override
  String get whyLan => 'Локальная сеть: всегда напрямую.';

  @override
  String get whyIpv6Off =>
      'IPv6 выключен, поэтому заблокирован (он никогда не идёт в обход VPN).';

  @override
  String whyRule(int n, String rule) {
    return 'Правило $n: $rule';
  }

  @override
  String whyAds(String entry) {
    return 'В списке рекламы ($entry).';
  }

  @override
  String whyIranSite(String entry) {
    return 'Иранский сайт ($entry): умный режим отправляет его напрямую.';
  }

  @override
  String whyIranIp(String entry) {
    return 'Иранский IP ($entry): умный режим отправляет его напрямую.';
  }

  @override
  String get whyGlobal =>
      'Ни одно правило не подошло: глобальный режим отправляет всё через VPN.';

  @override
  String get whySmartRest =>
      'Не иранский, и ни одно правило не подошло: через VPN.';

  @override
  String get whyDirectMode =>
      'Ни одно правило не подошло: режим \"Напрямую\" отправляет напрямую.';

  @override
  String get appsTitle => 'Приложения (раздельное туннелирование)';

  @override
  String get appsModeOff => 'Все приложения используют VPN';

  @override
  String appsIncludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Только $count приложения используют VPN',
      many: 'Только $count приложений используют VPN',
      few: 'Только $count приложения используют VPN',
      one: 'Только $count приложение использует VPN',
    );
    return '$_temp0';
  }

  @override
  String appsExcludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count приложения в обход VPN',
      many: '$count приложений в обход VPN',
      few: '$count приложения в обход VPN',
      one: '$count приложение в обход VPN',
    );
    return '$_temp0';
  }

  @override
  String get appsOff => 'Выкл.';

  @override
  String get appsInclude => 'Только эти';

  @override
  String get appsExclude => 'Все, кроме этих';

  @override
  String get appsOffBody =>
      'Все приложения используют VPN (и ваши правила маршрутизации).';

  @override
  String get appsIncludeBody =>
      'VPN используют только отмеченные приложения; остальные идут напрямую.';

  @override
  String get appsExcludeBody =>
      'Отмеченные приложения никогда не используют VPN (например, банковские); остальные используют.';

  @override
  String get appsIranPreset => 'Добавить иранские приложения';

  @override
  String appsIranAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count приложения',
      many: 'Добавлено $count приложений',
      few: 'Добавлено $count приложения',
      one: 'Добавлено $count приложение',
      zero: 'Иранских приложений не найдено',
    );
    return '$_temp0';
  }

  @override
  String get appsIranNote =>
      'Готовый список, который можно править (известные иранские приложения и пакеты, начинающиеся с \"ir.\"). Проверьте его и снимите отметку с того, что должно идти через VPN. Некоторые банковские приложения замечают любой VPN, даже если их собственный трафик идёт напрямую.';

  @override
  String get appsSearch => 'Поиск приложений';

  @override
  String get appsShowSystem => 'Показать системные приложения';

  @override
  String get appsLoadFailed => 'Не удалось прочитать список приложений.';

  @override
  String get dnsRemote => 'DNS-сервер';

  @override
  String get dnsRemoteBody =>
      'Отвечает на все имена, которые идут через VPN. Сам запрос тоже идёт через VPN.';

  @override
  String get dnsCustom => 'Свой';

  @override
  String get dnsCustomAddress => 'Свой адрес';

  @override
  String get dnsInvalid => 'Используйте https://…, tls://… или IP-адрес.';

  @override
  String get dnsDirect => 'DNS для прямых сайтов';

  @override
  String get dnsDirectBody =>
      'Используется для иранских сайтов в умном режиме и для ваших правил \"Напрямую\". Пусто = DNS самого телефона.';

  @override
  String get dnsDirectAddress => 'Адрес (необязательно)';

  @override
  String get dnsDirectHint => 'пусто = DNS телефона';

  @override
  String get dnsFakeIp => 'FakeIP';

  @override
  String get dnsFakeIpBody =>
      'Мгновенно отвечает адресом-заглушкой, а имя определяется на стороне сервера. Быстрее, но некоторым приложениям это не нравится.';

  @override
  String get dnsCacheNote =>
      'Кеш DNS очищается при каждом подключении; чтобы сбросить его, переподключитесь.';

  @override
  String get connTitle => 'Подключение и kill switch';

  @override
  String get killSwitchOn => 'Kill switch включён';

  @override
  String get killSwitchOff => 'Kill switch выключен';

  @override
  String get killSwitchBody =>
      'Если сервер перестаёт отвечать, туннель остаётся активным и блокирует трафик, чтобы телефон не выходил в открытый интернет.';

  @override
  String get alwaysOnTitle => 'Постоянный VPN (Android)';

  @override
  String get alwaysOnBody =>
      'Для полной защиты откройте настройки VPN в Android, нажмите на шестерёнку рядом с этим приложением и включите \"Постоянный VPN\" и \"Блокировать соединения без VPN\". Тогда Android после перезагрузки сам запустит последнее подключение и заблокирует всё, пока VPN не работает. Включить это может только Android.';

  @override
  String get alwaysOnFailed =>
      'Этот телефон не открыл настройки VPN. Найдите их в Настройки > Сеть > VPN.';

  @override
  String get connIpv6 => 'IPv6';

  @override
  String get connIpv6Allow => 'Разрешить';

  @override
  String get connIpv6Prefer => 'Предпочитать';

  @override
  String get connIpv6Off => 'Выкл.';

  @override
  String get connIpv6Body =>
      '\"Выкл.\" блокирует IPv6 внутри туннеля; он никогда не идёт в обход VPN.';

  @override
  String get connStack => 'Стек TUN';

  @override
  String get connStackBody =>
      'mixed — лучший выбор для большинства телефонов; пробуйте другой, только если какие-то приложения работают со сбоями.';

  @override
  String connMtu(String value) {
    return 'MTU: $value';
  }

  @override
  String get connSniff => 'Определять имена сайтов';

  @override
  String get connSniffBody =>
      'Считывает имя сайта из соединения, чтобы правила по именам всегда срабатывали.';

  @override
  String get connLan => 'Локальная сеть напрямую';

  @override
  String get connLanBody =>
      'Страница роутера, принтеры и другие локальные устройства никогда не идут через VPN.';

  @override
  String get connReset => 'Сбросить по умолчанию';

  @override
  String get leakTitle => 'Тест на утечки';

  @override
  String get leakIntroOn =>
      'Проверяет, что сейчас видят сайты: ваш публичный IP, какие DNS-серверы отвечают за вас и идёт ли IPv6 в обход VPN.';

  @override
  String get leakIntroOff =>
      'Вы не подключены: тест покажет ваш обычный интернет, без VPN.';

  @override
  String get leakRun => 'Запустить тест';

  @override
  String get leakRunning => 'Проверяем…';

  @override
  String get leakIp => 'Публичный IP';

  @override
  String get leakDns => 'Утечка DNS';

  @override
  String get leakIpv6 => 'Утечка IPv6';

  @override
  String get leakOk => 'Утечки нет';

  @override
  String get leakFound => 'Утечка';

  @override
  String get leakNoIpv6 => 'Нет IPv6';

  @override
  String get leakUnknown => 'Неизвестно (сервис проверки не ответил)';

  @override
  String get leakSources =>
      'Источники: 1.1.1.1/cdn-cgi/trace (IP), bash.ws (DNS), Cloudflare по IPv6. DNS-сервер или IPv6 в Иране при подключении считается утечкой.';

  @override
  String homeFallback(String from, String to) {
    return '$from не ответил; теперь используется $to.';
  }

  @override
  String get antiTitle => 'Обход блокировок';

  @override
  String get antiAuto => 'Автоматически (рекомендуется)';

  @override
  String get antiAutoBody =>
      'Переход на другой сервер включён; всё остальное — как в конфиге.';

  @override
  String get antiShowOptions => 'Показать все параметры';

  @override
  String get antiFragment => 'Фрагментация TLS';

  @override
  String get antiFragmentBody =>
      'Делит первое сообщение TLS на маленькие части, что помогает обойти некоторые SNI-фильтры. Может работать чуть медленнее.';

  @override
  String get antiFingerprint => 'Отпечаток TLS (uTLS)';

  @override
  String get antiFingerprintLink => 'Из конфига';

  @override
  String get antiMux => 'Мультиплексирование (Mux)';

  @override
  String get antiMuxBody =>
      'Несколько соединений в одном. Только для серверов sing-box: серверы 3x-ui (Xray) это не поддерживают и не подключатся.';

  @override
  String get cleanIpTitle => 'Найти чистый IP';

  @override
  String get cleanIpBody =>
      'Для конфигов за Cloudflare: проверяет до 200 случайных адресов Cloudflare с именем этого конфига (TLS + небольшой запрос) и показывает самые быстрые. Запускается только вами, при выключенном VPN; результаты остаются на этом телефоне.';

  @override
  String get cleanIpDisconnectFirst =>
      'Сначала отключитесь: через VPN сканирование измерит не тот путь.';

  @override
  String get cleanIpStart => 'Начать сканирование';

  @override
  String get cleanIpStop => 'Стоп';

  @override
  String cleanIpProgress(String done, String total, String found) {
    return 'Проверено $done / $total · рабочих: $found';
  }

  @override
  String get cleanIpNone =>
      'Рабочих адресов не найдено. Попробуйте позже или в другой сети.';

  @override
  String cleanIpMs(String ms) {
    return '$ms мс';
  }

  @override
  String get cleanIpUse => 'Использовать';

  @override
  String cleanIpAdded(String ip) {
    return 'Добавлен как новый сервер с $ip.';
  }

  @override
  String get statsRefresh => 'Обновить';

  @override
  String get statsNow => 'Это подключение';

  @override
  String get statsFailed => 'Не удалось прочитать статистику.';

  @override
  String get statsToday => 'Сегодня';

  @override
  String get stats7 => '7 дней';

  @override
  String get stats30 => '30 дней';

  @override
  String get statsDaily => 'Последние 14 дней';

  @override
  String get statsDailyNote =>
      'Считается ядром (весь трафик через туннель). Трафик, пока приложение было закрыто, добавится при следующем открытии.';

  @override
  String get statsServers => 'По серверам (30 дней)';

  @override
  String get statsEmpty =>
      'Пока ничего не посчитано. Подключитесь и пользуйтесь интернетом.';

  @override
  String get statsAutoServer => 'Автоматически';

  @override
  String get statsDeletedServer => 'Удалённый сервер';

  @override
  String get statsSessions => 'Подключения';

  @override
  String statsDuration(String minutes) {
    return '$minutes мин';
  }

  @override
  String get statsRunning => 'подключено сейчас';

  @override
  String get statsReset => 'Сбросить статистику';

  @override
  String get statsResetConfirm =>
      'Удалить всю статистику трафика? Это действие нельзя отменить.';

  @override
  String statsDown(String size) {
    return 'Загрузка $size';
  }

  @override
  String statsUp(String size) {
    return 'Отдача $size';
  }

  @override
  String get backupBody =>
      'Сохраняет ваши серверы, ссылки на подписки и настройки в один файл, зашифрованный выбранной вами парольной фразой. Без неё никто (даже вы) не сможет его открыть. При восстановлении данные добавляются к уже имеющимся.';

  @override
  String get backupCreate => 'Создать зашифрованную копию';

  @override
  String get backupPassword => 'Парольная фраза';

  @override
  String get backupPassword2 => 'Повторите парольную фразу';

  @override
  String get backupPassNote =>
      'Не меньше 8 символов. Запишите её: восстановить её нельзя.';

  @override
  String get backupPassShort =>
      'В парольной фразе должно быть не меньше 8 символов.';

  @override
  String get backupPassMismatch => 'Парольные фразы не совпадают.';

  @override
  String get backupSaved => 'Резервная копия сохранена.';

  @override
  String get backupCancelled => 'Не сохранено.';

  @override
  String get backupRestore => 'Восстановить';

  @override
  String get backupChooseFile => 'Выбрать файл резервной копии';

  @override
  String backupRestored(int servers, int subs, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '; не удалось загрузить сейчас подписок: $failed.',
      zero: '.',
    );
    return 'Восстановлено: серверов — $servers, подписок — $subs$_temp0';
  }

  @override
  String get backupWrongPass => 'Неверная парольная фраза.';

  @override
  String get backupTooNew =>
      'Эта копия создана в более новой версии приложения. Сначала обновите приложение.';

  @override
  String get backupNotBackup => 'Это не файл резервной копии этого приложения.';

  @override
  String get backupFailed =>
      'При работе с резервной копией что-то пошло не так.';

  @override
  String get secLock => 'Блокировка приложения';

  @override
  String get secLockBody =>
      'Запрашивает отпечаток пальца, лицо или PIN телефона при открытии приложения и после 30 секунд отсутствия.';

  @override
  String get secLockTitle => 'Разблокировать VPN-приложение';

  @override
  String get secLockFailed =>
      'Не удалось включить: на телефоне должна быть блокировка экрана, и проверка должна пройти успешно.';

  @override
  String get secScreen => 'Запретить скриншоты';

  @override
  String get secScreenBody =>
      'Никаких скриншотов и записи экрана приложения, а его превью в недавних приложениях остаётся пустым (защищает ссылки и номера карт).';

  @override
  String get secBoot => 'Подключаться при включении телефона';

  @override
  String get secBootBody =>
      'Использует последнее подключение. Сначала нужно хотя бы раз подключиться обычным способом. \"Постоянный VPN\" в Android — более надёжный вариант.';

  @override
  String get secLocked => 'Приложение заблокировано';

  @override
  String get secUnlock => 'Разблокировать';

  @override
  String get settingsRoutingBody => 'Умный режим, правила, блокировка рекламы';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get subsEdit => 'Изменить';

  @override
  String get subsEditTitle => 'Изменить подписку';

  @override
  String get subsName => 'Название';

  @override
  String subsNameHint(String name) {
    return 'Оставьте пустым, чтобы использовать имя панели: $name';
  }

  @override
  String get subsLink => 'Ссылка подписки';

  @override
  String get subsLinkBody =>
      'Сначала загружается новая ссылка. Если она не работает, ничего не меняется.';

  @override
  String get subsSaved => 'Сохранено';

  @override
  String subsDeleteConfirm(String name) {
    return 'Удалить подписку «$name» и все её серверы?';
  }

  @override
  String get subsDuplicate => 'Эта ссылка уже добавлена.';

  @override
  String get serversManage => 'Управление';

  @override
  String get serverRename => 'Переименовать';

  @override
  String serverDeleteConfirm(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get profilesTitle => 'OpenVPN и WireGuard';

  @override
  String get profilesIntro =>
      'Импортируйте файл .ovpn (OpenVPN) или .conf (WireGuard). Выбранный профиль подключается кнопкой на главном экране.';

  @override
  String get profilesImport => 'Импорт файла';

  @override
  String get profilesPaste => 'Вставить текст или ссылку';

  @override
  String get profilesEmpty =>
      'Профилей пока нет. Импортируйте файл от провайдера или администратора.';

  @override
  String profilesAdded(String name) {
    return '«$name» добавлен и выбран.';
  }

  @override
  String get profilesLogin => 'Логин и пароль';

  @override
  String get profilesLoginBody =>
      'Этот профиль OpenVPN требует логин и пароль (выданные провайдером).';

  @override
  String get profilesUsername => 'Логин';

  @override
  String get profilesPassword => 'Пароль';

  @override
  String get profilesErrNotVpn =>
      'Это не файл OpenVPN или WireGuard. Нужен файл .ovpn или .conf.';

  @override
  String profilesErrFileRef(String file) {
    return 'Файл ссылается на отдельный файл «$file». Нужен файл со встроенными сертификатами (inline).';
  }

  @override
  String get profilesErrTap => 'Режим TAP не поддерживается, только TUN.';

  @override
  String get profilesErrNoRemote => 'В файле нет адреса сервера (remote).';

  @override
  String get profilesErrNoCa => 'В файле нет сертификата сервера (<ca>).';

  @override
  String get profilesErrPkcs12 =>
      'PKCS#12 не поддерживается; нужен файл с текстовыми сертификатами (PEM).';

  @override
  String profilesErrWgMissing(String field) {
    return 'В файле WireGuard нет «$field».';
  }

  @override
  String profilesErrWgKey(String field) {
    return 'Ключ «$field» в файле WireGuard неверный.';
  }

  @override
  String get profilesErrAmnezia =>
      'Это файл AmneziaWG, он пока не поддерживается.';

  @override
  String get profilesErrBig => 'Файл слишком большой для профиля VPN.';

  @override
  String get profilesHint =>
      'Файлы из MikroTik, панелей и приложений WireGuard работают как есть. Сертификаты должны быть внутри файла.';

  @override
  String get logsTitle => 'Журнал подключения';

  @override
  String get logsRowBody =>
      'Что происходило при подключении; скопируйте для поддержки';

  @override
  String get advDetailedLog => 'Подробный журнал';

  @override
  String get advDetailedLogBody =>
      'Записывает каждое соединение (адреса сайтов) в журнал ядра. Включайте только для поиска проблемы; действует со следующего подключения.';

  @override
  String get advBattery => 'Батарея';

  @override
  String get advBackground => 'Работа в фоне';

  @override
  String get advBackgroundOk => 'Разрешено: Android не усыпляет VPN.';

  @override
  String get advBackgroundLimited =>
      'Ограничено: Android может остановить VPN ради экономии батареи.';

  @override
  String get advBackgroundAllow => 'Разрешить';

  @override
  String get advSamsungHint =>
      'Samsung: также проверьте Настройки > Батарея > Ограничения фонового использования и не держите приложение в «Спящих» и «Глубоко спящих».';

  @override
  String get advMotion => 'Анимация главного экрана';

  @override
  String get advMotionFull => 'Полная';

  @override
  String get advMotionSaver => 'Экономная';

  @override
  String get advMotionOff => 'Выкл.';

  @override
  String get advMotionFullBody => 'Всё движется, и во время подключения.';

  @override
  String get advMotionSaverBody =>
      'Движение только при подключении; после подключения картинка неподвижна (меньше расход батареи).';

  @override
  String get advMotionOffBody => 'Без движения.';

  @override
  String get advOpenWifi => 'Подключаться в Wi-Fi без пароля';

  @override
  String get advOpenWifiBody =>
      'Публичный Wi-Fi (кафе, аэропорты) легко прослушать. Когда телефон подключается к такой сети, последнее подключение запускается само, даже при закрытом приложении. Android 12 и новее, без доступа к местоположению.';

  @override
  String get advOpenWifiNeedsBattery =>
      'Разрешите работу в фоне (выше), иначе Android может не дать закрытому приложению подключиться.';

  @override
  String get logsBody =>
      'Хранится только на этом телефоне. Может содержать адреса серверов и сайтов. Скопируйте или сохраните, чтобы отправить в поддержку.';

  @override
  String get logsApp => 'Приложение';

  @override
  String get logsCore => 'Ядро';

  @override
  String get logsEmpty => 'Пока пусто. Подключитесь и посмотрите снова.';

  @override
  String get logsRefresh => 'Обновить';

  @override
  String get logsCopy => 'Копировать';

  @override
  String get logsCopied => 'Журнал скопирован';

  @override
  String get logsSave => 'Сохранить файл';

  @override
  String get logsSaved => 'Сохранено';

  @override
  String get logsClear => 'Очистить';

  @override
  String get logsClearConfirm => 'Очистить журнал?';

  @override
  String get logsCrash => 'Сбои';

  @override
  String get settingsProtocols => 'Настройки протоколов';

  @override
  String get settingsProtocolsBody => 'WireGuard, OpenVPN, Hysteria2, TUIC';

  @override
  String get settingsShare => 'Раздача прокси';

  @override
  String get settingsShareBody =>
      'Другие устройства в вашем Wi-Fi или точке доступа используют этот VPN';

  @override
  String get protoIntro =>
      'Заменяют значения из файла или ссылки для всех серверов этого типа. «Как в файле» ничего не меняет. Действуют со следующего подключения.';

  @override
  String get protoAsFile => 'Как в файле';

  @override
  String get protoWgMtu => 'MTU';

  @override
  String get protoWgMtuBody =>
      'Меньшее значение (1280) помогает, если страницы зависают в мобильной сети.';

  @override
  String get protoWgKeepalive => 'Keepalive';

  @override
  String get protoWgKeepaliveBody =>
      'Держит соединение открытым за NAT оператора; обычно 25 с.';

  @override
  String get protoOff => 'Выкл.';

  @override
  String protoSeconds(String n) {
    return '$n с';
  }

  @override
  String get protoOvpnTls => 'Минимальная версия TLS';

  @override
  String get protoOvpnTlsBody =>
      'Старым роутерам (MikroTik RouterOS 6) может понадобиться TLS 1.0.';

  @override
  String get protoOvpnLegacy => 'Принимать старые сертификаты';

  @override
  String get protoOvpnLegacyBody =>
      'Для роутеров с сертификатами SHA-1 / MD5 или короткими ключами. Менее безопасно; только если подключение не проходит из-за сертификата.';

  @override
  String get protoHy2Down => 'Скорость загрузки (Мбит/с)';

  @override
  String get protoHy2Up => 'Скорость отдачи (Мбит/с)';

  @override
  String get protoHy2Body =>
      'Реальная скорость вашей линии (Brutal). Слишком большое значение хуже; «Авто» использует BBR.';

  @override
  String get protoAuto => 'Авто';

  @override
  String get protoTuicCc => 'Контроль перегрузки';

  @override
  String get protoTuicUdp => 'Режим передачи UDP';

  @override
  String get protoOthers =>
      'VLESS, VMess, Trojan, Shadowsocks: отпечаток TLS, фрагментация и mux — в Настройки > Подключение.';

  @override
  String get protoReset => 'Вернуть значения из файлов';

  @override
  String get androidQuick => 'Быстрый доступ';

  @override
  String get androidTile => 'Плитка быстрых настроек';

  @override
  String get androidTileBody => 'Подключение / отключение из шторки.';

  @override
  String get androidWidget => 'Виджет на главном экране';

  @override
  String get androidWidgetBody =>
      'Состояние и кнопка подключения на главном экране.';

  @override
  String get androidShortcut => 'Ярлык подключения';

  @override
  String get androidShortcutBody =>
      'Значок на главном экране для подключения и отключения.';

  @override
  String get androidAdd => 'Добавить';

  @override
  String get androidAdded => 'Добавлено';

  @override
  String get androidAlready => 'Уже добавлено';

  @override
  String get androidAsked => 'Подтвердите в окне Android';

  @override
  String get androidUnsupported =>
      'Этот телефон не позволяет приложениям это добавить; добавьте вручную (долгое нажатие на главном экране или редактирование шторки).';

  @override
  String get androidAlwaysOnBody =>
      'Android сам запускает VPN и может блокировать интернет без него: откройте системную страницу VPN, затем шестерёнку этого приложения.';

  @override
  String get androidNotifications => 'Уведомления';

  @override
  String get androidNotificationsBody =>
      'Уведомление о подключении (нужно Android во время работы).';

  @override
  String get notifSpeeds => 'Показывать скорость';

  @override
  String get notifSpeedsBody =>
      'Добавляет текущую скорость отправки и загрузки в уведомление о подключении. Тогда ядро в фоне каждые несколько секунд сообщает о трафике, что немного расходует батарею.';

  @override
  String get shareIntro =>
      'Во время подключения другие устройства в том же Wi-Fi или в точке доступа этого телефона могут использовать VPN как прокси (SOCKS5 и HTTP на одном порту). Укажите его в настройках прокси Wi-Fi или приложения на том устройстве.';

  @override
  String get shareOn => 'Раздавать подключение';

  @override
  String get sharePort => 'Порт';

  @override
  String get sharePassword => 'Логин и пароль';

  @override
  String get sharePasswordBody =>
      'Настоятельно рекомендуется: без него любой в сети может пользоваться вашим VPN.';

  @override
  String get shareAddresses => 'Адреса для другого устройства';

  @override
  String get shareNoAddress =>
      'Подключитесь к Wi-Fi или включите точку доступа, чтобы увидеть адрес.';

  @override
  String get shareNewPassword => 'Новый пароль';

  @override
  String get shareReconnected => 'Переподключение с новыми настройками.';

  @override
  String get shareWarn =>
      'Трафик других устройств идёт через этот телефон и расходует трафик вашей подписки.';

  @override
  String get errWgNoHandshake =>
      'Сервер WireGuard так и не ответил (нет рукопожатия). Обычно сеть блокирует WireGuard, или файл устарел (сменились сервер / ключ). Проверьте тот же файл в официальном приложении WireGuard в этой сети.';

  @override
  String get errWgNoTraffic =>
      'WireGuard подключился к серверу (рукопожатие есть), но трафик не возвращается. Проверьте Address / AllowedIPs в файле или интернет самого сервера.';

  @override
  String get errWgNeedDetail =>
      'WireGuard не прошёл. Включите Настройки > Дополнительно > Подробный журнал и подключитесь ещё раз: тогда приложение покажет, отвечает ли сервер.';

  @override
  String get errOvpnAuth =>
      'Сервер OpenVPN отклонил имя пользователя или пароль. Проверьте их (измените профиль) или спросите поставщика.';

  @override
  String get errOvpnNoResponse =>
      'Сервер OpenVPN не отвечает вовремя. Возможно, сеть блокирует OpenVPN, адрес / порт в файле неверны или сервер выключен.';

  @override
  String get errOvpnTls =>
      'Защищённое рукопожатие с сервером OpenVPN не удалось (сертификат, версия TLS или ключ). Возможно, файл устарел или сделан не для этого сервера.';

  @override
  String get errOvpnTun =>
      'Телефон не смог создать VPN-интерфейс, который запросил сервер. Отключите другие VPN-приложения и повторите.';

  @override
  String get errOvpnCipher =>
      'У сервера и этого профиля нет общего шифра канала данных (сервер может назвать это «ошибка аутентификации»). Проверьте строки cipher / data-ciphers в профиле или настройки сервера.';

  @override
  String get errOvpnConfig =>
      'Движок OpenVPN не принял этот профиль. Точную причину смотрите в журнале подключения.';

  @override
  String get errOvpnEngine =>
      'Движок OpenVPN включён, но не входит в эту сборку приложения. Установите сборку, в которой он есть.';

  @override
  String get navShop => 'Магазин';

  @override
  String get addSheetTitle => 'Добавить';

  @override
  String get addSheetClipboard => 'Из буфера обмена';

  @override
  String get addSheetClipboardBody =>
      'Добавляет скопированную ссылку или конфиг';

  @override
  String get addSheetUrl => 'Добавить по адресу';

  @override
  String get addSheetUrlBody =>
      'Ссылка подписки или одиночная ссылка (vless://, wireguard://…)';

  @override
  String get addSheetQr => 'Сканировать QR-код';

  @override
  String get addSheetQrBody => 'Камерой или из изображения';

  @override
  String get addSheetFile => 'Импорт файла';

  @override
  String get addSheetFileBody => '.json · .conf · .ovpn · .txt';

  @override
  String get addSheetManual => 'Создать конфиг вручную';

  @override
  String get addSheetManualBody =>
      'Пошаговая форма для поддерживаемых протоколов';

  @override
  String get addClipboardEmpty => 'Буфер обмена пуст.';

  @override
  String get manualTitle => 'Ручной конфиг';

  @override
  String get manualIntro =>
      'Введённое превращается в обычную ссылку и проверяется как вставленная перед сохранением.';

  @override
  String get manualProtocol => 'Протокол';

  @override
  String get manualName => 'Название (необязательно)';

  @override
  String get manualHost => 'Адрес сервера';

  @override
  String get manualPort => 'Порт';

  @override
  String get manualUuid => 'UUID';

  @override
  String get manualPassword => 'Пароль';

  @override
  String get manualMethod => 'Метод шифрования';

  @override
  String get manualSecurity => 'Безопасность';

  @override
  String get manualNone => 'Нет';

  @override
  String get manualSni => 'SNI (имя сервера)';

  @override
  String get manualFingerprint => 'Отпечаток (необязательно)';

  @override
  String get manualPublicKey => 'Публичный ключ REALITY';

  @override
  String get manualShortId => 'Short ID';

  @override
  String get manualTransport => 'Транспорт';

  @override
  String get manualPath => 'Путь';

  @override
  String get manualHostHeader => 'Заголовок Host (необязательно)';

  @override
  String get manualServiceName => 'Имя сервиса gRPC';

  @override
  String get manualVision => 'XTLS Vision (flow)';

  @override
  String get manualInsecure => 'Разрешить недействительный сертификат';

  @override
  String get manualInsecureBody =>
      'Только для своих тестовых серверов: посредник сможет читать трафик.';

  @override
  String get manualNeedPassword => 'Введите пароль.';

  @override
  String get shopSoonTitle => 'Магазин ещё не открыт';

  @override
  String get shopSoonBody =>
      'Вход, управление подпиской и покупки появятся в следующем обновлении. Пока можно добавить свой конфиг или подписку через +.';

  @override
  String get shopReadyTitle => 'Купить или продлить';

  @override
  String get shopReadyBody =>
      'Тарифы и цены приходят с нашего сервера магазина; после оплаты подписка добавится в приложение.';

  @override
  String get shopAddOwn => 'Добавить свой конфиг';

  @override
  String get shopComing => 'Скоро';

  @override
  String get shopComingLogin => 'Вход в аккаунт';

  @override
  String get shopComingLoginBody => 'По ссылке подписки или логину';

  @override
  String get shopComingManage => 'Управление и продление';

  @override
  String get shopComingManageBody =>
      'Остаток трафика и дней, продление в приложении';

  @override
  String get shopComingBuy => 'Купить тариф';

  @override
  String get shopComingBuyBody => 'Перевод на карту с подтверждением или USDT';

  @override
  String get homeRefreshSub => 'Обновить подписку';

  @override
  String get serversFilesGroup => 'Файлы WG/OVPN';

  @override
  String get serversFastestNone => 'Ни один сервер группы не ответил.';

  @override
  String serversFastestPicked(String name) {
    return 'Быстрейший: $name';
  }

  @override
  String serversSubtitle(int servers, int groups) {
    return 'Серверов: $servers · групп: $groups';
  }

  @override
  String get serversSearch => 'Поиск по имени, протоколу или адресу';

  @override
  String get commonClear => 'Очистить';

  @override
  String get serversAllProtocols => 'Все';

  @override
  String get serversNoMatch => 'Ничего не найдено.';

  @override
  String get serversUdpReady => 'UDP · готов';

  @override
  String get settingsSearch => 'Поиск в настройках, напр. DNS';

  @override
  String get settingsModeSimple => 'Простые';

  @override
  String get settingsNoMatch => 'Ничего не найдено.';

  @override
  String get settingsSimpleHint =>
      '«Простые» показывают повседневные настройки. Переключитесь на «Дополнительно», чтобы увидеть все; поиск находит любую настройку.';

  @override
  String get groupAccount => 'Аккаунт и подписка';

  @override
  String get groupAccountBody =>
      'Подписки, исходная точка глобуса, информация о серверах';

  @override
  String get groupConnectionBody =>
      'Kill switch, запуск при включении, автоподключение, общий доступ к прокси';

  @override
  String get groupRouting => 'Маршрутизация и DNS';

  @override
  String get groupRoutingBody =>
      'Режим маршрутизации, туннель по приложениям, DNS, IPv6';

  @override
  String get groupCores => 'Ядра и протоколы';

  @override
  String get groupCoresBody =>
      'Журнал ядра, параметры TUN, обход цензуры, параметры протоколов';

  @override
  String get groupAppearance => 'Внешний вид и язык';

  @override
  String get groupAppearanceBody => 'Тема, язык, цифры, календарь, анимация';

  @override
  String get groupNotifications => 'Уведомления';

  @override
  String get groupNotificationsBody =>
      'Настройки уведомлений Android для этого приложения';

  @override
  String get groupSecurityBody =>
      'Блокировка приложения, защита от скриншотов, конфиденциальность';

  @override
  String get groupData => 'Данные и резервная копия';

  @override
  String get groupDataBody => 'Зашифрованная копия, восстановление, статистика';

  @override
  String get groupSupport => 'Поддержка и о приложении';

  @override
  String get groupSupportBody => 'Связь, журнал соединения, лицензии, версия';

  @override
  String get settingsEmptyGroup =>
      'Всё на этой странице относится к режиму «Дополнительно». Включите его вверху настроек.';

  @override
  String get settingsMoreAdvanced =>
      'Больше параметров — в режиме «Дополнительно».';

  @override
  String get settingsPrivacyBody => 'Что приложение хранит и отправляет';

  @override
  String get testUrlsTitle => 'Адреса проверки';

  @override
  String get testUrlsIntro =>
      'Только для измерений: реальная задержка через каждый сервер и внешний IP / страна после подключения. Только http и https.';

  @override
  String get testUrlsDelay => 'Адрес проверки задержки';

  @override
  String get testUrlsDelayHint =>
      'Должен быстро отвечать пустой страницей (напр. 204).';

  @override
  String get testUrlsIp => 'Адрес внешнего IP и страны';

  @override
  String get testUrlsIpFallback => 'Запасной адрес (необязательно)';

  @override
  String get testUrlsIpHint =>
      'Оба опрашиваются сразу; берётся первый настоящий ответ. JSON (ip, country_code) или формат Cloudflare trace.';

  @override
  String get testUrlsReconnect => 'Действует со следующего подключения';

  @override
  String get testUrlsDefault => 'По умолчанию';

  @override
  String get testUrlsTest => 'Проверить';

  @override
  String get testUrlsTesting => 'Проверка…';

  @override
  String get testUrlsSaved => 'Сохранено.';

  @override
  String get testUrlsSavedReconnect =>
      'Сохранено. Будет использовано при следующем подключении.';

  @override
  String testUrlsDelayOk(String ms) {
    return 'Задержка: ответ за $ms мс';
  }

  @override
  String get testUrlsDelayFail => 'Задержка: нет ответа';

  @override
  String testUrlsIpOk(String ip, String country) {
    return 'Внешний IP: $ip ($country)';
  }

  @override
  String get testUrlsIpFail => 'Внешний IP: ни один адрес не ответил';

  @override
  String get testUrlsErrEmpty => 'Введите адрес.';

  @override
  String get testUrlsErrSpaces => 'Адрес не может содержать пробелы.';

  @override
  String get testUrlsErrScheme => 'Только адреса http:// или https://.';

  @override
  String get testUrlsErrHost => 'В адресе нет имени сервера.';

  @override
  String get announceOpenTitle => 'Открыть эту ссылку?';

  @override
  String get announceOpen => 'Открыть';

  @override
  String get announceOpenLink => 'Открыть ссылку';

  @override
  String usageDaysUnit(String n) {
    return '$n дн.';
  }

  @override
  String get usageUnlimited => 'Без ограничений';

  @override
  String get usageRefreshed => 'Подписка обновлена';

  @override
  String usageRefreshFailed(String reason) {
    return 'Не удалось обновить: $reason';
  }

  @override
  String serverReplacedNotice(String name) {
    return 'Выбранный сервер удалён при обновлении. Вместо него выбран: $name';
  }

  @override
  String get homeConnectedWord => 'Подключено';

  @override
  String get homeDisconnectedWord => 'Отключено';

  @override
  String get themeNote =>
      'Смена темы перекрашивает кольца, кнопки, карточки, графики и навигацию. Расположение элементов не меняется.';

  @override
  String get fabTitle => 'Плавающая кнопка';

  @override
  String get fabTitleBody => 'Размер, положение и поведение кнопки подключения';

  @override
  String get fabSize => 'Размер';

  @override
  String get fabSizeSmall => 'Маленькая';

  @override
  String get fabSizeDefault => 'По умолчанию';

  @override
  String get fabSizeLarge => 'Большая';

  @override
  String get fabFixed => 'Фиксированное положение';

  @override
  String get fabFixedBody => 'Отключает перетаскивание';

  @override
  String get fabSnap => 'Прилипать к краю';

  @override
  String get fabSnapMargin => 'Отступ от края';

  @override
  String get fabAutoDim => 'Затемнять в простое';

  @override
  String get fabOff => 'Выкл.';

  @override
  String get fabShowPing => 'Показывать плашку Ping';

  @override
  String get fabHaptic => 'Тактильный отклик';

  @override
  String get fabConfirmDisconnect => 'Подтверждать отключение';

  @override
  String get fabConfirmDisconnectQ => 'Отключить VPN?';

  @override
  String get fabShowEverywhere => 'Показывать на всех экранах';

  @override
  String get fabShowEverywhereBody => 'Выкл.: только на главной';

  @override
  String get fabReset => 'Сбросить положение';

  @override
  String get fabLabelConnecting => 'Подключение, нажмите для отмены';

  @override
  String get fabLabelLocked => 'Подписка закончилась, нажмите для сведений';

  @override
  String get fabMoveLeft => 'К левому краю';

  @override
  String get fabMoveRight => 'К правому краю';

  @override
  String get fabPing => 'Ping';

  @override
  String get fabNoServerHint => 'Сначала выберите сервер';

  @override
  String get cfgChooseServer => 'Выберите сервер';

  @override
  String get cfgChooseServerBody => 'Нажмите, чтобы открыть серверы';

  @override
  String get cfgExitIp => 'Выходной IP';

  @override
  String get cfgCopied => 'Скопировано';

  @override
  String get cfgDownSpeed => 'Загрузка';

  @override
  String get cfgUpSpeed => 'Отдача';

  @override
  String cfgTotalOf(String value) {
    return 'всего $value';
  }

  @override
  String cfgPerSecond(String value) {
    return '$value/с';
  }

  @override
  String get settingsShowIp => 'Показывать выходной IP на главной';

  @override
  String get serversConnectFastest => 'Подключить самый быстрый';

  @override
  String serversSelectedHint(String name) {
    return 'Выбрано: $name';
  }

  @override
  String get settingsGlobeOrigin => 'Точка отправления на глобусе';

  @override
  String get settingsGlobeOriginBody =>
      'Страна, из которой исходят дуги на глобусе главного экрана. По умолчанию: Иран (Тегеран).';

  @override
  String get globeOriginSearch => 'Поиск страны';

  @override
  String get failoverTitle => 'Автоматическое подключение';

  @override
  String get failoverBody =>
      'Если выбранный сервер подписки не отвечает, остальные серверы этой же подписки пробуются по одному. Включается и выключается для каждой подписки на вкладке «Серверы».';

  @override
  String get failoverAttempts => 'Сколько серверов пробовать';

  @override
  String get failoverAttemptsBody => 'Не больше этого числа, включая выбранный';

  @override
  String get failoverTimeout => 'Время на одну попытку';

  @override
  String get failoverTimeoutBody =>
      'Сколько времени сервер может отвечать через туннель';

  @override
  String failoverSeconds(String n) {
    return '$n с';
  }

  @override
  String errFailoverAll(String n) {
    return 'Ни один из $n опробованных серверов не ответил. Проверьте сеть или попробуйте другую подписку.';
  }

  @override
  String get serversAutoConnect => 'Автоподключение';

  @override
  String serversHeaderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n сервера',
      many: '$n серверов',
      few: '$n сервера',
      one: '$n сервер',
    );
    return '$_temp0';
  }

  @override
  String get serversMenu => 'Ещё';

  @override
  String get serversUnfavorite => 'Убрать из избранного';

  @override
  String get settingsShowInfoEntries => 'Показывать информационные записи';

  @override
  String get settingsShowInfoEntriesBody =>
      'Некоторые панели добавляют фиктивные записи, несущие только информацию (код пользователя, квота, срок). Они никогда не являются серверами. Выкл.: только в сведениях о подписке. Вкл.: также списком над серверами, только для чтения.';

  @override
  String get subsInfoTitle => 'Информация от панели';

  @override
  String get shopDevTitle => 'В разработке';

  @override
  String get shopDevBody =>
      'Магазин ещё не открыт. Свои конфигурации и подписки можно добавить уже сейчас.';

  @override
  String get aboutPrivacyBodyNoShop =>
      'Ваши настройки, конфигурации и подписки остаются на этом телефоне, журнал вашего трафика не ведётся. Приложение обращается только к адресам, которые вы ему дали: ссылки ваших подписок и тестовые адреса в настройках.';

  @override
  String profilesErrUnsafe(String directive) {
    return 'Этот файл требует от OpenVPN запускать программы или открывать порт управления ($directive). Приложение никогда не запускает скрипты, поэтому файл не импортирован.';
  }

  @override
  String get serversCoreTitle => 'Ядро';

  @override
  String get serversSourceTitle => 'Конфиги и подписки';

  @override
  String get serversSortPing => 'Сортировка: пинг';

  @override
  String get serversSortList => 'Сортировка: порядок списка';

  @override
  String get settingsSendDevice =>
      'Отправлять данные об устройстве поставщику подписки';

  @override
  String get settingsSendDeviceBody =>
      'Позволяет поставщику применять лимит устройств. Хешированный ID устройства, модель телефона и версия Android отправляются только на ваши собственные ссылки подписки.';

  @override
  String get sendDeviceOffTitle => 'Отключить отправку данных об устройстве?';

  @override
  String get sendDeviceOffBody =>
      'Подписки с ограничением числа устройств могут перестать работать или не обновляться на этом телефоне, пока опция выключена.';

  @override
  String get sendDeviceOffConfirm => 'Отключить';

  @override
  String get settingsThisDevice => 'Это устройство';

  @override
  String thisDeviceLine(String model, String os, String id) {
    return '$model · Android $os · ID $id';
  }

  @override
  String get thisDeviceCopy => 'Копировать ID устройства';

  @override
  String get thisDeviceCopied =>
      'ID устройства скопирован. Отправьте его в поддержку, если нужно освободить место.';

  @override
  String get deviceLimitTitle => 'Лимит устройств достигнут';

  @override
  String get deviceLimitBody =>
      'Для этой подписки достигнут лимит устройств. Удалите старое устройство в своём аккаунте или обратитесь в поддержку. Ваши серверы сохранены.';

  @override
  String get deviceLimitContact => 'Связаться с поддержкой';

  @override
  String get aboutPrivacyDevice =>
      'Лимит устройств: при добавлении или обновлении подписки приложение отправляет поставщику хешированный ID устройства (SHA-256 от Android ID с солью бренда, никогда не исходное значение), модель телефона и версию Android, а также название приложения в User-Agent. Это уходит только на адрес самой ссылки подписки, никогда третьим лицам, и не пишется в журнал. Можно отключить в Настройки > Аккаунт и подписка; подписки с лимитом устройств тогда могут перестать работать.';

  @override
  String get shopActBuy => 'Купить';

  @override
  String get shopActInvite => 'Пригласить';

  @override
  String get shopAmount => 'Сумма';

  @override
  String get shopBalance => 'Баланс';

  @override
  String get shopBuyAsk => 'Как продолжить?';

  @override
  String get shopChangePassword => 'Сменить пароль';

  @override
  String get shopCheckoutTitle => 'Оформление заказа';

  @override
  String get shopChooseMethod => 'Сначала выберите способ оплаты.';

  @override
  String get shopCoupon => 'Промокод';

  @override
  String get shopCouponApply => 'Применить';

  @override
  String shopCouponOk(String amount) {
    return 'Промокод применён: -$amount';
  }

  @override
  String get shopCryptoAddress => 'Адрес';

  @override
  String shopCryptoStep(String amount, String asset, String network) {
    return 'Отправьте ровно $amount $asset в сети $network на адрес ниже. Другая сумма или сеть не распознаются.';
  }

  @override
  String get shopCurrentPassword => 'Текущий пароль';

  @override
  String shopDaysLeft(String days) {
    return 'Осталось дней: $days';
  }

  @override
  String get shopDeleteAccount => 'Запросить удаление аккаунта';

  @override
  String get shopDeleteBody =>
      'Аккаунт и его данные будут удалены после проверки запроса командой магазина. Подписки, уже добавленные в приложение, останутся на этом телефоне.';

  @override
  String get shopDeleteSent => 'Запрос отправлен.';

  @override
  String get shopDevices => 'Устройства и сеансы';

  @override
  String get shopDiscount => 'Скидка';

  @override
  String get shopEmail => 'Эл. почта (необязательно)';

  @override
  String get shopEndSession => 'Выйти на этом устройстве';

  @override
  String get shopErrAnswer => 'Не удалось разобрать ответ магазина.';

  @override
  String get shopErrBalance => 'На кошельке недостаточно средств.';

  @override
  String get shopErrCode => 'Неверный код.';

  @override
  String get shopErrCodeExpired => 'Срок действия кода истёк. Запросите новый.';

  @override
  String get shopErrCoupon => 'Этот промокод недействителен.';

  @override
  String get shopErrCredentials => 'Неверная электронная почта или пароль.';

  @override
  String get shopErrLimited =>
      'Этот вход ограничен. Войдите по электронной почте и паролю.';

  @override
  String shopErrRate(int s) {
    return 'Слишком много попыток. Подождите $s с и повторите.';
  }

  @override
  String get shopErrSession => 'Сеанс завершён. Войдите снова.';

  @override
  String get shopErrValidation => 'Проверьте поля и повторите попытку.';

  @override
  String get shopFromStaff => 'Поддержка';

  @override
  String get shopFromYou => 'Вы';

  @override
  String get shopGatewayCheck => 'Я оплатил: проверить';

  @override
  String get shopGatewayOpen => 'Открыть страницу оплаты';

  @override
  String get shopGatewayStep =>
      'Откройте страницу оплаты и оплатите. Когда вернётесь, эта страница обновится сама.';

  @override
  String get shopGuestNote =>
      'Новый клиент: аккаунт и подписка будут созданы после оплаты. Укажите, как с вами связаться.';

  @override
  String get shopGuestPhone => 'Номер телефона';

  @override
  String get shopGuestTelegram => 'Имя пользователя Telegram';

  @override
  String get shopHaveSub => 'У меня уже есть подписка';

  @override
  String get shopHaveSubBody =>
      'Войдите с подпиской, которая уже есть в приложении.';

  @override
  String shopHello(String name) {
    return 'Здравствуйте, $name';
  }

  @override
  String shopLastSeen(String date) {
    return 'Последняя активность $date';
  }

  @override
  String shopLastUpdated(String date) {
    return 'Обновлено: $date. Сервер недоступен.';
  }

  @override
  String get shopLimitedBanner =>
      'Ограниченный вход (по подписке). Войдите по номеру телефона, чтобы покупать и менять настройки.';

  @override
  String get shopLockPrompt => 'Открыть аккаунт';

  @override
  String get shopLockedBody =>
      'Раздел аккаунта заблокирован. Подтвердите отпечатком, лицом или PIN-кодом телефона.';

  @override
  String get shopLogin => 'Войти';

  @override
  String get shopLoginBody => 'По электронной почте и паролю.';

  @override
  String get shopLoginCode => 'Код';

  @override
  String get shopLoginEmail => 'Электронная почта';

  @override
  String get shopLoginEmailInvalid =>
      'Введите корректный адрес электронной почты.';

  @override
  String get shopLoginForgot => 'Забыли пароль?';

  @override
  String get shopLoginHidePassword => 'Скрыть пароль';

  @override
  String get shopLoginOr => 'Или';

  @override
  String get shopLoginPassword => 'Пароль';

  @override
  String get shopLoginPasswordEmpty => 'Введите пароль.';

  @override
  String get shopLoginPhone => 'Номер телефона';

  @override
  String shopLoginResend(int s) {
    return 'Повторить через $s с';
  }

  @override
  String get shopLoginSendCode => 'Отправить код';

  @override
  String get shopLoginSubFail =>
      'Магазин не узнал ни одной подписки из этого приложения.';

  @override
  String get shopLoginSubNone => 'В приложении пока нет подписок.';

  @override
  String get shopLoginShowPassword => 'Показать пароль';

  @override
  String get shopLoginTelegram => 'Войти через Telegram';

  @override
  String get shopLoginTelegramWait => 'Ожидание Telegram…';

  @override
  String get shopLoginTitle => 'Вход';

  @override
  String get shopLoginVerify => 'Войти';

  @override
  String get shopLoginWithCode => 'Код из SMS';

  @override
  String get shopLoginWithPassword => 'Почта и пароль';

  @override
  String get shopLogout => 'Выйти';

  @override
  String get shopLogoutBody =>
      'Вы выйдете из аккаунта. Подписки, уже добавленные в приложение, останутся в нём.';

  @override
  String get shopMethodCard => 'Перевод с карты на карту';

  @override
  String get shopMethodCrypto => 'Криптовалюта';

  @override
  String get shopMethodGateway => 'Онлайн-оплата';

  @override
  String get shopMethodGatewayHint =>
      'Оплатите на странице банка или платёжного шлюза.';

  @override
  String get shopMethodWallet => 'Баланс кошелька';

  @override
  String get shopMethodWalletHint => 'Оплата сразу с баланса.';

  @override
  String get shopMore => 'Ещё';

  @override
  String get shopName => 'Имя';

  @override
  String get shopNewCustomer => 'Я новый клиент';

  @override
  String get shopNewCustomerBody =>
      'Сначала оплатите; аккаунт создадут за вас.';

  @override
  String get shopNewPassword => 'Новый пароль (не менее 8 символов)';

  @override
  String get shopNewTicket => 'Новое обращение';

  @override
  String get shopNoSessions => 'Других устройств нет.';

  @override
  String get shopNoSubs => 'Подписок пока нет. Купите тариф, чтобы начать.';

  @override
  String get shopNoTickets => 'Обращений пока нет.';

  @override
  String get shopNoTransactions => 'Операций пока нет.';

  @override
  String get shopOpenWeb => 'Открыть на сайте';

  @override
  String get shopPay => 'Оплатить';

  @override
  String get shopPlansTitle => 'Тарифы';

  @override
  String get shopProfile => 'Профиль';

  @override
  String get shopPublicBody =>
      'Тарифы и цены берутся с сайта. Войдите, чтобы увидеть аккаунт, или купите как новый клиент.';

  @override
  String get shopPublicTitle => 'Купить подписку';

  @override
  String get shopRecommended => 'Рекомендуем';

  @override
  String get shopReferral => 'Пригласить друзей';

  @override
  String get shopReferralCode => 'Ваш код';

  @override
  String shopReferralEarned(String amount) {
    return 'Заработано: $amount';
  }

  @override
  String shopReferralInvited(String n) {
    return 'Приглашено друзей: $n';
  }

  @override
  String get shopReferralLink => 'Ваша ссылка';

  @override
  String get shopSaved => 'Сохранено';

  @override
  String get shopSessions => 'Устройства с входом';

  @override
  String get shopSubActive => 'Активна';

  @override
  String get shopSubExpired => 'Истекла';

  @override
  String get shopSubsTitle => 'Ваши подписки';

  @override
  String get shopSuccessAdded => 'Добавлено на экран «Серверы».';

  @override
  String shopSuccessExpiry(String date) {
    return 'Действует до $date';
  }

  @override
  String get shopTicketAnswered => 'Есть ответ';

  @override
  String get shopTicketClosed => 'Закрыто';

  @override
  String get shopTicketMessage => 'Ваше сообщение';

  @override
  String get shopTicketOpen => 'Открыто';

  @override
  String get shopTicketReply => 'Написать ответ';

  @override
  String get shopTicketSend => 'Отправить';

  @override
  String get shopTicketSubject => 'Тема';

  @override
  String get shopTickets => 'Обращения в поддержку';

  @override
  String get shopTopUp => 'Пополнить кошелёк';

  @override
  String get shopTopUpAmount => 'Сумма пополнения';

  @override
  String get shopTopUpDone => 'Кошелёк пополнен!';

  @override
  String get shopTotal => 'Итого';

  @override
  String get shopTransactions => 'Операции';

  @override
  String get shopTxPurchase => 'Покупка';

  @override
  String get shopTxRefund => 'Возврат';

  @override
  String get shopTxReward => 'Награда';

  @override
  String get shopTxTopup => 'Пополнение';

  @override
  String get shopUnlock => 'Разблокировать';

  @override
  String get shopUpgrade => 'Улучшить';

  @override
  String shopUsage(String used, String total) {
    return 'Использовано $used из $total';
  }

  @override
  String get shopWallet => 'Кошелёк';

  @override
  String get shopWebBlocked =>
      'Этот адрес здесь не разрешён, поэтому он не был открыт.';

  @override
  String get shopSecureScreens => 'Запретить скриншоты в магазине';

  @override
  String get shopSecureScreensBody =>
      'Скриншоты на экранах входа и оплаты магазина запрещены.';

  @override
  String get shopLockAccount => 'Заблокировать аккаунт магазина';

  @override
  String get shopLockAccountBody =>
      'Перед показом аккаунта магазина запрашивает отпечаток, лицо или PIN телефона.';
}
