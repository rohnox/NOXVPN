// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get navHome => 'Start';

  @override
  String get navServers => 'Server';

  @override
  String get navStats => 'Statistik';

  @override
  String get navRouting => 'Routing';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get homeBuy => 'Abo kaufen';

  @override
  String get homeAddConfig => 'Konfig hinzufügen';

  @override
  String get homeConnectLabel => 'Verbinden';

  @override
  String get homeConnecting => 'Verbinde…';

  @override
  String get homeVerifying => 'Verbindung wird geprüft…';

  @override
  String get homeDisconnecting => 'Trenne…';

  @override
  String get homeFailed => 'Verbindung fehlgeschlagen';

  @override
  String get homeDetails => 'Verbindungsdetails';

  @override
  String get homeDisconnectLabel => 'Trennen';

  @override
  String get errNoProfile => 'Füge zuerst eine Konfig hinzu.';

  @override
  String get errPermission => 'Die VPN-Berechtigung wurde nicht erteilt.';

  @override
  String get errStart => 'Die Verbindung konnte nicht gestartet werden.';

  @override
  String get errNoResponse =>
      'Der Server antwortet nicht. Prüfe die Konfig oder versuch einen anderen Server.';

  @override
  String get addTitle => 'Konfig hinzufügen';

  @override
  String get addFromClipboard => 'Aus der Zwischenablage';

  @override
  String get addSave => 'Speichern';

  @override
  String get addSaved => 'Konfig gespeichert';

  @override
  String get addErrUuid => 'Die Benutzer-ID (UUID) im Link ist ungültig.';

  @override
  String get addErrHost => 'Die Serveradresse im Link ist ungültig.';

  @override
  String get addErrPort => 'Der Port im Link ist ungültig.';

  @override
  String addErrTransport(String transport) {
    return 'Der Transport \"$transport\" wird von diesem Core nicht unterstützt.';
  }

  @override
  String addErrSecurity(String security) {
    return 'Der Sicherheitstyp \"$security\" wird nicht unterstützt.';
  }

  @override
  String get addErrReality =>
      'Dieser REALITY-Link hat keinen Public Key (pbk).';

  @override
  String addErrEncryption(String kind) {
    return 'Dieser VLESS-Verschlüsselungstyp ($kind) wird nicht unterstützt.';
  }

  @override
  String get addServer => 'Server';

  @override
  String get addTabLink => 'Link';

  @override
  String get addTabQr => 'QR';

  @override
  String get addTabFile => 'Datei';

  @override
  String get addLinkHint => 'Abo-Link oder Konfig-Links (einer pro Zeile)';

  @override
  String get addScanCamera => 'Mit Kamera scannen';

  @override
  String get addQrFromImage => 'QR aus einem Bild';

  @override
  String get addPickFile => 'Datei auswählen';

  @override
  String addFound(int count) {
    return '$count Konfigs gefunden';
  }

  @override
  String get addIsSubscription => 'Abo-Link';

  @override
  String get addAdding => 'Wird hinzugefügt…';

  @override
  String get addNothing => 'Nichts Brauchbares gefunden.';

  @override
  String get addErrUnknownScheme => 'Dieser Link-Typ ist unbekannt.';

  @override
  String addErrLater(String scheme) {
    return '$scheme kommt in einer späteren Version.';
  }

  @override
  String addErrMethod(String method) {
    return 'Die Shadowsocks-Methode \"$method\" wird nicht unterstützt.';
  }

  @override
  String addErrPlugin(String plugin) {
    return 'Das Shadowsocks-Plugin \"$plugin\" wird nicht unterstützt.';
  }

  @override
  String get addErrBadLink => 'Der Link ist beschädigt.';

  @override
  String get addNoCamera => 'Die Kamera konnte nicht geöffnet werden.';

  @override
  String get fetchBadUrl => 'Das ist kein gültiger Abo-Link.';

  @override
  String fetchHttp(String code) {
    return 'Das Panel hat mit Fehler $code geantwortet.';
  }

  @override
  String get fetchNetwork => 'Das Panel ist nicht erreichbar.';

  @override
  String get fetchTimeout => 'Das Panel hat nicht rechtzeitig geantwortet.';

  @override
  String get fetchEmpty => 'Das Abo ist leer.';

  @override
  String get importTitle => 'Hinzufügen?';

  @override
  String get importFromOtherApp => 'Aus einer anderen App geöffnet.';

  @override
  String get importWarn =>
      'Füge nur Links aus Quellen hinzu, denen du vertraust: Eine Konfig bestimmt, wohin dein Datenverkehr geht.';

  @override
  String get importAdd => 'Hinzufügen';

  @override
  String get importCancel => 'Abbrechen';

  @override
  String get serversAuto => 'Automatisch (schnellster)';

  @override
  String get serversAutoHint =>
      'Wählt den schnellsten funktionierenden Server und wechselt nur, wenn ein anderer deutlich schneller ist.';

  @override
  String get serversManualGroup => 'Meine Konfigs';

  @override
  String get serversTestAll => 'Alle testen';

  @override
  String get serversTesting => 'Teste…';

  @override
  String get serversEmpty =>
      'Noch keine Server. Füge ein Abo oder eine Konfig hinzu.';

  @override
  String get serversNoAnswer => 'Keine Antwort';

  @override
  String get serversNotTested => 'Nicht getestet';

  @override
  String serversMs(String ms) {
    return '$ms ms';
  }

  @override
  String get serversTcpLabel => 'TCP-Ping';

  @override
  String get serversDelayLabel => 'Echte Verzögerung';

  @override
  String get serversNeedDisconnect =>
      'Trenne zuerst die Verbindung, um diese Gruppe zu testen.';

  @override
  String serversSkipped(int count) {
    return '$count Konfigs brauchen eine neuere Version der App.';
  }

  @override
  String get serverDetailsTitle => 'Serverdetails';

  @override
  String get serverUse => 'Diesen Server nutzen';

  @override
  String get serverInUse => 'In Benutzung';

  @override
  String get serverFavorite => 'Favorit';

  @override
  String get serverDelete => 'Löschen';

  @override
  String get serverTestNow => 'Diesen Server testen';

  @override
  String get speedTest => 'Speedtest';

  @override
  String get speedRunning => 'Messe…';

  @override
  String get speedNeedConnect =>
      'Verbinde dich zuerst, um die Geschwindigkeit zu messen.';

  @override
  String get speedDownload => 'Download';

  @override
  String get speedUpload => 'Upload';

  @override
  String speedMbps(String value) {
    return '$value Mbit/s';
  }

  @override
  String get speedFailed => 'Die Messung ist fehlgeschlagen.';

  @override
  String get subsTitle => 'Abos';

  @override
  String subsUsedOf(String used, String total) {
    return '$used von $total';
  }

  @override
  String get subsUnlimited => 'Unbegrenzt';

  @override
  String subsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Noch $days Tage',
      one: 'Noch 1 Tag',
      zero: 'Endet heute',
    );
    return '$_temp0';
  }

  @override
  String get subsExpired => 'Abgelaufen';

  @override
  String get subsNoExpiry => 'Kein Ablaufdatum';

  @override
  String subsExpires(String date) {
    return 'Läuft ab: $date';
  }

  @override
  String subsUpdated(String when) {
    return 'Aktualisiert: $when';
  }

  @override
  String get subsUpdateNow => 'Jetzt aktualisieren';

  @override
  String get subsUpdateFailed =>
      'Die letzte Aktualisierung ist fehlgeschlagen. Die bisherige Serverliste bleibt erhalten.';

  @override
  String get subsHistory => 'Verlauf der Aktualisierungen';

  @override
  String subsHistoryOk(int count) {
    return '$count Server';
  }

  @override
  String get subsDelete => 'Abo löschen';

  @override
  String get subsSupport => 'Support';

  @override
  String subsServers(int count) {
    return '$count Server';
  }

  @override
  String get subsRunningOut =>
      'Fast aufgebraucht: weniger als 3 Tage oder 10 % des Datenvolumens übrig.';

  @override
  String get subsAdd => 'Abo oder Konfig hinzufügen';

  @override
  String get subsAnnounce => 'Mitteilung';

  @override
  String get subsAutoUpdate => 'Automatische Aktualisierung';

  @override
  String subsIntervalPanel(int hours) {
    return 'Wie vom Panel vorgegeben (alle $hours h)';
  }

  @override
  String subsInterval(int hours) {
    return 'Alle $hours h';
  }

  @override
  String subsNextUpdate(String when) {
    return 'Nächste Aktualisierung: $when';
  }

  @override
  String get subsAutoOff => 'Aus. Nur über den Aktualisieren-Button.';

  @override
  String get serversAllGroup => 'Alle';

  @override
  String get serversUpdate => 'Aktualisieren';

  @override
  String get serversUpdating => 'Aktualisiere…';

  @override
  String serversUpdated(int count) {
    return 'Aktualisiert · $count Server';
  }

  @override
  String serversAutoNow(String name) {
    return 'Jetzt: $name';
  }

  @override
  String serversAutoBest(String name) {
    return 'Schnellster im letzten Test: $name';
  }

  @override
  String homeAutoServer(String name) {
    return 'Automatisch · $name';
  }

  @override
  String get detailsState => 'Status';

  @override
  String get detailsServer => 'Server';

  @override
  String get detailsProtocol => 'Protokoll';

  @override
  String get detailsDuration => 'Verbunden seit';

  @override
  String get detailsDownload => 'Heruntergeladen';

  @override
  String get detailsUpload => 'Hochgeladen';

  @override
  String get detailsIpBefore => 'Öffentliche IP vor dem Verbinden';

  @override
  String get detailsIpAfter => 'Öffentliche IP jetzt';

  @override
  String get detailsCountry => 'Land';

  @override
  String get detailsUnknown => 'Unbekannt';

  @override
  String detailsSource(String source) {
    return 'Quelle: $source';
  }

  @override
  String get detailsTrafficSource =>
      'Die Datenzähler kommen vom sing-box-Core.';

  @override
  String get welcomeTitle => 'Wie möchtest du starten?';

  @override
  String get welcomeBuyTitle => 'Ein Abo kaufen';

  @override
  String get welcomeBuyBody =>
      'Wähl einen Tarif und bezahl; das Abo wird zur App hinzugefügt und du verlängerst es direkt hier.';

  @override
  String get welcomeBuyTagUsdt => 'USDT: sofort';

  @override
  String get welcomeBuyTagCard => 'Karte: nach Prüfung';

  @override
  String get welcomeOwnTitle => 'Ich habe meine eigene Konfig';

  @override
  String get welcomeOwnBody =>
      'Von überall: Abo-Link, VLESS- / VMess- / Trojan- / Hysteria-Konfig, WireGuard oder eine OpenVPN-Datei.';

  @override
  String get welcomeOpenVpn =>
      'Eine OpenVPN- oder WireGuard-Datei? Importieren';

  @override
  String get welcomeFooter =>
      'Keine Registrierung. Auch ohne Kauf ist die App ein vollständiger Client.';

  @override
  String get welcomeSkip => 'Überspringen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsAbout => 'Über die App';

  @override
  String get settingsConnection => 'Verbindung';

  @override
  String get settingsDns => 'DNS';

  @override
  String get settingsSecurity => 'Sicherheit und Datenschutz';

  @override
  String get settingsKillSwitch => 'Kill-Switch';

  @override
  String get settingsBackup => 'Sichern und wiederherstellen';

  @override
  String get settingsAdvanced => 'Erweitert';

  @override
  String get appearanceDigits => 'Ziffern';

  @override
  String get appearanceDigitsLocal => 'Lokale Ziffern';

  @override
  String get appearanceDigitsLatin => 'Lateinische Ziffern (123)';

  @override
  String get appearanceCalendar => 'Kalender';

  @override
  String get appearanceCalendarJalali => 'Iranischer Sonnenkalender (Jalali)';

  @override
  String get appearanceCalendarGregorian => 'Gregorianisch';

  @override
  String appearancePreview(String date) {
    return 'Heute: $date';
  }

  @override
  String get themeTitle => 'Design';

  @override
  String get themeSoftPurple => 'Sanftes Lila';

  @override
  String get themeIceBlue => 'Eisblau';

  @override
  String get themeAurora => 'Aurora';

  @override
  String get themeMinimalBlue => 'Minimal Blau';

  @override
  String get themeMinimalYellow => 'Minimal Gelb';

  @override
  String get themeMinimalPink => 'Minimal Pink';

  @override
  String get themeOled => 'Tiefschwarz';

  @override
  String get themeOledHint =>
      'Komplett schwarzer Hintergrund · spart Akku auf OLED-Displays';

  @override
  String get themeSelected => 'Ausgewählt';

  @override
  String get languageTitle => 'Sprache';

  @override
  String get languageSystem => 'Systemstandard';

  @override
  String get languageNeedsTranslation => 'Übersetzung ausstehend';

  @override
  String get languageSearch => 'Sprachen suchen';

  @override
  String get aboutTitle => 'Über die App';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutSupportEmail => 'Support-E-Mail';

  @override
  String get aboutSupportTelegram => 'Support auf Telegram';

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutPrivacyTitle => 'Datenschutz';

  @override
  String get aboutPrivacyBody =>
      'Ihre Einstellungen, Konfigurationen und Abos bleiben auf diesem Telefon, und es wird kein Protokoll Ihres Datenverkehrs geführt. Nur wenn Sie den Shop nutzen, spricht die App mit dem Server des Shops. Sie sendet, was Sie zum Anmelden oder Kaufen eingeben (Telefonnummer oder Benutzername, einen Kontakt für eine neue Bestellung), Ihre Bestellungen und das gewählte Belegfoto, eine zufällige Installations-ID und eine gehashte Geräte-ID sowie, wenn Sie „Ich habe bereits ein Abo“ nutzen, den Token dieses Abos. Sie liest Ihre Kontakte nie und sendet Ihren Datenverkehr nie. Die Shop-Bildschirme speichern Ihre Anmeldung im sicheren Speicher des Telefons, bis Sie sich abmelden.';

  @override
  String get aboutReportProblem => 'Problem melden';

  @override
  String get aboutReportCopied =>
      'Bericht kopiert. Schick ihn an den Support. Er enthält keine Links und keine persönlichen Daten.';

  @override
  String get aboutLicense => 'Lizenz: GPL-3.0';

  @override
  String get aboutLicenses => 'Open-Source-Lizenzen';

  @override
  String get storeTitle => 'Abo kaufen';

  @override
  String storeRenewTitle(String name) {
    return '$name verlängern';
  }

  @override
  String get storeRenewHint =>
      'Wähl einen Tarif; sein Datenvolumen und seine Tage werden genau diesem Abo hinzugefügt.';

  @override
  String get storeNotSetUp => 'Der Shop ist noch nicht eingerichtet.';

  @override
  String get storeClosed =>
      'Der Shop ist gerade geschlossen. Schau später noch mal vorbei.';

  @override
  String get storeNoPlans => 'Gerade sind keine Tarife im Angebot.';

  @override
  String get storeRetry => 'Erneut versuchen';

  @override
  String get storeBuy => 'Kaufen';

  @override
  String get storeRenew => 'Verlängern';

  @override
  String storeGb(String gb) {
    return '$gb GB';
  }

  @override
  String get storeUnlimitedData => 'Unbegrenztes Datenvolumen';

  @override
  String storeDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n Tage',
      one: '$n Tag',
    );
    return '$_temp0';
  }

  @override
  String get storeNoTimeLimit => 'Ohne Zeitlimit';

  @override
  String storeUsers(String n) {
    return '$n Geräte';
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
  String get storePayWith => 'Wie möchtest du bezahlen?';

  @override
  String get storeMethodCard => 'Karte zu Karte';

  @override
  String get storeMethodCardHint =>
      'Schick ein Foto des Belegs; aktiv nach kurzer Prüfung.';

  @override
  String get storeMethodUsdt => 'Tether (USDT · TRC20)';

  @override
  String get storeMethodUsdtHint =>
      'Wird automatisch aktiviert, sobald die Zahlung eingeht.';

  @override
  String get storeMyOrders => 'Meine Bestellungen';

  @override
  String get storeNoOrders => 'Noch keine Bestellungen.';

  @override
  String storeOrderTitle(String id) {
    return 'Bestellung $id';
  }

  @override
  String get storeOrderLabel => 'Tracking-Code';

  @override
  String get storeCardStep =>
      'Überweise genau diesen Betrag auf die Karte unten und schick dann ein Foto des Belegs.';

  @override
  String get storeAmount => 'Betrag';

  @override
  String get storeCardNumber => 'Kartennummer';

  @override
  String storeCardHolder(String name) {
    return 'Inhaber: $name';
  }

  @override
  String storeCardBank(String bank) {
    return 'Bank: $bank';
  }

  @override
  String get storeCopy => 'Kopieren';

  @override
  String get storeCopied => 'Kopiert';

  @override
  String get storeSendReceipt => 'Belegfoto auswählen';

  @override
  String get storeSending => 'Sende…';

  @override
  String get storeCancel => 'Bestellung stornieren';

  @override
  String get storeUsdtStep =>
      'Sende genau diesen USDT-Betrag im TRON-Netzwerk (TRC20) an die Adresse unten. Ein anderer Betrag oder ein anderes Netzwerk wird nicht erkannt.';

  @override
  String get storeWallet => 'Wallet-Adresse (TRC20)';

  @override
  String storeTimeLeft(String time) {
    return 'Verbleibende Zeit: $time';
  }

  @override
  String get storeWaitingPayment => 'Warte auf deine Zahlung…';

  @override
  String get storeReview =>
      'Beleg erhalten. Er wird geprüft; diese Seite aktualisiert sich von selbst.';

  @override
  String get storePaid => 'Zahlung bestätigt. Dein Abo wird erstellt…';

  @override
  String get storeFailed =>
      'Zahlung bestätigt, aber das Abo konnte nicht erstellt werden. Der Support wurde informiert und kümmert sich darum; diese Seite aktualisiert sich von selbst.';

  @override
  String get storeDone => 'Dein Abo ist aktiv!';

  @override
  String get storeDoneBody =>
      'Es wurde zur App hinzugefügt und ausgewählt. Bewahr den Link unten sicher auf: Das ist dein Abo.';

  @override
  String get storeRenewDone => 'Verlängert!';

  @override
  String get storeRenewDoneBody =>
      'Das Datenvolumen und die Tage wurden deinem Abo hinzugefügt; der Link hat sich nicht geändert.';

  @override
  String get storeNotAddedYet =>
      'Es konnte noch nicht zur App hinzugefügt werden; es wird automatisch erneut versucht.';

  @override
  String get storeYourLink => 'Dein Abo-Link';

  @override
  String get storeGoHome => 'Zur Startseite';

  @override
  String storeRejected(String reason) {
    return 'Die Zahlung wurde nicht akzeptiert: $reason';
  }

  @override
  String get storeReasonReceipt => 'der Beleg ist ungültig.';

  @override
  String get storeReasonAmount => 'der Betrag war falsch.';

  @override
  String get storeReasonOther => 'bitte wende dich an den Support.';

  @override
  String get storeExpired => 'Die Zeit für diese Bestellung ist abgelaufen.';

  @override
  String get storeCanceled => 'Diese Bestellung wurde storniert.';

  @override
  String get storeNewOrder => 'Neue Bestellung';

  @override
  String get storeSupport => 'Support';

  @override
  String get storeStPending => 'Warte auf Zahlung';

  @override
  String get storeStReview => 'Wird geprüft';

  @override
  String get storeStPaid => 'Bezahlt';

  @override
  String get storeStDone => 'Erledigt';

  @override
  String get storeStFailed => 'Wird behoben';

  @override
  String get storeStRejected => 'Nicht akzeptiert';

  @override
  String get storeStCanceled => 'Storniert';

  @override
  String get storeStExpired => 'Abgelaufen';

  @override
  String get storeErrNetwork =>
      'Der Shop ist nicht erreichbar. Prüf deine Internetverbindung und versuch es erneut.';

  @override
  String get storeErrSignature =>
      'Die Antwort des Shops konnte nicht verifiziert werden und wurde daher ignoriert.';

  @override
  String get storeErrTooMany =>
      'Du hast zu viele offene Bestellungen. Schließ zuerst eine ab oder storniere sie.';

  @override
  String get storeErrUnavailable =>
      'Dieser Tarif oder diese Zahlungsart ist nicht mehr verfügbar.';

  @override
  String get storeErrReceipt => 'Wähl ein JPG- oder PNG-Foto unter 5 MB.';

  @override
  String get storeErrOrderClosed => 'Diese Bestellung ist nicht mehr offen.';

  @override
  String get storeErrBlocked =>
      'Von diesem Gerät aus ist kein Kauf möglich. Bitte wende dich an den Support.';

  @override
  String storeErrGeneric(String code) {
    return 'Etwas ist schiefgelaufen ($code).';
  }

  @override
  String get errBlocked =>
      'Der Server antwortet nicht mehr. Der Kill-Switch blockiert das Internet, damit nichts durchsickert; tippe, um die Verbindung zu trennen.';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get netReconnectNeeded =>
      'Einstellungen geändert. Verbinde dich neu, um sie zu übernehmen.';

  @override
  String get netReconnect => 'Neu verbinden';

  @override
  String get routingMode => 'Modus';

  @override
  String get routingGlobal => 'Global';

  @override
  String get routingGlobalBody =>
      'Alles läuft über das VPN (außer deinem lokalen Netzwerk).';

  @override
  String get routingSmart => 'Smart (Iran direkt)';

  @override
  String get routingSmartBody =>
      'Iranische Seiten und IPs gehen direkt, alles andere über das VPN.';

  @override
  String get routingDirect => 'Direkt';

  @override
  String get routingDirectBody =>
      'Alles geht direkt; nur deine \"VPN\"-Regeln nutzen das VPN.';

  @override
  String get routingProfile => 'Profil';

  @override
  String get routingDefaultProfile => 'Standard';

  @override
  String get routingNewProfile => 'Neues Profil';

  @override
  String get routingProfileName => 'Profilname';

  @override
  String get routingRename => 'Umbenennen';

  @override
  String get routingDeleteProfile => 'Profil löschen';

  @override
  String get routingBlockAds => 'Werbung blockieren';

  @override
  String get routingBlockAdsBody =>
      'Bekannte Werbe- und Tracker-Domains werden blockiert.';

  @override
  String get routingRules => 'Regeln (oben = zuerst)';

  @override
  String get routingNoRules =>
      'Noch keine Regeln. Regeln gelten vor dem Modus; die erste passende Regel entscheidet.';

  @override
  String get routingWhy => 'Warum? (Adresse prüfen)';

  @override
  String get ruleAdd => 'Regel hinzufügen';

  @override
  String get ruleEdit => 'Regel bearbeiten';

  @override
  String get ruleType => 'Typ';

  @override
  String get ruleActionLabel => 'Senden über';

  @override
  String get ruleSave => 'Speichern';

  @override
  String get ruleDelete => 'Regel löschen';

  @override
  String get ruleValueInvalid =>
      'Dieser Wert ist für den gewählten Typ ungültig.';

  @override
  String get ruleProxy => 'VPN';

  @override
  String get ruleDirect => 'Direkt';

  @override
  String get ruleBlock => 'Blockieren';

  @override
  String get ruleTypeDomain => 'Exakte Domain';

  @override
  String get ruleTypeSuffix => 'Domain + Subdomains';

  @override
  String get ruleTypeKeyword => 'Domain-Stichwort';

  @override
  String get ruleTypeCidr => 'IP / Bereich';

  @override
  String get ruleTypeIran => 'Iranische Seiten und IPs (Liste)';

  @override
  String get ruleTypeAds => 'Werbung (Liste)';

  @override
  String get whyHint => 'z. B. digikala.com oder 8.8.8.8';

  @override
  String get whyCheck => 'Prüfen';

  @override
  String get whyLan => 'Lokales Netzwerk: immer direkt.';

  @override
  String get whyIpv6Off =>
      'IPv6 ist ausgeschaltet, daher wird es blockiert (es geht nie am VPN vorbei).';

  @override
  String whyRule(int n, String rule) {
    return 'Regel $n: $rule';
  }

  @override
  String whyAds(String entry) {
    return 'Auf der Werbeliste ($entry).';
  }

  @override
  String whyIranSite(String entry) {
    return 'Iranische Seite ($entry): Der Smart-Modus schickt sie direkt.';
  }

  @override
  String whyIranIp(String entry) {
    return 'Iranische IP ($entry): Der Smart-Modus schickt sie direkt.';
  }

  @override
  String get whyGlobal =>
      'Keine Regel passt: Der globale Modus schickt alles über das VPN.';

  @override
  String get whySmartRest =>
      'Nicht iranisch und keine Regel passt: über das VPN.';

  @override
  String get whyDirectMode =>
      'Keine Regel passt: Der Direkt-Modus schickt es direkt.';

  @override
  String get appsTitle => 'Apps (Split-Tunnel)';

  @override
  String get appsModeOff => 'Alle Apps nutzen das VPN';

  @override
  String appsIncludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nur $count Apps nutzen das VPN',
      one: 'Nur 1 App nutzt das VPN',
    );
    return '$_temp0';
  }

  @override
  String appsExcludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Apps umgehen das VPN',
      one: '1 App umgeht das VPN',
    );
    return '$_temp0';
  }

  @override
  String get appsOff => 'Aus';

  @override
  String get appsInclude => 'Nur diese';

  @override
  String get appsExclude => 'Alle außer diesen';

  @override
  String get appsOffBody =>
      'Jede App nutzt das VPN (und deine Routing-Regeln).';

  @override
  String get appsIncludeBody =>
      'Nur die Apps, die du anhakst, nutzen das VPN; alle anderen gehen direkt.';

  @override
  String get appsExcludeBody =>
      'Die Apps, die du anhakst, nutzen nie das VPN (z. B. Banking-Apps); alle anderen schon.';

  @override
  String get appsIranPreset => 'Iranische Apps hinzufügen';

  @override
  String appsIranAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Apps hinzugefügt',
      one: '1 App hinzugefügt',
      zero: 'Keine iranische App gefunden',
    );
    return '$_temp0';
  }

  @override
  String get appsIranNote =>
      'Eine fertige, bearbeitbare Liste (bekannte iranische Apps und Pakete, die mit \"ir.\" beginnen). Prüf sie und entferne den Haken bei allem, was über das VPN laufen soll. Manche Banking-Apps erkennen jedes VPN, auch wenn ihr eigener Datenverkehr direkt geht.';

  @override
  String get appsSearch => 'Apps suchen';

  @override
  String get appsShowSystem => 'System-Apps anzeigen';

  @override
  String get appsLoadFailed => 'Die App-Liste konnte nicht gelesen werden.';

  @override
  String get dnsRemote => 'DNS-Server';

  @override
  String get dnsRemoteBody =>
      'Beantwortet jeden Namen, der über das VPN geht. Auch die Anfrage selbst geht über das VPN.';

  @override
  String get dnsCustom => 'Eigener';

  @override
  String get dnsCustomAddress => 'Eigene Adresse';

  @override
  String get dnsInvalid => 'Nutze https://…, tls://… oder eine IP-Adresse.';

  @override
  String get dnsDirect => 'DNS für direkte Seiten';

  @override
  String get dnsDirectBody =>
      'Wird im Smart-Modus für iranische Seiten und für deine \"Direkt\"-Regeln genutzt. Leer = das DNS des Handys.';

  @override
  String get dnsDirectAddress => 'Adresse (optional)';

  @override
  String get dnsDirectHint => 'leer = DNS des Handys';

  @override
  String get dnsFakeIp => 'FakeIP';

  @override
  String get dnsFakeIpBody =>
      'Antwortet sofort mit einer Platzhalter-Adresse und löst den Namen auf dem Server auf. Schneller, aber manche Apps mögen das nicht.';

  @override
  String get dnsCacheNote =>
      'Der DNS-Cache wird bei jedem Verbinden geleert; verbinde dich neu, um ihn zu löschen.';

  @override
  String get connTitle => 'Verbindung und Kill-Switch';

  @override
  String get killSwitchOn => 'Kill-Switch an';

  @override
  String get killSwitchOff => 'Kill-Switch aus';

  @override
  String get killSwitchBody =>
      'Wenn der Server nicht mehr antwortet, bleibt der Tunnel aktiv und blockiert den Datenverkehr, statt das Handy ungeschützt ins Internet zu lassen.';

  @override
  String get alwaysOnTitle => 'Durchgehend aktives VPN (Android)';

  @override
  String get alwaysOnBody =>
      'Für vollen Schutz öffne die VPN-Einstellungen von Android, tippe auf das Zahnrad neben dieser App und schalte \"Durchgehend aktives VPN\" und \"Verbindungen ohne VPN blockieren\" ein. Android startet dann nach einem Neustart die letzte Verbindung und blockiert alles, solange das VPN nicht läuft. Nur Android kann das einschalten.';

  @override
  String get alwaysOnFailed =>
      'Dieses Handy hat die VPN-Einstellungen nicht geöffnet. Du findest sie unter Einstellungen > Netzwerk > VPN.';

  @override
  String get connIpv6 => 'IPv6';

  @override
  String get connIpv6Allow => 'Erlauben';

  @override
  String get connIpv6Prefer => 'Bevorzugen';

  @override
  String get connIpv6Off => 'Aus';

  @override
  String get connIpv6Body =>
      '\"Aus\" blockiert IPv6 im Tunnel; es geht nie am VPN vorbei.';

  @override
  String get connStack => 'TUN-Stack';

  @override
  String get connStackBody =>
      'mixed ist für die meisten Handys die beste Wahl; probier einen anderen nur, wenn manche Apps Probleme machen.';

  @override
  String connMtu(String value) {
    return 'MTU: $value';
  }

  @override
  String get connSniff => 'Seitennamen erkennen';

  @override
  String get connSniffBody =>
      'Liest den Seitennamen aus der Verbindung, damit Namensregeln immer greifen.';

  @override
  String get connLan => 'Lokales Netzwerk direkt';

  @override
  String get connLanBody =>
      'Router-Seite, Drucker und andere lokale Geräte laufen nie über das VPN.';

  @override
  String get connReset => 'Auf Standard zurücksetzen';

  @override
  String get leakTitle => 'Leak-Test';

  @override
  String get leakIntroOn =>
      'Prüft, was Websites gerade sehen: deine öffentliche IP, welche DNS-Server für dich antworten und ob IPv6 am VPN vorbeigeht.';

  @override
  String get leakIntroOff =>
      'Du bist nicht verbunden: Der Test zeigt dein normales Internet, ohne VPN.';

  @override
  String get leakRun => 'Test starten';

  @override
  String get leakRunning => 'Teste…';

  @override
  String get leakIp => 'Öffentliche IP';

  @override
  String get leakDns => 'DNS-Leak';

  @override
  String get leakIpv6 => 'IPv6-Leak';

  @override
  String get leakOk => 'Kein Leak';

  @override
  String get leakFound => 'Leak';

  @override
  String get leakNoIpv6 => 'Kein IPv6';

  @override
  String get leakUnknown => 'Unbekannt (der Testdienst hat nicht geantwortet)';

  @override
  String get leakSources =>
      'Quellen: 1.1.1.1/cdn-cgi/trace (IP), bash.ws (DNS), Cloudflare über IPv6. Ein DNS-Server oder IPv6 im Iran während der Verbindung gilt als Leak.';

  @override
  String homeFallback(String from, String to) {
    return '$from hat nicht geantwortet; jetzt wird $to genutzt.';
  }

  @override
  String get antiTitle => 'Anti-Zensur';

  @override
  String get antiAuto => 'Automatisch (empfohlen)';

  @override
  String get antiAutoBody =>
      'Ausweichen auf einen anderen Server an; alles andere wie in der Konfig.';

  @override
  String get antiShowOptions => 'Alle Optionen anzeigen';

  @override
  String get antiFragment => 'TLS-Fragment';

  @override
  String get antiFragmentBody =>
      'Teilt die erste TLS-Nachricht in kleine Stücke, was manche SNI-Filter umgeht. Kann etwas langsamer sein.';

  @override
  String get antiFingerprint => 'TLS-Fingerprint (uTLS)';

  @override
  String get antiFingerprintLink => 'Aus der Konfig';

  @override
  String get antiMux => 'Multiplex (Mux)';

  @override
  String get antiMuxBody =>
      'Mehrere Verbindungen in einer. Nur für sing-box-Server: 3x-ui-Server (Xray) unterstützen das nicht und verbinden sich dann nicht.';

  @override
  String get cleanIpTitle => 'Saubere IP finden';

  @override
  String get cleanIpBody =>
      'Für Konfigs hinter Cloudflare: testet bis zu 200 zufällige Cloudflare-Adressen mit dem Namen dieser Konfig (TLS + eine kleine Anfrage) und listet die schnellsten auf. Läuft nur, wenn du es startest, bei ausgeschaltetem VPN; die Ergebnisse bleiben auf diesem Handy.';

  @override
  String get cleanIpDisconnectFirst =>
      'Trenne zuerst die Verbindung: Über das VPN würde der Scan den falschen Weg messen.';

  @override
  String get cleanIpStart => 'Scan starten';

  @override
  String get cleanIpStop => 'Stopp';

  @override
  String cleanIpProgress(String done, String total, String found) {
    return '$done / $total getestet · $found funktionieren';
  }

  @override
  String get cleanIpNone =>
      'Keine funktionierende Adresse gefunden. Versuch es später oder in einem anderen Netzwerk erneut.';

  @override
  String cleanIpMs(String ms) {
    return '$ms ms';
  }

  @override
  String get cleanIpUse => 'Nutzen';

  @override
  String cleanIpAdded(String ip) {
    return 'Als neuer Server mit $ip hinzugefügt.';
  }

  @override
  String get statsRefresh => 'Aktualisieren';

  @override
  String get statsNow => 'Diese Verbindung';

  @override
  String get statsFailed => 'Die Statistik konnte nicht gelesen werden.';

  @override
  String get statsToday => 'Heute';

  @override
  String get stats7 => '7 Tage';

  @override
  String get stats30 => '30 Tage';

  @override
  String get statsDaily => 'Letzte 14 Tage';

  @override
  String get statsDailyNote =>
      'Vom Core gezählt (aller Datenverkehr durch den Tunnel). Datenverkehr bei geschlossener App wird beim nächsten Öffnen hinzugefügt.';

  @override
  String get statsServers => 'Pro Server (30 Tage)';

  @override
  String get statsEmpty =>
      'Noch nichts gezählt. Verbinde dich und nutze das Internet.';

  @override
  String get statsAutoServer => 'Automatisch';

  @override
  String get statsDeletedServer => 'Gelöschter Server';

  @override
  String get statsSessions => 'Verbindungen';

  @override
  String statsDuration(String minutes) {
    return '$minutes Min.';
  }

  @override
  String get statsRunning => 'jetzt verbunden';

  @override
  String get statsReset => 'Statistik zurücksetzen';

  @override
  String get statsResetConfirm =>
      'Alle Datenverkehrsstatistiken löschen? Das kann nicht rückgängig gemacht werden.';

  @override
  String statsDown(String size) {
    return 'Download $size';
  }

  @override
  String statsUp(String size) {
    return 'Upload $size';
  }

  @override
  String get backupBody =>
      'Speichert deine Server, Abo-Links und Einstellungen in einer Datei, verschlüsselt mit einer Passphrase deiner Wahl. Ohne die Passphrase kann niemand (nicht einmal du) sie öffnen. Beim Wiederherstellen wird zum Vorhandenen hinzugefügt.';

  @override
  String get backupCreate => 'Verschlüsseltes Backup erstellen';

  @override
  String get backupPassword => 'Passphrase';

  @override
  String get backupPassword2 => 'Passphrase wiederholen';

  @override
  String get backupPassNote =>
      'Mindestens 8 Zeichen. Schreib sie auf: Sie kann nicht wiederhergestellt werden.';

  @override
  String get backupPassShort => 'Die Passphrase braucht mindestens 8 Zeichen.';

  @override
  String get backupPassMismatch =>
      'Die beiden Passphrasen stimmen nicht überein.';

  @override
  String get backupSaved => 'Backup gespeichert.';

  @override
  String get backupCancelled => 'Nicht gespeichert.';

  @override
  String get backupRestore => 'Wiederherstellen';

  @override
  String get backupChooseFile => 'Backup-Datei auswählen';

  @override
  String backupRestored(int servers, int subs, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '; $failed Abos konnten gerade nicht geladen werden.',
      zero: '.',
    );
    return 'Wiederhergestellt: $servers Server, $subs Abos$_temp0';
  }

  @override
  String get backupWrongPass => 'Falsche Passphrase.';

  @override
  String get backupTooNew =>
      'Dieses Backup stammt aus einer neueren App-Version. Aktualisiere zuerst die App.';

  @override
  String get backupNotBackup => 'Das ist keine Backup-Datei dieser App.';

  @override
  String get backupFailed => 'Beim Backup ist etwas schiefgelaufen.';

  @override
  String get secLock => 'App-Sperre';

  @override
  String get secLockBody =>
      'Fragt beim Öffnen der App und nach 30 Sekunden Abwesenheit nach Fingerabdruck, Gesicht oder Handy-PIN.';

  @override
  String get secLockTitle => 'VPN-App entsperren';

  @override
  String get secLockFailed =>
      'Konnte nicht eingeschaltet werden: Das Handy braucht eine Displaysperre, und die Prüfung muss klappen.';

  @override
  String get secScreen => 'Screenshots blockieren';

  @override
  String get secScreenBody =>
      'Keine Screenshots oder Bildschirmaufnahmen der App, und ihre Vorschau in den letzten Apps bleibt leer (schützt Links und Kartennummern).';

  @override
  String get secBoot => 'Beim Start des Handys verbinden';

  @override
  String get secBootBody =>
      'Nutzt die letzte Verbindung. Braucht vorher einmal eine normale Verbindung. \"Durchgehend aktives VPN\" in Android ist die stärkere Option.';

  @override
  String get secLocked => 'Die App ist gesperrt';

  @override
  String get secUnlock => 'Entsperren';

  @override
  String get settingsRoutingBody => 'Smart-Modus, Regeln, Werbeblocker';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get subsEdit => 'Bearbeiten';

  @override
  String get subsEditTitle => 'Abo bearbeiten';

  @override
  String get subsName => 'Name';

  @override
  String subsNameHint(String name) {
    return 'Leer lassen für den Namen des Panels: $name';
  }

  @override
  String get subsLink => 'Abo-Link';

  @override
  String get subsLinkBody =>
      'Ein neuer Link wird zuerst geladen. Funktioniert er nicht, bleibt alles unverändert.';

  @override
  String get subsSaved => 'Gespeichert';

  @override
  String subsDeleteConfirm(String name) {
    return 'Abo „$name“ und alle seine Server löschen?';
  }

  @override
  String get subsDuplicate => 'Dieser Link ist schon hinzugefügt.';

  @override
  String get serversManage => 'Verwalten';

  @override
  String get serverRename => 'Umbenennen';

  @override
  String serverDeleteConfirm(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get profilesTitle => 'OpenVPN und WireGuard';

  @override
  String get profilesIntro =>
      'Importiere eine .ovpn- (OpenVPN) oder .conf-Datei (WireGuard). Das gewählte Profil verbindet sich über den Knopf auf dem Startbildschirm.';

  @override
  String get profilesImport => 'Datei importieren';

  @override
  String get profilesPaste => 'Text oder Link einfügen';

  @override
  String get profilesEmpty =>
      'Noch keine Profile. Importiere die Datei von deinem Anbieter oder Admin.';

  @override
  String profilesAdded(String name) {
    return '„$name“ hinzugefügt und ausgewählt.';
  }

  @override
  String get profilesLogin => 'Benutzername und Passwort';

  @override
  String get profilesLoginBody =>
      'Dieses OpenVPN-Profil verlangt Benutzername und Passwort (die von deinem Anbieter).';

  @override
  String get profilesUsername => 'Benutzername';

  @override
  String get profilesPassword => 'Passwort';

  @override
  String get profilesErrNotVpn =>
      'Das ist keine OpenVPN- oder WireGuard-Datei. Nötig ist eine .ovpn- oder .conf-Datei.';

  @override
  String profilesErrFileRef(String file) {
    return 'Diese Datei verweist auf eine separate Datei „$file“. Besorge eine Datei mit den Zertifikaten darin (inline).';
  }

  @override
  String get profilesErrTap => 'TAP-Modus wird nicht unterstützt, nur TUN.';

  @override
  String get profilesErrNoRemote =>
      'In der Datei fehlt die Serveradresse (remote).';

  @override
  String get profilesErrNoCa =>
      'In der Datei fehlt das Serverzertifikat (<ca>).';

  @override
  String get profilesErrPkcs12 =>
      'PKCS#12 wird nicht unterstützt; besorge eine Datei mit Text-Zertifikaten (PEM).';

  @override
  String profilesErrWgMissing(String field) {
    return 'In der WireGuard-Datei fehlt „$field“.';
  }

  @override
  String profilesErrWgKey(String field) {
    return 'Der Schlüssel „$field“ in der WireGuard-Datei ist ungültig.';
  }

  @override
  String get profilesErrAmnezia =>
      'Das ist eine AmneziaWG-Datei; sie wird noch nicht unterstützt.';

  @override
  String get profilesErrBig => 'Die Datei ist zu groß für ein VPN-Profil.';

  @override
  String get profilesHint =>
      'Dateien von MikroTik, Panels und WireGuard-Apps funktionieren direkt. Zertifikate müssen in der Datei stehen.';

  @override
  String get logsTitle => 'Verbindungsprotokoll';

  @override
  String get logsRowBody =>
      'Was beim Verbinden passiert ist; für den Support kopieren';

  @override
  String get advDetailedLog => 'Ausführliches Protokoll';

  @override
  String get advDetailedLogBody =>
      'Schreibt jede Verbindung (Seitenadressen) ins Kern-Protokoll. Nur zur Fehlersuche einschalten; gilt ab der nächsten Verbindung.';

  @override
  String get advBattery => 'Akku';

  @override
  String get advBackground => 'Im Hintergrund laufen';

  @override
  String get advBackgroundOk =>
      'Erlaubt: Android schickt das VPN nicht schlafen.';

  @override
  String get advBackgroundLimited =>
      'Eingeschränkt: Android kann das VPN zum Akkusparen beenden.';

  @override
  String get advBackgroundAllow => 'Erlauben';

  @override
  String get advSamsungHint =>
      'Samsung: Auch Einstellungen > Akku > Hintergrundnutzungslimits prüfen und die App nicht unter „Inaktive Apps“ oder „Apps in Tiefschlaf“ lassen.';

  @override
  String get advMotion => 'Animation des Startbildschirms';

  @override
  String get advMotionFull => 'Voll';

  @override
  String get advMotionSaver => 'Sparsam';

  @override
  String get advMotionOff => 'Aus';

  @override
  String get advMotionFullBody =>
      'Alles bewegt sich, auch während der Verbindung.';

  @override
  String get advMotionSaverBody =>
      'Bewegt sich nur beim Verbinden; danach steht das Bild still (weniger Akku).';

  @override
  String get advMotionOffBody => 'Keine Bewegung.';

  @override
  String get advOpenWifi => 'Bei WLAN ohne Passwort verbinden';

  @override
  String get advOpenWifiBody =>
      'Öffentliches WLAN (Cafés, Flughäfen) ist leicht abzuhören. Verbindet sich das Handy damit, startet die letzte Verbindung von selbst, auch bei geschlossener App. Ab Android 12, ohne Standortberechtigung.';

  @override
  String get advOpenWifiNeedsBattery =>
      'Hintergrundbetrieb (oben) erlauben, sonst lässt Android die geschlossene App evtl. nicht verbinden.';

  @override
  String get logsBody =>
      'Bleibt auf diesem Handy. Kann Server- und Seitenadressen enthalten. Zum Senden an den Support kopieren oder speichern.';

  @override
  String get logsApp => 'App';

  @override
  String get logsCore => 'Kern';

  @override
  String get logsEmpty => 'Noch nichts. Einmal verbinden, dann erneut ansehen.';

  @override
  String get logsRefresh => 'Aktualisieren';

  @override
  String get logsCopy => 'Kopieren';

  @override
  String get logsCopied => 'Protokoll kopiert';

  @override
  String get logsSave => 'Als Datei speichern';

  @override
  String get logsSaved => 'Gespeichert';

  @override
  String get logsClear => 'Leeren';

  @override
  String get logsClearConfirm => 'Protokoll leeren?';

  @override
  String get logsCrash => 'Absturz';

  @override
  String get settingsProtocols => 'Protokoll-Einstellungen';

  @override
  String get settingsProtocolsBody => 'WireGuard, OpenVPN, Hysteria2, TUIC';

  @override
  String get settingsShare => 'Proxy teilen';

  @override
  String get settingsShareBody =>
      'Andere Geräte in deinem WLAN oder Hotspot nutzen dieses VPN';

  @override
  String get protoIntro =>
      'Diese ersetzen für alle Server dieses Typs die Werte aus Datei oder Link. „Wie in der Datei“ ändert nichts. Gilt ab der nächsten Verbindung.';

  @override
  String get protoAsFile => 'Wie in der Datei';

  @override
  String get protoWgMtu => 'MTU';

  @override
  String get protoWgMtuBody =>
      'Kleiner (1280) hilft, wenn Seiten im Mobilnetz hängen.';

  @override
  String get protoWgKeepalive => 'Keepalive';

  @override
  String get protoWgKeepaliveBody =>
      'Hält die Verbindung hinter dem NAT des Anbieters offen; 25 s ist üblich.';

  @override
  String get protoOff => 'Aus';

  @override
  String protoSeconds(String n) {
    return '$n s';
  }

  @override
  String get protoOvpnTls => 'Minimale TLS-Version';

  @override
  String get protoOvpnTlsBody =>
      'Alte Router (MikroTik RouterOS 6) brauchen evtl. TLS 1.0.';

  @override
  String get protoOvpnLegacy => 'Alte Zertifikate akzeptieren';

  @override
  String get protoOvpnLegacyBody =>
      'Für Router mit SHA-1-/MD5-Zertifikaten oder kurzen Schlüsseln. Weniger sicher; nur wenn die Verbindung am Zertifikat scheitert.';

  @override
  String get protoHy2Down => 'Download (Mbit/s)';

  @override
  String get protoHy2Up => 'Upload (Mbit/s)';

  @override
  String get protoHy2Body =>
      'Deine echte Leitungsgeschwindigkeit (Brutal). Zu hoch macht es schlechter; „Automatisch“ nutzt BBR.';

  @override
  String get protoAuto => 'Automatisch';

  @override
  String get protoTuicCc => 'Staukontrolle';

  @override
  String get protoTuicUdp => 'UDP-Weiterleitung';

  @override
  String get protoOthers =>
      'VLESS, VMess, Trojan, Shadowsocks: TLS-Fingerprint, Fragment und Mux unter Einstellungen > Verbindung.';

  @override
  String get protoReset => 'Zurück zu den Dateiwerten';

  @override
  String get androidQuick => 'Schnellzugriff';

  @override
  String get androidTile => 'Schnelleinstellungs-Kachel';

  @override
  String get androidTileBody => 'Verbinden / trennen im Benachrichtigungsfeld.';

  @override
  String get androidWidget => 'Startbildschirm-Widget';

  @override
  String get androidWidgetBody =>
      'Status und Verbinden-Knopf auf dem Startbildschirm.';

  @override
  String get androidShortcut => 'Verbinden-Verknüpfung';

  @override
  String get androidShortcutBody =>
      'Ein Symbol auf dem Startbildschirm, das verbindet oder trennt.';

  @override
  String get androidAdd => 'Hinzufügen';

  @override
  String get androidAdded => 'Hinzugefügt';

  @override
  String get androidAlready => 'Schon hinzugefügt';

  @override
  String get androidAsked => 'Im Fenster von Android bestätigen';

  @override
  String get androidUnsupported =>
      'Dieses Handy lässt Apps das nicht hinzufügen; bitte manuell (Startbildschirm lange drücken oder Schnellzugriff bearbeiten).';

  @override
  String get androidAlwaysOnBody =>
      'Android startet das VPN selbst und kann Internet ohne VPN sperren: System-VPN-Seite öffnen, dann das Zahnrad dieser App.';

  @override
  String get androidNotifications => 'Benachrichtigungen';

  @override
  String get androidNotificationsBody =>
      'Die Verbindungsbenachrichtigung (Android braucht sie während der Verbindung).';

  @override
  String get notifSpeeds => 'Live-Geschwindigkeit anzeigen';

  @override
  String get notifSpeedsBody =>
      'Zeigt die aktuelle Upload- und Download-Geschwindigkeit in der Verbindungsbenachrichtigung. Der Kern meldet dann im Hintergrund alle paar Sekunden den Datenverkehr, was etwas Akku verbraucht.';

  @override
  String get shareIntro =>
      'Während der Verbindung können andere Geräte im selben WLAN oder im Hotspot dieses Handys dieses VPN als Proxy nutzen (SOCKS5 und HTTP auf einem Port). Im WLAN-Proxy oder in der App des Geräts eintragen.';

  @override
  String get shareOn => 'Verbindung teilen';

  @override
  String get sharePort => 'Port';

  @override
  String get sharePassword => 'Benutzername und Passwort';

  @override
  String get sharePasswordBody =>
      'Dringend empfohlen: ohne kann jeder im Netz dein VPN nutzen.';

  @override
  String get shareAddresses => 'Adressen für das andere Gerät';

  @override
  String get shareNoAddress =>
      'Mit WLAN verbinden oder Hotspot einschalten, um die Adresse zu sehen.';

  @override
  String get shareNewPassword => 'Neues Passwort';

  @override
  String get shareReconnected => 'Neu verbinden mit den neuen Einstellungen.';

  @override
  String get shareWarn =>
      'Der Verkehr anderer Geräte läuft über dieses Handy und verbraucht dein Abo-Datenvolumen.';

  @override
  String get errWgNoHandshake =>
      'Der WireGuard-Server hat nie geantwortet (kein Handshake). Meist blockiert das Netz WireGuard, oder die Datei ist veraltet (Server / Schlüssel geändert). Teste dieselbe Datei in diesem Netz in der offiziellen WireGuard-App.';

  @override
  String get errWgNoTraffic =>
      'WireGuard hat den Server erreicht (Handshake ok), aber es kommt kein Verkehr zurück. Address / AllowedIPs der Datei oder das Internet des Servers prüfen.';

  @override
  String get errWgNeedDetail =>
      'WireGuard kam nicht durch. Einstellungen > Erweitert > Ausführliches Protokoll einschalten und erneut verbinden: dann sieht die App, ob der Server antwortet.';

  @override
  String get errOvpnAuth =>
      'Der OpenVPN-Server hat den Benutzernamen oder das Passwort abgelehnt. Prüfe sie (Profil bearbeiten) oder frage deinen Anbieter.';

  @override
  String get errOvpnNoResponse =>
      'Der OpenVPN-Server antwortet nicht rechtzeitig. Das Netz blockiert vielleicht OpenVPN, oder Adresse / Port in der Datei sind falsch, oder der Server ist aus.';

  @override
  String get errOvpnTls =>
      'Der sichere Handshake mit dem OpenVPN-Server ist fehlgeschlagen (Zertifikat, TLS-Version oder Schlüssel). Die Datei ist vielleicht veraltet oder nicht für diesen Server gemacht.';

  @override
  String get errOvpnTun =>
      'Das Telefon konnte die vom Server verlangte VPN-Schnittstelle nicht erstellen. Trenne andere VPN-Apps und versuche es erneut.';

  @override
  String get errOvpnCipher =>
      'Server und dieses Profil haben keine gemeinsame Datenkanal-Verschlüsselung (der Server meldet das manchmal als \"Anmeldung fehlgeschlagen\"). Prüfe die Zeilen cipher / data-ciphers im Profil oder die Servereinstellungen.';

  @override
  String get errOvpnConfig =>
      'Die OpenVPN-Engine hat dieses Profil nicht akzeptiert. Den genauen Grund zeigt das Verbindungsprotokoll.';

  @override
  String get errOvpnEngine =>
      'Die OpenVPN-Engine ist eingeschaltet, aber nicht Teil dieser App-Version. Installiere eine Version, die sie enthält.';

  @override
  String get navShop => 'Shop';

  @override
  String get addSheetTitle => 'Hinzufügen';

  @override
  String get addSheetClipboard => 'Aus der Zwischenablage';

  @override
  String get addSheetClipboardBody =>
      'Fügt den kopierten Link oder die Konfiguration hinzu';

  @override
  String get addSheetUrl => 'Per Adresse hinzufügen';

  @override
  String get addSheetUrlBody =>
      'Abo-Link oder einzelner Link (vless://, wireguard://…)';

  @override
  String get addSheetQr => 'QR-Code scannen';

  @override
  String get addSheetQrBody => 'Mit der Kamera oder aus einem Bild';

  @override
  String get addSheetFile => 'Datei importieren';

  @override
  String get addSheetFileBody => '.json · .conf · .ovpn · .txt';

  @override
  String get addSheetManual => 'Konfiguration von Hand erstellen';

  @override
  String get addSheetManualBody =>
      'Schritt-für-Schritt-Formular für die unterstützten Protokolle';

  @override
  String get addClipboardEmpty => 'Die Zwischenablage ist leer.';

  @override
  String get manualTitle => 'Manuelle Konfiguration';

  @override
  String get manualIntro =>
      'Deine Eingaben werden zu einem normalen Link und vor dem Speichern wie ein eingefügter geprüft.';

  @override
  String get manualProtocol => 'Protokoll';

  @override
  String get manualName => 'Name (optional)';

  @override
  String get manualHost => 'Serveradresse';

  @override
  String get manualPort => 'Port';

  @override
  String get manualUuid => 'UUID';

  @override
  String get manualPassword => 'Passwort';

  @override
  String get manualMethod => 'Verschlüsselung';

  @override
  String get manualSecurity => 'Sicherheit';

  @override
  String get manualNone => 'Keine';

  @override
  String get manualSni => 'SNI (Servername)';

  @override
  String get manualFingerprint => 'Fingerprint (optional)';

  @override
  String get manualPublicKey => 'REALITY-Public-Key';

  @override
  String get manualShortId => 'Short ID';

  @override
  String get manualTransport => 'Transport';

  @override
  String get manualPath => 'Pfad';

  @override
  String get manualHostHeader => 'Host-Header (optional)';

  @override
  String get manualServiceName => 'gRPC-Dienstname';

  @override
  String get manualVision => 'XTLS Vision (flow)';

  @override
  String get manualInsecure => 'Ungültiges Zertifikat erlauben';

  @override
  String get manualInsecureBody =>
      'Nur für eigene Testserver: jeder dazwischen könnte mitlesen.';

  @override
  String get manualNeedPassword => 'Gib das Passwort ein.';

  @override
  String get shopSoonTitle => 'Der Shop ist noch nicht offen';

  @override
  String get shopSoonBody =>
      'Anmeldung, Abo-Verwaltung und Kauf kommen mit einem späteren Update. Bis dahin kannst du eigene Konfigurationen oder Abos mit + hinzufügen.';

  @override
  String get shopReadyTitle => 'Kaufen oder verlängern';

  @override
  String get shopReadyBody =>
      'Tarife und Preise kommen von unserem Shop-Server; nach der Zahlung wird das Abo hinzugefügt.';

  @override
  String get shopAddOwn => 'Eigene Konfiguration hinzufügen';

  @override
  String get shopComing => 'Demnächst';

  @override
  String get shopComingLogin => 'Anmeldung';

  @override
  String get shopComingLoginBody => 'Mit Abo-Link oder Benutzername';

  @override
  String get shopComingManage => 'Verwalten und verlängern';

  @override
  String get shopComingManageBody =>
      'Restdaten und Tage, Verlängerung in der App';

  @override
  String get shopComingBuy => 'Tarif kaufen';

  @override
  String get shopComingBuyBody => 'Kartenüberweisung mit Freigabe oder USDT';

  @override
  String get homeRefreshSub => 'Abo aktualisieren';

  @override
  String get serversFilesGroup => 'WG/OVPN-Dateien';

  @override
  String get serversFastestNone => 'Kein Server dieser Gruppe hat geantwortet.';

  @override
  String serversFastestPicked(String name) {
    return 'Schnellster: $name';
  }

  @override
  String serversSubtitle(int servers, int groups) {
    return '$servers Server · $groups Gruppen';
  }

  @override
  String get serversSearch => 'Name, Protokoll oder Adresse suchen';

  @override
  String get commonClear => 'Leeren';

  @override
  String get serversAllProtocols => 'Alle';

  @override
  String get serversNoMatch => 'Keine Treffer.';

  @override
  String get serversUdpReady => 'UDP · bereit';

  @override
  String get settingsSearch => 'Einstellungen suchen, z. B. DNS';

  @override
  String get settingsModeSimple => 'Einfach';

  @override
  String get settingsNoMatch => 'Keine Einstellung gefunden.';

  @override
  String get settingsSimpleHint =>
      '„Einfach“ zeigt die täglichen Einstellungen. Wechsle zu „Erweitert“, um alle zu sehen; die Suche findet immer jede Einstellung.';

  @override
  String get groupAccount => 'Konto und Abonnement';

  @override
  String get groupAccountBody => 'Abos, Globus-Ursprung, Serverinfos';

  @override
  String get groupConnectionBody =>
      'Kill-Switch, Start beim Hochfahren, automatische Verbindung, Proxy teilen';

  @override
  String get groupRouting => 'Routing und DNS';

  @override
  String get groupRoutingBody => 'Routing-Modus, Tunnel pro App, DNS, IPv6';

  @override
  String get groupCores => 'Kerne und Protokolle';

  @override
  String get groupCoresBody =>
      'Kernlog, TUN-Optionen, Zensurumgehung, Protokolloptionen';

  @override
  String get groupAppearance => 'Darstellung und Sprache';

  @override
  String get groupAppearanceBody =>
      'Design, Sprache, Ziffern, Kalender, Animation';

  @override
  String get groupNotifications => 'Benachrichtigungen';

  @override
  String get groupNotificationsBody =>
      'Android-Benachrichtigungseinstellungen dieser App';

  @override
  String get groupSecurityBody => 'App-Sperre, Screenshot-Schutz, Datenschutz';

  @override
  String get groupData => 'Daten und Sicherung';

  @override
  String get groupDataBody =>
      'Verschlüsselte Sicherung, Wiederherstellung, Statistik';

  @override
  String get groupSupport => 'Support und Info';

  @override
  String get groupSupportBody => 'Kontakt, Verbindungslog, Lizenzen, Version';

  @override
  String get settingsEmptyGroup =>
      'Alles auf dieser Seite gehört zum Modus Erweitert. Schalte oben in den Einstellungen auf Erweitert.';

  @override
  String get settingsMoreAdvanced =>
      'Weitere Optionen erscheinen im Modus Erweitert.';

  @override
  String get settingsPrivacyBody => 'Was die App speichert und sendet';

  @override
  String get testUrlsTitle => 'Testadressen';

  @override
  String get testUrlsIntro =>
      'Nur zum Messen: echte Latenz über jeden Server und Ausgangs-IP / Land nach dem Verbinden. Nur http und https.';

  @override
  String get testUrlsDelay => 'Adresse für den Latenztest';

  @override
  String get testUrlsDelayHint =>
      'Sollte schnell mit einer leeren Seite antworten (z. B. 204).';

  @override
  String get testUrlsIp => 'Adresse für Ausgangs-IP und Land';

  @override
  String get testUrlsIpFallback => 'Ersatzadresse (optional)';

  @override
  String get testUrlsIpHint =>
      'Beide werden gleichzeitig gefragt; die erste echte Antwort zählt. JSON (ip, country_code) oder Cloudflare-Trace.';

  @override
  String get testUrlsReconnect => 'Gilt ab der nächsten Verbindung';

  @override
  String get testUrlsDefault => 'Standard';

  @override
  String get testUrlsTest => 'Ausprobieren';

  @override
  String get testUrlsTesting => 'Wird getestet…';

  @override
  String get testUrlsSaved => 'Gespeichert.';

  @override
  String get testUrlsSavedReconnect =>
      'Gespeichert. Gilt ab der nächsten Verbindung.';

  @override
  String testUrlsDelayOk(String ms) {
    return 'Latenztest: Antwort in $ms ms';
  }

  @override
  String get testUrlsDelayFail => 'Latenztest: keine Antwort';

  @override
  String testUrlsIpOk(String ip, String country) {
    return 'Ausgangs-IP: $ip ($country)';
  }

  @override
  String get testUrlsIpFail => 'Ausgangs-IP: keine Adresse hat geantwortet';

  @override
  String get testUrlsErrEmpty => 'Gib eine Adresse ein.';

  @override
  String get testUrlsErrSpaces =>
      'Eine Adresse darf keine Leerzeichen enthalten.';

  @override
  String get testUrlsErrScheme => 'Nur http:// oder https://.';

  @override
  String get testUrlsErrHost => 'Der Adresse fehlt der Servername.';

  @override
  String get announceOpenTitle => 'Diesen Link öffnen?';

  @override
  String get announceOpen => 'Öffnen';

  @override
  String get announceOpenLink => 'Link öffnen';

  @override
  String usageDaysUnit(String n) {
    return '$n T';
  }

  @override
  String get usageUnlimited => 'Unbegrenzt';

  @override
  String get usageRefreshed => 'Abo aktualisiert';

  @override
  String usageRefreshFailed(String reason) {
    return 'Aktualisierung fehlgeschlagen: $reason';
  }

  @override
  String serverReplacedNotice(String name) {
    return 'Der gewählte Server wurde durch das Update entfernt. Stattdessen gewählt: $name';
  }

  @override
  String get homeConnectedWord => 'Verbunden';

  @override
  String get homeDisconnectedWord => 'Getrennt';

  @override
  String get themeNote =>
      'Ein Themenwechsel färbt Ringe, Tasten, Karten, Diagramme und Navigation gemeinsam um. Das Layout bleibt gleich.';

  @override
  String get fabTitle => 'Schwebende Taste';

  @override
  String get fabTitleBody =>
      'Größe, Position und Verhalten der Verbinden-Taste';

  @override
  String get fabSize => 'Größe';

  @override
  String get fabSizeSmall => 'Klein';

  @override
  String get fabSizeDefault => 'Standard';

  @override
  String get fabSizeLarge => 'Groß';

  @override
  String get fabFixed => 'Feste Position';

  @override
  String get fabFixedBody => 'Schaltet das Ziehen aus';

  @override
  String get fabSnap => 'An den Rand einrasten';

  @override
  String get fabSnapMargin => 'Randabstand';

  @override
  String get fabAutoDim => 'Bei Inaktivität abdunkeln';

  @override
  String get fabOff => 'Aus';

  @override
  String get fabShowPing => 'Ping-Pille anzeigen';

  @override
  String get fabHaptic => 'Haptisches Feedback';

  @override
  String get fabConfirmDisconnect => 'Vor dem Trennen bestätigen';

  @override
  String get fabConfirmDisconnectQ => 'VPN trennen?';

  @override
  String get fabShowEverywhere => 'Auf allen Bildschirmen anzeigen';

  @override
  String get fabShowEverywhereBody => 'Aus: nur auf Start';

  @override
  String get fabReset => 'Position zurücksetzen';

  @override
  String get fabLabelConnecting =>
      'Verbindung wird aufgebaut, zum Abbrechen tippen';

  @override
  String get fabLabelLocked => 'Abo abgelaufen, für Details tippen';

  @override
  String get fabMoveLeft => 'An den linken Rand';

  @override
  String get fabMoveRight => 'An den rechten Rand';

  @override
  String get fabPing => 'Ping';

  @override
  String get fabNoServerHint => 'Wähle zuerst einen Server';

  @override
  String get cfgChooseServer => 'Server wählen';

  @override
  String get cfgChooseServerBody => 'Tippen, um die Server zu öffnen';

  @override
  String get cfgExitIp => 'Exit-IP';

  @override
  String get cfgCopied => 'Kopiert';

  @override
  String get cfgDownSpeed => 'Download';

  @override
  String get cfgUpSpeed => 'Upload';

  @override
  String cfgTotalOf(String value) {
    return 'gesamt $value';
  }

  @override
  String cfgPerSecond(String value) {
    return '$value/s';
  }

  @override
  String get settingsShowIp => 'Exit-IP auf Start anzeigen';

  @override
  String get serversConnectFastest => 'Mit dem schnellsten verbinden';

  @override
  String serversSelectedHint(String name) {
    return 'Ausgewählt: $name';
  }

  @override
  String get settingsGlobeOrigin => 'Globus-Ausgangspunkt';

  @override
  String get settingsGlobeOriginBody =>
      'Das Land, von dem die Bögen auf dem Globus der Startseite ausgehen. Standard: Iran (Teheran).';

  @override
  String get globeOriginSearch => 'Land suchen';

  @override
  String get failoverTitle => 'Automatische Verbindung';

  @override
  String get failoverBody =>
      'Antwortet der gewählte Server eines Abos nicht, werden die anderen Server desselben Abos nacheinander versucht. Pro Abo im Reiter „Server“ ein- oder ausschaltbar.';

  @override
  String get failoverAttempts => 'Zu probierende Server';

  @override
  String get failoverAttemptsBody =>
      'Höchstens so viele, der gewählte eingeschlossen';

  @override
  String get failoverTimeout => 'Zeit pro Versuch';

  @override
  String get failoverTimeoutBody =>
      'Wie lange ein Server für die Antwort durch den Tunnel haben darf';

  @override
  String failoverSeconds(String n) {
    return '$n s';
  }

  @override
  String errFailoverAll(String n) {
    return 'Keiner der $n versuchten Server hat geantwortet. Prüfen Sie Ihr Netzwerk oder versuchen Sie ein anderes Abo.';
  }

  @override
  String get serversAutoConnect => 'Automatische Verbindung';

  @override
  String serversHeaderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Server',
      one: '1 Server',
    );
    return '$_temp0';
  }

  @override
  String get serversMenu => 'Mehr';

  @override
  String get serversUnfavorite => 'Aus Favoriten entfernen';

  @override
  String get settingsShowInfoEntries => 'Info-Einträge anzeigen';

  @override
  String get settingsShowInfoEntriesBody =>
      'Manche Panels fügen Schein-Einträge hinzu, die nur Informationen enthalten (Benutzercode, Kontingent, Ablauf). Sie sind nie Server. Aus: nur in den Abo-Details. An: zusätzlich schreibgeschützt über den Servern.';

  @override
  String get subsInfoTitle => 'Informationen vom Panel';

  @override
  String get shopDevTitle => 'In Entwicklung';

  @override
  String get shopDevBody =>
      'Der Shop ist noch nicht geöffnet. Eigene Konfigurationen und Abos können Sie schon jetzt hinzufügen.';

  @override
  String get aboutPrivacyBodyNoShop =>
      'Ihre Einstellungen, Konfigurationen und Abos bleiben auf diesem Telefon, ein Protokoll Ihres Datenverkehrs wird nicht geführt. Die App kontaktiert nur Adressen, die Sie ihr geben: Ihre Abo-Links und die Testadressen in den Einstellungen.';

  @override
  String profilesErrUnsafe(String directive) {
    return 'Diese Datei verlangt von OpenVPN, Programme auszuführen oder einen Steuerport zu öffnen ($directive). Die App führt nie Skripte aus, daher wurde die Datei nicht importiert.';
  }

  @override
  String get serversCoreTitle => 'Kern';

  @override
  String get serversSourceTitle => 'Konfigs & Abos';

  @override
  String get serversSortPing => 'Sortierung: Ping';

  @override
  String get serversSortList => 'Sortierung: Listenreihenfolge';

  @override
  String get settingsSendDevice => 'Geräteinfo an den Abo-Anbieter senden';

  @override
  String get settingsSendDeviceBody =>
      'Damit kann Ihr Anbieter sein Geräte-Limit durchsetzen. Gesendet werden eine gehashte Geräte-ID, das Telefonmodell und die Android-Version, nur an Ihre eigenen Abo-Links.';

  @override
  String get sendDeviceOffTitle => 'Geräteinfo ausschalten?';

  @override
  String get sendDeviceOffBody =>
      'Abos mit Geräte-Limit funktionieren auf diesem Telefon möglicherweise nicht mehr oder lassen sich nicht aktualisieren, solange dies aus ist.';

  @override
  String get sendDeviceOffConfirm => 'Ausschalten';

  @override
  String get settingsThisDevice => 'Dieses Gerät';

  @override
  String thisDeviceLine(String model, String os, String id) {
    return '$model · Android $os · ID $id';
  }

  @override
  String get thisDeviceCopy => 'Geräte-ID kopieren';

  @override
  String get thisDeviceCopied =>
      'Geräte-ID kopiert. Senden Sie sie an den Support, wenn ein Platz freigegeben werden soll.';

  @override
  String get deviceLimitTitle => 'Geräte-Limit erreicht';

  @override
  String get deviceLimitBody =>
      'Geräte-Limit für dieses Abo erreicht. Entfernen Sie ein altes Gerät in Ihrem Konto oder kontaktieren Sie den Support. Ihre Server bleiben erhalten.';

  @override
  String get deviceLimitContact => 'Support kontaktieren';

  @override
  String get aboutPrivacyDevice =>
      'Geräte-Limit: Beim Hinzufügen oder Aktualisieren eines Abos sendet die App Ihrem Anbieter eine gehashte Geräte-ID (SHA-256 der Android-ID mit einem markenspezifischen Salt, nie der Rohwert), das Telefonmodell und die Android-Version sowie den App-Namen im User-Agent. Das geht nur an die Adresse dieses Abo-Links, nie an Dritte, und wird nie ins Protokoll geschrieben. Sie können es unter Einstellungen > Konto und Abo ausschalten; Abos mit Geräte-Limit funktionieren dann eventuell nicht mehr.';

  @override
  String get shopActBuy => 'Kaufen';

  @override
  String get shopActInvite => 'Einladen';

  @override
  String get shopAmount => 'Betrag';

  @override
  String get shopBalance => 'Guthaben';

  @override
  String get shopBuyAsk => 'Wie möchten Sie fortfahren?';

  @override
  String get shopChangePassword => 'Passwort ändern';

  @override
  String get shopCheckoutTitle => 'Kasse';

  @override
  String get shopChooseMethod => 'Wählen Sie zuerst eine Zahlungsart.';

  @override
  String get shopCoupon => 'Gutscheincode';

  @override
  String get shopCouponApply => 'Einlösen';

  @override
  String shopCouponOk(String amount) {
    return 'Gutschein angewendet: -$amount';
  }

  @override
  String get shopCryptoAddress => 'Adresse';

  @override
  String shopCryptoStep(String amount, String asset, String network) {
    return 'Senden Sie genau $amount $asset im Netzwerk $network an die Adresse unten. Ein anderer Betrag oder ein anderes Netzwerk wird nicht erkannt.';
  }

  @override
  String get shopCurrentPassword => 'Aktuelles Passwort';

  @override
  String shopDaysLeft(String days) {
    return 'Noch $days Tage';
  }

  @override
  String get shopDeleteAccount => 'Kontolöschung beantragen';

  @override
  String get shopDeleteBody =>
      'Ihr Konto und seine Daten werden gelöscht, nachdem das Shop-Team die Anfrage geprüft hat. Bereits in dieser App hinzugefügte Abos bleiben auf diesem Telefon.';

  @override
  String get shopDeleteSent => 'Die Anfrage wurde gesendet.';

  @override
  String get shopDevices => 'Geräte und Sitzungen';

  @override
  String get shopDiscount => 'Rabatt';

  @override
  String get shopEmail => 'E-Mail (optional)';

  @override
  String get shopEndSession => 'Dieses Gerät abmelden';

  @override
  String get shopErrAnswer =>
      'Die Antwort des Shops konnte nicht verstanden werden.';

  @override
  String get shopErrBalance => 'Ihr Guthaben reicht nicht aus.';

  @override
  String get shopErrCode => 'Der Code ist falsch.';

  @override
  String get shopErrCodeExpired =>
      'Der Code ist abgelaufen. Fordern Sie einen neuen an.';

  @override
  String get shopErrCoupon => 'Dieser Gutschein ist nicht gültig.';

  @override
  String get shopErrCredentials => 'E-Mail oder Passwort ist falsch.';

  @override
  String get shopErrLimited =>
      'Diese Anmeldung ist eingeschränkt. Melden Sie sich mit E-Mail und Passwort an.';

  @override
  String shopErrRate(int s) {
    return 'Zu viele Versuche. Warten Sie $s Sekunden und versuchen Sie es erneut.';
  }

  @override
  String get shopErrSession =>
      'Ihre Sitzung ist beendet. Bitte melden Sie sich erneut an.';

  @override
  String get shopErrValidation =>
      'Bitte prüfen Sie die Felder und versuchen Sie es erneut.';

  @override
  String get shopFromStaff => 'Support';

  @override
  String get shopFromYou => 'Sie';

  @override
  String get shopGatewayCheck => 'Ich habe bezahlt: jetzt prüfen';

  @override
  String get shopGatewayOpen => 'Zahlungsseite öffnen';

  @override
  String get shopGatewayStep =>
      'Öffnen Sie die Zahlungsseite und bezahlen Sie. Wenn Sie zurückkommen, aktualisiert sich diese Seite von selbst.';

  @override
  String get shopGuestNote =>
      'Neukunde: Ihr Konto und Ihr Abo werden nach der Zahlung erstellt. Sagen Sie uns, wie wir Sie erreichen.';

  @override
  String get shopGuestPhone => 'Telefonnummer';

  @override
  String get shopGuestTelegram => 'Telegram-Benutzername';

  @override
  String get shopHaveSub => 'Ich habe bereits ein Abo';

  @override
  String get shopHaveSubBody =>
      'Melden Sie sich mit einem Abo an, das schon in dieser App ist.';

  @override
  String shopHello(String name) {
    return 'Hallo, $name';
  }

  @override
  String shopLastSeen(String date) {
    return 'Zuletzt aktiv $date';
  }

  @override
  String shopLastUpdated(String date) {
    return 'Zuletzt aktualisiert: $date. Der Server war nicht erreichbar.';
  }

  @override
  String get shopLimitedBanner =>
      'Eingeschränkte Anmeldung (über Ihr Abo). Melden Sie sich mit Ihrer Telefonnummer an, um zu kaufen oder Einstellungen zu ändern.';

  @override
  String get shopLockPrompt => 'Konto öffnen';

  @override
  String get shopLockedBody =>
      'Der Kontobereich ist gesperrt. Bestätigen Sie per Fingerabdruck, Gesicht oder Telefon-PIN.';

  @override
  String get shopLogin => 'Anmelden';

  @override
  String get shopLoginBody => 'Mit E-Mail und Passwort.';

  @override
  String get shopLoginCode => 'Code';

  @override
  String get shopLoginEmail => 'E-Mail';

  @override
  String get shopLoginEmailInvalid =>
      'Geben Sie eine gültige E-Mail-Adresse ein.';

  @override
  String get shopLoginForgot => 'Passwort vergessen?';

  @override
  String get shopLoginHidePassword => 'Passwort verbergen';

  @override
  String get shopLoginOr => 'Oder';

  @override
  String get shopLoginPassword => 'Passwort';

  @override
  String get shopLoginPasswordEmpty => 'Geben Sie Ihr Passwort ein.';

  @override
  String get shopLoginPhone => 'Telefonnummer';

  @override
  String shopLoginResend(int s) {
    return 'Erneut senden in $s s';
  }

  @override
  String get shopLoginSendCode => 'Code senden';

  @override
  String get shopLoginSubFail =>
      'Der Shop hat kein Abo aus dieser App erkannt.';

  @override
  String get shopLoginSubNone => 'In dieser App gibt es noch kein Abo.';

  @override
  String get shopLoginShowPassword => 'Passwort anzeigen';

  @override
  String get shopLoginTelegram => 'Mit Telegram anmelden';

  @override
  String get shopLoginTelegramWait => 'Warte auf Telegram…';

  @override
  String get shopLoginTitle => 'Anmelden';

  @override
  String get shopLoginVerify => 'Anmelden';

  @override
  String get shopLoginWithCode => 'SMS-Code';

  @override
  String get shopLoginWithPassword => 'E-Mail und Passwort';

  @override
  String get shopLogout => 'Abmelden';

  @override
  String get shopLogoutBody =>
      'Sie werden abgemeldet. Bereits in die App übernommene Abos bleiben in der App.';

  @override
  String get shopMethodCard => 'Kartenüberweisung';

  @override
  String get shopMethodCrypto => 'Krypto';

  @override
  String get shopMethodGateway => 'Online-Zahlung';

  @override
  String get shopMethodGatewayHint =>
      'Bezahlen Sie auf der Bank- oder Gateway-Seite.';

  @override
  String get shopMethodWallet => 'Guthaben';

  @override
  String get shopMethodWalletHint => 'Sofort vom Guthaben bezahlen.';

  @override
  String get shopMore => 'Mehr';

  @override
  String get shopName => 'Name';

  @override
  String get shopNewCustomer => 'Ich bin Neukunde';

  @override
  String get shopNewCustomerBody =>
      'Zuerst bezahlen; Ihr Konto wird für Sie erstellt.';

  @override
  String get shopNewPassword => 'Neues Passwort (mindestens 8 Zeichen)';

  @override
  String get shopNewTicket => 'Neues Ticket';

  @override
  String get shopNoSessions => 'Keine weiteren Geräte angemeldet.';

  @override
  String get shopNoSubs =>
      'Noch kein Abo. Kaufen Sie einen Tarif, um zu starten.';

  @override
  String get shopNoTickets => 'Noch keine Tickets.';

  @override
  String get shopNoTransactions => 'Noch keine Transaktionen.';

  @override
  String get shopOpenWeb => 'Auf der Website öffnen';

  @override
  String get shopPay => 'Bezahlen';

  @override
  String get shopPlansTitle => 'Tarife';

  @override
  String get shopProfile => 'Profil';

  @override
  String get shopPublicBody =>
      'Tarife und Preise kommen von der Website. Melden Sie sich an oder kaufen Sie als Neukunde.';

  @override
  String get shopPublicTitle => 'Abo kaufen';

  @override
  String get shopRecommended => 'Empfohlen';

  @override
  String get shopReferral => 'Freunde einladen';

  @override
  String get shopReferralCode => 'Ihr Code';

  @override
  String shopReferralEarned(String amount) {
    return 'Verdient: $amount';
  }

  @override
  String shopReferralInvited(String n) {
    return 'Eingeladene Freunde: $n';
  }

  @override
  String get shopReferralLink => 'Ihr Link';

  @override
  String get shopSaved => 'Gespeichert';

  @override
  String get shopSessions => 'Angemeldete Geräte';

  @override
  String get shopSubActive => 'Aktiv';

  @override
  String get shopSubExpired => 'Abgelaufen';

  @override
  String get shopSubsTitle => 'Ihre Abos';

  @override
  String get shopSuccessAdded => 'Es wurde zum Server-Bildschirm hinzugefügt.';

  @override
  String shopSuccessExpiry(String date) {
    return 'Gültig bis $date';
  }

  @override
  String get shopTicketAnswered => 'Beantwortet';

  @override
  String get shopTicketClosed => 'Geschlossen';

  @override
  String get shopTicketMessage => 'Ihre Nachricht';

  @override
  String get shopTicketOpen => 'Offen';

  @override
  String get shopTicketReply => 'Antwort schreiben';

  @override
  String get shopTicketSend => 'Senden';

  @override
  String get shopTicketSubject => 'Betreff';

  @override
  String get shopTickets => 'Support-Tickets';

  @override
  String get shopTopUp => 'Guthaben aufladen';

  @override
  String get shopTopUpAmount => 'Aufladebetrag';

  @override
  String get shopTopUpDone => 'Guthaben aufgeladen!';

  @override
  String get shopTotal => 'Gesamt';

  @override
  String get shopTransactions => 'Transaktionen';

  @override
  String get shopTxPurchase => 'Kauf';

  @override
  String get shopTxRefund => 'Erstattung';

  @override
  String get shopTxReward => 'Belohnung';

  @override
  String get shopTxTopup => 'Aufladung';

  @override
  String get shopUnlock => 'Entsperren';

  @override
  String get shopUpgrade => 'Upgrade';

  @override
  String shopUsage(String used, String total) {
    return '$used von $total verbraucht';
  }

  @override
  String get shopWallet => 'Guthaben';

  @override
  String get shopWebBlocked =>
      'Diese Adresse ist hier nicht erlaubt und wurde nicht geöffnet.';

  @override
  String get shopSecureScreens => 'Screenshots im Shop blockieren';

  @override
  String get shopSecureScreensBody =>
      'Keine Screenshots auf den Login- und Zahlungsseiten des Shops.';

  @override
  String get shopLockAccount => 'Shop-Konto sperren';

  @override
  String get shopLockAccountBody =>
      'Fragt vor dem Anzeigen Ihres Shop-Kontos nach Fingerabdruck, Gesicht oder Telefon-PIN.';
}
