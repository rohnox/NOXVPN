// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navServers => 'الخوادم';

  @override
  String get navStats => 'الإحصائيات';

  @override
  String get navRouting => 'التوجيه';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get homeBuy => 'شراء اشتراك';

  @override
  String get homeAddConfig => 'إضافة كونفيغ';

  @override
  String get homeConnectLabel => 'اتصال';

  @override
  String get homeConnecting => 'جارٍ الاتصال…';

  @override
  String get homeVerifying => 'جارٍ فحص الاتصال…';

  @override
  String get homeDisconnecting => 'جارٍ قطع الاتصال…';

  @override
  String get homeFailed => 'فشل الاتصال';

  @override
  String get homeDetails => 'تفاصيل الاتصال';

  @override
  String get homeDisconnectLabel => 'قطع الاتصال';

  @override
  String get errNoProfile => 'أضف كونفيغ أولًا.';

  @override
  String get errPermission => 'لم يتم منح إذن VPN.';

  @override
  String get errStart => 'تعذّر بدء الاتصال.';

  @override
  String get errNoResponse =>
      'الخادم لا يستجيب. تحقق من الكونفيغ أو جرّب خادمًا آخر.';

  @override
  String get addTitle => 'إضافة كونفيغ';

  @override
  String get addFromClipboard => 'من الحافظة';

  @override
  String get addSave => 'حفظ';

  @override
  String get addSaved => 'تم حفظ الكونفيغ';

  @override
  String get addErrUuid => 'معرّف المستخدم (UUID) في الرابط غير صالح.';

  @override
  String get addErrHost => 'عنوان الخادم في الرابط غير صالح.';

  @override
  String get addErrPort => 'المنفذ في الرابط غير صالح.';

  @override
  String addErrTransport(String transport) {
    return 'نوع النقل \"$transport\" غير مدعوم في هذه النواة.';
  }

  @override
  String addErrSecurity(String security) {
    return 'نوع الأمان \"$security\" غير مدعوم.';
  }

  @override
  String get addErrReality => 'رابط REALITY هذا لا يحتوي على مفتاح عام (pbk).';

  @override
  String addErrEncryption(String kind) {
    return 'نوع تشفير VLESS هذا ($kind) غير مدعوم.';
  }

  @override
  String get addServer => 'الخادم';

  @override
  String get addTabLink => 'رابط';

  @override
  String get addTabQr => 'QR';

  @override
  String get addTabFile => 'ملف';

  @override
  String get addLinkHint => 'رابط اشتراك أو روابط كونفيغ (رابط في كل سطر)';

  @override
  String get addScanCamera => 'المسح بالكاميرا';

  @override
  String get addQrFromImage => 'QR من صورة';

  @override
  String get addPickFile => 'اختيار ملف';

  @override
  String addFound(int count) {
    return 'تم العثور على $count كونفيغ';
  }

  @override
  String get addIsSubscription => 'رابط اشتراك';

  @override
  String get addAdding => 'جارٍ الإضافة…';

  @override
  String get addNothing => 'لم يتم العثور على شيء قابل للاستخدام.';

  @override
  String get addErrUnknownScheme => 'نوع هذا الرابط غير معروف.';

  @override
  String addErrLater(String scheme) {
    return 'دعم $scheme سيأتي في إصدار لاحق.';
  }

  @override
  String addErrMethod(String method) {
    return 'طريقة Shadowsocks \"$method\" غير مدعومة.';
  }

  @override
  String addErrPlugin(String plugin) {
    return 'إضافة Shadowsocks \"$plugin\" غير مدعومة.';
  }

  @override
  String get addErrBadLink => 'الرابط تالف.';

  @override
  String get addNoCamera => 'تعذّر فتح الكاميرا.';

  @override
  String get fetchBadUrl => 'هذا ليس رابط اشتراك صالحًا.';

  @override
  String fetchHttp(String code) {
    return 'ردّت اللوحة بالخطأ $code.';
  }

  @override
  String get fetchNetwork => 'تعذّر الوصول إلى اللوحة.';

  @override
  String get fetchTimeout => 'لم تردّ اللوحة في الوقت المحدد.';

  @override
  String get fetchEmpty => 'الاشتراك فارغ.';

  @override
  String get importTitle => 'هل تريد إضافة هذا؟';

  @override
  String get importFromOtherApp => 'تم الفتح من تطبيق آخر.';

  @override
  String get importWarn =>
      'أضف الروابط من مصادر تثق بها فقط: الكونفيغ يحدد إلى أين تذهب بياناتك.';

  @override
  String get importAdd => 'إضافة';

  @override
  String get importCancel => 'إلغاء';

  @override
  String get serversAuto => 'تلقائي (الأسرع)';

  @override
  String get serversAutoHint =>
      'يختار أسرع خادم يعمل، ولا يبدّل إلا عندما يكون خادم آخر أسرع بوضوح.';

  @override
  String get serversManualGroup => 'كونفيغاتي';

  @override
  String get serversTestAll => 'اختبار الكل';

  @override
  String get serversTesting => 'جارٍ الاختبار…';

  @override
  String get serversEmpty => 'لا توجد خوادم بعد. أضف اشتراكًا أو كونفيغ.';

  @override
  String get serversNoAnswer => 'لا استجابة';

  @override
  String get serversNotTested => 'لم يُختبر';

  @override
  String serversMs(String ms) {
    return '$ms ms';
  }

  @override
  String get serversTcpLabel => 'TCP ping';

  @override
  String get serversDelayLabel => 'التأخير الفعلي';

  @override
  String get serversNeedDisconnect =>
      'اقطع الاتصال أولًا لاختبار هذه المجموعة.';

  @override
  String serversSkipped(int count) {
    return 'يحتاج $count كونفيغ إلى إصدار أحدث من التطبيق.';
  }

  @override
  String get serverDetailsTitle => 'تفاصيل الخادم';

  @override
  String get serverUse => 'استخدام هذا الخادم';

  @override
  String get serverInUse => 'قيد الاستخدام';

  @override
  String get serverFavorite => 'المفضلة';

  @override
  String get serverDelete => 'حذف';

  @override
  String get serverTestNow => 'اختبار هذا الخادم';

  @override
  String get speedTest => 'اختبار السرعة';

  @override
  String get speedRunning => 'جارٍ القياس…';

  @override
  String get speedNeedConnect => 'اتصل أولًا لقياس السرعة.';

  @override
  String get speedDownload => 'التنزيل';

  @override
  String get speedUpload => 'الرفع';

  @override
  String speedMbps(String value) {
    return '$value ميغابت/ث';
  }

  @override
  String get speedFailed => 'فشل القياس.';

  @override
  String get subsTitle => 'الاشتراكات';

  @override
  String subsUsedOf(String used, String total) {
    return '$used من $total';
  }

  @override
  String get subsUnlimited => 'غير محدود';

  @override
  String subsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بقي $days يوم',
      many: 'بقي $days يومًا',
      few: 'بقي $days أيام',
      two: 'بقي يومان',
      one: 'بقي يوم واحد',
      zero: 'ينتهي اليوم',
    );
    return '$_temp0';
  }

  @override
  String get subsExpired => 'منتهي';

  @override
  String get subsNoExpiry => 'بلا تاريخ انتهاء';

  @override
  String subsExpires(String date) {
    return 'ينتهي في: $date';
  }

  @override
  String subsUpdated(String when) {
    return 'آخر تحديث: $when';
  }

  @override
  String get subsUpdateNow => 'تحديث الآن';

  @override
  String get subsUpdateFailed =>
      'فشل آخر تحديث. تم الإبقاء على قائمة الخوادم السابقة.';

  @override
  String get subsHistory => 'سجل التحديثات';

  @override
  String subsHistoryOk(int count) {
    return 'الخوادم: $count';
  }

  @override
  String get subsDelete => 'حذف الاشتراك';

  @override
  String get subsSupport => 'الدعم';

  @override
  String subsServers(int count) {
    return 'الخوادم: $count';
  }

  @override
  String get subsRunningOut =>
      'أوشك على النفاد: بقي أقل من 3 أيام أو 10% من البيانات.';

  @override
  String get subsAdd => 'إضافة اشتراك أو كونفيغ';

  @override
  String get subsAnnounce => 'إعلان';

  @override
  String get subsAutoUpdate => 'التحديث التلقائي';

  @override
  String subsIntervalPanel(int hours) {
    return 'حسب إعداد اللوحة (كل $hours ساعة)';
  }

  @override
  String subsInterval(int hours) {
    return 'كل $hours ساعة';
  }

  @override
  String subsNextUpdate(String when) {
    return 'التحديث التالي: $when';
  }

  @override
  String get subsAutoOff => 'متوقف. يتم التحديث فقط بزر التحديث.';

  @override
  String get serversAllGroup => 'الكل';

  @override
  String get serversUpdate => 'تحديث';

  @override
  String get serversUpdating => 'جارٍ التحديث…';

  @override
  String serversUpdated(int count) {
    return 'تم التحديث · الخوادم: $count';
  }

  @override
  String serversAutoNow(String name) {
    return 'الآن: $name';
  }

  @override
  String serversAutoBest(String name) {
    return 'الأسرع في آخر اختبار: $name';
  }

  @override
  String homeAutoServer(String name) {
    return 'تلقائي · $name';
  }

  @override
  String get detailsState => 'الحالة';

  @override
  String get detailsServer => 'الخادم';

  @override
  String get detailsProtocol => 'البروتوكول';

  @override
  String get detailsDuration => 'مدة الاتصال';

  @override
  String get detailsDownload => 'التنزيل';

  @override
  String get detailsUpload => 'الرفع';

  @override
  String get detailsIpBefore => 'IP العام قبل الاتصال';

  @override
  String get detailsIpAfter => 'IP العام الآن';

  @override
  String get detailsCountry => 'الدولة';

  @override
  String get detailsUnknown => 'غير معروف';

  @override
  String detailsSource(String source) {
    return 'المصدر: $source';
  }

  @override
  String get detailsTrafficSource =>
      'عدّادات البيانات مأخوذة من نواة sing-box.';

  @override
  String get welcomeTitle => 'كيف تريد أن تبدأ؟';

  @override
  String get welcomeBuyTitle => 'شراء اشتراك';

  @override
  String get welcomeBuyBody =>
      'اختر باقة وادفع؛ يُضاف الاشتراك إلى التطبيق وتجدده من هنا مباشرة.';

  @override
  String get welcomeBuyTagUsdt => 'USDT: فوري';

  @override
  String get welcomeBuyTagCard => 'بطاقة: بعد الموافقة';

  @override
  String get welcomeOwnTitle => 'لدي كونفيغ خاص بي';

  @override
  String get welcomeOwnBody =>
      'من أي مصدر: رابط اشتراك، أو كونفيغ VLESS / VMess / Trojan / Hysteria، أو WireGuard أو ملف OpenVPN.';

  @override
  String get welcomeOpenVpn => 'لديك ملف OpenVPN أو WireGuard؟ استورده';

  @override
  String get welcomeFooter => 'بدون تسجيل. حتى بدون شراء، التطبيق عميل كامل.';

  @override
  String get welcomeSkip => 'تخطي';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsAbout => 'حول التطبيق';

  @override
  String get settingsConnection => 'الاتصال';

  @override
  String get settingsDns => 'DNS';

  @override
  String get settingsSecurity => 'الأمان والخصوصية';

  @override
  String get settingsKillSwitch => 'مفتاح الإيقاف (Kill switch)';

  @override
  String get settingsBackup => 'النسخ الاحتياطي والاستعادة';

  @override
  String get settingsAdvanced => 'متقدم';

  @override
  String get appearanceDigits => 'الأرقام';

  @override
  String get appearanceDigitsLocal => 'أرقام محلية';

  @override
  String get appearanceDigitsLatin => 'أرقام لاتينية (123)';

  @override
  String get appearanceCalendar => 'التقويم';

  @override
  String get appearanceCalendarJalali => 'الهجري الشمسي (جلالي)';

  @override
  String get appearanceCalendarGregorian => 'الميلادي';

  @override
  String appearancePreview(String date) {
    return 'اليوم: $date';
  }

  @override
  String get themeTitle => 'السمة';

  @override
  String get themeSoftPurple => 'بنفسجي ناعم';

  @override
  String get themeIceBlue => 'أزرق جليدي';

  @override
  String get themeAurora => 'الشفق';

  @override
  String get themeMinimalBlue => 'أزرق بسيط';

  @override
  String get themeMinimalYellow => 'أصفر بسيط';

  @override
  String get themeMinimalPink => 'وردي بسيط';

  @override
  String get themeOled => 'أسود خالص';

  @override
  String get themeOledHint =>
      'خلفية سوداء بالكامل · استهلاك أقل للبطارية في شاشات OLED';

  @override
  String get themeSelected => 'محدد';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageSystem => 'لغة النظام';

  @override
  String get languageNeedsTranslation => 'الترجمة قيد الإعداد';

  @override
  String get languageSearch => 'البحث عن لغة';

  @override
  String get aboutTitle => 'حول التطبيق';

  @override
  String aboutVersion(String version, String build) {
    return 'الإصدار $version ($build)';
  }

  @override
  String get aboutSupportEmail => 'بريد الدعم';

  @override
  String get aboutSupportTelegram => 'الدعم على Telegram';

  @override
  String get aboutWebsite => 'الموقع الإلكتروني';

  @override
  String get aboutPrivacyTitle => 'الخصوصية';

  @override
  String get aboutPrivacyBody =>
      'تبقى إعداداتك وتكويناتك واشتراكاتك على هذا الهاتف ولا يُحفظ أي سجل لحركة مرورك. لا يتصل التطبيق بخادم المتجر إلا عند استخدامك للمتجر. يرسل ما تكتبه لتسجيل الدخول أو الشراء (رقم الهاتف أو اسم المستخدم، وجهة اتصال لطلب جديد) وطلباتك وصورة الإيصال التي تختارها ومعرّف تثبيت عشوائياً ومعرّف جهاز مجزّأ، وإذا استخدمت «لدي اشتراك» فرمز ذلك الاشتراك. لا يقرأ جهات اتصالك ولا يرسل حركة مرورك. تحتفظ شاشات المتجر بتسجيل دخولك في التخزين الآمن للهاتف حتى تسجّل الخروج.';

  @override
  String get aboutReportProblem => 'الإبلاغ عن مشكلة';

  @override
  String get aboutReportCopied =>
      'تم نسخ التقرير. أرسله إلى الدعم. لا يحتوي على أي روابط أو بيانات شخصية.';

  @override
  String get aboutLicense => 'الترخيص: GPL-3.0';

  @override
  String get aboutLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get storeTitle => 'شراء اشتراك';

  @override
  String storeRenewTitle(String name) {
    return 'تجديد $name';
  }

  @override
  String get storeRenewHint =>
      'اختر باقة؛ تُضاف بياناتها وأيامها إلى هذا الاشتراك نفسه.';

  @override
  String get storeNotSetUp => 'المتجر غير مُعدّ بعد.';

  @override
  String get storeClosed => 'المتجر مغلق الآن. يُرجى المحاولة لاحقًا.';

  @override
  String get storeNoPlans => 'لا توجد باقات معروضة للبيع الآن.';

  @override
  String get storeRetry => 'إعادة المحاولة';

  @override
  String get storeBuy => 'شراء';

  @override
  String get storeRenew => 'تجديد';

  @override
  String storeGb(String gb) {
    return '$gb GB';
  }

  @override
  String get storeUnlimitedData => 'بيانات غير محدودة';

  @override
  String storeDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get storeNoTimeLimit => 'بلا حد زمني';

  @override
  String storeUsers(String n) {
    return 'عدد الأجهزة: $n';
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
  String get storePayWith => 'كيف تريد الدفع؟';

  @override
  String get storeMethodCard => 'من بطاقة إلى بطاقة';

  @override
  String get storeMethodCardHint =>
      'أرسل صورة الإيصال؛ يتم التفعيل بعد مراجعة سريعة.';

  @override
  String get storeMethodUsdt => 'تيثر (USDT · TRC20)';

  @override
  String get storeMethodUsdtHint => 'يتم التفعيل تلقائيًا فور وصول الدفعة.';

  @override
  String get storeMyOrders => 'طلباتي';

  @override
  String get storeNoOrders => 'لا توجد طلبات بعد.';

  @override
  String storeOrderTitle(String id) {
    return 'الطلب $id';
  }

  @override
  String get storeOrderLabel => 'رمز التتبع';

  @override
  String get storeCardStep =>
      'حوّل هذا المبلغ بالضبط إلى البطاقة أدناه، ثم أرسل صورة الإيصال.';

  @override
  String get storeAmount => 'المبلغ';

  @override
  String get storeCardNumber => 'رقم البطاقة';

  @override
  String storeCardHolder(String name) {
    return 'صاحب البطاقة: $name';
  }

  @override
  String storeCardBank(String bank) {
    return 'البنك: $bank';
  }

  @override
  String get storeCopy => 'نسخ';

  @override
  String get storeCopied => 'تم النسخ';

  @override
  String get storeSendReceipt => 'اختر صورة الإيصال';

  @override
  String get storeSending => 'جارٍ الإرسال…';

  @override
  String get storeCancel => 'إلغاء الطلب';

  @override
  String get storeUsdtStep =>
      'أرسل هذا المبلغ بالضبط من USDT على شبكة TRON (TRC20) إلى العنوان أدناه. لن يتم التعرف على مبلغ أو شبكة مختلفة.';

  @override
  String get storeWallet => 'عنوان المحفظة (TRC20)';

  @override
  String storeTimeLeft(String time) {
    return 'الوقت المتبقي: $time';
  }

  @override
  String get storeWaitingPayment => 'بانتظار دفعتك…';

  @override
  String get storeReview =>
      'تم استلام الإيصال. جارٍ التحقق منه؛ هذه الصفحة تتحدث تلقائيًا.';

  @override
  String get storePaid => 'تم تأكيد الدفع. جارٍ إنشاء اشتراكك…';

  @override
  String get storeFailed =>
      'تم تأكيد الدفع، لكن فشل إنشاء الاشتراك. تم إبلاغ الدعم وسيتم إصلاحه؛ هذه الصفحة تتحدث تلقائيًا.';

  @override
  String get storeDone => 'اشتراكك مفعّل!';

  @override
  String get storeDoneBody =>
      'تمت إضافته إلى التطبيق واختياره. احتفظ بالرابط أدناه في مكان آمن: إنه اشتراكك.';

  @override
  String get storeRenewDone => 'تم التجديد!';

  @override
  String get storeRenewDoneBody =>
      'أُضيفت البيانات والأيام إلى اشتراكك؛ ولم يتغير رابطه.';

  @override
  String get storeNotAddedYet =>
      'تعذّرت إضافته إلى التطبيق حتى الآن؛ ستتم إعادة المحاولة تلقائيًا.';

  @override
  String get storeYourLink => 'رابط اشتراكك';

  @override
  String get storeGoHome => 'الذهاب إلى الرئيسية';

  @override
  String storeRejected(String reason) {
    return 'لم يتم قبول الدفع: $reason';
  }

  @override
  String get storeReasonReceipt => 'الإيصال غير صالح.';

  @override
  String get storeReasonAmount => 'المبلغ غير صحيح.';

  @override
  String get storeReasonOther => 'يُرجى التواصل مع الدعم.';

  @override
  String get storeExpired => 'انتهى وقت هذا الطلب.';

  @override
  String get storeCanceled => 'تم إلغاء هذا الطلب.';

  @override
  String get storeNewOrder => 'طلب جديد';

  @override
  String get storeSupport => 'الدعم';

  @override
  String get storeStPending => 'بانتظار الدفع';

  @override
  String get storeStReview => 'قيد المراجعة';

  @override
  String get storeStPaid => 'مدفوع';

  @override
  String get storeStDone => 'مكتمل';

  @override
  String get storeStFailed => 'قيد الإصلاح';

  @override
  String get storeStRejected => 'مرفوض';

  @override
  String get storeStCanceled => 'ملغى';

  @override
  String get storeStExpired => 'منتهي';

  @override
  String get storeErrNetwork =>
      'تعذّر الوصول إلى المتجر. تحقق من الإنترنت وحاول مرة أخرى.';

  @override
  String get storeErrSignature => 'تعذّر التحقق من رد المتجر، لذلك تم تجاهله.';

  @override
  String get storeErrTooMany =>
      'لديك طلبات مفتوحة كثيرة. أكمل أحدها أو ألغِه أولًا.';

  @override
  String get storeErrUnavailable => 'هذه الباقة أو طريقة الدفع لم تعد متاحة.';

  @override
  String get storeErrReceipt => 'اختر صورة JPG أو PNG بحجم أقل من 5 MB.';

  @override
  String get storeErrOrderClosed => 'هذا الطلب لم يعد مفتوحًا.';

  @override
  String get storeErrBlocked =>
      'الشراء من هذا الجهاز غير ممكن. يُرجى التواصل مع الدعم.';

  @override
  String storeErrGeneric(String code) {
    return 'حدث خطأ ما ($code).';
  }

  @override
  String get errBlocked =>
      'توقف الخادم عن الاستجابة. مفتاح الإيقاف يحجب الإنترنت حتى لا يتسرب شيء؛ اضغط لقطع الاتصال.';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get netReconnectNeeded => 'تغيّرت الإعدادات. أعد الاتصال لتطبيقها.';

  @override
  String get netReconnect => 'إعادة الاتصال';

  @override
  String get routingMode => 'الوضع';

  @override
  String get routingGlobal => 'شامل';

  @override
  String get routingGlobalBody => 'كل شيء يمر عبر VPN (ما عدا شبكتك المحلية).';

  @override
  String get routingSmart => 'ذكي (إيران مباشر)';

  @override
  String get routingSmartBody =>
      'المواقع وعناوين IP الإيرانية تذهب مباشرة، وكل ما عداها عبر VPN.';

  @override
  String get routingDirect => 'مباشر';

  @override
  String get routingDirectBody =>
      'كل شيء يذهب مباشرة؛ فقط قواعد \"VPN\" الخاصة بك تستخدم VPN.';

  @override
  String get routingProfile => 'الملف الشخصي';

  @override
  String get routingDefaultProfile => 'الافتراضي';

  @override
  String get routingNewProfile => 'ملف شخصي جديد';

  @override
  String get routingProfileName => 'اسم الملف الشخصي';

  @override
  String get routingRename => 'إعادة التسمية';

  @override
  String get routingDeleteProfile => 'حذف الملف الشخصي';

  @override
  String get routingBlockAds => 'حظر الإعلانات';

  @override
  String get routingBlockAdsBody =>
      'يتم حظر نطاقات الإعلانات والتتبع المعروفة.';

  @override
  String get routingRules => 'القواعد (الأعلى = الأول)';

  @override
  String get routingNoRules =>
      'لا توجد قواعد بعد. القواعد تُطبّق قبل الوضع؛ أول قاعدة مطابقة هي التي تقرر.';

  @override
  String get routingWhy => 'لماذا؟ (افحص عنوانًا)';

  @override
  String get ruleAdd => 'إضافة قاعدة';

  @override
  String get ruleEdit => 'تعديل القاعدة';

  @override
  String get ruleType => 'النوع';

  @override
  String get ruleActionLabel => 'إرسالها عبر';

  @override
  String get ruleSave => 'حفظ';

  @override
  String get ruleDelete => 'حذف القاعدة';

  @override
  String get ruleValueInvalid => 'هذه القيمة غير صالحة للنوع المختار.';

  @override
  String get ruleProxy => 'VPN';

  @override
  String get ruleDirect => 'مباشر';

  @override
  String get ruleBlock => 'حظر';

  @override
  String get ruleTypeDomain => 'نطاق مطابق تمامًا';

  @override
  String get ruleTypeSuffix => 'النطاق + النطاقات الفرعية';

  @override
  String get ruleTypeKeyword => 'كلمة في النطاق';

  @override
  String get ruleTypeCidr => 'IP / نطاق عناوين';

  @override
  String get ruleTypeIran => 'المواقع وعناوين IP الإيرانية (قائمة)';

  @override
  String get ruleTypeAds => 'الإعلانات (قائمة)';

  @override
  String get whyHint => 'مثلًا digikala.com أو 8.8.8.8';

  @override
  String get whyCheck => 'فحص';

  @override
  String get whyLan => 'شبكة محلية: مباشر دائمًا.';

  @override
  String get whyIpv6Off => 'IPv6 متوقف، لذلك يتم حظره (لا يتجاوز VPN أبدًا).';

  @override
  String whyRule(int n, String rule) {
    return 'القاعدة $n: $rule';
  }

  @override
  String whyAds(String entry) {
    return 'موجود في قائمة الإعلانات ($entry).';
  }

  @override
  String whyIranSite(String entry) {
    return 'موقع إيراني ($entry): الوضع الذكي يرسله مباشرة.';
  }

  @override
  String whyIranIp(String entry) {
    return 'IP إيراني ($entry): الوضع الذكي يرسله مباشرة.';
  }

  @override
  String get whyGlobal =>
      'لم تطابق أي قاعدة: الوضع الشامل يرسل كل شيء عبر VPN.';

  @override
  String get whySmartRest => 'ليس إيرانيًا ولم تطابق أي قاعدة: عبر VPN.';

  @override
  String get whyDirectMode => 'لم تطابق أي قاعدة: الوضع المباشر يرسله مباشرة.';

  @override
  String get appsTitle => 'التطبيقات (النفق المقسّم)';

  @override
  String get appsModeOff => 'كل التطبيقات تستخدم VPN';

  @override
  String appsIncludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تطبيقًا فقط تستخدم VPN',
      few: '$count تطبيقات فقط تستخدم VPN',
      two: 'تطبيقان فقط يستخدمان VPN',
      one: 'تطبيق واحد فقط يستخدم VPN',
    );
    return '$_temp0';
  }

  @override
  String appsExcludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تطبيقًا تتجاوز VPN',
      few: '$count تطبيقات تتجاوز VPN',
      two: 'تطبيقان يتجاوزان VPN',
      one: 'تطبيق واحد يتجاوز VPN',
    );
    return '$_temp0';
  }

  @override
  String get appsOff => 'متوقف';

  @override
  String get appsInclude => 'هذه فقط';

  @override
  String get appsExclude => 'الكل ما عدا هذه';

  @override
  String get appsOffBody => 'كل تطبيق يستخدم VPN (وقواعد التوجيه الخاصة بك).';

  @override
  String get appsIncludeBody =>
      'فقط التطبيقات التي تحددها تستخدم VPN؛ والباقي يذهب مباشرة.';

  @override
  String get appsExcludeBody =>
      'التطبيقات التي تحددها لا تستخدم VPN أبدًا (مثل تطبيقات البنوك)؛ والباقي يستخدمه.';

  @override
  String get appsIranPreset => 'إضافة التطبيقات الإيرانية';

  @override
  String appsIranAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count تطبيقًا',
      few: 'تمت إضافة $count تطبيقات',
      two: 'تمت إضافة تطبيقين',
      one: 'تمت إضافة تطبيق واحد',
      zero: 'لم يتم العثور على تطبيق إيراني',
    );
    return '$_temp0';
  }

  @override
  String get appsIranNote =>
      'قائمة جاهزة قابلة للتعديل (تطبيقات إيرانية معروفة وحزم تبدأ بـ \"ir.\"). راجعها وألغِ تحديد ما تريد تمريره عبر VPN. بعض تطبيقات البنوك تكتشف أي VPN حتى عندما تذهب بياناتها مباشرة.';

  @override
  String get appsSearch => 'البحث في التطبيقات';

  @override
  String get appsShowSystem => 'إظهار تطبيقات النظام';

  @override
  String get appsLoadFailed => 'تعذّرت قراءة قائمة التطبيقات.';

  @override
  String get dnsRemote => 'خادم DNS';

  @override
  String get dnsRemoteBody =>
      'يجيب عن كل اسم يمر عبر VPN. والاستعلام نفسه يمر أيضًا عبر VPN.';

  @override
  String get dnsCustom => 'مخصص';

  @override
  String get dnsCustomAddress => 'عنوان مخصص';

  @override
  String get dnsInvalid => 'استخدم https://… أو tls://… أو عنوان IP.';

  @override
  String get dnsDirect => 'DNS للمواقع المباشرة';

  @override
  String get dnsDirectBody =>
      'يُستخدم للمواقع الإيرانية في الوضع الذكي ولقواعد \"مباشر\" الخاصة بك. فارغ = DNS الهاتف نفسه.';

  @override
  String get dnsDirectAddress => 'العنوان (اختياري)';

  @override
  String get dnsDirectHint => 'فارغ = DNS الهاتف';

  @override
  String get dnsFakeIp => 'FakeIP';

  @override
  String get dnsFakeIpBody =>
      'يجيب فورًا بعنوان مؤقت ويحلّ الاسم على جهة الخادم. أسرع، لكن بعض التطبيقات لا تتوافق معه.';

  @override
  String get dnsCacheNote =>
      'يتم مسح ذاكرة DNS المؤقتة عند كل اتصال؛ أعد الاتصال لمسحها.';

  @override
  String get connTitle => 'الاتصال ومفتاح الإيقاف';

  @override
  String get killSwitchOn => 'مفتاح الإيقاف مفعّل';

  @override
  String get killSwitchOff => 'مفتاح الإيقاف متوقف';

  @override
  String get killSwitchBody =>
      'إذا توقف الخادم عن الاستجابة، يبقى النفق قائمًا ويحجب البيانات بدلًا من ترك الهاتف يستخدم الإنترنت المكشوف.';

  @override
  String get alwaysOnTitle => 'VPN الدائم (Android)';

  @override
  String get alwaysOnBody =>
      'للحماية الكاملة، افتح إعدادات VPN في Android، واضغط على الترس بجانب هذا التطبيق وفعّل \"VPN الدائم\" و\"حظر الاتصالات بدون VPN\". عندها يبدأ Android آخر اتصال بعد إعادة التشغيل ويحجب كل شيء أثناء توقف VPN. لا يمكن تفعيل هذين الخيارين إلا من Android.';

  @override
  String get alwaysOnFailed =>
      'لم يفتح هذا الهاتف إعدادات VPN. ابحث عنها في الإعدادات > الشبكة > VPN.';

  @override
  String get connIpv6 => 'IPv6';

  @override
  String get connIpv6Allow => 'سماح';

  @override
  String get connIpv6Prefer => 'تفضيل';

  @override
  String get connIpv6Off => 'متوقف';

  @override
  String get connIpv6Body =>
      'خيار \"متوقف\" يحظر IPv6 داخل النفق؛ ولا يتجاوز VPN أبدًا.';

  @override
  String get connStack => 'مكدس TUN';

  @override
  String get connStackBody =>
      'الخيار mixed هو الأفضل لمعظم الهواتف؛ جرّب غيره فقط إذا لم تعمل بعض التطبيقات بشكل صحيح.';

  @override
  String connMtu(String value) {
    return 'MTU: $value';
  }

  @override
  String get connSniff => 'اكتشاف أسماء المواقع';

  @override
  String get connSniffBody =>
      'يقرأ اسم الموقع من الاتصال حتى تعمل قواعد الأسماء دائمًا.';

  @override
  String get connLan => 'الشبكة المحلية مباشرة';

  @override
  String get connLanBody =>
      'صفحة الراوتر والطابعات والأجهزة المحلية الأخرى لا تمر أبدًا عبر VPN.';

  @override
  String get connReset => 'استعادة الإعدادات الافتراضية';

  @override
  String get leakTitle => 'اختبار التسريب';

  @override
  String get leakIntroOn =>
      'يفحص ما تراه المواقع الآن: IP العام الخاص بك، وخوادم DNS التي تجيب عنك، وما إذا كان IPv6 يتجاوز VPN.';

  @override
  String get leakIntroOff =>
      'أنت غير متصل: سيعرض الاختبار اتصالك العادي بالإنترنت، بدون VPN.';

  @override
  String get leakRun => 'بدء الاختبار';

  @override
  String get leakRunning => 'جارٍ الاختبار…';

  @override
  String get leakIp => 'IP العام';

  @override
  String get leakDns => 'تسريب DNS';

  @override
  String get leakIpv6 => 'تسريب IPv6';

  @override
  String get leakOk => 'لا يوجد تسريب';

  @override
  String get leakFound => 'يوجد تسريب';

  @override
  String get leakNoIpv6 => 'لا يوجد IPv6';

  @override
  String get leakUnknown => 'غير معروف (لم تستجب خدمة الاختبار)';

  @override
  String get leakSources =>
      'المصادر: 1.1.1.1/cdn-cgi/trace (IP)، وbash.ws (DNS)، وCloudflare عبر IPv6. وجود خادم DNS أو IPv6 في إيران أثناء الاتصال يُعدّ تسريبًا.';

  @override
  String homeFallback(String from, String to) {
    return 'لم يستجب $from؛ يتم الآن استخدام $to.';
  }

  @override
  String get antiTitle => 'مكافحة الحجب';

  @override
  String get antiAuto => 'تلقائي (موصى به)';

  @override
  String get antiAutoBody =>
      'التبديل إلى خادم آخر مفعّل؛ وكل شيء آخر حسب الكونفيغ.';

  @override
  String get antiShowOptions => 'إظهار كل الخيارات';

  @override
  String get antiFragment => 'تجزئة TLS (Fragment)';

  @override
  String get antiFragmentBody =>
      'يقسم أول رسالة TLS إلى أجزاء صغيرة، مما يساعد على تجاوز بعض فلاتر SNI. قد يكون أبطأ قليلًا.';

  @override
  String get antiFingerprint => 'بصمة TLS (uTLS)';

  @override
  String get antiFingerprintLink => 'من الكونفيغ';

  @override
  String get antiMux => 'تعدد الإرسال (Mux)';

  @override
  String get antiMuxBody =>
      'عدة اتصالات في اتصال واحد. فقط لخوادم sing-box: خوادم 3x-ui (Xray) لا تدعمه ولن تتصل.';

  @override
  String get cleanIpTitle => 'البحث عن IP نظيف';

  @override
  String get cleanIpBody =>
      'للكونفيغات خلف Cloudflare: يختبر حتى 200 عنوان عشوائي من Cloudflare باسم هذا الكونفيغ (TLS + طلب صغير) ويعرض الأسرع. يعمل فقط عندما تبدؤه، مع إيقاف VPN؛ وتبقى النتائج على هذا الهاتف.';

  @override
  String get cleanIpDisconnectFirst =>
      'اقطع الاتصال أولًا: عبر VPN سيقيس الفحص المسار الخاطئ.';

  @override
  String get cleanIpStart => 'بدء الفحص';

  @override
  String get cleanIpStop => 'إيقاف';

  @override
  String cleanIpProgress(String done, String total, String found) {
    return 'تم اختبار $done / $total · يعمل $found';
  }

  @override
  String get cleanIpNone =>
      'لم يتم العثور على عنوان يعمل. حاول لاحقًا أو على شبكة أخرى.';

  @override
  String cleanIpMs(String ms) {
    return '$ms ms';
  }

  @override
  String get cleanIpUse => 'استخدام';

  @override
  String cleanIpAdded(String ip) {
    return 'تمت الإضافة كخادم جديد بالعنوان $ip.';
  }

  @override
  String get statsRefresh => 'تحديث';

  @override
  String get statsNow => 'هذا الاتصال';

  @override
  String get statsFailed => 'تعذّرت قراءة الإحصائيات.';

  @override
  String get statsToday => 'اليوم';

  @override
  String get stats7 => '7 أيام';

  @override
  String get stats30 => '30 يومًا';

  @override
  String get statsDaily => 'آخر 14 يومًا';

  @override
  String get statsDailyNote =>
      'تحسبها النواة (كل البيانات عبر النفق). البيانات أثناء إغلاق التطبيق تُضاف عند فتحه مجددًا.';

  @override
  String get statsServers => 'حسب الخادم (30 يومًا)';

  @override
  String get statsEmpty => 'لم يُحسب شيء بعد. اتصل واستخدم الإنترنت.';

  @override
  String get statsAutoServer => 'تلقائي';

  @override
  String get statsDeletedServer => 'خادم محذوف';

  @override
  String get statsSessions => 'الاتصالات';

  @override
  String statsDuration(String minutes) {
    return '$minutes دقيقة';
  }

  @override
  String get statsRunning => 'متصل الآن';

  @override
  String get statsReset => 'إعادة ضبط الإحصائيات';

  @override
  String get statsResetConfirm =>
      'حذف كل إحصائيات البيانات؟ لا يمكن التراجع عن ذلك.';

  @override
  String statsDown(String size) {
    return 'تنزيل $size';
  }

  @override
  String statsUp(String size) {
    return 'رفع $size';
  }

  @override
  String get backupBody =>
      'يحفظ خوادمك وروابط اشتراكاتك وإعداداتك في ملف واحد، مشفّر بعبارة مرور تختارها. بدون عبارة المرور لا يمكن لأحد (ولا حتى أنت) فتحه. الاستعادة تضيف إلى ما هو موجود هنا.';

  @override
  String get backupCreate => 'إنشاء نسخة احتياطية مشفّرة';

  @override
  String get backupPassword => 'عبارة المرور';

  @override
  String get backupPassword2 => 'عبارة المرور مرة أخرى';

  @override
  String get backupPassNote =>
      '8 أحرف على الأقل. اكتبها في مكان ما: لا يمكن استرجاعها.';

  @override
  String get backupPassShort =>
      'يجب أن تتكون عبارة المرور من 8 أحرف على الأقل.';

  @override
  String get backupPassMismatch => 'عبارتا المرور غير متطابقتين.';

  @override
  String get backupSaved => 'تم حفظ النسخة الاحتياطية.';

  @override
  String get backupCancelled => 'لم يتم الحفظ.';

  @override
  String get backupRestore => 'استعادة';

  @override
  String get backupChooseFile => 'اختر ملف نسخة احتياطية';

  @override
  String backupRestored(int servers, int subs, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '؛ تعذّر تنزيل $failed من الاشتراكات الآن.',
      zero: '.',
    );
    return 'تمت الاستعادة: الخوادم: $servers، الاشتراكات: $subs$_temp0';
  }

  @override
  String get backupWrongPass => 'عبارة مرور خاطئة.';

  @override
  String get backupTooNew =>
      'هذه النسخة الاحتياطية من إصدار أحدث من التطبيق. حدّث التطبيق أولًا.';

  @override
  String get backupNotBackup => 'هذا ليس ملف نسخة احتياطية لهذا التطبيق.';

  @override
  String get backupFailed => 'حدث خطأ ما في النسخة الاحتياطية.';

  @override
  String get secLock => 'قفل التطبيق';

  @override
  String get secLockBody =>
      'يطلب بصمة إصبعك أو وجهك أو رمز قفل الهاتف عند فتح التطبيق وبعد 30 ثانية من الابتعاد عنه.';

  @override
  String get secLockTitle => 'فتح قفل تطبيق VPN';

  @override
  String get secLockFailed =>
      'تعذّر التفعيل: يجب أن يكون للهاتف قفل شاشة، ويجب أن ينجح التحقق.';

  @override
  String get secScreen => 'منع لقطات الشاشة';

  @override
  String get secScreenBody =>
      'لا يمكن التقاط صور أو تسجيل شاشة للتطبيق، وتبقى معاينته في التطبيقات الأخيرة فارغة (لحماية الروابط وأرقام البطاقات).';

  @override
  String get secBoot => 'الاتصال عند تشغيل الهاتف';

  @override
  String get secBootBody =>
      'يستخدم آخر اتصال. يحتاج إلى اتصال عادي واحد أولًا. خيار \"VPN الدائم\" في Android هو الخيار الأقوى.';

  @override
  String get secLocked => 'التطبيق مقفل';

  @override
  String get secUnlock => 'فتح القفل';

  @override
  String get settingsRoutingBody => 'الوضع الذكي، القواعد، حظر الإعلانات';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonDelete => 'حذف';

  @override
  String get subsEdit => 'تعديل';

  @override
  String get subsEditTitle => 'تعديل الاشتراك';

  @override
  String get subsName => 'الاسم';

  @override
  String subsNameHint(String name) {
    return 'اتركه فارغًا لاستخدام اسم اللوحة: $name';
  }

  @override
  String get subsLink => 'رابط الاشتراك';

  @override
  String get subsLinkBody =>
      'يتم تنزيل الرابط الجديد أولًا. إذا لم يعمل، لا يتغير شيء.';

  @override
  String get subsSaved => 'تم الحفظ';

  @override
  String subsDeleteConfirm(String name) {
    return 'هل تريد حذف الاشتراك «$name» وكل خوادمه؟';
  }

  @override
  String get subsDuplicate => 'هذا الرابط مضاف بالفعل.';

  @override
  String get serversManage => 'إدارة';

  @override
  String get serverRename => 'إعادة التسمية';

  @override
  String serverDeleteConfirm(String name) {
    return 'هل تريد حذف «$name»؟';
  }

  @override
  String get profilesTitle => 'OpenVPN و WireGuard';

  @override
  String get profilesIntro =>
      'استورد ملف ‎.ovpn (OpenVPN) أو ‎.conf (WireGuard). الملف الذي تختاره يتصل بزر الصفحة الرئيسية.';

  @override
  String get profilesImport => 'استيراد ملف';

  @override
  String get profilesPaste => 'لصق نص أو رابط';

  @override
  String get profilesEmpty =>
      'لا توجد ملفات بعد. استورد الملف الذي حصلت عليه من المزود أو المسؤول.';

  @override
  String profilesAdded(String name) {
    return 'تمت إضافة «$name» واختياره.';
  }

  @override
  String get profilesLogin => 'اسم المستخدم وكلمة المرور';

  @override
  String get profilesLoginBody =>
      'يطلب ملف OpenVPN هذا اسم مستخدم وكلمة مرور (التي أعطاك إياها المزود).';

  @override
  String get profilesUsername => 'اسم المستخدم';

  @override
  String get profilesPassword => 'كلمة المرور';

  @override
  String get profilesErrNotVpn =>
      'هذا ليس ملف OpenVPN أو WireGuard. أرسل ملف ‎.ovpn أو ‎.conf.';

  @override
  String profilesErrFileRef(String file) {
    return 'يشير هذا الملف إلى ملف منفصل «$file». احصل على ملف يحتوي الشهادات بداخله (inline).';
  }

  @override
  String get profilesErrTap => 'وضع TAP غير مدعوم، فقط TUN.';

  @override
  String get profilesErrNoRemote => 'لا يحتوي الملف على عنوان الخادم (remote).';

  @override
  String get profilesErrNoCa => 'لا يحتوي الملف على شهادة الخادم (<ca>).';

  @override
  String get profilesErrPkcs12 =>
      'ملفات PKCS#12 غير مدعومة؛ احصل على ملف بشهادات نصية (PEM).';

  @override
  String profilesErrWgMissing(String field) {
    return 'ملف WireGuard لا يحتوي «$field».';
  }

  @override
  String profilesErrWgKey(String field) {
    return 'المفتاح «$field» في ملف WireGuard غير صالح.';
  }

  @override
  String get profilesErrAmnezia => 'هذا ملف AmneziaWG وغير مدعوم بعد.';

  @override
  String get profilesErrBig => 'الملف كبير جدًا لملف VPN.';

  @override
  String get profilesHint =>
      'ملفات MikroTik واللوحات وتطبيقات WireGuard تعمل كما هي. يجب أن تكون الشهادات داخل الملف.';

  @override
  String get logsTitle => 'سجل الاتصال';

  @override
  String get logsRowBody => 'ما حدث أثناء الاتصال؛ انسخه للدعم';

  @override
  String get advDetailedLog => 'سجل مفصّل';

  @override
  String get advDetailedLogBody =>
      'يكتب كل اتصال (عناوين المواقع) في سجل النواة. شغّله فقط أثناء البحث عن مشكلة؛ يُطبّق من الاتصال التالي.';

  @override
  String get advBattery => 'البطارية';

  @override
  String get advBackground => 'العمل في الخلفية';

  @override
  String get advBackgroundOk => 'مسموح: لا يُنيم أندرويد الـ VPN.';

  @override
  String get advBackgroundLimited =>
      'مقيّد: قد يوقف أندرويد الـ VPN لتوفير البطارية.';

  @override
  String get advBackgroundAllow => 'اسمح';

  @override
  String get advSamsungHint =>
      'سامسونج: تحقق أيضًا من الإعدادات > البطارية > حدود الاستخدام في الخلفية، وأبقِ التطبيق خارج «التطبيقات النائمة» و«التطبيقات في سبات عميق».';

  @override
  String get advMotion => 'حركة الشاشة الرئيسية';

  @override
  String get advMotionFull => 'كاملة';

  @override
  String get advMotionSaver => 'موفّرة';

  @override
  String get advMotionOff => 'متوقفة';

  @override
  String get advMotionFullBody => 'كل شيء يتحرك، حتى أثناء الاتصال.';

  @override
  String get advMotionSaverBody =>
      'تتحرك فقط أثناء الاتصال؛ بعد الاتصال تبقى الصورة ثابتة (بطارية أقل).';

  @override
  String get advMotionOffBody => 'لا حركة إطلاقًا.';

  @override
  String get advOpenWifi => 'الاتصال على Wi-Fi بلا كلمة مرور';

  @override
  String get advOpenWifiBody =>
      'شبكات Wi-Fi العامة (المقاهي، المطارات) سهلة التجسس. عند انضمام الهاتف إلى إحداها يبدأ آخر اتصال تلقائيًا حتى والتطبيق مغلق. أندرويد 12 أو أحدث، بدون إذن الموقع.';

  @override
  String get advOpenWifiNeedsBattery =>
      'اسمح بالعمل في الخلفية (أعلاه)، وإلا قد لا يسمح أندرويد للتطبيق المغلق بالاتصال.';

  @override
  String get logsBody =>
      'يبقى على هذا الهاتف. قد يحتوي عناوين الخوادم والمواقع. انسخه أو احفظه لإرساله إلى الدعم.';

  @override
  String get logsApp => 'التطبيق';

  @override
  String get logsCore => 'النواة';

  @override
  String get logsEmpty => 'لا شيء بعد. اتصل مرة ثم انظر مجددًا.';

  @override
  String get logsRefresh => 'تحديث';

  @override
  String get logsCopy => 'نسخ';

  @override
  String get logsCopied => 'تم نسخ السجل';

  @override
  String get logsSave => 'حفظ كملف';

  @override
  String get logsSaved => 'تم الحفظ';

  @override
  String get logsClear => 'مسح';

  @override
  String get logsClearConfirm => 'مسح السجل؟';

  @override
  String get logsCrash => 'الأعطال';

  @override
  String get settingsProtocols => 'إعدادات البروتوكولات';

  @override
  String get settingsProtocolsBody => 'WireGuard، OpenVPN، Hysteria2، TUIC';

  @override
  String get settingsShare => 'مشاركة البروكسي';

  @override
  String get settingsShareBody =>
      'تستخدم الأجهزة الأخرى على شبكتك أو نقطة الاتصال هذا الـ VPN';

  @override
  String get protoIntro =>
      'تتجاوز هذه ما يقوله الملف أو الرابط لكل خوادم ذلك النوع. «حسب الملف» لا يغيّر شيئًا. تُطبّق من الاتصال التالي.';

  @override
  String get protoAsFile => 'حسب الملف';

  @override
  String get protoWgMtu => 'MTU';

  @override
  String get protoWgMtuBody =>
      'القيمة الأصغر (1280) تساعد عندما تتوقف الصفحات على بيانات الجوال.';

  @override
  String get protoWgKeepalive => 'إبقاء الاتصال';

  @override
  String get protoWgKeepaliveBody =>
      'يُبقي الاتصال مفتوحًا خلف NAT المشغّل؛ 25 ثانية شائعة.';

  @override
  String get protoOff => 'متوقف';

  @override
  String protoSeconds(String n) {
    return '$n ث';
  }

  @override
  String get protoOvpnTls => 'أدنى إصدار TLS';

  @override
  String get protoOvpnTlsBody =>
      'قد تحتاج الموجهات القديمة (MikroTik RouterOS 6) إلى TLS 1.0.';

  @override
  String get protoOvpnLegacy => 'قبول الشهادات القديمة';

  @override
  String get protoOvpnLegacyBody =>
      'للموجهات التي تستخدم شهاداتها SHA-1 / MD5 أو مفاتيح قصيرة. أقل أمانًا؛ فقط إذا فشل الاتصال بسبب الشهادة.';

  @override
  String get protoHy2Down => 'سرعة التنزيل (ميغابت/ث)';

  @override
  String get protoHy2Up => 'سرعة الرفع (ميغابت/ث)';

  @override
  String get protoHy2Body =>
      'السرعة الحقيقية لخطك (Brutal). القيمة العالية جدًا تسوء الأمر؛ «تلقائي» يستخدم BBR.';

  @override
  String get protoAuto => 'تلقائي';

  @override
  String get protoTuicCc => 'التحكم في الازدحام';

  @override
  String get protoTuicUdp => 'وضع ترحيل UDP';

  @override
  String get protoOthers =>
      'VLESS وVMess وTrojan وShadowsocks: بصمة TLS والتجزئة وMux في الإعدادات > الاتصال.';

  @override
  String get protoReset => 'العودة إلى قيم الملفات';

  @override
  String get androidQuick => 'الوصول السريع';

  @override
  String get androidTile => 'بلاطة الإعدادات السريعة';

  @override
  String get androidTileBody => 'الاتصال / قطع الاتصال من لوحة الإشعارات.';

  @override
  String get androidWidget => 'أداة الشاشة الرئيسية';

  @override
  String get androidWidgetBody => 'الحالة وزر الاتصال على الشاشة الرئيسية.';

  @override
  String get androidShortcut => 'اختصار الاتصال';

  @override
  String get androidShortcutBody =>
      'أيقونة على الشاشة الرئيسية للاتصال أو القطع.';

  @override
  String get androidAdd => 'إضافة';

  @override
  String get androidAdded => 'تمت الإضافة';

  @override
  String get androidAlready => 'مضاف بالفعل';

  @override
  String get androidAsked => 'أكّد في النافذة التي يعرضها أندرويد';

  @override
  String get androidUnsupported =>
      'هذا الهاتف لا يسمح للتطبيقات بإضافته؛ أضفه يدويًا (اضغط مطولًا على الشاشة الرئيسية أو حرّر اللوحة السريعة).';

  @override
  String get androidAlwaysOnBody =>
      'يشغّل أندرويد الـ VPN بنفسه ويمكنه حظر الإنترنت بدونه: افتح صفحة VPN في النظام ثم رمز الترس لهذا التطبيق.';

  @override
  String get androidNotifications => 'الإشعارات';

  @override
  String get androidNotificationsBody =>
      'إشعار الاتصال (يحتاجه أندرويد أثناء الاتصال).';

  @override
  String get notifSpeeds => 'عرض السرعة المباشرة';

  @override
  String get notifSpeedsBody =>
      'يضيف سرعة الرفع والتنزيل الحالية إلى إشعار الاتصال. عندها تُبلغ النواة عن حركة البيانات في الخلفية كل بضع ثوانٍ، مما يستهلك قليلًا من البطارية.';

  @override
  String get shareIntro =>
      'أثناء الاتصال، يمكن للأجهزة الأخرى على نفس الشبكة أو نقطة اتصال هذا الهاتف استخدام هذا الـ VPN كبروكسي (SOCKS5 وHTTP على منفذ واحد). أدخله في إعدادات بروكسي Wi-Fi أو التطبيق على ذلك الجهاز.';

  @override
  String get shareOn => 'مشاركة الاتصال';

  @override
  String get sharePort => 'المنفذ';

  @override
  String get sharePassword => 'اسم المستخدم وكلمة المرور';

  @override
  String get sharePasswordBody =>
      'يُنصح به بشدة: بدونه يمكن لأي شخص على الشبكة استخدام الـ VPN الخاص بك.';

  @override
  String get shareAddresses => 'العناوين للجهاز الآخر';

  @override
  String get shareNoAddress =>
      'اتصل بشبكة Wi-Fi أو شغّل نقطة الاتصال لرؤية العنوان.';

  @override
  String get shareNewPassword => 'كلمة مرور جديدة';

  @override
  String get shareReconnected => 'إعادة الاتصال بالإعدادات الجديدة.';

  @override
  String get shareWarn =>
      'تمر حركة الأجهزة الأخرى عبر هذا الهاتف وتستهلك بيانات اشتراكك.';

  @override
  String get errWgNoHandshake =>
      'لم يردّ خادم WireGuard إطلاقًا (لا مصافحة). غالبًا تحجب الشبكة WireGuard، أو الملف قديم (تغيّر الخادم / المفتاح). جرّب الملف نفسه في تطبيق WireGuard الرسمي على هذه الشبكة.';

  @override
  String get errWgNoTraffic =>
      'اتصل WireGuard بالخادم (تمت المصافحة)، لكن لا تعود أي حركة. تحقق من Address / AllowedIPs في الملف أو من إنترنت الخادم نفسه.';

  @override
  String get errWgNeedDetail =>
      'لم ينجح WireGuard. شغّل الإعدادات > متقدم > السجل المفصّل واتصل مرة أخرى: عندها يستطيع التطبيق معرفة إن كان الخادم يرد.';

  @override
  String get errOvpnAuth =>
      'رفض خادم OpenVPN اسم المستخدم أو كلمة المرور. تحقق منهما (عدّل الملف الشخصي) أو اسأل مزوّد الخدمة.';

  @override
  String get errOvpnNoResponse =>
      'لم يردّ خادم OpenVPN في الوقت المناسب. قد تحجب الشبكة OpenVPN، أو أن العنوان / المنفذ في الملف خاطئ، أو أن الخادم متوقف.';

  @override
  String get errOvpnTls =>
      'فشلت المصافحة الآمنة مع خادم OpenVPN (الشهادة أو إصدار TLS أو المفتاح). ربما الملف قديم أو غير مخصص لهذا الخادم.';

  @override
  String get errOvpnTun =>
      'لم يتمكن الهاتف من إنشاء واجهة VPN التي طلبها الخادم. افصل تطبيقات VPN الأخرى وحاول مرة أخرى.';

  @override
  String get errOvpnCipher =>
      'لا يوجد تشفير مشترك لقناة البيانات بين الخادم وهذا الملف الشخصي (قد يسمّيه الخادم «فشل المصادقة»). تحقق من سطور cipher / data-ciphers في الملف أو من إعدادات الخادم.';

  @override
  String get errOvpnConfig =>
      'لم يقبل محرك OpenVPN هذا الملف الشخصي. افتح سجل الاتصال لمعرفة السبب الدقيق.';

  @override
  String get errOvpnEngine =>
      'محرك OpenVPN مفعّل لكنه غير موجود في هذا الإصدار من التطبيق. ثبّت إصدارًا يتضمنه.';

  @override
  String get navShop => 'المتجر';

  @override
  String get addSheetTitle => 'إضافة';

  @override
  String get addSheetClipboard => 'من الحافظة';

  @override
  String get addSheetClipboardBody => 'يضيف الرابط أو الإعداد الذي نسخته';

  @override
  String get addSheetUrl => 'إضافة عبر رابط';

  @override
  String get addSheetUrlBody =>
      'رابط اشتراك أو رابط مفرد (vless://، wireguard://…)';

  @override
  String get addSheetQr => 'مسح رمز QR';

  @override
  String get addSheetQrBody => 'بالكاميرا أو من صورة';

  @override
  String get addSheetFile => 'استيراد ملف';

  @override
  String get addSheetFileBody => '.json · .conf · .ovpn · .txt';

  @override
  String get addSheetManual => 'إنشاء إعداد يدويًا';

  @override
  String get addSheetManualBody => 'نموذج خطوة بخطوة للبروتوكولات المدعومة';

  @override
  String get addClipboardEmpty => 'الحافظة فارغة.';

  @override
  String get manualTitle => 'إعداد يدوي';

  @override
  String get manualIntro =>
      'ما تكتبه يصبح رابط مشاركة عاديًا ويُفحص مثل الرابط الملصق قبل حفظه.';

  @override
  String get manualProtocol => 'البروتوكول';

  @override
  String get manualName => 'الاسم (اختياري)';

  @override
  String get manualHost => 'عنوان الخادم';

  @override
  String get manualPort => 'المنفذ';

  @override
  String get manualUuid => 'UUID';

  @override
  String get manualPassword => 'كلمة المرور';

  @override
  String get manualMethod => 'طريقة التشفير';

  @override
  String get manualSecurity => 'الأمان';

  @override
  String get manualNone => 'بدون';

  @override
  String get manualSni => 'SNI (اسم الخادم)';

  @override
  String get manualFingerprint => 'بصمة TLS (اختياري)';

  @override
  String get manualPublicKey => 'مفتاح REALITY العام';

  @override
  String get manualShortId => 'Short ID';

  @override
  String get manualTransport => 'النقل';

  @override
  String get manualPath => 'المسار';

  @override
  String get manualHostHeader => 'ترويسة Host (اختياري)';

  @override
  String get manualServiceName => 'اسم خدمة gRPC';

  @override
  String get manualVision => 'XTLS Vision (flow)';

  @override
  String get manualInsecure => 'السماح بشهادة غير صالحة';

  @override
  String get manualInsecureBody =>
      'لخوادم الاختبار الخاصة بك فقط: يمكن لأي وسيط قراءة حركة المرور.';

  @override
  String get manualNeedPassword => 'أدخل كلمة المرور.';

  @override
  String get shopSoonTitle => 'المتجر غير متاح بعد';

  @override
  String get shopSoonBody =>
      'سيُفعَّل تسجيل الدخول وإدارة الاشتراك والشراء في تحديث لاحق. حتى ذلك الحين يمكنك إضافة إعدادك أو اشتراكك عبر +.';

  @override
  String get shopReadyTitle => 'شراء أو تجديد';

  @override
  String get shopReadyBody =>
      'الخطط والأسعار تأتي من خادم متجرنا؛ بعد الدفع يُضاف الاشتراك إلى التطبيق.';

  @override
  String get shopAddOwn => 'إضافة إعدادي الخاص';

  @override
  String get shopComing => 'قادم';

  @override
  String get shopComingLogin => 'تسجيل الدخول';

  @override
  String get shopComingLoginBody => 'برابط الاشتراك أو اسم المستخدم';

  @override
  String get shopComingManage => 'الإدارة والتجديد';

  @override
  String get shopComingManageBody =>
      'البيانات والأيام المتبقية، التجديد داخل التطبيق';

  @override
  String get shopComingBuy => 'شراء خطة';

  @override
  String get shopComingBuyBody => 'تحويل بطاقة بموافقة المسؤول أو USDT';

  @override
  String get homeRefreshSub => 'تحديث الاشتراك';

  @override
  String get serversFilesGroup => 'ملفات WG/OVPN';

  @override
  String get serversFastestNone => 'لم يستجب أي خادم في هذه المجموعة.';

  @override
  String serversFastestPicked(String name) {
    return 'الأسرع: $name';
  }

  @override
  String serversSubtitle(int servers, int groups) {
    return '$servers خادم في $groups مجموعات';
  }

  @override
  String get serversSearch => 'ابحث بالاسم أو البروتوكول أو العنوان';

  @override
  String get commonClear => 'مسح';

  @override
  String get serversAllProtocols => 'الكل';

  @override
  String get serversNoMatch => 'لا نتائج.';

  @override
  String get serversUdpReady => 'UDP · جاهز';

  @override
  String get settingsSearch => 'ابحث في الإعدادات، مثل DNS';

  @override
  String get settingsModeSimple => 'بسيط';

  @override
  String get settingsNoMatch => 'لا يوجد إعداد مطابق.';

  @override
  String get settingsSimpleHint =>
      'الوضع البسيط يعرض الإعدادات اليومية فقط. اختر «متقدم» لرؤية الكل؛ والبحث يجد كل الإعدادات دائماً.';

  @override
  String get groupAccount => 'الحساب والاشتراك';

  @override
  String get groupAccountBody =>
      'الاشتراكات، نقطة انطلاق الكرة، معلومات الخادم';

  @override
  String get groupConnectionBody =>
      'مفتاح الإيقاف، الاتصال عند التشغيل، الاتصال التلقائي، مشاركة الوكيل';

  @override
  String get groupRouting => 'التوجيه وDNS';

  @override
  String get groupRoutingBody => 'وضع التوجيه، النفق لكل تطبيق، DNS، IPv6';

  @override
  String get groupCores => 'الأنوية والبروتوكولات';

  @override
  String get groupCoresBody =>
      'سجل النواة، خيارات TUN، مكافحة الرقابة، خيارات البروتوكول';

  @override
  String get groupAppearance => 'المظهر واللغة';

  @override
  String get groupAppearanceBody => 'السمة، اللغة، الأرقام، التقويم، الحركة';

  @override
  String get groupNotifications => 'الإشعارات';

  @override
  String get groupNotificationsBody => 'إعدادات إشعارات أندرويد لهذا التطبيق';

  @override
  String get groupSecurityBody => 'قفل التطبيق، منع لقطات الشاشة، الخصوصية';

  @override
  String get groupData => 'البيانات والنسخ الاحتياطي';

  @override
  String get groupDataBody => 'نسخة احتياطية مشفرة، استعادة، إحصاءات';

  @override
  String get groupSupport => 'الدعم وحول التطبيق';

  @override
  String get groupSupportBody => 'التواصل، سجل الاتصال، التراخيص، الإصدار';

  @override
  String get settingsEmptyGroup =>
      'كل خيارات هذه الصفحة في الوضع المتقدم. اختر «متقدم» أعلى الإعدادات.';

  @override
  String get settingsMoreAdvanced => 'تظهر خيارات أخرى في الوضع المتقدم.';

  @override
  String get settingsPrivacyBody => 'ما الذي يخزنه التطبيق ويرسله';

  @override
  String get testUrlsTitle => 'عناوين الاختبار';

  @override
  String get testUrlsIntro =>
      'تُستخدم للقياس فقط: التأخير الفعلي عبر كل خادم وIP/دولة الخروج بعد الاتصال. تُقبل عناوين http وhttps فقط.';

  @override
  String get testUrlsDelay => 'عنوان اختبار التأخير الفعلي';

  @override
  String get testUrlsDelayHint => 'يجب أن يرد بسرعة بصفحة فارغة (مثل 204).';

  @override
  String get testUrlsIp => 'عنوان IP الخروج والدولة';

  @override
  String get testUrlsIpFallback => 'عنوان بديل (اختياري)';

  @override
  String get testUrlsIpHint =>
      'يُسأل الاثنان معًا ويُستخدم أول رد صحيح. بصيغة JSON (ip، country_code) أو trace من Cloudflare.';

  @override
  String get testUrlsReconnect => 'يسري عند الاتصال التالي';

  @override
  String get testUrlsDefault => 'الافتراضي';

  @override
  String get testUrlsTest => 'جرّبها';

  @override
  String get testUrlsTesting => 'جارٍ الاختبار…';

  @override
  String get testUrlsSaved => 'تم الحفظ.';

  @override
  String get testUrlsSavedReconnect => 'تم الحفظ. يُستخدم من الاتصال التالي.';

  @override
  String testUrlsDelayOk(String ms) {
    return 'اختبار التأخير: رد خلال $ms ms';
  }

  @override
  String get testUrlsDelayFail => 'اختبار التأخير: لا رد';

  @override
  String testUrlsIpOk(String ip, String country) {
    return 'IP الخروج: $ip ($country)';
  }

  @override
  String get testUrlsIpFail => 'IP الخروج: لم يرد أي عنوان';

  @override
  String get testUrlsErrEmpty => 'أدخل عنوانًا.';

  @override
  String get testUrlsErrSpaces => 'لا يمكن أن يحتوي العنوان على مسافات.';

  @override
  String get testUrlsErrScheme => 'عناوين http:// أو https:// فقط.';

  @override
  String get testUrlsErrHost => 'العنوان بلا اسم خادم.';

  @override
  String get announceOpenTitle => 'هل تريد فتح هذا الرابط؟';

  @override
  String get announceOpen => 'فتح';

  @override
  String get announceOpenLink => 'فتح الرابط';

  @override
  String usageDaysUnit(String n) {
    return '$n يوم';
  }

  @override
  String get usageUnlimited => 'غير محدود';

  @override
  String get usageRefreshed => 'تم تحديث الاشتراك';

  @override
  String usageRefreshFailed(String reason) {
    return 'فشل التحديث: $reason';
  }

  @override
  String serverReplacedNotice(String name) {
    return 'أُزيل الخادم المحدد في التحديث. تم اختيار بدلاً منه: $name';
  }

  @override
  String get homeConnectedWord => 'متصل';

  @override
  String get homeDisconnectedWord => 'غير متصل';

  @override
  String get themeNote =>
      'تغيير السمة يغيّر ألوان الحلقات والأزرار والبطاقات والمخططات والتنقل معاً. يبقى التخطيط كما هو.';

  @override
  String get fabTitle => 'الزر العائم';

  @override
  String get fabTitleBody => 'حجم زر الاتصال وموضعه وسلوكه';

  @override
  String get fabSize => 'الحجم';

  @override
  String get fabSizeSmall => 'صغير';

  @override
  String get fabSizeDefault => 'افتراضي';

  @override
  String get fabSizeLarge => 'كبير';

  @override
  String get fabFixed => 'موضع ثابت';

  @override
  String get fabFixedBody => 'يوقف السحب';

  @override
  String get fabSnap => 'الالتصاق بالحافة';

  @override
  String get fabSnapMargin => 'الهامش عن الحافة';

  @override
  String get fabAutoDim => 'تعتيم عند عدم الاستخدام';

  @override
  String get fabOff => 'إيقاف';

  @override
  String get fabShowPing => 'إظهار زر Ping';

  @override
  String get fabHaptic => 'الاهتزاز عند اللمس';

  @override
  String get fabConfirmDisconnect => 'تأكيد قبل قطع الاتصال';

  @override
  String get fabConfirmDisconnectQ => 'قطع اتصال VPN؟';

  @override
  String get fabShowEverywhere => 'إظهار في كل الشاشات';

  @override
  String get fabShowEverywhereBody => 'إيقاف: في الرئيسية فقط';

  @override
  String get fabReset => 'إعادة تعيين الموضع';

  @override
  String get fabLabelConnecting => 'جارٍ الاتصال، اضغط للإلغاء';

  @override
  String get fabLabelLocked => 'انتهى الاشتراك، اضغط للتفاصيل';

  @override
  String get fabMoveLeft => 'الانتقال إلى الحافة اليسرى';

  @override
  String get fabMoveRight => 'الانتقال إلى الحافة اليمنى';

  @override
  String get fabPing => 'Ping';

  @override
  String get fabNoServerHint => 'اختر خادماً أولاً';

  @override
  String get cfgChooseServer => 'اختر خادماً';

  @override
  String get cfgChooseServerBody => 'اضغط لفتح تبويب الخوادم';

  @override
  String get cfgExitIp => 'عنوان IP للخروج';

  @override
  String get cfgCopied => 'تم النسخ';

  @override
  String get cfgDownSpeed => 'تنزيل';

  @override
  String get cfgUpSpeed => 'رفع';

  @override
  String cfgTotalOf(String value) {
    return 'الإجمالي $value';
  }

  @override
  String cfgPerSecond(String value) {
    return '$value/ث';
  }

  @override
  String get settingsShowIp => 'إظهار عنوان IP للخروج في الرئيسية';

  @override
  String get serversConnectFastest => 'الاتصال بالأسرع';

  @override
  String serversSelectedHint(String name) {
    return 'تم اختيار: $name';
  }

  @override
  String get settingsGlobeOrigin => 'نقطة انطلاق الكرة';

  @override
  String get settingsGlobeOriginBody =>
      'البلد الذي تنطلق منه الأقواس على كرة الشاشة الرئيسية. الافتراضي: إيران (طهران).';

  @override
  String get globeOriginSearch => 'ابحث عن بلد';

  @override
  String get failoverTitle => 'الاتصال التلقائي';

  @override
  String get failoverBody =>
      'عندما لا يستجيب الخادم المختار في اشتراك، تُجرَّب بقية خوادم الاشتراك نفسه واحدًا تلو الآخر. فعّله أو أوقفه لكل اشتراك في تبويب «الخوادم».';

  @override
  String get failoverAttempts => 'عدد الخوادم المجرَّبة';

  @override
  String get failoverAttemptsBody =>
      'بحد أقصى هذا العدد، بما فيه الخادم المختار';

  @override
  String get failoverTimeout => 'مدة كل محاولة';

  @override
  String get failoverTimeoutBody => 'المدة المسموحة للخادم ليردّ عبر النفق';

  @override
  String failoverSeconds(String n) {
    return '$n ث';
  }

  @override
  String errFailoverAll(String n) {
    return 'لم يستجب أيٌّ من الخوادم التي جُرِّبت وعددها $n. تحقق من الشبكة أو جرّب اشتراكًا آخر.';
  }

  @override
  String get serversAutoConnect => 'الاتصال التلقائي';

  @override
  String serversHeaderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n خادم',
      many: '$n خادمًا',
      few: '$n خوادم',
      two: 'خادمان',
      one: 'خادم واحد',
      zero: 'لا خوادم',
    );
    return '$_temp0';
  }

  @override
  String get serversMenu => 'المزيد';

  @override
  String get serversUnfavorite => 'إزالة من المفضلة';

  @override
  String get settingsShowInfoEntries => 'عرض الإدخالات الإعلامية';

  @override
  String get settingsShowInfoEntriesBody =>
      'تضيف بعض اللوحات إدخالات وهمية تحمل معلومات فقط (رمز المستخدم، الحصة، الانتهاء). ليست خوادم أبدًا. متوقف: تظهر في تفاصيل الاشتراك فقط. مفعّل: تُعرض أيضًا للقراءة فقط فوق الخوادم.';

  @override
  String get subsInfoTitle => 'معلومات من اللوحة';

  @override
  String get shopDevTitle => 'قيد التطوير';

  @override
  String get shopDevBody =>
      'المتجر لم يُفتح بعد. يمكنك الآن إضافة إعداداتك واشتراكاتك الخاصة.';

  @override
  String get aboutPrivacyBodyNoShop =>
      'تبقى إعداداتك وتهيئاتك واشتراكاتك على هذا الهاتف ولا يُحفظ أي سجل لحركة بياناتك. يتصل التطبيق فقط بالعناوين التي تمنحه إياها: روابط اشتراكاتك وعناوين الاختبار في الإعدادات.';

  @override
  String profilesErrUnsafe(String directive) {
    return 'يطلب هذا الملف من OpenVPN تشغيل برامج أو فتح منفذ تحكم ($directive). التطبيق لا يشغّل أي سكربت، لذلك لم يُستورد الملف.';
  }

  @override
  String get serversCoreTitle => 'النواة';

  @override
  String get serversSourceTitle => 'الكونفيغات والاشتراكات';

  @override
  String get serversSortPing => 'الترتيب: البنغ';

  @override
  String get serversSortList => 'الترتيب: ترتيب القائمة';

  @override
  String get settingsSendDevice => 'إرسال معلومات الجهاز إلى مزوّد الاشتراك';

  @override
  String get settingsSendDeviceBody =>
      'يتيح لمزوّدك تطبيق حدّ عدد الأجهزة. يُرسَل معرّف جهاز مشفّر (هاش) وطراز الهاتف وإصدار أندرويد إلى روابط اشتراكك أنت فقط.';

  @override
  String get sendDeviceOffTitle => 'إيقاف إرسال معلومات الجهاز؟';

  @override
  String get sendDeviceOffBody =>
      'قد تتوقف الاشتراكات التي تحدّ من عدد الأجهزة عن العمل أو ترفض التحديث على هذا الهاتف طالما أن هذا الخيار متوقف.';

  @override
  String get sendDeviceOffConfirm => 'إيقاف';

  @override
  String get settingsThisDevice => 'هذا الجهاز';

  @override
  String thisDeviceLine(String model, String os, String id) {
    return '$model · أندرويد $os · المعرّف $id';
  }

  @override
  String get thisDeviceCopy => 'نسخ معرّف الجهاز';

  @override
  String get thisDeviceCopied =>
      'تم نسخ معرّف الجهاز. أرسله إلى الدعم إذا احتجت إلى تحرير مكان.';

  @override
  String get deviceLimitTitle => 'تم بلوغ حدّ الأجهزة';

  @override
  String get deviceLimitBody =>
      'تم بلوغ حدّ الأجهزة لهذا الاشتراك. أزل جهازًا قديمًا من حسابك أو تواصل مع الدعم. خوادمك محفوظة.';

  @override
  String get deviceLimitContact => 'التواصل مع الدعم';

  @override
  String get aboutPrivacyDevice =>
      'حدّ الأجهزة: عند إضافة اشتراك أو تحديثه يرسل التطبيق إلى مزوّدك معرّف جهاز مشفّرًا (SHA-256 لمعرّف أندرويد مع ملح خاص بالعلامة، وليس القيمة الخام أبدًا) وطراز الهاتف وإصدار أندرويد، إضافةً إلى اسم التطبيق في User-Agent. يذهب هذا إلى عنوان رابط الاشتراك نفسه فقط، ولا يُرسل إلى أي طرف ثالث، ولا يُكتب في السجل أبدًا. يمكنك إيقافه من الإعدادات > الحساب والاشتراك؛ وقد تتوقف حينها الاشتراكات التي تحدّ من الأجهزة.';

  @override
  String get shopActBuy => 'شراء';

  @override
  String get shopActInvite => 'دعوة';

  @override
  String get shopAmount => 'المبلغ';

  @override
  String get shopBalance => 'الرصيد';

  @override
  String get shopBuyAsk => 'كيف تريد المتابعة؟';

  @override
  String get shopChangePassword => 'تغيير كلمة المرور';

  @override
  String get shopCheckoutTitle => 'إتمام الشراء';

  @override
  String get shopChooseMethod => 'اختر طريقة الدفع أولاً.';

  @override
  String get shopCoupon => 'رمز القسيمة';

  @override
  String get shopCouponApply => 'تطبيق';

  @override
  String shopCouponOk(String amount) {
    return 'تم تطبيق القسيمة: -$amount';
  }

  @override
  String get shopCryptoAddress => 'العنوان';

  @override
  String shopCryptoStep(String amount, String asset, String network) {
    return 'أرسل بالضبط $amount $asset عبر شبكة $network إلى العنوان أدناه. لا يتم اكتشاف مبلغ أو شبكة مختلفة.';
  }

  @override
  String get shopCurrentPassword => 'كلمة المرور الحالية';

  @override
  String shopDaysLeft(String days) {
    return 'متبقي $days يوم';
  }

  @override
  String get shopDeleteAccount => 'طلب حذف الحساب';

  @override
  String get shopDeleteBody =>
      'سيتم حذف حسابك وبياناتك بعد أن يراجع فريق المتجر الطلب. تبقى الاشتراكات المضافة إلى هذا التطبيق على هذا الهاتف.';

  @override
  String get shopDeleteSent => 'تم إرسال الطلب.';

  @override
  String get shopDevices => 'الأجهزة والجلسات';

  @override
  String get shopDiscount => 'الخصم';

  @override
  String get shopEmail => 'البريد الإلكتروني (اختياري)';

  @override
  String get shopEndSession => 'تسجيل خروج هذا الجهاز';

  @override
  String get shopErrAnswer => 'تعذر فهم رد المتجر.';

  @override
  String get shopErrBalance => 'رصيد محفظتك غير كافٍ.';

  @override
  String get shopErrCode => 'الرمز غير صحيح.';

  @override
  String get shopErrCodeExpired => 'انتهت صلاحية الرمز. اطلب رمزاً جديداً.';

  @override
  String get shopErrCoupon => 'هذه القسيمة غير صالحة.';

  @override
  String get shopErrCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get shopErrLimited =>
      'هذا الدخول محدود. سجّل الدخول بالبريد الإلكتروني وكلمة المرور للقيام بذلك.';

  @override
  String shopErrRate(int s) {
    return 'محاولات كثيرة. انتظر $s ثانية ثم حاول مرة أخرى.';
  }

  @override
  String get shopErrSession => 'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get shopErrValidation => 'يرجى التحقق من الحقول والمحاولة مرة أخرى.';

  @override
  String get shopFromStaff => 'الدعم';

  @override
  String get shopFromYou => 'أنت';

  @override
  String get shopGatewayCheck => 'لقد دفعت: تحقق الآن';

  @override
  String get shopGatewayOpen => 'فتح صفحة الدفع';

  @override
  String get shopGatewayStep =>
      'افتح صفحة الدفع وادفع. عند عودتك تتحدث هذه الصفحة تلقائياً.';

  @override
  String get shopGuestNote =>
      'عميل جديد: يتم إنشاء حسابك واشتراكك بعد الدفع. أخبرنا كيف نتواصل معك.';

  @override
  String get shopGuestPhone => 'رقم الهاتف';

  @override
  String get shopGuestTelegram => 'اسم مستخدم تيليجرام';

  @override
  String get shopHaveSub => 'لدي اشتراك بالفعل';

  @override
  String get shopHaveSubBody =>
      'سجّل الدخول باشتراك موجود بالفعل في هذا التطبيق.';

  @override
  String shopHello(String name) {
    return 'مرحباً، $name';
  }

  @override
  String shopLastSeen(String date) {
    return 'آخر ظهور $date';
  }

  @override
  String shopLastUpdated(String date) {
    return 'آخر تحديث: $date. تعذر الوصول إلى الخادم.';
  }

  @override
  String get shopLimitedBanner =>
      'دخول محدود (من اشتراكك). سجّل الدخول برقم هاتفك للشراء أو لتغيير الإعدادات.';

  @override
  String get shopLockPrompt => 'فتح حسابك';

  @override
  String get shopLockedBody =>
      'قسم الحساب مقفل. أكّد ببصمتك أو وجهك أو رمز الهاتف.';

  @override
  String get shopLogin => 'تسجيل الدخول';

  @override
  String get shopLoginBody => 'بالبريد الإلكتروني وكلمة المرور.';

  @override
  String get shopLoginCode => 'الرمز';

  @override
  String get shopLoginEmail => 'البريد الإلكتروني';

  @override
  String get shopLoginEmailInvalid => 'أدخل عنوان بريد إلكتروني صالحاً.';

  @override
  String get shopLoginForgot => 'هل نسيت كلمة المرور؟';

  @override
  String get shopLoginHidePassword => 'إخفاء كلمة المرور';

  @override
  String get shopLoginOr => 'أو';

  @override
  String get shopLoginPassword => 'كلمة المرور';

  @override
  String get shopLoginPasswordEmpty => 'أدخل كلمة المرور.';

  @override
  String get shopLoginPhone => 'رقم الهاتف';

  @override
  String shopLoginResend(int s) {
    return 'إعادة الإرسال بعد $s ث';
  }

  @override
  String get shopLoginSendCode => 'إرسال الرمز';

  @override
  String get shopLoginSubFail =>
      'لم يتعرف المتجر على أي اشتراك في هذا التطبيق.';

  @override
  String get shopLoginSubNone => 'لا يوجد اشتراك في هذا التطبيق بعد.';

  @override
  String get shopLoginShowPassword => 'إظهار كلمة المرور';

  @override
  String get shopLoginTelegram => 'الدخول عبر تيليجرام';

  @override
  String get shopLoginTelegramWait => 'في انتظار تيليجرام…';

  @override
  String get shopLoginTitle => 'تسجيل الدخول';

  @override
  String get shopLoginVerify => 'دخول';

  @override
  String get shopLoginWithCode => 'رمز SMS';

  @override
  String get shopLoginWithPassword => 'البريد وكلمة المرور';

  @override
  String get shopLogout => 'تسجيل الخروج';

  @override
  String get shopLogoutBody =>
      'سيتم تسجيل خروجك من حسابك. تبقى الاشتراكات المضافة إلى التطبيق فيه.';

  @override
  String get shopMethodCard => 'تحويل بين البطاقات';

  @override
  String get shopMethodCrypto => 'عملة رقمية';

  @override
  String get shopMethodGateway => 'دفع إلكتروني';

  @override
  String get shopMethodGatewayHint => 'ادفع في صفحة البنك أو بوابة الدفع.';

  @override
  String get shopMethodWallet => 'رصيد المحفظة';

  @override
  String get shopMethodWalletHint => 'ادفع من رصيدك فوراً.';

  @override
  String get shopMore => 'المزيد';

  @override
  String get shopName => 'الاسم';

  @override
  String get shopNewCustomer => 'أنا عميل جديد';

  @override
  String get shopNewCustomerBody => 'ادفع أولاً؛ وسيتم إنشاء حسابك لك.';

  @override
  String get shopNewPassword => 'كلمة مرور جديدة (8 أحرف على الأقل)';

  @override
  String get shopNewTicket => 'تذكرة جديدة';

  @override
  String get shopNoSessions => 'لا توجد أجهزة أخرى مسجلة الدخول.';

  @override
  String get shopNoSubs => 'لا يوجد اشتراك بعد. اشترِ باقة للبدء.';

  @override
  String get shopNoTickets => 'لا توجد تذاكر بعد.';

  @override
  String get shopNoTransactions => 'لا توجد معاملات بعد.';

  @override
  String get shopOpenWeb => 'فتح في الموقع';

  @override
  String get shopPay => 'ادفع';

  @override
  String get shopPlansTitle => 'الباقات';

  @override
  String get shopProfile => 'الملف الشخصي';

  @override
  String get shopPublicBody =>
      'الباقات والأسعار تأتي من الموقع. سجّل الدخول لرؤية حسابك أو اشترِ كعميل جديد.';

  @override
  String get shopPublicTitle => 'شراء اشتراك';

  @override
  String get shopRecommended => 'موصى به';

  @override
  String get shopReferral => 'دعوة الأصدقاء';

  @override
  String get shopReferralCode => 'رمزك';

  @override
  String shopReferralEarned(String amount) {
    return 'المكتسب: $amount';
  }

  @override
  String shopReferralInvited(String n) {
    return 'الأصدقاء المدعوون: $n';
  }

  @override
  String get shopReferralLink => 'رابطك';

  @override
  String get shopSaved => 'تم الحفظ';

  @override
  String get shopSessions => 'الأجهزة المسجلة';

  @override
  String get shopSubActive => 'نشط';

  @override
  String get shopSubExpired => 'منتهي';

  @override
  String get shopSubsTitle => 'اشتراكاتك';

  @override
  String get shopSuccessAdded => 'تمت إضافته إلى شاشة الخوادم.';

  @override
  String shopSuccessExpiry(String date) {
    return 'صالح حتى $date';
  }

  @override
  String get shopTicketAnswered => 'تمت الإجابة';

  @override
  String get shopTicketClosed => 'مغلقة';

  @override
  String get shopTicketMessage => 'رسالتك';

  @override
  String get shopTicketOpen => 'مفتوحة';

  @override
  String get shopTicketReply => 'اكتب رداً';

  @override
  String get shopTicketSend => 'إرسال';

  @override
  String get shopTicketSubject => 'الموضوع';

  @override
  String get shopTickets => 'تذاكر الدعم';

  @override
  String get shopTopUp => 'شحن المحفظة';

  @override
  String get shopTopUpAmount => 'المبلغ المراد إضافته';

  @override
  String get shopTopUpDone => 'تم شحن المحفظة!';

  @override
  String get shopTotal => 'الإجمالي';

  @override
  String get shopTransactions => 'المعاملات';

  @override
  String get shopTxPurchase => 'شراء';

  @override
  String get shopTxRefund => 'استرداد';

  @override
  String get shopTxReward => 'مكافأة';

  @override
  String get shopTxTopup => 'شحن';

  @override
  String get shopUnlock => 'فتح القفل';

  @override
  String get shopUpgrade => 'ترقية';

  @override
  String shopUsage(String used, String total) {
    return 'تم استخدام $used من $total';
  }

  @override
  String get shopWallet => 'المحفظة';

  @override
  String get shopWebBlocked => 'هذا العنوان غير مسموح هنا ولذلك لم يُفتح.';

  @override
  String get shopSecureScreens => 'منع لقطات الشاشة في المتجر';

  @override
  String get shopSecureScreensBody =>
      'لا لقطات شاشة في شاشتي الدخول والدفع بالمتجر.';

  @override
  String get shopLockAccount => 'قفل حساب المتجر';

  @override
  String get shopLockAccountBody =>
      'يطلب بصمتك أو وجهك أو رمز الهاتف قبل عرض حساب المتجر.';
}
