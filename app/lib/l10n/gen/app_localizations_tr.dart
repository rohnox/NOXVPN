// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navServers => 'Sunucular';

  @override
  String get navStats => 'İstatistik';

  @override
  String get navRouting => 'Yönlendirme';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get homeBuy => 'Abonelik satın al';

  @override
  String get homeAddConfig => 'Yapılandırma ekle';

  @override
  String get homeConnectLabel => 'Bağlan';

  @override
  String get homeConnecting => 'Bağlanıyor…';

  @override
  String get homeVerifying => 'Bağlantı kontrol ediliyor…';

  @override
  String get homeDisconnecting => 'Bağlantı kesiliyor…';

  @override
  String get homeFailed => 'Bağlantı başarısız';

  @override
  String get homeDetails => 'Bağlantı ayrıntıları';

  @override
  String get homeDisconnectLabel => 'Bağlantıyı kes';

  @override
  String get errNoProfile => 'Önce bir yapılandırma ekle.';

  @override
  String get errPermission => 'VPN izni verilmedi.';

  @override
  String get errStart => 'Bağlantı başlatılamadı.';

  @override
  String get errNoResponse =>
      'Sunucu yanıt vermiyor. Yapılandırmayı kontrol et veya başka bir sunucu dene.';

  @override
  String get addTitle => 'Yapılandırma ekle';

  @override
  String get addFromClipboard => 'Panodan';

  @override
  String get addSave => 'Kaydet';

  @override
  String get addSaved => 'Yapılandırma kaydedildi';

  @override
  String get addErrUuid => 'Linkteki kullanıcı kimliği (UUID) geçersiz.';

  @override
  String get addErrHost => 'Linkteki sunucu adresi geçersiz.';

  @override
  String get addErrPort => 'Linkteki port geçersiz.';

  @override
  String addErrTransport(String transport) {
    return '\"$transport\" aktarım türü bu çekirdekte desteklenmiyor.';
  }

  @override
  String addErrSecurity(String security) {
    return '\"$security\" güvenlik türü desteklenmiyor.';
  }

  @override
  String get addErrReality => 'Bu REALITY linkinde açık anahtar (pbk) yok.';

  @override
  String addErrEncryption(String kind) {
    return 'Bu VLESS şifreleme türü ($kind) desteklenmiyor.';
  }

  @override
  String get addServer => 'Sunucu';

  @override
  String get addTabLink => 'Link';

  @override
  String get addTabQr => 'QR';

  @override
  String get addTabFile => 'Dosya';

  @override
  String get addLinkHint =>
      'Abonelik linki veya yapılandırma linkleri (her satıra bir tane)';

  @override
  String get addScanCamera => 'Kamerayla tara';

  @override
  String get addQrFromImage => 'Resimden QR';

  @override
  String get addPickFile => 'Dosya seç';

  @override
  String addFound(int count) {
    return '$count yapılandırma bulundu';
  }

  @override
  String get addIsSubscription => 'Abonelik linki';

  @override
  String get addAdding => 'Ekleniyor…';

  @override
  String get addNothing => 'Kullanılabilir bir şey bulunamadı.';

  @override
  String get addErrUnknownScheme => 'Bu link türü tanınmıyor.';

  @override
  String addErrLater(String scheme) {
    return '$scheme desteği sonraki bir sürümde gelecek.';
  }

  @override
  String addErrMethod(String method) {
    return '\"$method\" Shadowsocks yöntemi desteklenmiyor.';
  }

  @override
  String addErrPlugin(String plugin) {
    return '\"$plugin\" Shadowsocks eklentisi desteklenmiyor.';
  }

  @override
  String get addErrBadLink => 'Link bozuk.';

  @override
  String get addNoCamera => 'Kamera açılamadı.';

  @override
  String get fetchBadUrl => 'Bu geçerli bir abonelik linki değil.';

  @override
  String fetchHttp(String code) {
    return 'Panel $code hatasıyla yanıt verdi.';
  }

  @override
  String get fetchNetwork => 'Panele ulaşılamadı.';

  @override
  String get fetchTimeout => 'Panel zamanında yanıt vermedi.';

  @override
  String get fetchEmpty => 'Abonelik boş.';

  @override
  String get importTitle => 'Bu eklensin mi?';

  @override
  String get importFromOtherApp => 'Başka bir uygulamadan açıldı.';

  @override
  String get importWarn =>
      'Yalnızca güvendiğin kaynaklardan link ekle: bir yapılandırma, trafiğinin nereye gideceğine karar verir.';

  @override
  String get importAdd => 'Ekle';

  @override
  String get importCancel => 'İptal';

  @override
  String get serversAuto => 'Otomatik (en hızlı)';

  @override
  String get serversAutoHint =>
      'Çalışan en hızlı sunucuyu seçer ve yalnızca başka biri açıkça daha hızlıysa değiştirir.';

  @override
  String get serversManualGroup => 'Yapılandırmalarım';

  @override
  String get serversTestAll => 'Tümünü test et';

  @override
  String get serversTesting => 'Test ediliyor…';

  @override
  String get serversEmpty =>
      'Henüz sunucu yok. Bir abonelik veya yapılandırma ekle.';

  @override
  String get serversNoAnswer => 'Yanıt yok';

  @override
  String get serversNotTested => 'Test edilmedi';

  @override
  String serversMs(String ms) {
    return '$ms ms';
  }

  @override
  String get serversTcpLabel => 'TCP ping';

  @override
  String get serversDelayLabel => 'Gerçek gecikme';

  @override
  String get serversNeedDisconnect =>
      'Bu grubu test etmek için önce bağlantıyı kes.';

  @override
  String serversSkipped(int count) {
    return '$count yapılandırma, uygulamanın daha yeni bir sürümünü gerektiriyor.';
  }

  @override
  String get serverDetailsTitle => 'Sunucu ayrıntıları';

  @override
  String get serverUse => 'Bu sunucuyu kullan';

  @override
  String get serverInUse => 'Kullanımda';

  @override
  String get serverFavorite => 'Favori';

  @override
  String get serverDelete => 'Sil';

  @override
  String get serverTestNow => 'Bu sunucuyu test et';

  @override
  String get speedTest => 'Hız testi';

  @override
  String get speedRunning => 'Ölçülüyor…';

  @override
  String get speedNeedConnect => 'Hızı ölçmek için önce bağlan.';

  @override
  String get speedDownload => 'İndirme';

  @override
  String get speedUpload => 'Yükleme';

  @override
  String speedMbps(String value) {
    return '$value Mbit/s';
  }

  @override
  String get speedFailed => 'Ölçüm başarısız oldu.';

  @override
  String get subsTitle => 'Abonelikler';

  @override
  String subsUsedOf(String used, String total) {
    return '$used / $total';
  }

  @override
  String get subsUnlimited => 'Sınırsız';

  @override
  String subsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün kaldı',
      one: '1 gün kaldı',
      zero: 'Bugün bitiyor',
    );
    return '$_temp0';
  }

  @override
  String get subsExpired => 'Süresi doldu';

  @override
  String get subsNoExpiry => 'Bitiş tarihi yok';

  @override
  String subsExpires(String date) {
    return 'Bitiş: $date';
  }

  @override
  String subsUpdated(String when) {
    return 'Güncellendi: $when';
  }

  @override
  String get subsUpdateNow => 'Şimdi güncelle';

  @override
  String get subsUpdateFailed =>
      'Son güncelleme başarısız oldu. Önceki sunucu listesi korunuyor.';

  @override
  String get subsHistory => 'Güncelleme geçmişi';

  @override
  String subsHistoryOk(int count) {
    return '$count sunucu';
  }

  @override
  String get subsDelete => 'Aboneliği sil';

  @override
  String get subsSupport => 'Destek';

  @override
  String subsServers(int count) {
    return '$count sunucu';
  }

  @override
  String get subsRunningOut =>
      'Neredeyse bitti: 3 günden az veya verinin %10\'undan azı kaldı.';

  @override
  String get subsAdd => 'Abonelik veya yapılandırma ekle';

  @override
  String get subsAnnounce => 'Duyuru';

  @override
  String get subsAutoUpdate => 'Otomatik güncelleme';

  @override
  String subsIntervalPanel(int hours) {
    return 'Panelin belirttiği gibi ($hours saatte bir)';
  }

  @override
  String subsInterval(int hours) {
    return '$hours saatte bir';
  }

  @override
  String subsNextUpdate(String when) {
    return 'Sonraki güncelleme: $when';
  }

  @override
  String get subsAutoOff => 'Kapalı. Yalnızca güncelle düğmesiyle güncellenir.';

  @override
  String get serversAllGroup => 'Tümü';

  @override
  String get serversUpdate => 'Güncelle';

  @override
  String get serversUpdating => 'Güncelleniyor…';

  @override
  String serversUpdated(int count) {
    return 'Güncellendi · $count sunucu';
  }

  @override
  String serversAutoNow(String name) {
    return 'Şu an: $name';
  }

  @override
  String serversAutoBest(String name) {
    return 'Son testte en hızlı: $name';
  }

  @override
  String homeAutoServer(String name) {
    return 'Otomatik · $name';
  }

  @override
  String get detailsState => 'Durum';

  @override
  String get detailsServer => 'Sunucu';

  @override
  String get detailsProtocol => 'Protokol';

  @override
  String get detailsDuration => 'Bağlantı süresi';

  @override
  String get detailsDownload => 'İndirilen';

  @override
  String get detailsUpload => 'Yüklenen';

  @override
  String get detailsIpBefore => 'Bağlanmadan önceki genel IP';

  @override
  String get detailsIpAfter => 'Şu anki genel IP';

  @override
  String get detailsCountry => 'Ülke';

  @override
  String get detailsUnknown => 'Bilinmiyor';

  @override
  String detailsSource(String source) {
    return 'Kaynak: $source';
  }

  @override
  String get detailsTrafficSource =>
      'Trafik sayaçları sing-box çekirdeğinden gelir.';

  @override
  String get welcomeTitle => 'Nasıl başlamak istersin?';

  @override
  String get welcomeBuyTitle => 'Abonelik satın al';

  @override
  String get welcomeBuyBody =>
      'Bir paket seç ve öde; abonelik uygulamaya eklenir ve onu burada yenilersin.';

  @override
  String get welcomeBuyTagUsdt => 'USDT: anında';

  @override
  String get welcomeBuyTagCard => 'Kart: onaydan sonra';

  @override
  String get welcomeOwnTitle => 'Kendi yapılandırmam var';

  @override
  String get welcomeOwnBody =>
      'Her yerden: abonelik linki, VLESS / VMess / Trojan / Hysteria yapılandırması, WireGuard veya bir OpenVPN dosyası.';

  @override
  String get welcomeOpenVpn =>
      'OpenVPN veya WireGuard dosyan mı var? İçe aktar';

  @override
  String get welcomeFooter =>
      'Kayıt yok. Satın almadan da uygulama eksiksiz bir istemcidir.';

  @override
  String get welcomeSkip => 'Atla';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get settingsConnection => 'Bağlantı';

  @override
  String get settingsDns => 'DNS';

  @override
  String get settingsSecurity => 'Güvenlik ve gizlilik';

  @override
  String get settingsKillSwitch => 'Kill switch';

  @override
  String get settingsBackup => 'Yedekleme ve geri yükleme';

  @override
  String get settingsAdvanced => 'Gelişmiş';

  @override
  String get appearanceDigits => 'Rakamlar';

  @override
  String get appearanceDigitsLocal => 'Yerel rakamlar';

  @override
  String get appearanceDigitsLatin => 'Latin rakamları (123)';

  @override
  String get appearanceCalendar => 'Takvim';

  @override
  String get appearanceCalendarJalali => 'Hicri Şemsi (Celali)';

  @override
  String get appearanceCalendarGregorian => 'Miladi';

  @override
  String appearancePreview(String date) {
    return 'Bugün: $date';
  }

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeSoftPurple => 'Yumuşak Mor';

  @override
  String get themeIceBlue => 'Buz Mavisi';

  @override
  String get themeAurora => 'Aurora';

  @override
  String get themeMinimalBlue => 'Minimal Mavi';

  @override
  String get themeMinimalYellow => 'Minimal Sarı';

  @override
  String get themeMinimalPink => 'Minimal Pembe';

  @override
  String get themeOled => 'Saf Siyah';

  @override
  String get themeOledHint =>
      'Tamamen siyah arka plan · OLED ekranlarda daha az pil tüketimi';

  @override
  String get themeSelected => 'Seçili';

  @override
  String get languageTitle => 'Dil';

  @override
  String get languageSystem => 'Sistem varsayılanı';

  @override
  String get languageNeedsTranslation => 'Çeviri bekleniyor';

  @override
  String get languageSearch => 'Dil ara';

  @override
  String get aboutTitle => 'Hakkında';

  @override
  String aboutVersion(String version, String build) {
    return 'Sürüm $version ($build)';
  }

  @override
  String get aboutSupportEmail => 'Destek e-postası';

  @override
  String get aboutSupportTelegram => 'Telegram\'da destek';

  @override
  String get aboutWebsite => 'Web sitesi';

  @override
  String get aboutPrivacyTitle => 'Gizlilik';

  @override
  String get aboutPrivacyBody =>
      'Ayarlarınız, yapılandırmalarınız ve abonelikleriniz bu telefonda kalır ve trafiğinize ait hiçbir kayıt tutulmaz. Uygulama yalnızca mağazayı kullandığınızda mağaza sunucusuyla konuşur. Giriş yapmak veya satın almak için yazdıklarınızı (telefon numarası veya kullanıcı adı, yeni sipariş için bir iletişim bilgisi), siparişlerinizi ve seçtiğiniz makbuz fotoğrafını, rastgele bir kurulum kimliğini ve karma haline getirilmiş bir cihaz kimliğini, “Zaten aboneliğim var” seçeneğini kullanırsanız da o aboneliğin belirtecini gönderir. Kişilerinizi asla okumaz ve trafiğinizi asla göndermez. Mağaza ekranları oturumunuzu, çıkış yapana kadar telefonun güvenli depolamasında tutar.';

  @override
  String get aboutReportProblem => 'Sorun bildir';

  @override
  String get aboutReportCopied =>
      'Rapor kopyalandı. Desteğe gönder. Hiçbir link veya kişisel veri içermez.';

  @override
  String get aboutLicense => 'Lisans: GPL-3.0';

  @override
  String get aboutLicenses => 'Açık kaynak lisansları';

  @override
  String get storeTitle => 'Abonelik satın al';

  @override
  String storeRenewTitle(String name) {
    return 'Yenile: $name';
  }

  @override
  String get storeRenewHint =>
      'Bir paket seç; verisi ve günleri bu aboneliğe eklenir.';

  @override
  String get storeNotSetUp => 'Mağaza henüz kurulmadı.';

  @override
  String get storeClosed =>
      'Mağaza şu an kapalı. Lütfen daha sonra tekrar bak.';

  @override
  String get storeNoPlans => 'Şu an satışta paket yok.';

  @override
  String get storeRetry => 'Tekrar dene';

  @override
  String get storeBuy => 'Satın al';

  @override
  String get storeRenew => 'Yenile';

  @override
  String storeGb(String gb) {
    return '$gb GB';
  }

  @override
  String get storeUnlimitedData => 'Sınırsız veri';

  @override
  String storeDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n gün',
      one: '$n gün',
    );
    return '$_temp0';
  }

  @override
  String get storeNoTimeLimit => 'Süre sınırı yok';

  @override
  String storeUsers(String n) {
    return '$n cihaz';
  }

  @override
  String storeToman(String amount) {
    return '$amount Toman';
  }

  @override
  String storeUsdt(String amount) {
    return '$amount USDT';
  }

  @override
  String get storePayWith => 'Nasıl ödemek istersin?';

  @override
  String get storeMethodCard => 'Karttan karta';

  @override
  String get storeMethodCardHint =>
      'Dekontun fotoğrafını gönder; kısa bir kontrolden sonra aktif olur.';

  @override
  String get storeMethodUsdt => 'Tether (USDT · TRC20)';

  @override
  String get storeMethodUsdtHint =>
      'Ödeme ulaşır ulaşmaz otomatik olarak etkinleşir.';

  @override
  String get storeMyOrders => 'Siparişlerim';

  @override
  String get storeNoOrders => 'Henüz sipariş yok.';

  @override
  String storeOrderTitle(String id) {
    return 'Sipariş $id';
  }

  @override
  String get storeOrderLabel => 'Takip kodu';

  @override
  String get storeCardStep =>
      'Tam olarak bu tutarı aşağıdaki karta aktar, ardından dekontun fotoğrafını gönder.';

  @override
  String get storeAmount => 'Tutar';

  @override
  String get storeCardNumber => 'Kart numarası';

  @override
  String storeCardHolder(String name) {
    return 'Kart sahibi: $name';
  }

  @override
  String storeCardBank(String bank) {
    return 'Banka: $bank';
  }

  @override
  String get storeCopy => 'Kopyala';

  @override
  String get storeCopied => 'Kopyalandı';

  @override
  String get storeSendReceipt => 'Dekont fotoğrafını seç';

  @override
  String get storeSending => 'Gönderiliyor…';

  @override
  String get storeCancel => 'Siparişi iptal et';

  @override
  String get storeUsdtStep =>
      'Tam olarak bu miktarda USDT\'yi TRON (TRC20) ağı üzerinden aşağıdaki adrese gönder. Farklı bir miktar veya ağ algılanmaz.';

  @override
  String get storeWallet => 'Cüzdan adresi (TRC20)';

  @override
  String storeTimeLeft(String time) {
    return 'Kalan süre: $time';
  }

  @override
  String get storeWaitingPayment => 'Ödemen bekleniyor…';

  @override
  String get storeReview =>
      'Dekont alındı. Kontrol ediliyor; bu sayfa kendiliğinden güncellenir.';

  @override
  String get storePaid => 'Ödeme onaylandı. Aboneliğin oluşturuluyor…';

  @override
  String get storeFailed =>
      'Ödeme onaylandı ama abonelik oluşturulamadı. Destek bilgilendirildi ve sorunu çözecek; bu sayfa kendiliğinden güncellenir.';

  @override
  String get storeDone => 'Aboneliğin aktif!';

  @override
  String get storeDoneBody =>
      'Uygulamaya eklendi ve seçildi. Aşağıdaki linki güvenli bir yerde sakla: bu senin aboneliğin.';

  @override
  String get storeRenewDone => 'Yenilendi!';

  @override
  String get storeRenewDoneBody =>
      'Veri ve günler aboneliğine eklendi; linki değişmedi.';

  @override
  String get storeNotAddedYet =>
      'Henüz uygulamaya eklenemedi; otomatik olarak tekrar denenecek.';

  @override
  String get storeYourLink => 'Abonelik linkin';

  @override
  String get storeGoHome => 'Ana sayfaya git';

  @override
  String storeRejected(String reason) {
    return 'Ödeme kabul edilmedi: $reason';
  }

  @override
  String get storeReasonReceipt => 'dekont geçerli değil.';

  @override
  String get storeReasonAmount => 'tutar yanlıştı.';

  @override
  String get storeReasonOther => 'lütfen destekle iletişime geç.';

  @override
  String get storeExpired => 'Bu siparişin süresi doldu.';

  @override
  String get storeCanceled => 'Bu sipariş iptal edildi.';

  @override
  String get storeNewOrder => 'Yeni sipariş';

  @override
  String get storeSupport => 'Destek';

  @override
  String get storeStPending => 'Ödeme bekleniyor';

  @override
  String get storeStReview => 'Kontrol ediliyor';

  @override
  String get storeStPaid => 'Ödendi';

  @override
  String get storeStDone => 'Tamamlandı';

  @override
  String get storeStFailed => 'Düzeltiliyor';

  @override
  String get storeStRejected => 'Kabul edilmedi';

  @override
  String get storeStCanceled => 'İptal edildi';

  @override
  String get storeStExpired => 'Süresi doldu';

  @override
  String get storeErrNetwork =>
      'Mağazaya ulaşılamadı. İnternetini kontrol et ve tekrar dene.';

  @override
  String get storeErrSignature =>
      'Mağazanın yanıtı doğrulanamadı, bu yüzden yok sayıldı.';

  @override
  String get storeErrTooMany =>
      'Çok fazla açık siparişin var. Önce birini tamamla veya iptal et.';

  @override
  String get storeErrUnavailable =>
      'Bu paket veya ödeme yöntemi artık mevcut değil.';

  @override
  String get storeErrReceipt =>
      '5 MB\'tan küçük bir JPG veya PNG fotoğraf seç.';

  @override
  String get storeErrOrderClosed => 'Bu sipariş artık açık değil.';

  @override
  String get storeErrBlocked =>
      'Bu cihazdan satın alma yapılamıyor. Lütfen destekle iletişime geç.';

  @override
  String storeErrGeneric(String code) {
    return 'Bir şeyler ters gitti ($code).';
  }

  @override
  String get errBlocked =>
      'Sunucu yanıt vermeyi bıraktı. Hiçbir şey sızmasın diye kill switch interneti engelliyor; bağlantıyı kesmek için dokun.';

  @override
  String get commonCancel => 'İptal';

  @override
  String get netReconnectNeeded =>
      'Ayarlar değişti. Uygulamak için yeniden bağlan.';

  @override
  String get netReconnect => 'Yeniden bağlan';

  @override
  String get routingMode => 'Mod';

  @override
  String get routingGlobal => 'Global';

  @override
  String get routingGlobalBody =>
      'Her şey VPN üzerinden gider (yerel ağın hariç).';

  @override
  String get routingSmart => 'Akıllı (İran doğrudan)';

  @override
  String get routingSmartBody =>
      'İran siteleri ve IP\'leri doğrudan, geri kalan her şey VPN üzerinden gider.';

  @override
  String get routingDirect => 'Doğrudan';

  @override
  String get routingDirectBody =>
      'Her şey doğrudan gider; yalnızca \"VPN\" kuralların VPN\'i kullanır.';

  @override
  String get routingProfile => 'Profil';

  @override
  String get routingDefaultProfile => 'Varsayılan';

  @override
  String get routingNewProfile => 'Yeni profil';

  @override
  String get routingProfileName => 'Profil adı';

  @override
  String get routingRename => 'Yeniden adlandır';

  @override
  String get routingDeleteProfile => 'Profili sil';

  @override
  String get routingBlockAds => 'Reklamları engelle';

  @override
  String get routingBlockAdsBody =>
      'Bilinen reklam ve izleyici alan adları engellenir.';

  @override
  String get routingRules => 'Kurallar (üstteki = ilk)';

  @override
  String get routingNoRules =>
      'Henüz kural yok. Kurallar moddan önce çalışır; eşleşen ilk kural karar verir.';

  @override
  String get routingWhy => 'Neden? (bir adresi kontrol et)';

  @override
  String get ruleAdd => 'Kural ekle';

  @override
  String get ruleEdit => 'Kuralı düzenle';

  @override
  String get ruleType => 'Tür';

  @override
  String get ruleActionLabel => 'Gönderim yolu';

  @override
  String get ruleSave => 'Kaydet';

  @override
  String get ruleDelete => 'Kuralı sil';

  @override
  String get ruleValueInvalid => 'Bu değer seçilen tür için geçerli değil.';

  @override
  String get ruleProxy => 'VPN';

  @override
  String get ruleDirect => 'Doğrudan';

  @override
  String get ruleBlock => 'Engelle';

  @override
  String get ruleTypeDomain => 'Tam alan adı';

  @override
  String get ruleTypeSuffix => 'Alan adı + alt alan adları';

  @override
  String get ruleTypeKeyword => 'Alan adı anahtar kelimesi';

  @override
  String get ruleTypeCidr => 'IP / aralık';

  @override
  String get ruleTypeIran => 'İran siteleri ve IP\'leri (liste)';

  @override
  String get ruleTypeAds => 'Reklamlar (liste)';

  @override
  String get whyHint => 'ör. digikala.com veya 8.8.8.8';

  @override
  String get whyCheck => 'Kontrol et';

  @override
  String get whyLan => 'Yerel ağ: her zaman doğrudan.';

  @override
  String get whyIpv6Off =>
      'IPv6 kapalı, bu yüzden engellenir (asla VPN\'in dışından gitmez).';

  @override
  String whyRule(int n, String rule) {
    return 'Kural $n: $rule';
  }

  @override
  String whyAds(String entry) {
    return 'Reklam listesinde ($entry).';
  }

  @override
  String whyIranSite(String entry) {
    return 'İran sitesi ($entry): akıllı mod doğrudan gönderir.';
  }

  @override
  String whyIranIp(String entry) {
    return 'İran IP\'si ($entry): akıllı mod doğrudan gönderir.';
  }

  @override
  String get whyGlobal =>
      'Hiçbir kural eşleşmedi: global mod her şeyi VPN üzerinden gönderir.';

  @override
  String get whySmartRest =>
      'İran\'a ait değil ve hiçbir kural eşleşmedi: VPN üzerinden.';

  @override
  String get whyDirectMode =>
      'Hiçbir kural eşleşmedi: doğrudan mod doğrudan gönderir.';

  @override
  String get appsTitle => 'Uygulamalar (bölünmüş tünel)';

  @override
  String get appsModeOff => 'Tüm uygulamalar VPN kullanır';

  @override
  String appsIncludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yalnızca $count uygulama VPN kullanıyor',
      one: 'Yalnızca 1 uygulama VPN kullanıyor',
    );
    return '$_temp0';
  }

  @override
  String appsExcludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uygulama VPN\'i atlıyor',
      one: '1 uygulama VPN\'i atlıyor',
    );
    return '$_temp0';
  }

  @override
  String get appsOff => 'Kapalı';

  @override
  String get appsInclude => 'Yalnızca bunlar';

  @override
  String get appsExclude => 'Bunlar hariç hepsi';

  @override
  String get appsOffBody =>
      'Her uygulama VPN\'i (ve yönlendirme kurallarını) kullanır.';

  @override
  String get appsIncludeBody =>
      'Yalnızca işaretlediğin uygulamalar VPN kullanır; diğerleri doğrudan gider.';

  @override
  String get appsExcludeBody =>
      'İşaretlediğin uygulamalar asla VPN kullanmaz (ör. banka uygulamaları); diğerleri kullanır.';

  @override
  String get appsIranPreset => 'İran uygulamalarını ekle';

  @override
  String appsIranAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uygulama eklendi',
      one: '1 uygulama eklendi',
      zero: 'İran uygulaması bulunamadı',
    );
    return '$_temp0';
  }

  @override
  String get appsIranNote =>
      'Hazır, düzenlenebilir bir liste (bilinen İran uygulamaları ve \"ir.\" ile başlayan paketler). Kontrol et ve VPN üzerinden kullanmak istediklerinin işaretini kaldır. Bazı banka uygulamaları, kendi trafikleri doğrudan gitse bile herhangi bir VPN\'i algılar.';

  @override
  String get appsSearch => 'Uygulama ara';

  @override
  String get appsShowSystem => 'Sistem uygulamalarını göster';

  @override
  String get appsLoadFailed => 'Uygulama listesi okunamadı.';

  @override
  String get dnsRemote => 'DNS sunucusu';

  @override
  String get dnsRemoteBody =>
      'VPN üzerinden giden her adı yanıtlar. Sorgunun kendisi de VPN üzerinden gider.';

  @override
  String get dnsCustom => 'Özel';

  @override
  String get dnsCustomAddress => 'Özel adres';

  @override
  String get dnsInvalid => 'https://…, tls://… veya bir IP adresi kullan.';

  @override
  String get dnsDirect => 'Doğrudan siteler için DNS';

  @override
  String get dnsDirectBody =>
      'Akıllı modda İran siteleri ve \"Doğrudan\" kuralların için kullanılır. Boş = telefonun kendi DNS\'i.';

  @override
  String get dnsDirectAddress => 'Adres (isteğe bağlı)';

  @override
  String get dnsDirectHint => 'boş = telefonun DNS\'i';

  @override
  String get dnsFakeIp => 'FakeIP';

  @override
  String get dnsFakeIpBody =>
      'Geçici bir adresle anında yanıt verir ve adı sunucu tarafında çözer. Daha hızlıdır ama bazı uygulamalar bunu sevmez.';

  @override
  String get dnsCacheNote =>
      'DNS önbelleği her bağlantıda boşaltılır; temizlemek için yeniden bağlan.';

  @override
  String get connTitle => 'Bağlantı ve kill switch';

  @override
  String get killSwitchOn => 'Kill switch açık';

  @override
  String get killSwitchOff => 'Kill switch kapalı';

  @override
  String get killSwitchBody =>
      'Sunucu yanıt vermeyi bırakırsa tünel açık kalır ve telefonun korumasız internete çıkmasına izin vermek yerine trafiği engeller.';

  @override
  String get alwaysOnTitle => 'Her zaman açık VPN (Android)';

  @override
  String get alwaysOnBody =>
      'Tam koruma için Android\'in VPN ayarlarını aç, bu uygulamanın yanındaki dişli simgesine dokun ve \"Her zaman açık VPN\" ile \"VPN olmadan bağlantıları engelle\" seçeneklerini aç. Böylece Android yeniden başlatmadan sonra son bağlantıyı başlatır ve VPN kapalıyken her şeyi engeller. Bunları yalnızca Android açabilir.';

  @override
  String get alwaysOnFailed =>
      'Bu telefon VPN ayarlarını açmadı. Ayarlar > Ağ > VPN altında bulabilirsin.';

  @override
  String get connIpv6 => 'IPv6';

  @override
  String get connIpv6Allow => 'İzin ver';

  @override
  String get connIpv6Prefer => 'Tercih et';

  @override
  String get connIpv6Off => 'Kapalı';

  @override
  String get connIpv6Body =>
      '\"Kapalı\", tünel içinde IPv6\'yı engeller; asla VPN\'in dışından gitmez.';

  @override
  String get connStack => 'TUN yığını';

  @override
  String get connStackBody =>
      'mixed çoğu telefon için en iyi seçimdir; başka birini yalnızca bazı uygulamalar sorun çıkarırsa dene.';

  @override
  String connMtu(String value) {
    return 'MTU: $value';
  }

  @override
  String get connSniff => 'Site adlarını algıla';

  @override
  String get connSniffBody =>
      'Ad kurallarının her zaman çalışması için site adını bağlantıdan okur.';

  @override
  String get connLan => 'Yerel ağ doğrudan';

  @override
  String get connLanBody =>
      'Modem sayfası, yazıcılar ve diğer yerel cihazlar asla VPN\'den geçmez.';

  @override
  String get connReset => 'Varsayılanlara sıfırla';

  @override
  String get leakTitle => 'Sızıntı testi';

  @override
  String get leakIntroOn =>
      'Web sitelerinin şu an ne gördüğünü kontrol eder: genel IP\'n, senin için hangi DNS sunucularının yanıt verdiği ve IPv6\'nın VPN\'in dışından gidip gitmediği.';

  @override
  String get leakIntroOff =>
      'Bağlı değilsin: test, VPN olmadan normal internetini gösterecek.';

  @override
  String get leakRun => 'Testi başlat';

  @override
  String get leakRunning => 'Test ediliyor…';

  @override
  String get leakIp => 'Genel IP';

  @override
  String get leakDns => 'DNS sızıntısı';

  @override
  String get leakIpv6 => 'IPv6 sızıntısı';

  @override
  String get leakOk => 'Sızıntı yok';

  @override
  String get leakFound => 'Sızıntı var';

  @override
  String get leakNoIpv6 => 'IPv6 yok';

  @override
  String get leakUnknown => 'Bilinmiyor (test hizmeti yanıt vermedi)';

  @override
  String get leakSources =>
      'Kaynaklar: 1.1.1.1/cdn-cgi/trace (IP), bash.ws (DNS), IPv6 üzerinden Cloudflare. Bağlıyken İran\'da bir DNS sunucusu veya IPv6 görülmesi sızıntı sayılır.';

  @override
  String homeFallback(String from, String to) {
    return '$from yanıt vermedi; şimdi $to kullanılıyor.';
  }

  @override
  String get antiTitle => 'Sansür aşma';

  @override
  String get antiAuto => 'Otomatik (önerilen)';

  @override
  String get antiAutoBody =>
      'Başka sunucuya geçiş açık; diğer her şey yapılandırmadaki gibi.';

  @override
  String get antiShowOptions => 'Tüm seçenekleri göster';

  @override
  String get antiFragment => 'TLS fragment';

  @override
  String get antiFragmentBody =>
      'İlk TLS mesajını küçük parçalara böler; bu, bazı SNI filtrelerini aşmaya yardım eder. Biraz daha yavaş olabilir.';

  @override
  String get antiFingerprint => 'TLS parmak izi (uTLS)';

  @override
  String get antiFingerprintLink => 'Yapılandırmadan';

  @override
  String get antiMux => 'Çoklama (Mux)';

  @override
  String get antiMuxBody =>
      'Birden çok bağlantı tek bağlantıda. Yalnızca sing-box sunucuları için: 3x-ui (Xray) sunucuları bunu desteklemez ve bağlanmaz.';

  @override
  String get cleanIpTitle => 'Temiz IP bul';

  @override
  String get cleanIpBody =>
      'Cloudflare arkasındaki yapılandırmalar için: bu yapılandırmanın adıyla en fazla 200 rastgele Cloudflare adresini test eder (TLS + küçük bir istek) ve en hızlılarını listeler. Yalnızca sen başlattığında, VPN kapalıyken çalışır; sonuçlar bu telefonda kalır.';

  @override
  String get cleanIpDisconnectFirst =>
      'Önce bağlantıyı kes: VPN üzerinden tarama yanlış yolu ölçer.';

  @override
  String get cleanIpStart => 'Taramayı başlat';

  @override
  String get cleanIpStop => 'Durdur';

  @override
  String cleanIpProgress(String done, String total, String found) {
    return '$done / $total test edildi · $found çalışıyor';
  }

  @override
  String get cleanIpNone =>
      'Çalışan adres bulunamadı. Daha sonra veya başka bir ağda tekrar dene.';

  @override
  String cleanIpMs(String ms) {
    return '$ms ms';
  }

  @override
  String get cleanIpUse => 'Kullan';

  @override
  String cleanIpAdded(String ip) {
    return '$ip ile yeni sunucu olarak eklendi.';
  }

  @override
  String get statsRefresh => 'Yenile';

  @override
  String get statsNow => 'Bu bağlantı';

  @override
  String get statsFailed => 'İstatistikler okunamadı.';

  @override
  String get statsToday => 'Bugün';

  @override
  String get stats7 => '7 gün';

  @override
  String get stats30 => '30 gün';

  @override
  String get statsDaily => 'Son 14 gün';

  @override
  String get statsDailyNote =>
      'Çekirdek tarafından sayılır (tünelden geçen tüm trafik). Uygulama kapalıyken oluşan trafik, uygulama tekrar açıldığında eklenir.';

  @override
  String get statsServers => 'Sunucuya göre (30 gün)';

  @override
  String get statsEmpty =>
      'Henüz bir şey sayılmadı. Bağlan ve interneti kullan.';

  @override
  String get statsAutoServer => 'Otomatik';

  @override
  String get statsDeletedServer => 'Silinmiş sunucu';

  @override
  String get statsSessions => 'Bağlantılar';

  @override
  String statsDuration(String minutes) {
    return '$minutes dk';
  }

  @override
  String get statsRunning => 'şu an bağlı';

  @override
  String get statsReset => 'İstatistikleri sıfırla';

  @override
  String get statsResetConfirm =>
      'Tüm trafik istatistikleri silinsin mi? Bu geri alınamaz.';

  @override
  String statsDown(String size) {
    return 'İndirme $size';
  }

  @override
  String statsUp(String size) {
    return 'Yükleme $size';
  }

  @override
  String get backupBody =>
      'Sunucularını, abonelik linklerini ve ayarlarını tek bir dosyaya kaydeder; dosya seçtiğin bir parolayla şifrelenir. Parola olmadan kimse (sen bile) açamaz. Geri yükleme, burada zaten olanlara ekleme yapar.';

  @override
  String get backupCreate => 'Şifreli yedek oluştur';

  @override
  String get backupPassword => 'Parola';

  @override
  String get backupPassword2 => 'Parola (tekrar)';

  @override
  String get backupPassNote => 'En az 8 karakter. Bir yere yaz: kurtarılamaz.';

  @override
  String get backupPassShort => 'Parola en az 8 karakter olmalı.';

  @override
  String get backupPassMismatch => 'İki parola aynı değil.';

  @override
  String get backupSaved => 'Yedek kaydedildi.';

  @override
  String get backupCancelled => 'Kaydedilmedi.';

  @override
  String get backupRestore => 'Geri yükle';

  @override
  String get backupChooseFile => 'Yedek dosyası seç';

  @override
  String backupRestored(int servers, int subs, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '; $failed abonelik şu an indirilemedi.',
      zero: '.',
    );
    return 'Geri yüklendi: $servers sunucu, $subs abonelik$_temp0';
  }

  @override
  String get backupWrongPass => 'Yanlış parola.';

  @override
  String get backupTooNew =>
      'Bu yedek, uygulamanın daha yeni bir sürümünden. Önce uygulamayı güncelle.';

  @override
  String get backupNotBackup => 'Bu, bu uygulamanın bir yedek dosyası değil.';

  @override
  String get backupFailed => 'Yedeklemede bir sorun oluştu.';

  @override
  String get secLock => 'Uygulama kilidi';

  @override
  String get secLockBody =>
      'Uygulama açıldığında ve 30 saniye uzak kaldıktan sonra parmak izini, yüzünü veya telefon PIN\'ini ister.';

  @override
  String get secLockTitle => 'VPN uygulamasının kilidini aç';

  @override
  String get secLockFailed =>
      'Açılamadı: telefonda ekran kilidi olmalı ve doğrulama başarılı olmalı.';

  @override
  String get secScreen => 'Ekran görüntüsünü engelle';

  @override
  String get secScreenBody =>
      'Uygulamanın ekran görüntüsü veya ekran kaydı alınamaz ve son uygulamalardaki önizlemesi boş kalır (linkleri ve kart numaralarını korur).';

  @override
  String get secBoot => 'Telefon açılınca bağlan';

  @override
  String get secBootBody =>
      'Son bağlantıyı kullanır. Önce bir kez normal şekilde bağlanmış olman gerekir. Android\'deki \"Her zaman açık VPN\" daha güçlü bir seçenektir.';

  @override
  String get secLocked => 'Uygulama kilitli';

  @override
  String get secUnlock => 'Kilidi aç';

  @override
  String get settingsRoutingBody => 'Akıllı mod, kurallar, reklam engelleme';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonDelete => 'Sil';

  @override
  String get subsEdit => 'Düzenle';

  @override
  String get subsEditTitle => 'Aboneliği düzenle';

  @override
  String get subsName => 'Ad';

  @override
  String subsNameHint(String name) {
    return 'Boş bırakırsan panel adı kullanılır: $name';
  }

  @override
  String get subsLink => 'Abonelik bağlantısı';

  @override
  String get subsLinkBody =>
      'Yeni bağlantı önce indirilir. Çalışmazsa hiçbir şey değişmez.';

  @override
  String get subsSaved => 'Kaydedildi';

  @override
  String subsDeleteConfirm(String name) {
    return '“$name” aboneliği ve tüm sunucuları silinsin mi?';
  }

  @override
  String get subsDuplicate => 'Bu bağlantı zaten ekli.';

  @override
  String get serversManage => 'Yönet';

  @override
  String get serverRename => 'Yeniden adlandır';

  @override
  String serverDeleteConfirm(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get profilesTitle => 'OpenVPN ve WireGuard';

  @override
  String get profilesIntro =>
      '.ovpn (OpenVPN) veya .conf (WireGuard) dosyası içe aktar. Seçtiğin profil ana ekrandaki düğmeyle bağlanır.';

  @override
  String get profilesImport => 'Dosya içe aktar';

  @override
  String get profilesPaste => 'Metin veya bağlantı yapıştır';

  @override
  String get profilesEmpty =>
      'Henüz profil yok. Sağlayıcından veya yöneticinden aldığın dosyayı içe aktar.';

  @override
  String profilesAdded(String name) {
    return '“$name” eklendi ve seçildi.';
  }

  @override
  String get profilesLogin => 'Kullanıcı adı ve şifre';

  @override
  String get profilesLoginBody =>
      'Bu OpenVPN profili kullanıcı adı ve şifre istiyor (sağlayıcının verdiği).';

  @override
  String get profilesUsername => 'Kullanıcı adı';

  @override
  String get profilesPassword => 'Şifre';

  @override
  String get profilesErrNotVpn =>
      'Bu bir OpenVPN veya WireGuard dosyası değil. .ovpn ya da .conf dosyası gerekli.';

  @override
  String profilesErrFileRef(String file) {
    return 'Bu dosya ayrı bir “$file” dosyasına işaret ediyor. Sertifikaları içinde olan (inline) bir dosya al.';
  }

  @override
  String get profilesErrTap => 'TAP modu desteklenmiyor, yalnızca TUN.';

  @override
  String get profilesErrNoRemote => 'Dosyada sunucu adresi (remote) yok.';

  @override
  String get profilesErrNoCa => 'Dosyada sunucu sertifikası (<ca>) yok.';

  @override
  String get profilesErrPkcs12 =>
      'PKCS#12 dosyaları desteklenmiyor; metin (PEM) sertifikalı bir dosya al.';

  @override
  String profilesErrWgMissing(String field) {
    return 'WireGuard dosyasında “$field” yok.';
  }

  @override
  String profilesErrWgKey(String field) {
    return 'WireGuard dosyasındaki “$field” anahtarı geçersiz.';
  }

  @override
  String get profilesErrAmnezia =>
      'Bu bir AmneziaWG dosyası; henüz desteklenmiyor.';

  @override
  String get profilesErrBig => 'Dosya bir VPN profili için çok büyük.';

  @override
  String get profilesHint =>
      'MikroTik, panel ve WireGuard uygulamalarından gelen dosyalar olduğu gibi çalışır. Sertifikalar dosyanın içinde olmalı.';

  @override
  String get logsTitle => 'Bağlantı kaydı';

  @override
  String get logsRowBody => 'Bağlanırken ne oldu; destek için kopyala';

  @override
  String get advDetailedLog => 'Ayrıntılı kayıt';

  @override
  String get advDetailedLogBody =>
      'Her bağlantıyı (site adresleri) çekirdek kaydına yazar. Yalnızca sorun ararken aç; bir sonraki bağlantıdan itibaren geçerli.';

  @override
  String get advBattery => 'Pil';

  @override
  String get advBackground => 'Arka planda çalışma';

  @override
  String get advBackgroundOk => 'İzinli: Android VPN\'i uyutmaz.';

  @override
  String get advBackgroundLimited =>
      'Kısıtlı: Android pil için VPN\'i durdurabilir.';

  @override
  String get advBackgroundAllow => 'İzin ver';

  @override
  String get advSamsungHint =>
      'Samsung: Ayarlar > Pil > Arka plan kullanım sınırları\'nı da kontrol et; uygulamayı \"Uyuyan uygulamalar\" ve \"Derin uyuyan uygulamalar\" dışında tut.';

  @override
  String get advMotion => 'Ana ekran animasyonu';

  @override
  String get advMotionFull => 'Tam';

  @override
  String get advMotionSaver => 'Tasarruf';

  @override
  String get advMotionOff => 'Kapalı';

  @override
  String get advMotionFullBody => 'Bağlıyken de her şey hareket eder.';

  @override
  String get advMotionSaverBody =>
      'Yalnızca bağlanırken hareket eder; bağlanınca görüntü durur (daha az pil).';

  @override
  String get advMotionOffBody => 'Hiç hareket yok.';

  @override
  String get advOpenWifi => 'Şifresiz Wi-Fi\'da bağlan';

  @override
  String get advOpenWifiBody =>
      'Halka açık Wi-Fi (kafe, havalimanı) kolayca dinlenebilir. Telefon böyle bir ağa katılınca son bağlantı, uygulama kapalıyken bile kendiliğinden başlar. Android 12 ve üstü, konum izni gerekmez.';

  @override
  String get advOpenWifiNeedsBattery =>
      'Arka planda çalışmaya (yukarıda) izin ver; yoksa Android kapalı uygulamanın bağlanmasına izin vermeyebilir.';

  @override
  String get logsBody =>
      'Bu telefonda kalır. Sunucu ve site adresleri içerebilir. Desteğe göndermek için kopyala veya kaydet.';

  @override
  String get logsApp => 'Uygulama';

  @override
  String get logsCore => 'Çekirdek';

  @override
  String get logsEmpty =>
      'Henüz bir şey yok. Bir kez bağlan, sonra tekrar bak.';

  @override
  String get logsRefresh => 'Yenile';

  @override
  String get logsCopy => 'Kopyala';

  @override
  String get logsCopied => 'Kayıt kopyalandı';

  @override
  String get logsSave => 'Dosyaya kaydet';

  @override
  String get logsSaved => 'Kaydedildi';

  @override
  String get logsClear => 'Temizle';

  @override
  String get logsClearConfirm => 'Kayıt temizlensin mi?';

  @override
  String get logsCrash => 'Çökme';

  @override
  String get settingsProtocols => 'Protokol ayarları';

  @override
  String get settingsProtocolsBody => 'WireGuard, OpenVPN, Hysteria2, TUIC';

  @override
  String get settingsShare => 'Proxy paylaşımı';

  @override
  String get settingsShareBody =>
      'Wi-Fi\'ındaki veya hotspot\'undaki diğer cihazlar bu VPN\'i kullanır';

  @override
  String get protoIntro =>
      'Bunlar o türdeki tüm sunucular için dosyanın veya bağlantının değerinin yerine geçer. \"Dosyadaki gibi\" hiçbir şeyi değiştirmez. Bir sonraki bağlantıdan itibaren geçerlidir.';

  @override
  String get protoAsFile => 'Dosyadaki gibi';

  @override
  String get protoWgMtu => 'MTU';

  @override
  String get protoWgMtuBody =>
      'Mobil veride sayfalar takılınca daha küçük değer (1280) yardımcı olur.';

  @override
  String get protoWgKeepalive => 'Keepalive';

  @override
  String get protoWgKeepaliveBody =>
      'Operatör NAT\'ı arkasında bağlantıyı açık tutar; 25 sn yaygındır.';

  @override
  String get protoOff => 'Kapalı';

  @override
  String protoSeconds(String n) {
    return '$n sn';
  }

  @override
  String get protoOvpnTls => 'En düşük TLS sürümü';

  @override
  String get protoOvpnTlsBody =>
      'Eski yönlendiriciler (MikroTik RouterOS 6) TLS 1.0 isteyebilir.';

  @override
  String get protoOvpnLegacy => 'Eski sertifikaları kabul et';

  @override
  String get protoOvpnLegacyBody =>
      'Sertifikası SHA-1 / MD5 veya kısa anahtar kullanan yönlendiriciler için. Daha az güvenli; yalnızca bağlantı sertifika yüzünden başarısız olursa.';

  @override
  String get protoHy2Down => 'İndirme hızı (Mbit/sn)';

  @override
  String get protoHy2Up => 'Yükleme hızı (Mbit/sn)';

  @override
  String get protoHy2Body =>
      'Hattının gerçek hızı (Brutal). Çok yüksek daha kötü yapar; \"Otomatik\" BBR kullanır.';

  @override
  String get protoAuto => 'Otomatik';

  @override
  String get protoTuicCc => 'Tıkanıklık kontrolü';

  @override
  String get protoTuicUdp => 'UDP aktarma modu';

  @override
  String get protoOthers =>
      'VLESS, VMess, Trojan, Shadowsocks: TLS parmak izi, fragment ve mux Ayarlar > Bağlantı\'da.';

  @override
  String get protoReset => 'Dosya değerlerine dön';

  @override
  String get androidQuick => 'Hızlı erişim';

  @override
  String get androidTile => 'Hızlı Ayarlar kutucuğu';

  @override
  String get androidTileBody => 'Bildirim panelinden bağlan / kes.';

  @override
  String get androidWidget => 'Ana ekran widget\'ı';

  @override
  String get androidWidgetBody => 'Ana ekranda durum ve bağlan düğmesi.';

  @override
  String get androidShortcut => 'Bağlantı kısayolu';

  @override
  String get androidShortcutBody =>
      'Ana ekranda bağlayan veya kesen bir simge.';

  @override
  String get androidAdd => 'Ekle';

  @override
  String get androidAdded => 'Eklendi';

  @override
  String get androidAlready => 'Zaten ekli';

  @override
  String get androidAsked => 'Android\'in gösterdiği ekranda onayla';

  @override
  String get androidUnsupported =>
      'Bu telefon uygulamaların eklemesine izin vermiyor; elle ekle (ana ekrana uzun bas veya hızlı paneli düzenle).';

  @override
  String get androidAlwaysOnBody =>
      'Android VPN\'i kendisi başlatır ve VPN olmadan interneti engelleyebilir: sistem VPN sayfasını aç, sonra bu uygulamanın dişli simgesine dokun.';

  @override
  String get androidNotifications => 'Bildirimler';

  @override
  String get androidNotificationsBody =>
      'Bağlantı bildirimi (bağlıyken Android buna ihtiyaç duyar).';

  @override
  String get notifSpeeds => 'Canlı hızı göster';

  @override
  String get notifSpeedsBody =>
      'Bağlantı bildirimine anlık yükleme ve indirme hızını ekler. Çekirdek bu durumda arka planda birkaç saniyede bir trafiği bildirir, bu da biraz pil harcar.';

  @override
  String get shareIntro =>
      'Bağlıyken aynı Wi-Fi\'daki veya bu telefonun hotspot\'undaki diğer cihazlar bu VPN\'i proxy olarak kullanabilir (tek portta SOCKS5 ve HTTP). O cihazın Wi-Fi proxy veya uygulama ayarlarına gir.';

  @override
  String get shareOn => 'Bağlantıyı paylaş';

  @override
  String get sharePort => 'Port';

  @override
  String get sharePassword => 'Kullanıcı adı ve şifre';

  @override
  String get sharePasswordBody =>
      'Şiddetle önerilir: olmadan ağdaki herkes VPN\'ini kullanabilir.';

  @override
  String get shareAddresses => 'Diğer cihaz için adresler';

  @override
  String get shareNoAddress =>
      'Adresi görmek için Wi-Fi\'a bağlan veya hotspot\'u aç.';

  @override
  String get shareNewPassword => 'Yeni şifre';

  @override
  String get shareReconnected => 'Yeni ayarlarla yeniden bağlanılıyor.';

  @override
  String get shareWarn =>
      'Diğer cihazların trafiği bu telefondan geçer ve aboneliğinin verisini kullanır.';

  @override
  String get errWgNoHandshake =>
      'WireGuard sunucusu hiç yanıt vermedi (el sıkışma yok). Genellikle ağ WireGuard\'ı engelliyor veya dosya eski (sunucu / anahtar değişti). Aynı dosyayı bu ağda resmi WireGuard uygulamasında dene.';

  @override
  String get errWgNoTraffic =>
      'WireGuard sunucuya bağlandı (el sıkışma tamam) ama hiç trafik dönmüyor. Dosyadaki Address / AllowedIPs\'i veya sunucunun kendi internetini kontrol et.';

  @override
  String get errWgNeedDetail =>
      'WireGuard geçemedi. Ayarlar > Gelişmiş > Ayrıntılı kayıt\'ı aç ve bir kez daha bağlan: o zaman uygulama sunucunun yanıt verip vermediğini söyleyebilir.';

  @override
  String get errOvpnAuth =>
      'OpenVPN sunucusu kullanıcı adını veya parolayı reddetti. Kontrol et (profili düzenle) veya sağlayıcına sor.';

  @override
  String get errOvpnNoResponse =>
      'OpenVPN sunucusu zamanında yanıt vermedi. Ağ OpenVPN\'i engelliyor olabilir, dosyadaki adres / port yanlış olabilir veya sunucu kapalı olabilir.';

  @override
  String get errOvpnTls =>
      'OpenVPN sunucusuyla güvenli el sıkışma başarısız oldu (sertifika, TLS sürümü veya anahtar). Dosya eski olabilir veya bu sunucu için hazırlanmamış olabilir.';

  @override
  String get errOvpnTun =>
      'Telefon, sunucunun istediği VPN arayüzünü oluşturamadı. Diğer VPN uygulamalarını kapatıp tekrar dene.';

  @override
  String get errOvpnCipher =>
      'Sunucu ile bu profilin ortak bir veri kanalı şifresi yok (sunucu bunu \"kimlik doğrulama başarısız\" diye bildirebilir). Profildeki cipher / data-ciphers satırlarına veya sunucu ayarlarına bak.';

  @override
  String get errOvpnConfig =>
      'OpenVPN motoru bu profili kabul etmedi. Kesin nedeni bağlantı günlüğünde gör.';

  @override
  String get errOvpnEngine =>
      'OpenVPN motoru açık ama bu uygulama sürümünde yok. Onu içeren bir sürüm yükle.';

  @override
  String get navShop => 'Mağaza';

  @override
  String get addSheetTitle => 'Ekle';

  @override
  String get addSheetClipboard => 'Panodan';

  @override
  String get addSheetClipboardBody =>
      'Kopyaladığın bağlantıyı veya yapılandırmayı ekler';

  @override
  String get addSheetUrl => 'Adresle ekle';

  @override
  String get addSheetUrlBody =>
      'Abonelik bağlantısı veya tek bağlantı (vless://, wireguard://…)';

  @override
  String get addSheetQr => 'QR kodu tara';

  @override
  String get addSheetQrBody => 'Kamerayla veya bir resimden';

  @override
  String get addSheetFile => 'Dosya içe aktar';

  @override
  String get addSheetFileBody => '.json · .conf · .ovpn · .txt';

  @override
  String get addSheetManual => 'Elle yapılandırma oluştur';

  @override
  String get addSheetManualBody =>
      'Desteklenen protokoller için adım adım form';

  @override
  String get addClipboardEmpty => 'Pano boş.';

  @override
  String get manualTitle => 'Elle yapılandırma';

  @override
  String get manualIntro =>
      'Yazdıkların normal bir paylaşım bağlantısına dönüşür ve kaydedilmeden önce yapıştırılmış gibi denetlenir.';

  @override
  String get manualProtocol => 'Protokol';

  @override
  String get manualName => 'Ad (isteğe bağlı)';

  @override
  String get manualHost => 'Sunucu adresi';

  @override
  String get manualPort => 'Port';

  @override
  String get manualUuid => 'UUID';

  @override
  String get manualPassword => 'Parola';

  @override
  String get manualMethod => 'Şifreleme yöntemi';

  @override
  String get manualSecurity => 'Güvenlik';

  @override
  String get manualNone => 'Yok';

  @override
  String get manualSni => 'SNI (sunucu adı)';

  @override
  String get manualFingerprint => 'Parmak izi (isteğe bağlı)';

  @override
  String get manualPublicKey => 'REALITY açık anahtarı';

  @override
  String get manualShortId => 'Short ID';

  @override
  String get manualTransport => 'Taşıma';

  @override
  String get manualPath => 'Yol';

  @override
  String get manualHostHeader => 'Host başlığı (isteğe bağlı)';

  @override
  String get manualServiceName => 'gRPC hizmet adı';

  @override
  String get manualVision => 'XTLS Vision (flow)';

  @override
  String get manualInsecure => 'Geçersiz sertifikaya izin ver';

  @override
  String get manualInsecureBody =>
      'Yalnızca kendi test sunucuların için: aradaki biri trafiği okuyabilir.';

  @override
  String get manualNeedPassword => 'Parolayı gir.';

  @override
  String get shopSoonTitle => 'Mağaza henüz açık değil';

  @override
  String get shopSoonBody =>
      'Hesap girişi, abonelik yönetimi ve satın alma sonraki bir güncellemede açılacak. O zamana kadar kendi yapılandırmanı veya aboneliğini + ile ekleyebilirsin.';

  @override
  String get shopReadyTitle => 'Satın al veya yenile';

  @override
  String get shopReadyBody =>
      'Planlar ve fiyatlar mağaza sunucumuzdan gelir; ödemeden sonra abonelik uygulamaya eklenir.';

  @override
  String get shopAddOwn => 'Kendi yapılandırmamı ekle';

  @override
  String get shopComing => 'Yakında';

  @override
  String get shopComingLogin => 'Hesap girişi';

  @override
  String get shopComingLoginBody => 'Abonelik bağlantın veya kullanıcı adınla';

  @override
  String get shopComingManage => 'Yönet ve yenile';

  @override
  String get shopComingManageBody =>
      'Kalan veri ve gün, uygulama içinden yenileme';

  @override
  String get shopComingBuy => 'Plan satın al';

  @override
  String get shopComingBuyBody => 'Yönetici onaylı kart transferi veya USDT';

  @override
  String get homeRefreshSub => 'Aboneliği güncelle';

  @override
  String get serversFilesGroup => 'WG/OVPN dosyaları';

  @override
  String get serversFastestNone => 'Bu gruptaki hiçbir sunucu yanıt vermedi.';

  @override
  String serversFastestPicked(String name) {
    return 'En hızlı: $name';
  }

  @override
  String serversSubtitle(int servers, int groups) {
    return '$servers sunucu · $groups grup';
  }

  @override
  String get serversSearch => 'Ad, protokol veya adres ara';

  @override
  String get commonClear => 'Temizle';

  @override
  String get serversAllProtocols => 'Tümü';

  @override
  String get serversNoMatch => 'Eşleşen yok.';

  @override
  String get serversUdpReady => 'UDP · hazır';

  @override
  String get settingsSearch => 'Ayarlarda ara, ör. DNS';

  @override
  String get settingsModeSimple => 'Basit';

  @override
  String get settingsNoMatch => 'Eşleşen ayar yok.';

  @override
  String get settingsSimpleHint =>
      'Basit mod günlük ayarları gösterir. Hepsini görmek için Gelişmiş\'e geç; arama her ayarı bulur.';

  @override
  String get groupAccount => 'Hesap ve abonelik';

  @override
  String get groupAccountBody => 'Abonelikler, küre başlangıcı, sunucu bilgisi';

  @override
  String get groupConnectionBody =>
      'Kill switch, açılışta bağlan, otomatik bağlantı, proxy paylaşımı';

  @override
  String get groupRouting => 'Yönlendirme ve DNS';

  @override
  String get groupRoutingBody =>
      'Yönlendirme modu, uygulama başına tünel, DNS, IPv6';

  @override
  String get groupCores => 'Çekirdekler ve protokoller';

  @override
  String get groupCoresBody =>
      'Çekirdek günlüğü, TUN seçenekleri, sansür aşma, protokol seçenekleri';

  @override
  String get groupAppearance => 'Görünüm ve dil';

  @override
  String get groupAppearanceBody => 'Tema, dil, rakamlar, takvim, animasyon';

  @override
  String get groupNotifications => 'Bildirimler';

  @override
  String get groupNotificationsBody =>
      'Bu uygulama için Android bildirim ayarları';

  @override
  String get groupSecurityBody =>
      'Uygulama kilidi, ekran görüntüsü koruması, gizlilik';

  @override
  String get groupData => 'Veri ve yedekleme';

  @override
  String get groupDataBody => 'Şifreli yedek, geri yükleme, istatistikler';

  @override
  String get groupSupport => 'Destek ve hakkında';

  @override
  String get groupSupportBody => 'İletişim, bağlantı günlüğü, lisanslar, sürüm';

  @override
  String get settingsEmptyGroup =>
      'Bu sayfadaki her şey Gelişmiş modda. Ayarların üstünden Gelişmiş\'e geç.';

  @override
  String get settingsMoreAdvanced =>
      'Daha fazla seçenek Gelişmiş modda gösterilir.';

  @override
  String get settingsPrivacyBody => 'Uygulamanın neyi sakladığı ve gönderdiği';

  @override
  String get testUrlsTitle => 'Test adresleri';

  @override
  String get testUrlsIntro =>
      'Yalnızca ölçüm için: her sunucu üzerinden gerçek gecikme ve bağlandıktan sonra çıkış IP / ülke. Yalnızca http ve https kabul edilir.';

  @override
  String get testUrlsDelay => 'Gerçek gecikme test adresi';

  @override
  String get testUrlsDelayHint =>
      'Boş bir sayfayla hızlı yanıt vermeli (ör. 204).';

  @override
  String get testUrlsIp => 'Çıkış IP ve ülke adresi';

  @override
  String get testUrlsIpFallback => 'Yedek adres (isteğe bağlı)';

  @override
  String get testUrlsIpHint =>
      'İkisi aynı anda sorulur; ilk gerçek yanıt kullanılır. JSON (ip, country_code) veya Cloudflare trace biçimi.';

  @override
  String get testUrlsReconnect => 'Sonraki bağlantıda geçerli olur';

  @override
  String get testUrlsDefault => 'Varsayılan';

  @override
  String get testUrlsTest => 'Dene';

  @override
  String get testUrlsTesting => 'Deneniyor…';

  @override
  String get testUrlsSaved => 'Kaydedildi.';

  @override
  String get testUrlsSavedReconnect =>
      'Kaydedildi. Sonraki bağlantıdan itibaren kullanılır.';

  @override
  String testUrlsDelayOk(String ms) {
    return 'Gecikme testi: $ms ms içinde yanıt';
  }

  @override
  String get testUrlsDelayFail => 'Gecikme testi: yanıt yok';

  @override
  String testUrlsIpOk(String ip, String country) {
    return 'Çıkış IP: $ip ($country)';
  }

  @override
  String get testUrlsIpFail => 'Çıkış IP: hiçbir adres yanıt vermedi';

  @override
  String get testUrlsErrEmpty => 'Bir adres gir.';

  @override
  String get testUrlsErrSpaces => 'Adres boşluk içeremez.';

  @override
  String get testUrlsErrScheme => 'Yalnızca http:// veya https:// adresleri.';

  @override
  String get testUrlsErrHost => 'Adreste sunucu adı yok.';

  @override
  String get announceOpenTitle => 'Bu bağlantı açılsın mı?';

  @override
  String get announceOpen => 'Aç';

  @override
  String get announceOpenLink => 'Bağlantıyı aç';

  @override
  String usageDaysUnit(String n) {
    return '$n gün';
  }

  @override
  String get usageUnlimited => 'Sınırsız';

  @override
  String get usageRefreshed => 'Abonelik güncellendi';

  @override
  String usageRefreshFailed(String reason) {
    return 'Güncelleme başarısız: $reason';
  }

  @override
  String serverReplacedNotice(String name) {
    return 'Seçili sunucu güncellemeyle kaldırıldı. Bunun yerine seçildi: $name';
  }

  @override
  String get homeConnectedWord => 'Bağlandı';

  @override
  String get homeDisconnectedWord => 'Bağlı değil';

  @override
  String get themeNote =>
      'Temayı değiştirmek halkaların, düğmelerin, kartların, grafiklerin ve gezinmenin rengini birlikte değiştirir. Düzen aynı kalır.';

  @override
  String get fabTitle => 'Yüzen düğme';

  @override
  String get fabTitleBody => 'Bağlan düğmesinin boyutu, konumu ve davranışı';

  @override
  String get fabSize => 'Boyut';

  @override
  String get fabSizeSmall => 'Küçük';

  @override
  String get fabSizeDefault => 'Varsayılan';

  @override
  String get fabSizeLarge => 'Büyük';

  @override
  String get fabFixed => 'Sabit konum';

  @override
  String get fabFixedBody => 'Sürüklemeyi kapatır';

  @override
  String get fabSnap => 'Kenara yapış';

  @override
  String get fabSnapMargin => 'Kenar boşluğu';

  @override
  String get fabAutoDim => 'Boştayken karart';

  @override
  String get fabOff => 'Kapalı';

  @override
  String get fabShowPing => 'Ping etiketini göster';

  @override
  String get fabHaptic => 'Dokunsal geri bildirim';

  @override
  String get fabConfirmDisconnect => 'Kesmeden önce onayla';

  @override
  String get fabConfirmDisconnectQ => 'VPN bağlantısı kesilsin mi?';

  @override
  String get fabShowEverywhere => 'Tüm ekranlarda göster';

  @override
  String get fabShowEverywhereBody => 'Kapalı: yalnızca Ana sayfada';

  @override
  String get fabReset => 'Konumu sıfırla';

  @override
  String get fabLabelConnecting => 'Bağlanıyor, iptal için dokun';

  @override
  String get fabLabelLocked => 'Abonelik bitti, ayrıntılar için dokun';

  @override
  String get fabMoveLeft => 'Sol kenara taşı';

  @override
  String get fabMoveRight => 'Sağ kenara taşı';

  @override
  String get fabPing => 'Ping';

  @override
  String get fabNoServerHint => 'Önce bir sunucu seç';

  @override
  String get cfgChooseServer => 'Bir sunucu seç';

  @override
  String get cfgChooseServerBody => 'Sunucular sekmesini açmak için dokun';

  @override
  String get cfgExitIp => 'Çıkış IP\'si';

  @override
  String get cfgCopied => 'Kopyalandı';

  @override
  String get cfgDownSpeed => 'İndirme';

  @override
  String get cfgUpSpeed => 'Yükleme';

  @override
  String cfgTotalOf(String value) {
    return 'toplam $value';
  }

  @override
  String cfgPerSecond(String value) {
    return '$value/sn';
  }

  @override
  String get settingsShowIp => 'Çıkış IP\'sini Ana sayfada göster';

  @override
  String get serversConnectFastest => 'En hızlıya bağlan';

  @override
  String serversSelectedHint(String name) {
    return 'Seçildi: $name';
  }

  @override
  String get settingsGlobeOrigin => 'Küre başlangıcı';

  @override
  String get settingsGlobeOriginBody =>
      'Ana ekrandaki küredeki yayların başladığı ülke. Varsayılan: İran (Tahran).';

  @override
  String get globeOriginSearch => 'Ülke ara';

  @override
  String get failoverTitle => 'Otomatik bağlantı';

  @override
  String get failoverBody =>
      'Bir aboneliğin seçili sunucusu yanıt vermezse, aynı aboneliğin diğer sunucuları tek tek denenir. Her abonelik için Sunucular sekmesinden açıp kapatabilirsiniz.';

  @override
  String get failoverAttempts => 'Denenecek sunucu sayısı';

  @override
  String get failoverAttemptsBody => 'En fazla bu kadar, seçili sunucu dahil';

  @override
  String get failoverTimeout => 'Deneme başına süre';

  @override
  String get failoverTimeoutBody =>
      'Bir sunucunun tünelden yanıt vermek için süresi';

  @override
  String failoverSeconds(String n) {
    return '$n sn';
  }

  @override
  String errFailoverAll(String n) {
    return 'Denenen $n sunucunun hiçbiri yanıt vermedi. Ağınızı kontrol edin veya başka bir abonelik deneyin.';
  }

  @override
  String get serversAutoConnect => 'Otomatik bağlantı';

  @override
  String serversHeaderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sunucu',
      one: '1 sunucu',
    );
    return '$_temp0';
  }

  @override
  String get serversMenu => 'Daha fazla';

  @override
  String get serversUnfavorite => 'Favorilerden çıkar';

  @override
  String get settingsShowInfoEntries => 'Bilgi girdilerini göster';

  @override
  String get settingsShowInfoEntriesBody =>
      'Bazı paneller yalnızca bilgi taşıyan sahte girdiler ekler (kullanıcı kodu, kota, bitiş). Bunlar asla sunucu değildir. Kapalı: yalnızca abonelik ayrıntılarında. Açık: sunucuların üstünde salt okunur olarak da listelenir.';

  @override
  String get subsInfoTitle => 'Panelden bilgiler';

  @override
  String get shopDevTitle => 'Geliştiriliyor';

  @override
  String get shopDevBody =>
      'Mağaza henüz açılmadı. Kendi yapılandırmalarınızı ve aboneliklerinizi şimdiden ekleyebilirsiniz.';

  @override
  String get aboutPrivacyBodyNoShop =>
      'Ayarlarınız, yapılandırmalarınız ve abonelikleriniz bu telefonda kalır; trafiğinizin kaydı tutulmaz. Uygulama yalnızca sizin verdiğiniz adreslere bağlanır: abonelik bağlantılarınız ve ayarlardaki test adresleri.';

  @override
  String profilesErrUnsafe(String directive) {
    return 'Bu dosya OpenVPN\'den program çalıştırmasını veya bir denetim portu açmasını istiyor ($directive). Uygulama hiçbir betik çalıştırmaz, bu yüzden dosya içe aktarılmadı.';
  }

  @override
  String get serversCoreTitle => 'Çekirdek';

  @override
  String get serversSourceTitle => 'Yapılandırmalar ve abonelikler';

  @override
  String get serversSortPing => 'Sırala: ping';

  @override
  String get serversSortList => 'Sırala: liste sırası';

  @override
  String get settingsSendDevice =>
      'Cihaz bilgisini abonelik sağlayıcısına gönder';

  @override
  String get settingsSendDeviceBody =>
      'Sağlayıcınızın cihaz sınırını uygulamasını sağlar. Karma (hash) cihaz kimliği, telefon modeli ve Android sürümü yalnızca kendi abonelik bağlantılarınıza gönderilir.';

  @override
  String get sendDeviceOffTitle => 'Cihaz bilgisi kapatılsın mı?';

  @override
  String get sendDeviceOffBody =>
      'Cihaz sayısını sınırlayan abonelikler, bu kapalıyken bu telefonda çalışmayabilir veya güncellemeyi reddedebilir.';

  @override
  String get sendDeviceOffConfirm => 'Kapat';

  @override
  String get settingsThisDevice => 'Bu cihaz';

  @override
  String thisDeviceLine(String model, String os, String id) {
    return '$model · Android $os · Kimlik $id';
  }

  @override
  String get thisDeviceCopy => 'Cihaz kimliğini kopyala';

  @override
  String get thisDeviceCopied =>
      'Cihaz kimliği kopyalandı. Bir yer açılması gerekirse destek ekibine gönderin.';

  @override
  String get deviceLimitTitle => 'Cihaz sınırına ulaşıldı';

  @override
  String get deviceLimitBody =>
      'Bu abonelik için cihaz sınırına ulaşıldı. Hesabınızdan eski bir cihazı kaldırın veya destekle iletişime geçin. Sunucularınız korunuyor.';

  @override
  String get deviceLimitContact => 'Destekle iletişime geç';

  @override
  String get aboutPrivacyDevice =>
      'Cihaz sınırı: bir abonelik eklediğinizde veya güncellediğinizde uygulama sağlayıcınıza karma bir cihaz kimliği (Android kimliğinin markaya özel bir tuzla SHA-256 değeri, ham değer asla), telefon modeli ve Android sürümü ile User-Agent içinde uygulama adını gönderir. Bu yalnızca o abonelik bağlantısının adresine gider, hiçbir üçüncü tarafa gitmez ve günlüğe asla yazılmaz. Ayarlar > Hesap ve abonelik bölümünden kapatabilirsiniz; cihaz sınırlayan abonelikler o zaman çalışmayabilir.';

  @override
  String get shopActBuy => 'Satın al';

  @override
  String get shopActInvite => 'Davet et';

  @override
  String get shopAmount => 'Tutar';

  @override
  String get shopBalance => 'Bakiye';

  @override
  String get shopBuyAsk => 'Nasıl devam etmek istersiniz?';

  @override
  String get shopChangePassword => 'Parolayı değiştir';

  @override
  String get shopCheckoutTitle => 'Ödeme';

  @override
  String get shopChooseMethod => 'Önce bir ödeme yöntemi seçin.';

  @override
  String get shopCoupon => 'Kupon kodu';

  @override
  String get shopCouponApply => 'Uygula';

  @override
  String shopCouponOk(String amount) {
    return 'Kupon uygulandı: -$amount';
  }

  @override
  String get shopCryptoAddress => 'Adres';

  @override
  String shopCryptoStep(String amount, String asset, String network) {
    return 'Aşağıdaki adrese $network ağı üzerinden tam olarak $amount $asset gönderin. Farklı tutar veya ağ algılanmaz.';
  }

  @override
  String get shopCurrentPassword => 'Mevcut parola';

  @override
  String shopDaysLeft(String days) {
    return '$days gün kaldı';
  }

  @override
  String get shopDeleteAccount => 'Hesap silme talebi';

  @override
  String get shopDeleteBody =>
      'Mağaza ekibi talebi inceledikten sonra hesabınız ve verileriniz silinecek. Bu uygulamaya daha önce eklenen abonelikler bu telefonda kalır.';

  @override
  String get shopDeleteSent => 'Talep gönderildi.';

  @override
  String get shopDevices => 'Cihazlar ve oturumlar';

  @override
  String get shopDiscount => 'İndirim';

  @override
  String get shopEmail => 'E-posta (isteğe bağlı)';

  @override
  String get shopEndSession => 'Bu cihazın oturumunu kapat';

  @override
  String get shopErrAnswer => 'Mağazanın yanıtı anlaşılamadı.';

  @override
  String get shopErrBalance => 'Cüzdan bakiyeniz yetersiz.';

  @override
  String get shopErrCode => 'Kod yanlış.';

  @override
  String get shopErrCodeExpired => 'Kodun süresi doldu. Yeni bir kod isteyin.';

  @override
  String get shopErrCoupon => 'Bu kupon geçerli değil.';

  @override
  String get shopErrCredentials => 'E-posta veya parola yanlış.';

  @override
  String get shopErrLimited =>
      'Bu oturum sınırlı. Bunun için e-posta ve parolanızla giriş yapın.';

  @override
  String shopErrRate(int s) {
    return 'Çok fazla deneme. $s saniye bekleyip tekrar deneyin.';
  }

  @override
  String get shopErrSession =>
      'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.';

  @override
  String get shopErrValidation =>
      'Lütfen alanları kontrol edip tekrar deneyin.';

  @override
  String get shopFromStaff => 'Destek';

  @override
  String get shopFromYou => 'Siz';

  @override
  String get shopGatewayCheck => 'Ödedim: şimdi kontrol et';

  @override
  String get shopGatewayOpen => 'Ödeme sayfasını aç';

  @override
  String get shopGatewayStep =>
      'Ödeme sayfasını açıp ödeyin. Döndüğünüzde bu sayfa kendiliğinden güncellenir.';

  @override
  String get shopGuestNote =>
      'Yeni müşteri: hesabınız ve aboneliğiniz ödemeden sonra oluşturulur. Size nasıl ulaşacağımızı belirtin.';

  @override
  String get shopGuestPhone => 'Telefon numarası';

  @override
  String get shopGuestTelegram => 'Telegram kullanıcı adı';

  @override
  String get shopHaveSub => 'Zaten aboneliğim var';

  @override
  String get shopHaveSubBody =>
      'Bu uygulamada zaten bulunan bir abonelikle giriş yapın.';

  @override
  String shopHello(String name) {
    return 'Merhaba, $name';
  }

  @override
  String shopLastSeen(String date) {
    return 'Son görülme $date';
  }

  @override
  String shopLastUpdated(String date) {
    return 'Son güncelleme: $date. Sunucuya ulaşılamadı.';
  }

  @override
  String get shopLimitedBanner =>
      'Sınırlı giriş (aboneliğinizden). Satın almak veya ayarları değiştirmek için telefon numaranızla giriş yapın.';

  @override
  String get shopLockPrompt => 'Hesabınızı açın';

  @override
  String get shopLockedBody =>
      'Hesap alanı kilitli. Parmak iziniz, yüzünüz veya telefon PIN’inizle onaylayın.';

  @override
  String get shopLogin => 'Giriş yap';

  @override
  String get shopLoginBody => 'E-posta ve parolanızla.';

  @override
  String get shopLoginCode => 'Kod';

  @override
  String get shopLoginEmail => 'E-posta';

  @override
  String get shopLoginEmailInvalid => 'Geçerli bir e-posta adresi girin.';

  @override
  String get shopLoginForgot => 'Parolanızı mı unuttunuz?';

  @override
  String get shopLoginHidePassword => 'Parolayı gizle';

  @override
  String get shopLoginOr => 'Veya';

  @override
  String get shopLoginPassword => 'Parola';

  @override
  String get shopLoginPasswordEmpty => 'Parolanızı girin.';

  @override
  String get shopLoginPhone => 'Telefon numarası';

  @override
  String shopLoginResend(int s) {
    return '$s sn sonra tekrar gönder';
  }

  @override
  String get shopLoginSendCode => 'Kodu gönder';

  @override
  String get shopLoginSubFail =>
      'Mağaza bu uygulamadaki hiçbir aboneliği tanımadı.';

  @override
  String get shopLoginSubNone => 'Bu uygulamada henüz abonelik yok.';

  @override
  String get shopLoginShowPassword => 'Parolayı göster';

  @override
  String get shopLoginTelegram => 'Telegram ile giriş yap';

  @override
  String get shopLoginTelegramWait => 'Telegram bekleniyor…';

  @override
  String get shopLoginTitle => 'Giriş';

  @override
  String get shopLoginVerify => 'Giriş yap';

  @override
  String get shopLoginWithCode => 'SMS kodu';

  @override
  String get shopLoginWithPassword => 'E-posta ve parola';

  @override
  String get shopLogout => 'Çıkış yap';

  @override
  String get shopLogoutBody =>
      'Hesabınızdan çıkış yapılacak. Uygulamaya eklenen abonelikler uygulamada kalır.';

  @override
  String get shopMethodCard => 'Karttan karta';

  @override
  String get shopMethodCrypto => 'Kripto';

  @override
  String get shopMethodGateway => 'Online ödeme';

  @override
  String get shopMethodGatewayHint => 'Banka veya ödeme sayfasında ödeyin.';

  @override
  String get shopMethodWallet => 'Cüzdan bakiyesi';

  @override
  String get shopMethodWalletHint => 'Bakiyenizden hemen ödeyin.';

  @override
  String get shopMore => 'Daha fazla';

  @override
  String get shopName => 'Ad';

  @override
  String get shopNewCustomer => 'Yeni müşteriyim';

  @override
  String get shopNewCustomerBody =>
      'Önce ödeyin; hesabınız sizin için oluşturulur.';

  @override
  String get shopNewPassword => 'Yeni parola (en az 8 karakter)';

  @override
  String get shopNewTicket => 'Yeni destek talebi';

  @override
  String get shopNoSessions => 'Başka oturum açık cihaz yok.';

  @override
  String get shopNoSubs =>
      'Henüz abonelik yok. Başlamak için bir paket satın alın.';

  @override
  String get shopNoTickets => 'Henüz destek talebi yok.';

  @override
  String get shopNoTransactions => 'Henüz işlem yok.';

  @override
  String get shopOpenWeb => 'Web sitesinde aç';

  @override
  String get shopPay => 'Öde';

  @override
  String get shopPlansTitle => 'Paketler';

  @override
  String get shopProfile => 'Profil';

  @override
  String get shopPublicBody =>
      'Paketler ve fiyatlar web sitesinden gelir. Hesabınızı görmek için giriş yapın veya yeni müşteri olarak satın alın.';

  @override
  String get shopPublicTitle => 'Abonelik satın al';

  @override
  String get shopRecommended => 'Önerilen';

  @override
  String get shopReferral => 'Arkadaşlarını davet et';

  @override
  String get shopReferralCode => 'Kodunuz';

  @override
  String shopReferralEarned(String amount) {
    return 'Kazanılan: $amount';
  }

  @override
  String shopReferralInvited(String n) {
    return 'Davet edilen arkadaşlar: $n';
  }

  @override
  String get shopReferralLink => 'Bağlantınız';

  @override
  String get shopSaved => 'Kaydedildi';

  @override
  String get shopSessions => 'Oturum açık cihazlar';

  @override
  String get shopSubActive => 'Etkin';

  @override
  String get shopSubExpired => 'Süresi doldu';

  @override
  String get shopSubsTitle => 'Aboneliklerin';

  @override
  String get shopSuccessAdded => 'Sunucular ekranına eklendi.';

  @override
  String shopSuccessExpiry(String date) {
    return '$date tarihine kadar geçerli';
  }

  @override
  String get shopTicketAnswered => 'Yanıtlandı';

  @override
  String get shopTicketClosed => 'Kapalı';

  @override
  String get shopTicketMessage => 'Mesajınız';

  @override
  String get shopTicketOpen => 'Açık';

  @override
  String get shopTicketReply => 'Yanıt yazın';

  @override
  String get shopTicketSend => 'Gönder';

  @override
  String get shopTicketSubject => 'Konu';

  @override
  String get shopTickets => 'Destek talepleri';

  @override
  String get shopTopUp => 'Cüzdanı doldur';

  @override
  String get shopTopUpAmount => 'Eklenecek tutar';

  @override
  String get shopTopUpDone => 'Cüzdan dolduruldu!';

  @override
  String get shopTotal => 'Toplam';

  @override
  String get shopTransactions => 'İşlemler';

  @override
  String get shopTxPurchase => 'Satın alma';

  @override
  String get shopTxRefund => 'İade';

  @override
  String get shopTxReward => 'Ödül';

  @override
  String get shopTxTopup => 'Yükleme';

  @override
  String get shopUnlock => 'Kilidi aç';

  @override
  String get shopUpgrade => 'Yükselt';

  @override
  String shopUsage(String used, String total) {
    return '$total içinden $used kullanıldı';
  }

  @override
  String get shopWallet => 'Cüzdan';

  @override
  String get shopWebBlocked =>
      'Bu adrese burada izin verilmiyor, bu yüzden açılmadı.';

  @override
  String get shopSecureScreens => 'Mağazada ekran görüntüsünü engelle';

  @override
  String get shopSecureScreensBody =>
      'Mağazanın giriş ve ödeme ekranlarında ekran görüntüsü alınamaz.';

  @override
  String get shopLockAccount => 'Mağaza hesabını kilitle';

  @override
  String get shopLockAccountBody =>
      'Mağaza hesabınızı göstermeden önce parmak izi, yüz veya telefon PIN’i ister.';
}
