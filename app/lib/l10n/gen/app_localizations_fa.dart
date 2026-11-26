// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get navHome => 'خانه';

  @override
  String get navServers => 'سرورها';

  @override
  String get navStats => 'آمار';

  @override
  String get navRouting => 'مسیریابی';

  @override
  String get navSettings => 'تنظیمات';

  @override
  String get homeBuy => 'خرید اشتراک';

  @override
  String get homeAddConfig => 'افزودن کانفیگ';

  @override
  String get homeConnectLabel => 'اتصال';

  @override
  String get homeConnecting => 'در حال اتصال…';

  @override
  String get homeVerifying => 'در حال بررسی اتصال…';

  @override
  String get homeDisconnecting => 'در حال قطع…';

  @override
  String get homeFailed => 'اتصال برقرار نشد';

  @override
  String get homeDetails => 'جزئیات اتصال';

  @override
  String get homeDisconnectLabel => 'قطع اتصال';

  @override
  String get errNoProfile => 'اول یک کانفیگ اضافه کن.';

  @override
  String get errPermission => 'اجازه‌ی VPN داده نشد.';

  @override
  String get errStart => 'اتصال شروع نشد.';

  @override
  String get errNoResponse =>
      'سرور جواب نمی‌دهد. کانفیگ را بررسی کن یا سرور دیگری امتحان کن.';

  @override
  String get addTitle => 'افزودن کانفیگ';

  @override
  String get addFromClipboard => 'از کلیپ‌بورد';

  @override
  String get addSave => 'ذخیره';

  @override
  String get addSaved => 'کانفیگ ذخیره شد';

  @override
  String get addErrUuid => 'شناسه‌ی کاربر (UUID) در لینک معتبر نیست.';

  @override
  String get addErrHost => 'آدرس سرور در لینک معتبر نیست.';

  @override
  String get addErrPort => 'پورت در لینک معتبر نیست.';

  @override
  String addErrTransport(String transport) {
    return 'نوع انتقال «$transport» در این هسته پشتیبانی نمی‌شود.';
  }

  @override
  String addErrSecurity(String security) {
    return 'نوع امنیت «$security» پشتیبانی نمی‌شود.';
  }

  @override
  String get addErrReality => 'این لینک REALITY کلید عمومی (pbk) ندارد.';

  @override
  String addErrEncryption(String kind) {
    return 'این نوع رمزگذاری VLESS ($kind) پشتیبانی نمی‌شود.';
  }

  @override
  String get addServer => 'سرور';

  @override
  String get addTabLink => 'لینک';

  @override
  String get addTabQr => 'QR';

  @override
  String get addTabFile => 'فایل';

  @override
  String get addLinkHint => 'لینک اشتراک یا لینک کانفیگ (هر خط یکی)';

  @override
  String get addScanCamera => 'اسکن با دوربین';

  @override
  String get addQrFromImage => 'QR از عکس';

  @override
  String get addPickFile => 'انتخاب فایل';

  @override
  String addFound(int count) {
    return '$count کانفیگ پیدا شد';
  }

  @override
  String get addIsSubscription => 'لینک اشتراک';

  @override
  String get addAdding => 'در حال افزودن…';

  @override
  String get addNothing => 'چیز قابل استفاده‌ای پیدا نشد.';

  @override
  String get addErrUnknownScheme => 'این نوع لینک شناخته نشد.';

  @override
  String addErrLater(String scheme) {
    return '$scheme در نسخه‌ی بعد اضافه می‌شود.';
  }

  @override
  String addErrMethod(String method) {
    return 'روش رمزنگاری «$method» برای Shadowsocks پشتیبانی نمی‌شود.';
  }

  @override
  String addErrPlugin(String plugin) {
    return 'افزونه‌ی «$plugin» برای Shadowsocks پشتیبانی نمی‌شود.';
  }

  @override
  String get addErrBadLink => 'لینک خراب است.';

  @override
  String get addNoCamera => 'دوربین باز نشد.';

  @override
  String get fetchBadUrl => 'این لینک اشتراک معتبر نیست.';

  @override
  String fetchHttp(String code) {
    return 'پنل با خطای $code جواب داد.';
  }

  @override
  String get fetchNetwork => 'به پنل دسترسی نشد.';

  @override
  String get fetchTimeout => 'پنل به‌موقع جواب نداد.';

  @override
  String get fetchEmpty => 'اشتراک خالی است.';

  @override
  String get importTitle => 'این اضافه شود؟';

  @override
  String get importFromOtherApp => 'از برنامه‌ی دیگری باز شد.';

  @override
  String get importWarn =>
      'فقط لینک‌هایی را اضافه کن که به منبعشان اعتماد داری؛ کانفیگ تعیین می‌کند ترافیکت از کجا برود.';

  @override
  String get importAdd => 'افزودن';

  @override
  String get importCancel => 'انصراف';

  @override
  String get serversAuto => 'خودکار (سریع‌ترین)';

  @override
  String get serversAutoHint =>
      'سریع‌ترین سرور سالم را انتخاب می‌کند و فقط وقتی عوضش می‌کند که سرور دیگری واقعاً سریع‌تر باشد.';

  @override
  String get serversManualGroup => 'کانفیگ‌های من';

  @override
  String get serversTestAll => 'تست همه';

  @override
  String get serversTesting => 'در حال تست…';

  @override
  String get serversEmpty => 'هنوز سروری نیست. اشتراک یا کانفیگ اضافه کن.';

  @override
  String get serversNoAnswer => 'جواب نمی‌دهد';

  @override
  String get serversNotTested => 'تست نشده';

  @override
  String serversMs(String ms) {
    return '$ms میلی‌ثانیه';
  }

  @override
  String get serversTcpLabel => 'پینگ TCP';

  @override
  String get serversDelayLabel => 'تأخیر واقعی';

  @override
  String get serversNeedDisconnect => 'برای تست این گروه، اول اتصال را قطع کن.';

  @override
  String serversSkipped(int count) {
    return '$count کانفیگ به نسخه‌ی بعدی اپ نیاز دارد.';
  }

  @override
  String get serverDetailsTitle => 'جزئیات سرور';

  @override
  String get serverUse => 'استفاده از این سرور';

  @override
  String get serverInUse => 'در حال استفاده';

  @override
  String get serverFavorite => 'علاقه‌مندی';

  @override
  String get serverDelete => 'حذف';

  @override
  String get serverTestNow => 'تست این سرور';

  @override
  String get speedTest => 'تست سرعت';

  @override
  String get speedRunning => 'در حال اندازه‌گیری…';

  @override
  String get speedNeedConnect => 'برای تست سرعت اول وصل شو.';

  @override
  String get speedDownload => 'دانلود';

  @override
  String get speedUpload => 'آپلود';

  @override
  String speedMbps(String value) {
    return '$value مگابیت بر ثانیه';
  }

  @override
  String get speedFailed => 'اندازه‌گیری ناموفق بود.';

  @override
  String get subsTitle => 'اشتراک‌ها';

  @override
  String subsUsedOf(String used, String total) {
    return '$used از $total';
  }

  @override
  String get subsUnlimited => 'نامحدود';

  @override
  String subsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days روز مانده',
      zero: 'امروز تمام می‌شود',
    );
    return '$_temp0';
  }

  @override
  String get subsExpired => 'منقضی شده';

  @override
  String get subsNoExpiry => 'بدون تاریخ انقضا';

  @override
  String subsExpires(String date) {
    return 'انقضا: $date';
  }

  @override
  String subsUpdated(String when) {
    return 'به‌روزرسانی: $when';
  }

  @override
  String get subsUpdateNow => 'به‌روزرسانی';

  @override
  String get subsUpdateFailed =>
      'آخرین به‌روزرسانی ناموفق بود. لیست قبلی سرورها حفظ شده است.';

  @override
  String get subsHistory => 'تاریخچه‌ی به‌روزرسانی';

  @override
  String subsHistoryOk(int count) {
    return '$count سرور';
  }

  @override
  String get subsDelete => 'حذف اشتراک';

  @override
  String get subsSupport => 'پشتیبانی';

  @override
  String subsServers(int count) {
    return '$count سرور';
  }

  @override
  String get subsRunningOut => 'رو به اتمام: کمتر از ۳ روز یا ۱۰٪ حجم مانده.';

  @override
  String get subsAdd => 'افزودن اشتراک یا کانفیگ';

  @override
  String get subsAnnounce => 'اطلاعیه';

  @override
  String get subsAutoUpdate => 'به‌روزرسانی خودکار';

  @override
  String subsIntervalPanel(int hours) {
    return 'طبق پنل (هر $hours ساعت)';
  }

  @override
  String subsInterval(int hours) {
    return 'هر $hours ساعت';
  }

  @override
  String subsNextUpdate(String when) {
    return 'به‌روزرسانی بعدی: $when';
  }

  @override
  String get subsAutoOff =>
      'خاموش است. فقط با دکمه‌ی به‌روزرسانی به‌روز می‌شود.';

  @override
  String get serversAllGroup => 'همه';

  @override
  String get serversUpdate => 'به‌روزرسانی';

  @override
  String get serversUpdating => 'در حال به‌روزرسانی…';

  @override
  String serversUpdated(int count) {
    return 'به‌روز شد · $count سرور';
  }

  @override
  String serversAutoNow(String name) {
    return 'الان: $name';
  }

  @override
  String serversAutoBest(String name) {
    return 'سریع‌ترین در آخرین تست: $name';
  }

  @override
  String homeAutoServer(String name) {
    return 'خودکار · $name';
  }

  @override
  String get detailsState => 'وضعیت';

  @override
  String get detailsServer => 'سرور';

  @override
  String get detailsProtocol => 'پروتکل';

  @override
  String get detailsDuration => 'مدت اتصال';

  @override
  String get detailsDownload => 'دانلود';

  @override
  String get detailsUpload => 'آپلود';

  @override
  String get detailsIpBefore => 'IP عمومی قبل از اتصال';

  @override
  String get detailsIpAfter => 'IP عمومی الان';

  @override
  String get detailsCountry => 'کشور';

  @override
  String get detailsUnknown => 'نامعلوم';

  @override
  String detailsSource(String source) {
    return 'منبع: $source';
  }

  @override
  String get detailsTrafficSource =>
      'شمارنده‌ی ترافیک از خود هسته‌ی sing-box می‌آید.';

  @override
  String get welcomeTitle => 'چطور شروع کنیم؟';

  @override
  String get welcomeBuyTitle => 'اشتراک می‌خرم';

  @override
  String get welcomeBuyBody =>
      'پلن را انتخاب کن و پرداخت کن؛ اشتراک خودش داخل اپ اضافه می‌شود و همین‌جا تمدیدش می‌کنی.';

  @override
  String get welcomeBuyTagUsdt => 'تتر: فوری';

  @override
  String get welcomeBuyTagCard => 'کارت: بعد از تأیید';

  @override
  String get welcomeOwnTitle => 'کانفیگ خودم را دارم';

  @override
  String get welcomeOwnBody =>
      'از هر جایی: لینک اشتراک، کانفیگ VLESS / VMess / Trojan / Hysteria، WireGuard یا فایل OpenVPN.';

  @override
  String get welcomeOpenVpn => 'فایل OpenVPN یا WireGuard داری؟ واردش کن';

  @override
  String get welcomeFooter =>
      'بدون ثبت‌نام. اپ بدون خرید هم یک کلاینت کامل است.';

  @override
  String get welcomeSkip => 'رد شدن';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get settingsTheme => 'تم';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get settingsAbout => 'درباره';

  @override
  String get settingsConnection => 'اتصال';

  @override
  String get settingsDns => 'DNS';

  @override
  String get settingsSecurity => 'امنیت و حریم خصوصی';

  @override
  String get settingsKillSwitch => 'کیل‌سوییچ';

  @override
  String get settingsBackup => 'پشتیبان و بازیابی';

  @override
  String get settingsAdvanced => 'پیشرفته';

  @override
  String get appearanceDigits => 'اعداد';

  @override
  String get appearanceDigitsLocal => 'اعداد فارسی (۱۲۳)';

  @override
  String get appearanceDigitsLatin => 'اعداد لاتین (123)';

  @override
  String get appearanceCalendar => 'تقویم';

  @override
  String get appearanceCalendarJalali => 'شمسی';

  @override
  String get appearanceCalendarGregorian => 'میلادی';

  @override
  String appearancePreview(String date) {
    return 'امروز: $date';
  }

  @override
  String get themeTitle => 'تم';

  @override
  String get themeSoftPurple => 'بنفش ملایم';

  @override
  String get themeIceBlue => 'آبی یخی';

  @override
  String get themeAurora => 'شفق';

  @override
  String get themeMinimalBlue => 'آبی مینیمال';

  @override
  String get themeMinimalYellow => 'زرد مینیمال';

  @override
  String get themeMinimalPink => 'صورتی مینیمال';

  @override
  String get themeOled => 'مشکی خالص';

  @override
  String get themeOledHint =>
      'پس‌زمینه‌ی کاملاً سیاه · مصرف باتری کمتر روی صفحه‌ی OLED';

  @override
  String get themeSelected => 'انتخاب‌شده';

  @override
  String get languageTitle => 'زبان';

  @override
  String get languageSystem => 'پیش‌فرض سیستم';

  @override
  String get languageNeedsTranslation => 'در انتظار ترجمه';

  @override
  String get languageSearch => 'جستجوی زبان';

  @override
  String get aboutTitle => 'درباره';

  @override
  String aboutVersion(String version, String build) {
    return 'نسخه‌ی $version ($build)';
  }

  @override
  String get aboutSupportEmail => 'ایمیل پشتیبانی';

  @override
  String get aboutSupportTelegram => 'پشتیبانی در تلگرام';

  @override
  String get aboutWebsite => 'سایت';

  @override
  String get aboutPrivacyTitle => 'حریم خصوصی';

  @override
  String get aboutPrivacyBody =>
      'تنظیمات، کانفیگ‌ها و اشتراک‌های شما روی همین گوشی می‌مانند و هیچ لاگی از ترافیک شما نگه داشته نمی‌شود. فقط وقتی از فروشگاه استفاده می‌کنید برنامه با سرور فروشگاه حرف می‌زند. آنچه برای ورود یا خرید می‌نویسید (شماره یا نام کاربری، راه تماس برای سفارش جدید)، سفارش‌ها و عکس رسیدی که انتخاب می‌کنید، یک شناسه‌ی تصادفی نصب و یک شناسه‌ی هش‌شده‌ی دستگاه را می‌فرستد و اگر «من اشتراک دارم» را بزنید، توکن همان اشتراک را هم. مخاطبین شما را نمی‌خواند و ترافیک شما را نمی‌فرستد. ورود شما تا زمان خروج در حافظه‌ی امن گوشی می‌ماند.';

  @override
  String get aboutReportProblem => 'گزارش مشکل';

  @override
  String get aboutReportCopied =>
      'گزارش کپی شد. آن را برای پشتیبانی بفرست. هیچ لینک یا اطلاعات شخصی در آن نیست.';

  @override
  String get aboutLicense => 'مجوز: GPL-3.0';

  @override
  String get aboutLicenses => 'مجوزهای متن‌باز';

  @override
  String get storeTitle => 'خرید اشتراک';

  @override
  String storeRenewTitle(String name) {
    return 'تمدید $name';
  }

  @override
  String get storeRenewHint =>
      'یک پلن انتخاب کن؛ حجم و روزش به همین اشتراک اضافه می‌شود.';

  @override
  String get storeNotSetUp => 'فروشگاه هنوز راه‌اندازی نشده است.';

  @override
  String get storeClosed => 'فروشگاه فعلاً بسته است. کمی بعد دوباره سر بزن.';

  @override
  String get storeNoPlans => 'فعلاً پلنی برای فروش نیست.';

  @override
  String get storeRetry => 'دوباره امتحان کن';

  @override
  String get storeBuy => 'خرید';

  @override
  String get storeRenew => 'تمدید';

  @override
  String storeGb(String gb) {
    return '$gb گیگ';
  }

  @override
  String get storeUnlimitedData => 'حجم نامحدود';

  @override
  String storeDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n روز',
    );
    return '$_temp0';
  }

  @override
  String get storeNoTimeLimit => 'بدون محدودیت زمان';

  @override
  String storeUsers(String n) {
    return '$n کاربر همزمان';
  }

  @override
  String storeToman(String amount) {
    return '$amount تومان';
  }

  @override
  String storeUsdt(String amount) {
    return '$amount USDT';
  }

  @override
  String get storePayWith => 'با کدام روش پرداخت می‌کنی؟';

  @override
  String get storeMethodCard => 'کارت‌به‌کارت';

  @override
  String get storeMethodCardHint =>
      'عکس رسید را می‌فرستی؛ بعد از یک بررسی کوتاه فعال می‌شود.';

  @override
  String get storeMethodUsdt => 'تتر (USDT · TRC20)';

  @override
  String get storeMethodUsdtHint => 'به‌محض رسیدن واریز، خودکار فعال می‌شود.';

  @override
  String get storeMyOrders => 'سفارش‌های من';

  @override
  String get storeNoOrders => 'هنوز سفارشی نداری.';

  @override
  String storeOrderTitle(String id) {
    return 'سفارش $id';
  }

  @override
  String get storeOrderLabel => 'کد پیگیری';

  @override
  String get storeCardStep =>
      'دقیقاً همین مبلغ را به کارت زیر واریز کن و بعد عکس رسید را بفرست.';

  @override
  String get storeAmount => 'مبلغ';

  @override
  String get storeCardNumber => 'شماره کارت';

  @override
  String storeCardHolder(String name) {
    return 'به نام: $name';
  }

  @override
  String storeCardBank(String bank) {
    return 'بانک: $bank';
  }

  @override
  String get storeCopy => 'کپی';

  @override
  String get storeCopied => 'کپی شد';

  @override
  String get storeSendReceipt => 'انتخاب عکس رسید';

  @override
  String get storeSending => 'در حال فرستادن…';

  @override
  String get storeCancel => 'لغو سفارش';

  @override
  String get storeUsdtStep =>
      'دقیقاً همین مقدار تتر را روی شبکه‌ی TRON (TRC20) به آدرس زیر بفرست. مبلغ یا شبکه‌ی دیگر تشخیص داده نمی‌شود.';

  @override
  String get storeWallet => 'آدرس کیف پول (TRC20)';

  @override
  String storeTimeLeft(String time) {
    return 'زمان باقی‌مانده: $time';
  }

  @override
  String get storeWaitingPayment => 'منتظر واریز تو هستیم…';

  @override
  String get storeReview =>
      'رسید رسید و در حال بررسی است. این صفحه خودش به‌روز می‌شود.';

  @override
  String get storePaid => 'پرداخت تأیید شد. در حال ساخت اشتراک…';

  @override
  String get storeFailed =>
      'پرداخت تأیید شد ولی ساخت اشتراک خطا داد. پشتیبانی خبردار شده و درستش می‌کند؛ این صفحه خودش به‌روز می‌شود.';

  @override
  String get storeDone => 'اشتراکت فعال شد!';

  @override
  String get storeDoneBody =>
      'به اپ اضافه و انتخاب شد. لینک زیر را جایی نگه دار؛ اشتراک تو همین است.';

  @override
  String get storeRenewDone => 'تمدید شد!';

  @override
  String get storeRenewDoneBody =>
      'حجم و روز به اشتراکت اضافه شد؛ لینکش عوض نشد.';

  @override
  String get storeNotAddedYet =>
      'هنوز به اپ اضافه نشد؛ خودکار دوباره امتحان می‌شود.';

  @override
  String get storeYourLink => 'لینک اشتراک تو';

  @override
  String get storeGoHome => 'برو به صفحه‌ی اصلی';

  @override
  String storeRejected(String reason) {
    return 'پرداخت تأیید نشد: $reason';
  }

  @override
  String get storeReasonReceipt => 'رسید معتبر نبود.';

  @override
  String get storeReasonAmount => 'مبلغ اشتباه بود.';

  @override
  String get storeReasonOther => 'لطفاً با پشتیبانی تماس بگیر.';

  @override
  String get storeExpired => 'مهلت این سفارش تمام شد.';

  @override
  String get storeCanceled => 'این سفارش لغو شد.';

  @override
  String get storeNewOrder => 'سفارش جدید';

  @override
  String get storeSupport => 'پشتیبانی';

  @override
  String get storeStPending => 'منتظر پرداخت';

  @override
  String get storeStReview => 'در حال بررسی';

  @override
  String get storeStPaid => 'پرداخت شد';

  @override
  String get storeStDone => 'انجام شد';

  @override
  String get storeStFailed => 'در حال رفع مشکل';

  @override
  String get storeStRejected => 'تأیید نشد';

  @override
  String get storeStCanceled => 'لغو شد';

  @override
  String get storeStExpired => 'منقضی شد';

  @override
  String get storeErrNetwork =>
      'به فروشگاه وصل نشد. اینترنت را چک کن و دوباره امتحان کن.';

  @override
  String get storeErrSignature => 'جواب فروشگاه تأیید نشد و کنار گذاشته شد.';

  @override
  String get storeErrTooMany =>
      'سفارش باز زیادی داری؛ اول یکی را تمام یا لغو کن.';

  @override
  String get storeErrUnavailable => 'این پلن یا روش پرداخت دیگر در دسترس نیست.';

  @override
  String get storeErrReceipt =>
      'یک عکس JPG یا PNG کمتر از ۵ مگابایت انتخاب کن.';

  @override
  String get storeErrOrderClosed => 'این سفارش دیگر باز نیست.';

  @override
  String get storeErrBlocked =>
      'خرید از این دستگاه ممکن نیست. با پشتیبانی تماس بگیر.';

  @override
  String storeErrGeneric(String code) {
    return 'مشکلی پیش آمد ($code).';
  }

  @override
  String get errBlocked =>
      'سرور جواب نمی‌دهد. کیل‌سوییچ اینترنت را بسته تا چیزی بیرون نرود؛ برای قطع، روی دکمه بزن.';

  @override
  String get commonCancel => 'انصراف';

  @override
  String get netReconnectNeeded => 'تنظیمات عوض شد. برای اعمال، دوباره وصل شو.';

  @override
  String get netReconnect => 'وصل دوباره';

  @override
  String get routingMode => 'حالت';

  @override
  String get routingGlobal => 'جهانی';

  @override
  String get routingGlobalBody => 'همه‌چیز از VPN می‌رود (جز شبکه‌ی محلی).';

  @override
  String get routingSmart => 'هوشمند (ایران مستقیم)';

  @override
  String get routingSmartBody => 'سایت‌ها و IPهای ایرانی مستقیم، بقیه از VPN.';

  @override
  String get routingDirect => 'مستقیم';

  @override
  String get routingDirectBody =>
      'همه‌چیز مستقیم؛ فقط قانون‌هایی که «VPN» گذاشته‌ای از VPN می‌روند.';

  @override
  String get routingProfile => 'پروفایل';

  @override
  String get routingDefaultProfile => 'پیش‌فرض';

  @override
  String get routingNewProfile => 'پروفایل جدید';

  @override
  String get routingProfileName => 'اسم پروفایل';

  @override
  String get routingRename => 'تغییر اسم';

  @override
  String get routingDeleteProfile => 'حذف پروفایل';

  @override
  String get routingBlockAds => 'مسدود کردن تبلیغات';

  @override
  String get routingBlockAdsBody =>
      'دامنه‌های شناخته‌شده‌ی تبلیغات و ردیاب مسدود می‌شوند.';

  @override
  String get routingRules => 'قانون‌ها (بالایی اول)';

  @override
  String get routingNoRules =>
      'هنوز قانونی نیست. قانون‌ها قبل از حالت بررسی می‌شوند؛ اولین قانونی که بخورد تصمیم می‌گیرد.';

  @override
  String get routingWhy => 'چرا؟ (بررسی یک آدرس)';

  @override
  String get ruleAdd => 'قانون جدید';

  @override
  String get ruleEdit => 'ویرایش قانون';

  @override
  String get ruleType => 'نوع';

  @override
  String get ruleActionLabel => 'بفرست از';

  @override
  String get ruleSave => 'ذخیره';

  @override
  String get ruleDelete => 'حذف قانون';

  @override
  String get ruleValueInvalid => 'این مقدار برای نوع انتخاب‌شده درست نیست.';

  @override
  String get ruleProxy => 'VPN';

  @override
  String get ruleDirect => 'مستقیم';

  @override
  String get ruleBlock => 'مسدود';

  @override
  String get ruleTypeDomain => 'دامنه‌ی دقیق';

  @override
  String get ruleTypeSuffix => 'دامنه و زیردامنه‌ها';

  @override
  String get ruleTypeKeyword => 'کلمه در دامنه';

  @override
  String get ruleTypeCidr => 'IP یا بازه';

  @override
  String get ruleTypeIran => 'سایت‌ها و IPهای ایرانی (لیست)';

  @override
  String get ruleTypeAds => 'تبلیغات (لیست)';

  @override
  String get whyHint => 'مثلاً digikala.com یا 8.8.8.8';

  @override
  String get whyCheck => 'بررسی';

  @override
  String get whyLan => 'شبکه‌ی محلی: همیشه مستقیم.';

  @override
  String get whyIpv6Off =>
      'IPv6 خاموش است، پس مسدود می‌شود (هیچ‌وقت از کنار VPN رد نمی‌شود).';

  @override
  String whyRule(int n, String rule) {
    return 'قانون $n: $rule';
  }

  @override
  String whyAds(String entry) {
    return 'در لیست تبلیغات است ($entry).';
  }

  @override
  String whyIranSite(String entry) {
    return 'سایت ایرانی ($entry): حالت هوشمند مستقیم می‌فرستد.';
  }

  @override
  String whyIranIp(String entry) {
    return 'IP ایرانی ($entry): حالت هوشمند مستقیم می‌فرستد.';
  }

  @override
  String get whyGlobal =>
      'هیچ قانونی نخورد: حالت جهانی همه را از VPN می‌فرستد.';

  @override
  String get whySmartRest => 'ایرانی نیست و هیچ قانونی نخورد: از VPN.';

  @override
  String get whyDirectMode => 'هیچ قانونی نخورد: حالت مستقیم، مستقیم می‌فرستد.';

  @override
  String get appsTitle => 'اپ‌ها (تونل جدا)';

  @override
  String get appsModeOff => 'همه‌ی اپ‌ها از VPN';

  @override
  String appsIncludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فقط $count اپ از VPN',
    );
    return '$_temp0';
  }

  @override
  String appsExcludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اپ بدون VPN',
    );
    return '$_temp0';
  }

  @override
  String get appsOff => 'خاموش';

  @override
  String get appsInclude => 'فقط این‌ها';

  @override
  String get appsExclude => 'همه جز این‌ها';

  @override
  String get appsOffBody =>
      'همه‌ی اپ‌ها از VPN (و قانون‌های مسیریابی) استفاده می‌کنند.';

  @override
  String get appsIncludeBody =>
      'فقط اپ‌هایی که تیک می‌زنی از VPN می‌روند؛ بقیه مستقیم.';

  @override
  String get appsExcludeBody =>
      'اپ‌هایی که تیک می‌زنی هیچ‌وقت از VPN نمی‌روند (مثلاً اپ بانک)؛ بقیه از VPN.';

  @override
  String get appsIranPreset => 'افزودن اپ‌های ایرانی';

  @override
  String appsIranAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اپ اضافه شد',
      zero: 'اپ ایرانی پیدا نشد',
    );
    return '$_temp0';
  }

  @override
  String get appsIranNote =>
      'لیست آماده و قابل ویرایش (اپ‌های ایرانی شناخته‌شده و پکیج‌هایی که با «ir.» شروع می‌شوند). نگاهش کن و تیک هر کدام را که می‌خواهی از VPN برود بردار. بعضی اپ‌های بانکی هر VPNی را تشخیص می‌دهند، حتی وقتی ترافیک خودشان مستقیم است.';

  @override
  String get appsSearch => 'جستجوی اپ';

  @override
  String get appsShowSystem => 'نمایش اپ‌های سیستمی';

  @override
  String get appsLoadFailed => 'لیست اپ‌ها خوانده نشد.';

  @override
  String get dnsRemote => 'سرور DNS';

  @override
  String get dnsRemoteBody =>
      'به همه‌ی اسم‌هایی که از VPN می‌روند جواب می‌دهد. خود سؤال هم از داخل VPN می‌رود.';

  @override
  String get dnsCustom => 'دستی';

  @override
  String get dnsCustomAddress => 'آدرس دستی';

  @override
  String get dnsInvalid => 'به شکل https://… یا tls://… یا یک IP بنویس.';

  @override
  String get dnsDirect => 'DNS برای سایت‌های مستقیم';

  @override
  String get dnsDirectBody =>
      'برای سایت‌های ایرانی در حالت هوشمند و قانون‌های «مستقیم». خالی = DNS خود گوشی.';

  @override
  String get dnsDirectAddress => 'آدرس (اختیاری)';

  @override
  String get dnsDirectHint => 'خالی = DNS گوشی';

  @override
  String get dnsFakeIp => 'FakeIP';

  @override
  String get dnsFakeIpBody =>
      'فوراً یک آدرس موقت جواب می‌دهد و اسم را سمت سرور پیدا می‌کند. سریع‌تر است ولی بعضی اپ‌ها با آن مشکل دارند.';

  @override
  String get dnsCacheNote =>
      'حافظه‌ی DNS با هر اتصال خالی می‌شود؛ برای پاک کردنش دوباره وصل شو.';

  @override
  String get connTitle => 'اتصال و کیل‌سوییچ';

  @override
  String get killSwitchOn => 'کیل‌سوییچ روشن';

  @override
  String get killSwitchOff => 'کیل‌سوییچ خاموش';

  @override
  String get killSwitchBody =>
      'اگر سرور جواب ندهد، تونل باز می‌ماند و ترافیک را مسدود می‌کند، به‌جای اینکه گوشی بی‌صدا از اینترنت معمولی استفاده کند.';

  @override
  String get alwaysOnTitle => 'VPN همیشه‌روشن (اندروید)';

  @override
  String get alwaysOnBody =>
      'برای محافظت کامل، تنظیمات VPN اندروید را باز کن، روی چرخ‌دنده‌ی کنار این اپ بزن و «Always-on VPN» و «Block connections without VPN» را روشن کن. بعد اندروید آخرین اتصال را بعد از ری‌استارت خودش وصل می‌کند و تا VPN وصل نیست همه‌چیز را مسدود می‌کند. این دو را فقط خود اندروید می‌تواند روشن کند.';

  @override
  String get alwaysOnFailed =>
      'این گوشی تنظیمات VPN را باز نکرد. در تنظیمات > شبکه > VPN پیدایش کن.';

  @override
  String get connIpv6 => 'IPv6';

  @override
  String get connIpv6Allow => 'مجاز';

  @override
  String get connIpv6Prefer => 'ترجیح';

  @override
  String get connIpv6Off => 'خاموش';

  @override
  String get connIpv6Body =>
      '«خاموش» یعنی IPv6 داخل تونل مسدود می‌شود؛ هیچ‌وقت از کنار VPN رد نمی‌شود.';

  @override
  String get connStack => 'پشته‌ی TUN';

  @override
  String get connStackBody =>
      'mixed برای بیشتر گوشی‌ها بهترین است؛ فقط اگر بعضی اپ‌ها مشکل داشتند بقیه را امتحان کن.';

  @override
  String connMtu(String value) {
    return 'MTU: $value';
  }

  @override
  String get connSniff => 'تشخیص اسم سایت';

  @override
  String get connSniffBody =>
      'اسم سایت را از خود اتصال می‌خواند تا قانون‌های دامنه همیشه کار کنند.';

  @override
  String get connLan => 'شبکه‌ی محلی مستقیم';

  @override
  String get connLanBody =>
      'صفحه‌ی مودم، پرینتر و دستگاه‌های شبکه‌ی خانه هیچ‌وقت از VPN نمی‌روند.';

  @override
  String get connReset => 'بازگشت به پیش‌فرض';

  @override
  String get leakTitle => 'تست نشت';

  @override
  String get leakIntroOn =>
      'بررسی می‌کند سایت‌ها الان چه می‌بینند: IP عمومی تو، کدام DNSها برایت جواب می‌دهند، و آیا IPv6 از کنار VPN رد می‌شود.';

  @override
  String get leakIntroOff =>
      'وصل نیستی: نتیجه اینترنت معمولی خودت، بدون VPN، را نشان می‌دهد.';

  @override
  String get leakRun => 'شروع تست';

  @override
  String get leakRunning => 'در حال تست…';

  @override
  String get leakIp => 'IP عمومی';

  @override
  String get leakDns => 'نشت DNS';

  @override
  String get leakIpv6 => 'نشت IPv6';

  @override
  String get leakOk => 'بدون نشت';

  @override
  String get leakFound => 'نشت دارد';

  @override
  String get leakNoIpv6 => 'IPv6 ندارد';

  @override
  String get leakUnknown => 'نامشخص (سرویس تست جواب نداد)';

  @override
  String get leakSources =>
      'منبع‌ها: 1.1.1.1/cdn-cgi/trace (IP)، bash.ws (DNS)، Cloudflare روی IPv6. اگر در حالت وصل، DNS یا IPv6 از ایران دیده شود، نشت حساب می‌شود.';

  @override
  String homeFallback(String from, String to) {
    return '«$from» جواب نداد؛ الان «$to».';
  }

  @override
  String get antiTitle => 'ضد فیلتر';

  @override
  String get antiAuto => 'خودکار (پیشنهادی)';

  @override
  String get antiAutoBody =>
      'رفتن خودکار به سرور دیگر روشن؛ بقیه طبق خود کانفیگ.';

  @override
  String get antiShowOptions => 'نمایش همه‌ی گزینه‌ها';

  @override
  String get antiFragment => 'تکه‌تکه کردن TLS (Fragment)';

  @override
  String get antiFragmentBody =>
      'اولین پیام TLS را تکه‌تکه می‌فرستد تا از بعضی فیلترهای SNI رد شود. ممکن است کمی کندتر شود.';

  @override
  String get antiFingerprint => 'اثرانگشت TLS (uTLS)';

  @override
  String get antiFingerprintLink => 'از خود کانفیگ';

  @override
  String get antiMux => 'Multiplex (Mux)';

  @override
  String get antiMuxBody =>
      'چند اتصال در یکی. فقط برای سرورهای sing-box: سرورهای 3x-ui (Xray) پشتیبانی نمی‌کنند و وصل نمی‌شوند.';

  @override
  String get cleanIpTitle => 'پیدا کردن IP تمیز';

  @override
  String get cleanIpBody =>
      'برای کانفیگ‌های پشت Cloudflare: تا ۲۰۰ آدرس تصادفی Cloudflare را با اسم همین کانفیگ تست می‌کند (TLS و یک درخواست کوچک) و سریع‌ترها را نشان می‌دهد. فقط وقتی خودت شروع کنی و VPN خاموش باشد اجرا می‌شود؛ نتیجه فقط روی همین گوشی می‌ماند.';

  @override
  String get cleanIpDisconnectFirst =>
      'اول قطع کن: از داخل VPN، اسکن مسیر اشتباه را اندازه می‌گیرد.';

  @override
  String get cleanIpStart => 'شروع اسکن';

  @override
  String get cleanIpStop => 'توقف';

  @override
  String cleanIpProgress(String done, String total, String found) {
    return '$done از $total تست شد · $found سالم';
  }

  @override
  String get cleanIpNone =>
      'آدرس سالمی پیدا نشد. بعداً یا روی شبکه‌ی دیگر دوباره امتحان کن.';

  @override
  String cleanIpMs(String ms) {
    return '$ms میلی‌ثانیه';
  }

  @override
  String get cleanIpUse => 'استفاده';

  @override
  String cleanIpAdded(String ip) {
    return 'با $ip به‌عنوان سرور جدید اضافه شد.';
  }

  @override
  String get statsRefresh => 'به‌روزرسانی';

  @override
  String get statsNow => 'این اتصال';

  @override
  String get statsFailed => 'آمار خوانده نشد.';

  @override
  String get statsToday => 'امروز';

  @override
  String get stats7 => '۷ روز';

  @override
  String get stats30 => '۳۰ روز';

  @override
  String get statsDaily => '۱۴ روز اخیر';

  @override
  String get statsDailyNote =>
      'شمارش خود هسته (همه‌ی ترافیک داخل تونل). ترافیک زمانی که اپ بسته بوده، دفعه‌ی بعد که باز شود اضافه می‌شود.';

  @override
  String get statsServers => 'به تفکیک سرور (۳۰ روز)';

  @override
  String get statsEmpty =>
      'هنوز چیزی شمرده نشده. وصل شو و از اینترنت استفاده کن.';

  @override
  String get statsAutoServer => 'خودکار';

  @override
  String get statsDeletedServer => 'سرور حذف‌شده';

  @override
  String get statsSessions => 'اتصال‌ها';

  @override
  String statsDuration(String minutes) {
    return '$minutes دقیقه';
  }

  @override
  String get statsRunning => 'الان وصل';

  @override
  String get statsReset => 'پاک کردن آمار';

  @override
  String get statsResetConfirm => 'همه‌ی آمار ترافیک پاک شود؟ قابل برگشت نیست.';

  @override
  String statsDown(String size) {
    return 'دانلود $size';
  }

  @override
  String statsUp(String size) {
    return 'آپلود $size';
  }

  @override
  String get backupBody =>
      'سرورها، لینک اشتراک‌ها و تنظیماتت را در یک فایل ذخیره می‌کند، رمزشده با عبارتی که خودت انتخاب می‌کنی. بدون آن عبارت هیچ‌کس (حتی خودت) نمی‌تواند بازش کند. بازیابی به چیزهایی که الان هست اضافه می‌کند.';

  @override
  String get backupCreate => 'ساخت پشتیبان رمزشده';

  @override
  String get backupPassword => 'عبارت عبور';

  @override
  String get backupPassword2 => 'تکرار عبارت عبور';

  @override
  String get backupPassNote =>
      'حداقل ۸ حرف. جایی یادداشتش کن؛ قابل بازیابی نیست.';

  @override
  String get backupPassShort => 'عبارت عبور باید حداقل ۸ حرف باشد.';

  @override
  String get backupPassMismatch => 'دو عبارت عبور یکی نیستند.';

  @override
  String get backupSaved => 'پشتیبان ذخیره شد.';

  @override
  String get backupCancelled => 'ذخیره نشد.';

  @override
  String get backupRestore => 'بازیابی';

  @override
  String get backupChooseFile => 'انتخاب فایل پشتیبان';

  @override
  String backupRestored(int servers, int subs, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '؛ $failed اشتراک الان دانلود نشد.',
      zero: '.',
    );
    return 'بازیابی شد: $servers سرور، $subs اشتراک$_temp0';
  }

  @override
  String get backupWrongPass => 'عبارت عبور اشتباه است.';

  @override
  String get backupTooNew =>
      'این پشتیبان از نسخه‌ی جدیدتر اپ است. اول اپ را به‌روز کن.';

  @override
  String get backupNotBackup => 'این فایل پشتیبان این اپ نیست.';

  @override
  String get backupFailed => 'در پشتیبان‌گیری مشکلی پیش آمد.';

  @override
  String get secLock => 'قفل اپ';

  @override
  String get secLockBody =>
      'موقع باز شدن اپ و بعد از ۳۰ ثانیه دوری، اثر انگشت، چهره یا رمز گوشی را می‌خواهد.';

  @override
  String get secLockTitle => 'باز کردن قفل اپ VPN';

  @override
  String get secLockFailed =>
      'روشن نشد: گوشی باید قفل صفحه داشته باشد و تأیید هم موفق باشد.';

  @override
  String get secScreen => 'جلوگیری از اسکرین‌شات';

  @override
  String get secScreenBody =>
      'از اپ اسکرین‌شات یا فیلم صفحه گرفته نمی‌شود و پیش‌نمایشش در برنامه‌های اخیر خالی می‌ماند (از لینک‌ها و شماره کارت محافظت می‌کند).';

  @override
  String get secBoot => 'اتصال با روشن شدن گوشی';

  @override
  String get secBootBody =>
      'با آخرین اتصال وصل می‌شود. اول باید یک بار عادی وصل شده باشی. «VPN همیشه‌روشن» اندروید گزینه‌ی قوی‌تری است.';

  @override
  String get secLocked => 'اپ قفل است';

  @override
  String get secUnlock => 'باز کردن قفل';

  @override
  String get settingsRoutingBody => 'حالت هوشمند، قانون‌ها، مسدود کردن تبلیغات';

  @override
  String get commonSave => 'ذخیره';

  @override
  String get commonDelete => 'حذف';

  @override
  String get subsEdit => 'ویرایش';

  @override
  String get subsEditTitle => 'ویرایش اشتراک';

  @override
  String get subsName => 'نام';

  @override
  String subsNameHint(String name) {
    return 'خالی بگذاری، نام پنل می‌ماند: $name';
  }

  @override
  String get subsLink => 'لینک اشتراک';

  @override
  String get subsLinkBody =>
      'لینک تازه اول دانلود می‌شود. اگر کار نکند، چیزی عوض نمی‌شود.';

  @override
  String get subsSaved => 'ذخیره شد';

  @override
  String subsDeleteConfirm(String name) {
    return 'اشتراک «$name» و همه‌ی سرورهایش حذف شود؟';
  }

  @override
  String get subsDuplicate => 'این لینک قبلاً اضافه شده است.';

  @override
  String get serversManage => 'مدیریت';

  @override
  String get serverRename => 'تغییر نام';

  @override
  String serverDeleteConfirm(String name) {
    return '«$name» حذف شود؟';
  }

  @override
  String get profilesTitle => 'OpenVPN و WireGuard';

  @override
  String get profilesIntro =>
      'فایل ‎.ovpn (OpenVPN) یا ‎.conf (WireGuard) را وارد کن. پروفایلی که انتخاب کنی با دکمه‌ی اتصال صفحه‌ی خانه وصل می‌شود.';

  @override
  String get profilesImport => 'وارد کردن فایل';

  @override
  String get profilesPaste => 'چسباندن متن یا لینک';

  @override
  String get profilesEmpty =>
      'هنوز پروفایلی نیست. فایلی را که از فروشنده یا ادمین گرفتی وارد کن.';

  @override
  String profilesAdded(String name) {
    return '«$name» اضافه و انتخاب شد.';
  }

  @override
  String get profilesLogin => 'نام کاربری و رمز';

  @override
  String get profilesLoginBody =>
      'این پروفایل OpenVPN نام کاربری و رمز می‌خواهد (همان که فروشنده داده است).';

  @override
  String get profilesUsername => 'نام کاربری';

  @override
  String get profilesPassword => 'رمز';

  @override
  String get profilesErrNotVpn =>
      'این فایل OpenVPN یا WireGuard نیست. فایل ‎.ovpn یا ‎.conf لازم است.';

  @override
  String profilesErrFileRef(String file) {
    return 'این فایل به فایل جداگانه‌ی «$file» اشاره می‌کند. فایلی بگیر که گواهی‌ها داخل خودش باشد (inline).';
  }

  @override
  String get profilesErrTap => 'حالت TAP پشتیبانی نمی‌شود؛ فقط TUN.';

  @override
  String get profilesErrNoRemote => 'آدرس سرور (remote) در فایل نیست.';

  @override
  String get profilesErrNoCa => 'گواهی سرور (<ca>) در فایل نیست.';

  @override
  String get profilesErrPkcs12 =>
      'فایل PKCS#12 پشتیبانی نمی‌شود؛ فایلی با گواهی متنی (PEM) بگیر.';

  @override
  String profilesErrWgMissing(String field) {
    return 'در فایل WireGuard «$field» نیست.';
  }

  @override
  String profilesErrWgKey(String field) {
    return 'کلید «$field» در فایل WireGuard درست نیست.';
  }

  @override
  String get profilesErrAmnezia =>
      'این فایل AmneziaWG است و هنوز پشتیبانی نمی‌شود.';

  @override
  String get profilesErrBig => 'این فایل برای پروفایل VPN خیلی بزرگ است.';

  @override
  String get profilesHint =>
      'فایل‌های میکروتیک، پنل‌ها و اپ‌های WireGuard همان‌طور که هستند کار می‌کنند. گواهی‌ها باید داخل خود فایل باشند.';

  @override
  String get logsTitle => 'گزارش اتصال';

  @override
  String get logsRowBody => 'موقع اتصال چه شد؛ برای پشتیبانی کپی کن';

  @override
  String get advDetailedLog => 'گزارش کامل';

  @override
  String get advDetailedLogBody =>
      'هر اتصال (آدرس سایت‌ها) را در گزارش هسته می‌نویسد. فقط موقع پیدا کردن مشکل روشنش کن؛ از اتصال بعدی اعمال می‌شود.';

  @override
  String get advBattery => 'باتری';

  @override
  String get advBackground => 'اجرا در پس‌زمینه';

  @override
  String get advBackgroundOk => 'آزاد: اندروید VPN را نمی‌خواباند.';

  @override
  String get advBackgroundLimited =>
      'محدود: اندروید ممکن است برای صرفه‌جویی باتری VPN را ببندد.';

  @override
  String get advBackgroundAllow => 'اجازه بده';

  @override
  String get advSamsungHint =>
      'سامسونگ: در تنظیمات > باتری > محدودیت‌های استفاده در پس‌زمینه هم این اپ را از «برنامه‌های در حال خواب» و «برنامه‌های در خواب عمیق» بیرون نگه دار.';

  @override
  String get advMotion => 'انیمیشن صفحه‌ی خانه';

  @override
  String get advMotionFull => 'کامل';

  @override
  String get advMotionSaver => 'کم‌مصرف';

  @override
  String get advMotionOff => 'خاموش';

  @override
  String get advMotionFullBody => 'همه‌چیز حرکت دارد، حتی وقتی وصلی.';

  @override
  String get advMotionSaverBody =>
      'فقط موقع وصل شدن حرکت دارد؛ بعد از اتصال تصویر ثابت می‌ماند (باتری کمتر).';

  @override
  String get advMotionOffBody => 'هیچ حرکتی نیست.';

  @override
  String get advOpenWifi => 'اتصال روی وای‌فای بدون رمز';

  @override
  String get advOpenWifiBody =>
      'وای‌فای عمومی (کافه، فرودگاه) به‌راحتی شنود می‌شود. وقتی گوشی به چنین شبکه‌ای وصل شود، آخرین اتصال خودش روشن می‌شود، حتی با اپ بسته. اندروید ۱۲ به بالا، بدون مجوز موقعیت مکانی.';

  @override
  String get advOpenWifiNeedsBattery =>
      'اجرا در پس‌زمینه را (بالا) آزاد کن، وگرنه ممکن است اندروید نگذارد اپِ بسته وصل شود.';

  @override
  String get logsBody =>
      'روی همین گوشی می‌ماند. ممکن است آدرس سرورها و سایت‌ها در آن باشد. برای فرستادن به پشتیبانی کپی یا ذخیره‌اش کن.';

  @override
  String get logsApp => 'اپ';

  @override
  String get logsCore => 'هسته';

  @override
  String get logsEmpty => 'هنوز چیزی نیست. یک بار وصل شو و دوباره ببین.';

  @override
  String get logsRefresh => 'تازه کردن';

  @override
  String get logsCopy => 'کپی';

  @override
  String get logsCopied => 'گزارش کپی شد';

  @override
  String get logsSave => 'ذخیره در فایل';

  @override
  String get logsSaved => 'ذخیره شد';

  @override
  String get logsClear => 'پاک کردن';

  @override
  String get logsClearConfirm => 'گزارش پاک شود؟';

  @override
  String get logsCrash => 'خرابی';

  @override
  String get settingsProtocols => 'تنظیمات پروتکل‌ها';

  @override
  String get settingsProtocolsBody => 'WireGuard، OpenVPN، Hysteria2، TUIC';

  @override
  String get settingsShare => 'اشتراک‌گذاری پراکسی';

  @override
  String get settingsShareBody =>
      'دستگاه‌های دیگر روی وای‌فای یا هات‌اسپات تو از این VPN استفاده کنند';

  @override
  String get protoIntro =>
      'این‌ها برای همه‌ی سرورهای آن نوع، جای مقدار فایل یا لینک می‌نشینند. «طبق فایل» چیزی را عوض نمی‌کند. از اتصال بعدی اعمال می‌شوند.';

  @override
  String get protoAsFile => 'طبق فایل';

  @override
  String get protoWgMtu => 'MTU';

  @override
  String get protoWgMtuBody =>
      'عدد کوچک‌تر (۱۲۸۰) وقتی صفحه‌ها روی اینترنت موبایل گیر می‌کنند کمک می‌کند.';

  @override
  String get protoWgKeepalive => 'Keepalive';

  @override
  String get protoWgKeepaliveBody =>
      'اتصال را پشت NAT اپراتور باز نگه می‌دارد؛ ۲۵ ثانیه رایج است.';

  @override
  String get protoOff => 'خاموش';

  @override
  String protoSeconds(String n) {
    return '$n ثانیه';
  }

  @override
  String get protoOvpnTls => 'کمترین نسخه‌ی TLS';

  @override
  String get protoOvpnTlsBody =>
      'روترهای قدیمی (میکروتیک RouterOS 6) ممکن است TLS 1.0 بخواهند.';

  @override
  String get protoOvpnLegacy => 'پذیرفتن گواهی‌های قدیمی';

  @override
  String get protoOvpnLegacyBody =>
      'برای روترهایی که گواهی‌شان SHA-1 / MD5 یا کلید کوتاه دارد. امنیت کمتر است؛ فقط اگر اتصال به‌خاطر گواهی وصل نمی‌شود.';

  @override
  String get protoHy2Down => 'سرعت دانلود (مگابیت)';

  @override
  String get protoHy2Up => 'سرعت آپلود (مگابیت)';

  @override
  String get protoHy2Body =>
      'سرعت واقعی خط خودت (Brutal). عدد خیلی بالا بدترش می‌کند؛ «خودکار» از BBR استفاده می‌کند.';

  @override
  String get protoAuto => 'خودکار';

  @override
  String get protoTuicCc => 'کنترل ازدحام';

  @override
  String get protoTuicUdp => 'حالت انتقال UDP';

  @override
  String get protoOthers =>
      'VLESS، VMess، Trojan، Shadowsocks: اثرانگشت TLS، Fragment و Mux در تنظیمات > اتصال هستند.';

  @override
  String get protoReset => 'برگشت به مقدارهای فایل';

  @override
  String get androidQuick => 'دسترسی سریع';

  @override
  String get androidTile => 'کاشی تنظیمات سریع';

  @override
  String get androidTileBody => 'وصل و قطع از پنل اعلان‌ها.';

  @override
  String get androidWidget => 'ویجت صفحه‌ی اصلی';

  @override
  String get androidWidgetBody => 'وضعیت و دکمه‌ی اتصال روی صفحه‌ی اصلی.';

  @override
  String get androidShortcut => 'میانبر اتصال';

  @override
  String get androidShortcutBody =>
      'آیکونی روی صفحه‌ی اصلی که وصل یا قطع می‌کند.';

  @override
  String get androidAdd => 'افزودن';

  @override
  String get androidAdded => 'اضافه شد';

  @override
  String get androidAlready => 'از قبل اضافه شده';

  @override
  String get androidAsked => 'روی پنجره‌ای که اندروید نشان می‌دهد تأیید کن';

  @override
  String get androidUnsupported =>
      'این گوشی اجازه نمی‌دهد اپ اضافه‌اش کند؛ دستی اضافه کن (روی صفحه‌ی اصلی نگه دار یا پنل سریع را ویرایش کن).';

  @override
  String get androidAlwaysOnBody =>
      'اندروید خودش VPN را روشن می‌کند و می‌تواند اینترنت بدون VPN را ببندد: صفحه‌ی VPN سیستم را باز کن، بعد آیکون چرخ‌دنده‌ی همین اپ.';

  @override
  String get androidNotifications => 'اعلان‌ها';

  @override
  String get androidNotificationsBody =>
      'اعلان اتصال (اندروید وقتی وصلی لازمش دارد).';

  @override
  String get notifSpeeds => 'نمایش سرعت زنده';

  @override
  String get notifSpeedsBody =>
      'سرعت آپلود و دانلود فعلی را به اعلان اتصال اضافه می‌کند. در این حالت هسته در پس‌زمینه هر چند ثانیه ترافیک را گزارش می‌دهد و کمی باتری مصرف می‌شود.';

  @override
  String get shareIntro =>
      'وقتی وصلی، دستگاه‌های دیگر روی همین وای‌فای یا هات‌اسپات این گوشی می‌توانند از این VPN به‌عنوان پراکسی استفاده کنند (SOCKS5 و HTTP روی یک پورت). آن را در تنظیمات پراکسی وای‌فای یا اپ آن دستگاه وارد کن.';

  @override
  String get shareOn => 'اشتراک‌گذاری اتصال';

  @override
  String get sharePort => 'پورت';

  @override
  String get sharePassword => 'نام کاربری و رمز';

  @override
  String get sharePasswordBody =>
      'به‌شدت توصیه می‌شود: بدون آن هر کسی در شبکه می‌تواند از VPN تو استفاده کند.';

  @override
  String get shareAddresses => 'آدرس برای دستگاه دیگر';

  @override
  String get shareNoAddress =>
      'برای دیدن آدرس به وای‌فای وصل شو یا هات‌اسپات را روشن کن.';

  @override
  String get shareNewPassword => 'رمز جدید';

  @override
  String get shareReconnected => 'با تنظیمات جدید دوباره وصل می‌شود.';

  @override
  String get shareWarn =>
      'ترافیک دستگاه‌های دیگر از همین گوشی رد می‌شود و از حجم اشتراک تو کم می‌کند.';

  @override
  String get errWgNoHandshake =>
      'سرور WireGuard هیچ جوابی نداد (handshake انجام نشد). معمولاً شبکه WireGuard را مسدود کرده، یا فایل قدیمی است (سرور یا کلید عوض شده). همین فایل را روی همین شبکه در اپ رسمی WireGuard امتحان کن.';

  @override
  String get errWgNoTraffic =>
      'WireGuard به سرور وصل شد (handshake انجام شد)، ولی هیچ ترافیکی برنمی‌گردد. Address / AllowedIPs فایل یا اینترنت خود سرور را بررسی کن.';

  @override
  String get errWgNeedDetail =>
      'WireGuard رد نشد. تنظیمات > پیشرفته > گزارش کامل را روشن کن و یک بار دیگر وصل شو: آن‌وقت اپ می‌تواند بگوید سرور جواب می‌دهد یا نه.';

  @override
  String get errOvpnAuth =>
      'سرور OpenVPN نام کاربری یا رمز عبور را نپذیرفت. آن‌ها را بررسی کن (پروفایل را ویرایش کن) یا از ارائه‌دهنده بپرس.';

  @override
  String get errOvpnNoResponse =>
      'سرور OpenVPN به‌موقع جواب نداد. ممکن است شبکه OpenVPN را مسدود کرده باشد، یا آدرس / پورت فایل اشتباه باشد یا سرور خاموش باشد.';

  @override
  String get errOvpnTls =>
      'دست‌دهی امن با سرور OpenVPN انجام نشد (گواهی، نسخه TLS یا کلید). ممکن است فایل قدیمی باشد یا برای این سرور ساخته نشده باشد.';

  @override
  String get errOvpnTun =>
      'گوشی نتوانست رابط VPN مورد درخواست سرور را بسازد. برنامه‌های VPN دیگر را قطع کن و دوباره امتحان کن.';

  @override
  String get errOvpnCipher =>
      'سرور و این پروفایل هیچ رمزِ مشترکی برای انتقال داده ندارند (سرور ممکن است آن را «احراز هویت ناموفق» بنامد). خطوط cipher / data-ciphers پروفایل یا تنظیمات سرور را بررسی کن.';

  @override
  String get errOvpnConfig =>
      'موتور OpenVPN این پروفایل را نپذیرفت. دلیل دقیق را در لاگ اتصال ببین.';

  @override
  String get errOvpnEngine =>
      'موتور OpenVPN فعال شده ولی در این نسخهٔ برنامه وجود ندارد. نسخه‌ای را نصب کن که آن را دارد.';

  @override
  String get navShop => 'فروشگاه';

  @override
  String get addSheetTitle => 'افزودن';

  @override
  String get addSheetClipboard => 'از کلیپ‌بورد';

  @override
  String get addSheetClipboardBody =>
      'لینک یا کانفیگی که کپی کرده‌ای را اضافه می‌کند';

  @override
  String get addSheetUrl => 'افزودن با آدرس';

  @override
  String get addSheetUrlBody =>
      'لینک اشتراک یا لینک تکی (vless://، wireguard://…)';

  @override
  String get addSheetQr => 'اسکن کد QR';

  @override
  String get addSheetQrBody => 'با دوربین یا از عکس گالری';

  @override
  String get addSheetFile => 'وارد کردن فایل';

  @override
  String get addSheetFileBody => '.json · .conf · .ovpn · .txt';

  @override
  String get addSheetManual => 'ساخت دستی کانفیگ';

  @override
  String get addSheetManualBody =>
      'فرم مرحله‌به‌مرحله برای پروتکل‌های پشتیبانی‌شده';

  @override
  String get addClipboardEmpty => 'کلیپ‌بورد خالی است.';

  @override
  String get manualTitle => 'ساخت دستی کانفیگ';

  @override
  String get manualIntro =>
      'آنچه وارد می‌کنی به یک لینک معمولی تبدیل می‌شود و مثل لینک کپی‌شده بررسی می‌شود، بعد ذخیره می‌شود.';

  @override
  String get manualProtocol => 'پروتکل';

  @override
  String get manualName => 'نام (اختیاری)';

  @override
  String get manualHost => 'آدرس سرور';

  @override
  String get manualPort => 'پورت';

  @override
  String get manualUuid => 'UUID';

  @override
  String get manualPassword => 'رمز';

  @override
  String get manualMethod => 'روش رمزنگاری';

  @override
  String get manualSecurity => 'امنیت';

  @override
  String get manualNone => 'بدون';

  @override
  String get manualSni => 'SNI (نام سرور)';

  @override
  String get manualFingerprint => 'اثر انگشت TLS (اختیاری)';

  @override
  String get manualPublicKey => 'کلید عمومی REALITY';

  @override
  String get manualShortId => 'Short ID';

  @override
  String get manualTransport => 'نوع انتقال';

  @override
  String get manualPath => 'مسیر (Path)';

  @override
  String get manualHostHeader => 'هدر Host (اختیاری)';

  @override
  String get manualServiceName => 'نام سرویس gRPC';

  @override
  String get manualVision => 'XTLS Vision (flow)';

  @override
  String get manualInsecure => 'پذیرفتن گواهی نامعتبر';

  @override
  String get manualInsecureBody =>
      'فقط برای سرور تست خودت: هر کسی وسط راه می‌تواند ترافیک را بخواند.';

  @override
  String get manualNeedPassword => 'رمز را وارد کن.';

  @override
  String get shopSoonTitle => 'فروشگاه هنوز فعال نیست';

  @override
  String get shopSoonBody =>
      'ورود به حساب، مدیریت اشتراک و خرید در یک به‌روزرسانی بعدی فعال می‌شود. تا آن موقع می‌توانی کانفیگ یا اشتراک خودت را با + اضافه کنی.';

  @override
  String get shopReadyTitle => 'خرید یا تمدید';

  @override
  String get shopReadyBody =>
      'پلن‌ها و قیمت‌ها از سرور فروش ما می‌آیند؛ بعد از پرداخت، اشتراک به اپ اضافه می‌شود.';

  @override
  String get shopAddOwn => 'افزودن کانفیگ خودم';

  @override
  String get shopComing => 'آنچه اضافه می‌شود';

  @override
  String get shopComingLogin => 'ورود به حساب';

  @override
  String get shopComingLoginBody => 'با لینک اشتراک یا نام کاربری';

  @override
  String get shopComingManage => 'مدیریت و تمدید اشتراک';

  @override
  String get shopComingManageBody => 'دیدن حجم و روز، تمدید از داخل اپ';

  @override
  String get shopComingBuy => 'خرید پلن';

  @override
  String get shopComingBuyBody => 'کارت به کارت با تأیید ادمین یا تتر';

  @override
  String get homeRefreshSub => 'به‌روزرسانی اشتراک';

  @override
  String get serversFilesGroup => 'فایل‌های WG/OVPN';

  @override
  String get serversFastestNone => 'هیچ سروری در این گروه جواب نداد.';

  @override
  String serversFastestPicked(String name) {
    return 'سریع‌ترین: $name';
  }

  @override
  String serversSubtitle(int servers, int groups) {
    return '$servers سرور در $groups گروه';
  }

  @override
  String get serversSearch => 'جستجوی نام، پروتکل یا آدرس';

  @override
  String get commonClear => 'پاک کردن';

  @override
  String get serversAllProtocols => 'همه';

  @override
  String get serversNoMatch => 'موردی پیدا نشد.';

  @override
  String get serversUdpReady => 'UDP · آماده';

  @override
  String get settingsSearch => 'جستجو در تنظیمات، مثلاً DNS';

  @override
  String get settingsModeSimple => 'ساده';

  @override
  String get settingsNoMatch => 'تنظیمی پیدا نشد.';

  @override
  String get settingsSimpleHint =>
      'حالت ساده فقط تنظیمات روزمره را نشان می‌دهد. برای دیدن همه‌ی آن‌ها «پیشرفته» را بزن؛ جستجو همیشه همه‌ی تنظیمات را پیدا می‌کند.';

  @override
  String get groupAccount => 'حساب و اشتراک';

  @override
  String get groupAccountBody => 'اشتراک‌ها، مبدأ کره، اطلاعات سرور';

  @override
  String get groupConnectionBody =>
      'کیل‌سوییچ، اتصال هنگام روشن شدن گوشی، اتصال خودکار، اشتراک پراکسی';

  @override
  String get groupRouting => 'مسیریابی و DNS';

  @override
  String get groupRoutingBody =>
      'حالت مسیریابی، تونل جدا برای هر برنامه، DNS، IPv6';

  @override
  String get groupCores => 'هسته‌ها و پروتکل‌ها';

  @override
  String get groupCoresBody =>
      'لاگ هسته، گزینه‌های TUN، ضدسانسور، گزینه‌های پروتکل';

  @override
  String get groupAppearance => 'ظاهر و زبان';

  @override
  String get groupAppearanceBody => 'تم، زبان، ارقام، تقویم، انیمیشن';

  @override
  String get groupNotifications => 'اعلان‌ها';

  @override
  String get groupNotificationsBody => 'تنظیمات اعلان اندروید برای این برنامه';

  @override
  String get groupSecurityBody =>
      'قفل برنامه، جلوگیری از اسکرین‌شات، حریم خصوصی';

  @override
  String get groupData => 'داده و پشتیبان‌گیری';

  @override
  String get groupDataBody => 'پشتیبان رمزنگاری‌شده، بازیابی، آمار';

  @override
  String get groupSupport => 'پشتیبانی و درباره';

  @override
  String get groupSupportBody => 'تماس، لاگ اتصال، مجوزها، نسخه';

  @override
  String get settingsEmptyGroup =>
      'همه‌ی گزینه‌های این صفحه در حالت پیشرفته هستند. بالای تنظیمات، «پیشرفته» را بزن.';

  @override
  String get settingsMoreAdvanced =>
      'گزینه‌های بیشتر در حالت پیشرفته نمایش داده می‌شوند.';

  @override
  String get settingsPrivacyBody => 'چه چیزی ذخیره و ارسال می‌شود';

  @override
  String get testUrlsTitle => 'آدرس‌های تست';

  @override
  String get testUrlsIntro =>
      'فقط برای اندازه‌گیری استفاده می‌شوند: تأخیر واقعی از راه هر سرور، و IP و کشور خروجی بعد از اتصال. فقط آدرس http و https قبول می‌شود.';

  @override
  String get testUrlsDelay => 'آدرس تست تأخیر واقعی';

  @override
  String get testUrlsDelayHint =>
      'باید سریع با یک صفحه‌ی خالی جواب بدهد (مثلاً 204).';

  @override
  String get testUrlsIp => 'آدرس IP خروجی و کشور';

  @override
  String get testUrlsIpFallback => 'آدرس جایگزین (اختیاری)';

  @override
  String get testUrlsIpHint =>
      'هر دو هم‌زمان پرسیده می‌شوند و اولین جواب درست استفاده می‌شود. قالب JSON (ip، country_code) یا trace کلادفلر.';

  @override
  String get testUrlsReconnect => 'با اتصال دوباره اعمال می‌شود';

  @override
  String get testUrlsDefault => 'پیش‌فرض';

  @override
  String get testUrlsTest => 'امتحان کن';

  @override
  String get testUrlsTesting => 'در حال امتحان…';

  @override
  String get testUrlsSaved => 'ذخیره شد.';

  @override
  String get testUrlsSavedReconnect =>
      'ذخیره شد. از اتصال بعدی استفاده می‌شود.';

  @override
  String testUrlsDelayOk(String ms) {
    return 'تست تأخیر: جواب در $ms میلی‌ثانیه';
  }

  @override
  String get testUrlsDelayFail => 'تست تأخیر: جوابی نیامد';

  @override
  String testUrlsIpOk(String ip, String country) {
    return 'IP خروجی: $ip ($country)';
  }

  @override
  String get testUrlsIpFail => 'IP خروجی: هیچ‌کدام از آدرس‌ها جواب نداد';

  @override
  String get testUrlsErrEmpty => 'یک آدرس وارد کن.';

  @override
  String get testUrlsErrSpaces => 'آدرس نباید فاصله داشته باشد.';

  @override
  String get testUrlsErrScheme => 'فقط آدرس http:// یا https://.';

  @override
  String get testUrlsErrHost => 'آدرس نام سرور ندارد.';

  @override
  String get announceOpenTitle => 'این لینک باز شود؟';

  @override
  String get announceOpen => 'باز کن';

  @override
  String get announceOpenLink => 'باز کردن لینک';

  @override
  String usageDaysUnit(String n) {
    return '$n روز';
  }

  @override
  String get usageUnlimited => 'نامحدود';

  @override
  String get usageRefreshed => 'اشتراک به‌روز شد';

  @override
  String usageRefreshFailed(String reason) {
    return 'به‌روزرسانی ناموفق بود: $reason';
  }

  @override
  String serverReplacedNotice(String name) {
    return 'سرور انتخابی در به‌روزرسانی حذف شد. به‌جایش انتخاب شد: $name';
  }

  @override
  String get homeConnectedWord => 'متصل';

  @override
  String get homeDisconnectedWord => 'قطع';

  @override
  String get themeNote =>
      'با عوض کردن تم، رنگ حلقه‌ها، دکمه‌ها، کارت‌ها، نمودارها و ناوبری با هم عوض می‌شوند. ساختار صفحه‌ها ثابت می‌ماند.';

  @override
  String get fabTitle => 'دکمه‌ی شناور';

  @override
  String get fabTitleBody => 'اندازه، جایگاه و رفتار دکمه‌ی اتصال';

  @override
  String get fabSize => 'اندازه';

  @override
  String get fabSizeSmall => 'کوچک';

  @override
  String get fabSizeDefault => 'پیش‌فرض';

  @override
  String get fabSizeLarge => 'بزرگ';

  @override
  String get fabFixed => 'جایگاه ثابت';

  @override
  String get fabFixedBody => 'جابه‌جا کردن با کشیدن خاموش می‌شود';

  @override
  String get fabSnap => 'چسبیدن به لبه';

  @override
  String get fabSnapMargin => 'فاصله از لبه';

  @override
  String get fabAutoDim => 'کم‌نور شدن در بی‌کاری';

  @override
  String get fabOff => 'خاموش';

  @override
  String get fabShowPing => 'نمایش دکمه‌ی Ping';

  @override
  String get fabHaptic => 'لرزش هنگام لمس';

  @override
  String get fabConfirmDisconnect => 'تأیید قبل از قطع اتصال';

  @override
  String get fabConfirmDisconnectQ => 'اتصال VPN قطع شود؟';

  @override
  String get fabShowEverywhere => 'نمایش در همه‌ی صفحه‌ها';

  @override
  String get fabShowEverywhereBody => 'خاموش: فقط در خانه';

  @override
  String get fabReset => 'بازنشانی جایگاه';

  @override
  String get fabLabelConnecting => 'در حال اتصال، برای لغو بزن';

  @override
  String get fabLabelLocked => 'اشتراک تمام شده، برای جزئیات بزن';

  @override
  String get fabMoveLeft => 'رفتن به لبه‌ی چپ';

  @override
  String get fabMoveRight => 'رفتن به لبه‌ی راست';

  @override
  String get fabPing => 'Ping';

  @override
  String get fabNoServerHint => 'اول یک سرور انتخاب کن';

  @override
  String get cfgChooseServer => 'یک سرور انتخاب کن';

  @override
  String get cfgChooseServerBody => 'برای باز شدن صفحه‌ی سرورها بزن';

  @override
  String get cfgExitIp => 'IP خروجی';

  @override
  String get cfgCopied => 'کپی شد';

  @override
  String get cfgDownSpeed => 'دانلود';

  @override
  String get cfgUpSpeed => 'آپلود';

  @override
  String cfgTotalOf(String value) {
    return 'مجموع $value';
  }

  @override
  String cfgPerSecond(String value) {
    return '$value در ثانیه';
  }

  @override
  String get settingsShowIp => 'نمایش IP خروجی در خانه';

  @override
  String get serversConnectFastest => 'وصل شدن به سریع‌ترین';

  @override
  String serversSelectedHint(String name) {
    return 'انتخاب شد: $name';
  }

  @override
  String get settingsGlobeOrigin => 'مبدأ کره';

  @override
  String get settingsGlobeOriginBody =>
      'کشوری که کمان‌های کره‌ی صفحه‌ی خانه از آن شروع می‌شوند. پیش‌فرض: ایران (تهران).';

  @override
  String get globeOriginSearch => 'جستجوی کشور';

  @override
  String get failoverTitle => 'اتصال خودکار';

  @override
  String get failoverBody =>
      'وقتی سرور انتخابی یک اشتراک جواب نمی‌دهد، سرورهای دیگرِ همان اشتراک یکی‌یکی امتحان می‌شوند. برای هر اشتراک در تب «سرورها» روشن یا خاموشش کن.';

  @override
  String get failoverAttempts => 'تعداد سرورِ امتحانی';

  @override
  String get failoverAttemptsBody => 'حداکثر این تعداد، با احتساب سرور انتخابی';

  @override
  String get failoverTimeout => 'زمان هر تلاش';

  @override
  String get failoverTimeoutBody =>
      'هر سرور چقدر وقت دارد تا از داخل تونل جواب بدهد';

  @override
  String failoverSeconds(String n) {
    return '$n ثانیه';
  }

  @override
  String errFailoverAll(String n) {
    return 'هیچ‌کدام از $n سرورِ امتحان‌شده جواب ندادند. شبکه‌ات را بررسی کن یا اشتراک دیگری را امتحان کن.';
  }

  @override
  String get serversAutoConnect => 'اتصال خودکار';

  @override
  String serversHeaderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n سرور',
    );
    return '$_temp0';
  }

  @override
  String get serversMenu => 'بیشتر';

  @override
  String get serversUnfavorite => 'حذف از علاقه‌مندی‌ها';

  @override
  String get settingsShowInfoEntries => 'نمایش ورودی‌های اطلاعاتی';

  @override
  String get settingsShowInfoEntriesBody =>
      'بعضی پنل‌ها ورودی‌های ساختگی اضافه می‌کنند که فقط اطلاعات دارند (کد کاربر، حجم، انقضا). این‌ها هرگز سرور نیستند. خاموش: فقط در جزئیات اشتراک. روشن: بالای سرورها هم به‌صورت فقط‌خواندنی فهرست می‌شوند.';

  @override
  String get subsInfoTitle => 'اطلاعات پنل';

  @override
  String get shopDevTitle => 'در حال توسعه';

  @override
  String get shopDevBody =>
      'فروشگاه هنوز باز نشده است. همین حالا می‌توانی کانفیگ و اشتراک خودت را اضافه کنی.';

  @override
  String get aboutPrivacyBodyNoShop =>
      'تنظیمات، کانفیگ‌ها و اشتراک‌هایت روی همین گوشی می‌مانند و هیچ لاگی از ترافیکت نگهداری نمی‌شود. اپ فقط با آدرس‌هایی که خودت می‌دهی ارتباط می‌گیرد: لینک اشتراک‌هایت و آدرس‌های تست در تنظیمات.';

  @override
  String profilesErrUnsafe(String directive) {
    return 'این فایل از OpenVPN می‌خواهد برنامه اجرا کند یا پورت کنترل باز کند ($directive). اپ هرگز اسکریپت اجرا نمی‌کند، پس فایل وارد نشد.';
  }

  @override
  String get serversCoreTitle => 'هسته';

  @override
  String get serversSourceTitle => 'کانفیگ‌ها و ساب‌ها';

  @override
  String get serversSortPing => 'مرتب‌سازی: پینگ';

  @override
  String get serversSortList => 'مرتب‌سازی: ترتیب لیست';

  @override
  String get settingsSendDevice => 'ارسال اطلاعات دستگاه به ارائه‌دهنده اشتراک';

  @override
  String get settingsSendDeviceBody =>
      'به ارائه‌دهنده اجازه می‌دهد محدودیت تعداد دستگاه را اعمال کند. یک شناسه‌ی هش‌شده‌ی دستگاه، مدل گوشی و نسخه‌ی اندروید فقط به لینک‌های اشتراک خودتان فرستاده می‌شود.';

  @override
  String get sendDeviceOffTitle => 'ارسال اطلاعات دستگاه خاموش شود؟';

  @override
  String get sendDeviceOffBody =>
      'اشتراک‌هایی که تعداد دستگاه را محدود می‌کنند ممکن است تا وقتی این گزینه خاموش است روی این گوشی کار نکنند یا به‌روزرسانی نشوند.';

  @override
  String get sendDeviceOffConfirm => 'خاموش کن';

  @override
  String get settingsThisDevice => 'این دستگاه';

  @override
  String thisDeviceLine(String model, String os, String id) {
    return '$model · اندروید $os · شناسه $id';
  }

  @override
  String get thisDeviceCopy => 'کپی شناسه‌ی دستگاه';

  @override
  String get thisDeviceCopied =>
      'شناسه‌ی دستگاه کپی شد. اگر لازم است یک جایگاه آزاد شود، آن را برای پشتیبانی بفرستید.';

  @override
  String get deviceLimitTitle => 'سقف تعداد دستگاه پر شده است';

  @override
  String get deviceLimitBody =>
      'سقف تعداد دستگاه این اشتراک پر شده است. یک دستگاه قدیمی را از حساب خود حذف کنید یا با پشتیبانی تماس بگیرید. سرورهای شما حفظ شده‌اند.';

  @override
  String get deviceLimitContact => 'تماس با پشتیبانی';

  @override
  String get aboutPrivacyDevice =>
      'محدودیت دستگاه: هنگام افزودن یا به‌روزرسانی اشتراک، برنامه یک شناسه‌ی هش‌شده‌ی دستگاه (SHA-256 شناسه‌ی اندروید همراه با نمک مخصوص برند، هرگز مقدار خام)، مدل گوشی و نسخه‌ی اندروید، به‌علاوه‌ی نام برنامه در User-Agent را برای ارائه‌دهنده‌ی شما می‌فرستد. این اطلاعات فقط به نشانی همان لینک اشتراک می‌رود، هرگز به شخص ثالث، و هیچ‌وقت در لاگ نوشته نمی‌شود. می‌توانید آن را در تنظیمات > حساب و اشتراک خاموش کنید؛ اشتراک‌های دارای محدودیت دستگاه ممکن است آن‌وقت کار نکنند.';

  @override
  String get shopActBuy => 'خرید';

  @override
  String get shopActInvite => 'دعوت';

  @override
  String get shopAmount => 'مبلغ';

  @override
  String get shopBalance => 'موجودی';

  @override
  String get shopBuyAsk => 'چطور ادامه می‌دهید؟';

  @override
  String get shopChangePassword => 'تغییر گذرواژه';

  @override
  String get shopCheckoutTitle => 'پرداخت و تسویه';

  @override
  String get shopChooseMethod => 'ابتدا روش پرداخت را انتخاب کنید.';

  @override
  String get shopCoupon => 'کد تخفیف';

  @override
  String get shopCouponApply => 'اعمال';

  @override
  String shopCouponOk(String amount) {
    return 'کد تخفیف اعمال شد: -$amount';
  }

  @override
  String get shopCryptoAddress => 'آدرس';

  @override
  String shopCryptoStep(String amount, String asset, String network) {
    return 'دقیقاً $amount $asset را روی شبکه $network به آدرس زیر بفرستید. مبلغ یا شبکه‌ی دیگر شناسایی نمی‌شود.';
  }

  @override
  String get shopCurrentPassword => 'گذرواژه‌ی فعلی';

  @override
  String shopDaysLeft(String days) {
    return '$days روز مانده';
  }

  @override
  String get shopDeleteAccount => 'درخواست حذف حساب';

  @override
  String get shopDeleteBody =>
      'حساب و داده‌های شما پس از بررسی درخواست توسط تیم فروشگاه حذف می‌شود. اشتراک‌هایی که قبلاً به این برنامه اضافه شده‌اند روی همین گوشی می‌مانند.';

  @override
  String get shopDeleteSent => 'درخواست ارسال شد.';

  @override
  String get shopDevices => 'دستگاه‌ها و نشست‌ها';

  @override
  String get shopDiscount => 'تخفیف';

  @override
  String get shopEmail => 'ایمیل (اختیاری)';

  @override
  String get shopEndSession => 'خروج این دستگاه';

  @override
  String get shopErrAnswer => 'پاسخ فروشگاه قابل فهم نبود.';

  @override
  String get shopErrBalance => 'موجودی کیف پول کافی نیست.';

  @override
  String get shopErrCode => 'کد اشتباه است.';

  @override
  String get shopErrCodeExpired => 'کد منقضی شده است. کد جدید بخواهید.';

  @override
  String get shopErrCoupon => 'این کد تخفیف معتبر نیست.';

  @override
  String get shopErrCredentials => 'ایمیل یا گذرواژه اشتباه است.';

  @override
  String get shopErrLimited =>
      'این ورود محدود است. برای این کار با ایمیل و گذرواژه وارد شوید.';

  @override
  String shopErrRate(int s) {
    return 'تلاش بیش از حد. $s ثانیه صبر کنید و دوباره امتحان کنید.';
  }

  @override
  String get shopErrSession => 'نشست شما پایان یافت. دوباره وارد شوید.';

  @override
  String get shopErrValidation =>
      'لطفاً فیلدها را بررسی کنید و دوباره امتحان کنید.';

  @override
  String get shopFromStaff => 'پشتیبانی';

  @override
  String get shopFromYou => 'شما';

  @override
  String get shopGatewayCheck => 'پرداخت کردم: بررسی کن';

  @override
  String get shopGatewayOpen => 'باز کردن صفحه‌ی پرداخت';

  @override
  String get shopGatewayStep =>
      'صفحه‌ی پرداخت را باز کنید و پرداخت کنید. وقتی برگشتید این صفحه خودش به‌روز می‌شود.';

  @override
  String get shopGuestNote =>
      'مشتری جدید: حساب و اشتراک شما بعد از پرداخت ساخته می‌شود. راه ارتباطی خود را بدهید.';

  @override
  String get shopGuestPhone => 'شماره تلفن';

  @override
  String get shopGuestTelegram => 'نام کاربری تلگرام';

  @override
  String get shopHaveSub => 'من اشتراک دارم';

  @override
  String get shopHaveSubBody =>
      'با اشتراکی که از قبل در این برنامه است وارد شوید.';

  @override
  String shopHello(String name) {
    return 'سلام، $name';
  }

  @override
  String shopLastSeen(String date) {
    return 'آخرین فعالیت $date';
  }

  @override
  String shopLastUpdated(String date) {
    return 'آخرین به‌روزرسانی: $date. به سرور دسترسی نبود.';
  }

  @override
  String get shopLimitedBanner =>
      'ورود محدود (از طریق اشتراک). برای خرید یا تغییر تنظیمات با شماره‌ی خود وارد شوید.';

  @override
  String get shopLockPrompt => 'باز کردن حساب شما';

  @override
  String get shopLockedBody =>
      'بخش حساب قفل است. با اثر انگشت، چهره یا پین گوشی تأیید کنید.';

  @override
  String get shopLogin => 'ورود';

  @override
  String get shopLoginBody => 'با ایمیل و گذرواژه.';

  @override
  String get shopLoginCode => 'کد';

  @override
  String get shopLoginEmail => 'ایمیل';

  @override
  String get shopLoginEmailInvalid => 'یک ایمیل معتبر وارد کنید.';

  @override
  String get shopLoginForgot => 'گذرواژه را فراموش کرده‌اید؟';

  @override
  String get shopLoginHidePassword => 'پنهان کردن گذرواژه';

  @override
  String get shopLoginOr => 'یا';

  @override
  String get shopLoginPassword => 'گذرواژه';

  @override
  String get shopLoginPasswordEmpty => 'گذرواژه را وارد کنید.';

  @override
  String get shopLoginPhone => 'شماره تلفن';

  @override
  String shopLoginResend(int s) {
    return 'ارسال دوباره تا $s ثانیه دیگر';
  }

  @override
  String get shopLoginSendCode => 'ارسال کد';

  @override
  String get shopLoginSubFail => 'فروشگاه هیچ اشتراکی از این برنامه را نشناخت.';

  @override
  String get shopLoginSubNone => 'هنوز اشتراکی در این برنامه نیست.';

  @override
  String get shopLoginShowPassword => 'نمایش گذرواژه';

  @override
  String get shopLoginTelegram => 'ورود با تلگرام';

  @override
  String get shopLoginTelegramWait => 'در انتظار تلگرام…';

  @override
  String get shopLoginTitle => 'ورود به حساب';

  @override
  String get shopLoginVerify => 'ورود';

  @override
  String get shopLoginWithCode => 'کد پیامکی';

  @override
  String get shopLoginWithPassword => 'ایمیل و گذرواژه';

  @override
  String get shopLogout => 'خروج از حساب';

  @override
  String get shopLogoutBody =>
      'از حساب خود خارج می‌شوید. اشتراک‌هایی که به برنامه اضافه شده‌اند در برنامه می‌مانند.';

  @override
  String get shopMethodCard => 'کارت به کارت';

  @override
  String get shopMethodCrypto => 'ارز دیجیتال';

  @override
  String get shopMethodGateway => 'پرداخت اینترنتی';

  @override
  String get shopMethodGatewayHint => 'در صفحه‌ی بانک یا درگاه پرداخت کنید.';

  @override
  String get shopMethodWallet => 'موجودی کیف پول';

  @override
  String get shopMethodWalletHint => 'فوری از موجودی خود پرداخت کنید.';

  @override
  String get shopMore => 'بیشتر';

  @override
  String get shopName => 'نام';

  @override
  String get shopNewCustomer => 'مشتری جدید هستم';

  @override
  String get shopNewCustomerBody =>
      'اول پرداخت کنید؛ حساب برای شما ساخته می‌شود.';

  @override
  String get shopNewPassword => 'گذرواژه‌ی جدید (حداقل ۸ نویسه)';

  @override
  String get shopNewTicket => 'تیکت جدید';

  @override
  String get shopNoSessions => 'دستگاه دیگری وارد نشده است.';

  @override
  String get shopNoSubs => 'هنوز اشتراکی ندارید. برای شروع یک بسته بخرید.';

  @override
  String get shopNoTickets => 'هنوز تیکتی نیست.';

  @override
  String get shopNoTransactions => 'هنوز تراکنشی نیست.';

  @override
  String get shopOpenWeb => 'باز کردن در وب‌سایت';

  @override
  String get shopPay => 'پرداخت';

  @override
  String get shopPlansTitle => 'بسته‌ها';

  @override
  String get shopProfile => 'پروفایل';

  @override
  String get shopPublicBody =>
      'بسته‌ها و قیمت‌ها از وب‌سایت می‌آید. برای دیدن حساب وارد شوید یا به‌عنوان مشتری جدید بخرید.';

  @override
  String get shopPublicTitle => 'خرید اشتراک';

  @override
  String get shopRecommended => 'پیشنهادی';

  @override
  String get shopReferral => 'دعوت از دوستان';

  @override
  String get shopReferralCode => 'کد شما';

  @override
  String shopReferralEarned(String amount) {
    return 'درآمد: $amount';
  }

  @override
  String shopReferralInvited(String n) {
    return 'دوستان دعوت‌شده: $n';
  }

  @override
  String get shopReferralLink => 'لینک شما';

  @override
  String get shopSaved => 'ذخیره شد';

  @override
  String get shopSessions => 'دستگاه‌های واردشده';

  @override
  String get shopSubActive => 'فعال';

  @override
  String get shopSubExpired => 'منقضی';

  @override
  String get shopSubsTitle => 'اشتراک‌های شما';

  @override
  String get shopSuccessAdded => 'به صفحه‌ی سرورها اضافه شد.';

  @override
  String shopSuccessExpiry(String date) {
    return 'اعتبار تا $date';
  }

  @override
  String get shopTicketAnswered => 'پاسخ داده شد';

  @override
  String get shopTicketClosed => 'بسته شد';

  @override
  String get shopTicketMessage => 'پیام شما';

  @override
  String get shopTicketOpen => 'باز';

  @override
  String get shopTicketReply => 'پاسخ بنویسید';

  @override
  String get shopTicketSend => 'ارسال';

  @override
  String get shopTicketSubject => 'موضوع';

  @override
  String get shopTickets => 'تیکت‌های پشتیبانی';

  @override
  String get shopTopUp => 'شارژ کیف پول';

  @override
  String get shopTopUpAmount => 'مبلغ شارژ';

  @override
  String get shopTopUpDone => 'کیف پول شارژ شد!';

  @override
  String get shopTotal => 'جمع کل';

  @override
  String get shopTransactions => 'تراکنش‌ها';

  @override
  String get shopTxPurchase => 'خرید';

  @override
  String get shopTxRefund => 'بازپرداخت';

  @override
  String get shopTxReward => 'پاداش';

  @override
  String get shopTxTopup => 'شارژ';

  @override
  String get shopUnlock => 'باز کردن قفل';

  @override
  String get shopUpgrade => 'ارتقا';

  @override
  String shopUsage(String used, String total) {
    return '$used از $total مصرف شده';
  }

  @override
  String get shopWallet => 'کیف پول';

  @override
  String get shopWebBlocked => 'این آدرس اینجا مجاز نیست و باز نشد.';

  @override
  String get shopSecureScreens => 'جلوگیری از اسکرین‌شات در فروشگاه';

  @override
  String get shopSecureScreensBody =>
      'روی صفحه‌های ورود و پرداخت فروشگاه اسکرین‌شات گرفته نمی‌شود.';

  @override
  String get shopLockAccount => 'قفل حساب فروشگاه';

  @override
  String get shopLockAccountBody =>
      'پیش از نمایش حساب فروشگاه، اثر انگشت، چهره یا پین گوشی را می‌پرسد.';
}
