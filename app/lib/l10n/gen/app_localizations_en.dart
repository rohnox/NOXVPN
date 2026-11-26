// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navServers => 'Servers';

  @override
  String get navStats => 'Stats';

  @override
  String get navRouting => 'Routing';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeBuy => 'Buy subscription';

  @override
  String get homeAddConfig => 'Add config';

  @override
  String get homeConnectLabel => 'Connect';

  @override
  String get homeConnecting => 'Connecting…';

  @override
  String get homeVerifying => 'Checking the connection…';

  @override
  String get homeDisconnecting => 'Disconnecting…';

  @override
  String get homeFailed => 'Connection failed';

  @override
  String get homeDetails => 'Connection details';

  @override
  String get homeDisconnectLabel => 'Disconnect';

  @override
  String get errNoProfile => 'Add a config first.';

  @override
  String get errPermission => 'VPN permission was not given.';

  @override
  String get errStart => 'The connection could not start.';

  @override
  String get errNoResponse =>
      'The server does not answer. Check the config or try another server.';

  @override
  String get addTitle => 'Add config';

  @override
  String get addFromClipboard => 'From clipboard';

  @override
  String get addSave => 'Save';

  @override
  String get addSaved => 'Config saved';

  @override
  String get addErrUuid => 'The user ID (UUID) in the link is not valid.';

  @override
  String get addErrHost => 'The server address in the link is not valid.';

  @override
  String get addErrPort => 'The port in the link is not valid.';

  @override
  String addErrTransport(String transport) {
    return 'The transport \"$transport\" is not supported by this core.';
  }

  @override
  String addErrSecurity(String security) {
    return 'The security type \"$security\" is not supported.';
  }

  @override
  String get addErrReality => 'This REALITY link has no public key (pbk).';

  @override
  String addErrEncryption(String kind) {
    return 'This VLESS encryption type ($kind) is not supported.';
  }

  @override
  String get addServer => 'Server';

  @override
  String get addTabLink => 'Link';

  @override
  String get addTabQr => 'QR';

  @override
  String get addTabFile => 'File';

  @override
  String get addLinkHint => 'Subscription link or config links (one per line)';

  @override
  String get addScanCamera => 'Scan with camera';

  @override
  String get addQrFromImage => 'QR from a picture';

  @override
  String get addPickFile => 'Choose a file';

  @override
  String addFound(int count) {
    return '$count configs found';
  }

  @override
  String get addIsSubscription => 'Subscription link';

  @override
  String get addAdding => 'Adding…';

  @override
  String get addNothing => 'Nothing usable was found.';

  @override
  String get addErrUnknownScheme => 'This link type is not recognised.';

  @override
  String addErrLater(String scheme) {
    return '$scheme arrives in a later version.';
  }

  @override
  String addErrMethod(String method) {
    return 'The Shadowsocks method \"$method\" is not supported.';
  }

  @override
  String addErrPlugin(String plugin) {
    return 'The Shadowsocks plugin \"$plugin\" is not supported.';
  }

  @override
  String get addErrBadLink => 'The link is damaged.';

  @override
  String get addNoCamera => 'The camera could not be opened.';

  @override
  String get fetchBadUrl => 'This is not a valid subscription link.';

  @override
  String fetchHttp(String code) {
    return 'The panel answered with error $code.';
  }

  @override
  String get fetchNetwork => 'The panel could not be reached.';

  @override
  String get fetchTimeout => 'The panel did not answer in time.';

  @override
  String get fetchEmpty => 'The subscription is empty.';

  @override
  String get importTitle => 'Add this?';

  @override
  String get importFromOtherApp => 'Opened from another app.';

  @override
  String get importWarn =>
      'Only add links from sources you trust: a config decides where your traffic goes.';

  @override
  String get importAdd => 'Add';

  @override
  String get importCancel => 'Cancel';

  @override
  String get serversAuto => 'Automatic (fastest)';

  @override
  String get serversAutoHint =>
      'Picks the fastest working server and switches only when another one is clearly faster.';

  @override
  String get serversManualGroup => 'My configs';

  @override
  String get serversTestAll => 'Test all';

  @override
  String get serversTesting => 'Testing…';

  @override
  String get serversEmpty => 'No servers yet. Add a subscription or a config.';

  @override
  String get serversNoAnswer => 'No answer';

  @override
  String get serversNotTested => 'Not tested';

  @override
  String serversMs(String ms) {
    return '$ms ms';
  }

  @override
  String get serversTcpLabel => 'TCP ping';

  @override
  String get serversDelayLabel => 'Real delay';

  @override
  String get serversNeedDisconnect => 'Disconnect first to test this group.';

  @override
  String serversSkipped(int count) {
    return '$count configs need a later version of the app.';
  }

  @override
  String get serverDetailsTitle => 'Server details';

  @override
  String get serverUse => 'Use this server';

  @override
  String get serverInUse => 'In use';

  @override
  String get serverFavorite => 'Favorite';

  @override
  String get serverDelete => 'Delete';

  @override
  String get serverTestNow => 'Test this server';

  @override
  String get speedTest => 'Speed test';

  @override
  String get speedRunning => 'Measuring…';

  @override
  String get speedNeedConnect => 'Connect first to measure the speed.';

  @override
  String get speedDownload => 'Download';

  @override
  String get speedUpload => 'Upload';

  @override
  String speedMbps(String value) {
    return '$value Mbit/s';
  }

  @override
  String get speedFailed => 'The measurement failed.';

  @override
  String get subsTitle => 'Subscriptions';

  @override
  String subsUsedOf(String used, String total) {
    return '$used of $total';
  }

  @override
  String get subsUnlimited => 'Unlimited';

  @override
  String subsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'Ends today',
    );
    return '$_temp0';
  }

  @override
  String get subsExpired => 'Expired';

  @override
  String get subsNoExpiry => 'No expiry date';

  @override
  String subsExpires(String date) {
    return 'Expires: $date';
  }

  @override
  String subsUpdated(String when) {
    return 'Updated: $when';
  }

  @override
  String get subsUpdateNow => 'Update now';

  @override
  String get subsUpdateFailed =>
      'The last update failed. The previous server list is kept.';

  @override
  String get subsHistory => 'Update history';

  @override
  String subsHistoryOk(int count) {
    return '$count servers';
  }

  @override
  String get subsDelete => 'Delete subscription';

  @override
  String get subsSupport => 'Support';

  @override
  String subsServers(int count) {
    return '$count servers';
  }

  @override
  String get subsRunningOut =>
      'Almost used up: less than 3 days or 10% of the data left.';

  @override
  String get subsAdd => 'Add subscription or config';

  @override
  String get subsAnnounce => 'Announcement';

  @override
  String get subsAutoUpdate => 'Automatic update';

  @override
  String subsIntervalPanel(int hours) {
    return 'As the panel says (every $hours h)';
  }

  @override
  String subsInterval(int hours) {
    return 'Every $hours h';
  }

  @override
  String subsNextUpdate(String when) {
    return 'Next update: $when';
  }

  @override
  String get subsAutoOff => 'Off. Updated only with the update button.';

  @override
  String get serversAllGroup => 'All';

  @override
  String get serversUpdate => 'Update';

  @override
  String get serversUpdating => 'Updating…';

  @override
  String serversUpdated(int count) {
    return 'Updated · $count servers';
  }

  @override
  String serversAutoNow(String name) {
    return 'Now: $name';
  }

  @override
  String serversAutoBest(String name) {
    return 'Fastest in the last test: $name';
  }

  @override
  String homeAutoServer(String name) {
    return 'Automatic · $name';
  }

  @override
  String get detailsState => 'Status';

  @override
  String get detailsServer => 'Server';

  @override
  String get detailsProtocol => 'Protocol';

  @override
  String get detailsDuration => 'Connected for';

  @override
  String get detailsDownload => 'Downloaded';

  @override
  String get detailsUpload => 'Uploaded';

  @override
  String get detailsIpBefore => 'Public IP before connecting';

  @override
  String get detailsIpAfter => 'Public IP now';

  @override
  String get detailsCountry => 'Country';

  @override
  String get detailsUnknown => 'Unknown';

  @override
  String detailsSource(String source) {
    return 'Source: $source';
  }

  @override
  String get detailsTrafficSource =>
      'Traffic counters come from the sing-box core.';

  @override
  String get welcomeTitle => 'How do you want to start?';

  @override
  String get welcomeBuyTitle => 'Buy a subscription';

  @override
  String get welcomeBuyBody =>
      'Pick a plan and pay; the subscription is added to the app and you renew it right here.';

  @override
  String get welcomeBuyTagUsdt => 'USDT: instant';

  @override
  String get welcomeBuyTagCard => 'Card: after approval';

  @override
  String get welcomeOwnTitle => 'I have my own config';

  @override
  String get welcomeOwnBody =>
      'From anywhere: subscription link, VLESS / VMess / Trojan / Hysteria config, WireGuard or an OpenVPN file.';

  @override
  String get welcomeOpenVpn => 'Have an OpenVPN or WireGuard file? Import it';

  @override
  String get welcomeFooter =>
      'No sign-up. Without buying, the app is still a complete client.';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsConnection => 'Connection';

  @override
  String get settingsDns => 'DNS';

  @override
  String get settingsSecurity => 'Security and privacy';

  @override
  String get settingsKillSwitch => 'Kill switch';

  @override
  String get settingsBackup => 'Backup and restore';

  @override
  String get settingsAdvanced => 'Advanced';

  @override
  String get appearanceDigits => 'Digits';

  @override
  String get appearanceDigitsLocal => 'Local digits';

  @override
  String get appearanceDigitsLatin => 'Latin digits (123)';

  @override
  String get appearanceCalendar => 'Calendar';

  @override
  String get appearanceCalendarJalali => 'Solar Hijri (Jalali)';

  @override
  String get appearanceCalendarGregorian => 'Gregorian';

  @override
  String appearancePreview(String date) {
    return 'Today: $date';
  }

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeSoftPurple => 'Soft Purple';

  @override
  String get themeIceBlue => 'Ice Blue';

  @override
  String get themeAurora => 'Aurora';

  @override
  String get themeMinimalBlue => 'Minimal Blue';

  @override
  String get themeMinimalYellow => 'Minimal Yellow';

  @override
  String get themeMinimalPink => 'Minimal Pink';

  @override
  String get themeOled => 'Pure Black';

  @override
  String get themeOledHint =>
      'Fully black background · less battery on OLED screens';

  @override
  String get themeSelected => 'Selected';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageNeedsTranslation => 'Translation pending';

  @override
  String get languageSearch => 'Search languages';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutSupportEmail => 'Support email';

  @override
  String get aboutSupportTelegram => 'Support on Telegram';

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutPrivacyTitle => 'Privacy';

  @override
  String get aboutPrivacyBody =>
      'Your settings, configs and subscriptions stay on this phone, and no log of your traffic is kept. Only when you use the shop does the app talk to the shop’s server. It sends what you type to log in or buy (phone number or username, a contact for a new order), your orders and the receipt photo you choose, a random installation id and a hashed device id, and, if you use “I have a subscription”, that subscription’s token. It never reads your contacts and never sends your traffic. The shop screens keep a login in the phone’s secure storage until you log out.';

  @override
  String get aboutReportProblem => 'Report a problem';

  @override
  String get aboutReportCopied =>
      'Report copied. Send it to support. It contains no links or personal data.';

  @override
  String get aboutLicense => 'License: GPL-3.0';

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get storeTitle => 'Buy subscription';

  @override
  String storeRenewTitle(String name) {
    return 'Renew $name';
  }

  @override
  String get storeRenewHint =>
      'Choose a plan; its data and days are added to this same subscription.';

  @override
  String get storeNotSetUp => 'The shop is not set up yet.';

  @override
  String get storeClosed =>
      'The shop is closed right now. Please check again later.';

  @override
  String get storeNoPlans => 'No plans are on sale right now.';

  @override
  String get storeRetry => 'Try again';

  @override
  String get storeBuy => 'Buy';

  @override
  String get storeRenew => 'Renew';

  @override
  String storeGb(String gb) {
    return '$gb GB';
  }

  @override
  String get storeUnlimitedData => 'Unlimited data';

  @override
  String storeDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return '$_temp0';
  }

  @override
  String get storeNoTimeLimit => 'No time limit';

  @override
  String storeUsers(String n) {
    return '$n devices';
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
  String get storePayWith => 'How do you want to pay?';

  @override
  String get storeMethodCard => 'Card to card';

  @override
  String get storeMethodCardHint =>
      'Send a photo of the receipt; active after a quick check.';

  @override
  String get storeMethodUsdt => 'Tether (USDT · TRC20)';

  @override
  String get storeMethodUsdtHint =>
      'Activated automatically as soon as the payment arrives.';

  @override
  String get storeMyOrders => 'My orders';

  @override
  String get storeNoOrders => 'No orders yet.';

  @override
  String storeOrderTitle(String id) {
    return 'Order $id';
  }

  @override
  String get storeOrderLabel => 'Tracking code';

  @override
  String get storeCardStep =>
      'Transfer exactly this amount to the card below, then send a photo of the receipt.';

  @override
  String get storeAmount => 'Amount';

  @override
  String get storeCardNumber => 'Card number';

  @override
  String storeCardHolder(String name) {
    return 'Holder: $name';
  }

  @override
  String storeCardBank(String bank) {
    return 'Bank: $bank';
  }

  @override
  String get storeCopy => 'Copy';

  @override
  String get storeCopied => 'Copied';

  @override
  String get storeSendReceipt => 'Choose the receipt photo';

  @override
  String get storeSending => 'Sending…';

  @override
  String get storeCancel => 'Cancel order';

  @override
  String get storeUsdtStep =>
      'Send exactly this amount of USDT on the TRON (TRC20) network to the address below. A different amount or network is not detected.';

  @override
  String get storeWallet => 'Wallet address (TRC20)';

  @override
  String storeTimeLeft(String time) {
    return 'Time left: $time';
  }

  @override
  String get storeWaitingPayment => 'Waiting for your payment…';

  @override
  String get storeReview =>
      'Receipt received. It is being checked; this page updates by itself.';

  @override
  String get storePaid => 'Payment confirmed. Creating your subscription…';

  @override
  String get storeFailed =>
      'Payment confirmed, but creating the subscription failed. Support has been told and will fix it; this page updates by itself.';

  @override
  String get storeDone => 'Your subscription is active!';

  @override
  String get storeDoneBody =>
      'It was added to the app and selected. Keep the link below somewhere safe: it is your subscription.';

  @override
  String get storeRenewDone => 'Renewed!';

  @override
  String get storeRenewDoneBody =>
      'The data and days were added to your subscription; its link did not change.';

  @override
  String get storeNotAddedYet =>
      'It could not be added to the app yet; it will be tried again automatically.';

  @override
  String get storeYourLink => 'Your subscription link';

  @override
  String get storeGoHome => 'Go to home';

  @override
  String storeRejected(String reason) {
    return 'The payment was not accepted: $reason';
  }

  @override
  String get storeReasonReceipt => 'the receipt is not valid.';

  @override
  String get storeReasonAmount => 'the amount was wrong.';

  @override
  String get storeReasonOther => 'please contact support.';

  @override
  String get storeExpired => 'Time for this order ran out.';

  @override
  String get storeCanceled => 'This order was canceled.';

  @override
  String get storeNewOrder => 'New order';

  @override
  String get storeSupport => 'Support';

  @override
  String get storeStPending => 'Waiting for payment';

  @override
  String get storeStReview => 'Being checked';

  @override
  String get storeStPaid => 'Paid';

  @override
  String get storeStDone => 'Done';

  @override
  String get storeStFailed => 'Being fixed';

  @override
  String get storeStRejected => 'Not accepted';

  @override
  String get storeStCanceled => 'Canceled';

  @override
  String get storeStExpired => 'Expired';

  @override
  String get storeErrNetwork =>
      'Could not reach the shop. Check the internet and try again.';

  @override
  String get storeErrSignature =>
      'The shop\'s answer could not be verified, so it was ignored.';

  @override
  String get storeErrTooMany =>
      'You have too many open orders. Finish or cancel one first.';

  @override
  String get storeErrUnavailable =>
      'This plan or payment method is not available any more.';

  @override
  String get storeErrReceipt => 'Choose a JPG or PNG photo under 5 MB.';

  @override
  String get storeErrOrderClosed => 'This order is no longer open.';

  @override
  String get storeErrBlocked =>
      'Buying from this device is not possible. Please contact support.';

  @override
  String storeErrGeneric(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get errBlocked =>
      'The server stopped answering. The kill switch is blocking the internet so nothing leaks; tap to disconnect.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get netReconnectNeeded => 'Settings changed. Reconnect to apply them.';

  @override
  String get netReconnect => 'Reconnect';

  @override
  String get routingMode => 'Mode';

  @override
  String get routingGlobal => 'Global';

  @override
  String get routingGlobalBody =>
      'Everything goes through the VPN (except your local network).';

  @override
  String get routingSmart => 'Smart (Iran direct)';

  @override
  String get routingSmartBody =>
      'Iranian sites and IPs go direct, everything else through the VPN.';

  @override
  String get routingDirect => 'Direct';

  @override
  String get routingDirectBody =>
      'Everything goes direct; only your \"VPN\" rules use the VPN.';

  @override
  String get routingProfile => 'Profile';

  @override
  String get routingDefaultProfile => 'Default';

  @override
  String get routingNewProfile => 'New profile';

  @override
  String get routingProfileName => 'Profile name';

  @override
  String get routingRename => 'Rename';

  @override
  String get routingDeleteProfile => 'Delete profile';

  @override
  String get routingBlockAds => 'Block ads';

  @override
  String get routingBlockAdsBody => 'Known ad and tracker domains are blocked.';

  @override
  String get routingRules => 'Rules (top = first)';

  @override
  String get routingNoRules =>
      'No rules yet. Rules run before the mode; the first rule that matches decides.';

  @override
  String get routingWhy => 'Why? (check an address)';

  @override
  String get ruleAdd => 'Add rule';

  @override
  String get ruleEdit => 'Edit rule';

  @override
  String get ruleType => 'Type';

  @override
  String get ruleActionLabel => 'Send it';

  @override
  String get ruleSave => 'Save';

  @override
  String get ruleDelete => 'Delete rule';

  @override
  String get ruleValueInvalid => 'This value is not valid for the chosen type.';

  @override
  String get ruleProxy => 'VPN';

  @override
  String get ruleDirect => 'Direct';

  @override
  String get ruleBlock => 'Block';

  @override
  String get ruleTypeDomain => 'Exact domain';

  @override
  String get ruleTypeSuffix => 'Domain + subdomains';

  @override
  String get ruleTypeKeyword => 'Domain keyword';

  @override
  String get ruleTypeCidr => 'IP / range';

  @override
  String get ruleTypeIran => 'Iranian sites and IPs (list)';

  @override
  String get ruleTypeAds => 'Ads (list)';

  @override
  String get whyHint => 'e.g. digikala.com or 8.8.8.8';

  @override
  String get whyCheck => 'Check';

  @override
  String get whyLan => 'Local network: always direct.';

  @override
  String get whyIpv6Off =>
      'IPv6 is turned off, so it is blocked (it never goes around the VPN).';

  @override
  String whyRule(int n, String rule) {
    return 'Rule $n: $rule';
  }

  @override
  String whyAds(String entry) {
    return 'On the ads list ($entry).';
  }

  @override
  String whyIranSite(String entry) {
    return 'Iranian site ($entry): smart mode sends it direct.';
  }

  @override
  String whyIranIp(String entry) {
    return 'Iranian IP ($entry): smart mode sends it direct.';
  }

  @override
  String get whyGlobal =>
      'No rule matched: global mode sends everything through the VPN.';

  @override
  String get whySmartRest =>
      'Not Iranian and no rule matched: through the VPN.';

  @override
  String get whyDirectMode => 'No rule matched: direct mode sends it direct.';

  @override
  String get appsTitle => 'Apps (split tunnel)';

  @override
  String get appsModeOff => 'All apps use the VPN';

  @override
  String appsIncludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count apps use the VPN',
      one: 'Only 1 app uses the VPN',
    );
    return '$_temp0';
  }

  @override
  String appsExcludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps bypass the VPN',
      one: '1 app bypasses the VPN',
    );
    return '$_temp0';
  }

  @override
  String get appsOff => 'Off';

  @override
  String get appsInclude => 'Only these';

  @override
  String get appsExclude => 'All but these';

  @override
  String get appsOffBody => 'Every app uses the VPN (and your routing rules).';

  @override
  String get appsIncludeBody =>
      'Only the apps you tick use the VPN; all others go direct.';

  @override
  String get appsExcludeBody =>
      'The apps you tick never use the VPN (e.g. banking apps); all others do.';

  @override
  String get appsIranPreset => 'Add Iranian apps';

  @override
  String appsIranAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps added',
      one: '1 app added',
      zero: 'No Iranian app found',
    );
    return '$_temp0';
  }

  @override
  String get appsIranNote =>
      'A ready-made, editable list (known Iranian apps and packages starting with \"ir.\"). Check it and untick what you want through the VPN. Some banking apps detect any VPN even when their own traffic goes direct.';

  @override
  String get appsSearch => 'Search apps';

  @override
  String get appsShowSystem => 'Show system apps';

  @override
  String get appsLoadFailed => 'The app list could not be read.';

  @override
  String get dnsRemote => 'DNS server';

  @override
  String get dnsRemoteBody =>
      'Answers every name that goes through the VPN. The question itself also goes through the VPN.';

  @override
  String get dnsCustom => 'Custom';

  @override
  String get dnsCustomAddress => 'Custom address';

  @override
  String get dnsInvalid => 'Use https://…, tls://… or an IP address.';

  @override
  String get dnsDirect => 'DNS for direct sites';

  @override
  String get dnsDirectBody =>
      'Used for Iranian sites in smart mode and for your \"Direct\" rules. Empty = the phone\'s own DNS.';

  @override
  String get dnsDirectAddress => 'Address (optional)';

  @override
  String get dnsDirectHint => 'empty = phone\'s DNS';

  @override
  String get dnsFakeIp => 'FakeIP';

  @override
  String get dnsFakeIpBody =>
      'Answers instantly with a placeholder address and resolves on the server side. Faster, but some apps dislike it.';

  @override
  String get dnsCacheNote =>
      'The DNS cache is emptied on every connect; reconnect to clear it.';

  @override
  String get connTitle => 'Connection and kill switch';

  @override
  String get killSwitchOn => 'Kill switch on';

  @override
  String get killSwitchOff => 'Kill switch off';

  @override
  String get killSwitchBody =>
      'If the server stops answering, the tunnel stays up and blocks traffic instead of letting the phone use the open internet.';

  @override
  String get alwaysOnTitle => 'Always-on VPN (Android)';

  @override
  String get alwaysOnBody =>
      'For full protection, open Android\'s VPN settings, tap the gear next to this app and turn on \"Always-on VPN\" and \"Block connections without VPN\". Android then starts the last connection after a reboot and blocks everything while the VPN is down. Only Android can turn these on.';

  @override
  String get alwaysOnFailed =>
      'This phone did not open the VPN settings. Find them in Settings > Network > VPN.';

  @override
  String get connIpv6 => 'IPv6';

  @override
  String get connIpv6Allow => 'Allow';

  @override
  String get connIpv6Prefer => 'Prefer';

  @override
  String get connIpv6Off => 'Off';

  @override
  String get connIpv6Body =>
      '\"Off\" blocks IPv6 inside the tunnel; it never goes around the VPN.';

  @override
  String get connStack => 'TUN stack';

  @override
  String get connStackBody =>
      'mixed is the best choice for most phones; try another one only if some apps misbehave.';

  @override
  String connMtu(String value) {
    return 'MTU: $value';
  }

  @override
  String get connSniff => 'Detect site names';

  @override
  String get connSniffBody =>
      'Reads the site name from the connection so name rules always work.';

  @override
  String get connLan => 'Local network direct';

  @override
  String get connLanBody =>
      'Router page, printers and other local devices never go through the VPN.';

  @override
  String get connReset => 'Reset to defaults';

  @override
  String get leakTitle => 'Leak test';

  @override
  String get leakIntroOn =>
      'Checks what websites see right now: your public IP, which DNS servers answer for you, and whether IPv6 goes around the VPN.';

  @override
  String get leakIntroOff =>
      'You are not connected: the test will show your normal internet, without VPN.';

  @override
  String get leakRun => 'Run the test';

  @override
  String get leakRunning => 'Testing…';

  @override
  String get leakIp => 'Public IP';

  @override
  String get leakDns => 'DNS leak';

  @override
  String get leakIpv6 => 'IPv6 leak';

  @override
  String get leakOk => 'No leak';

  @override
  String get leakFound => 'Leak';

  @override
  String get leakNoIpv6 => 'No IPv6';

  @override
  String get leakUnknown => 'Unknown (the test service did not answer)';

  @override
  String get leakSources =>
      'Sources: 1.1.1.1/cdn-cgi/trace (IP), bash.ws (DNS), Cloudflare over IPv6. A DNS server or IPv6 in Iran while connected counts as a leak.';

  @override
  String homeFallback(String from, String to) {
    return '$from did not answer; now using $to.';
  }

  @override
  String get antiTitle => 'Anti-censorship';

  @override
  String get antiAuto => 'Automatic (recommended)';

  @override
  String get antiAutoBody =>
      'Fallback to another server on; everything else as the config says.';

  @override
  String get antiShowOptions => 'Show all options';

  @override
  String get antiFragment => 'TLS fragment';

  @override
  String get antiFragmentBody =>
      'Splits the first TLS message into small pieces, which gets past some SNI filters. Can be a little slower.';

  @override
  String get antiFingerprint => 'TLS fingerprint (uTLS)';

  @override
  String get antiFingerprintLink => 'From the config';

  @override
  String get antiMux => 'Multiplex (Mux)';

  @override
  String get antiMuxBody =>
      'Several connections in one. Only for sing-box servers: 3x-ui (Xray) servers do not support it and will not connect.';

  @override
  String get cleanIpTitle => 'Find a clean IP';

  @override
  String get cleanIpBody =>
      'For configs behind Cloudflare: tests up to 200 random Cloudflare addresses with this config\'s name (TLS + a small request) and lists the fastest. Runs only when you start it, with the VPN off; results stay on this phone.';

  @override
  String get cleanIpDisconnectFirst =>
      'Disconnect first: through the VPN the scan would measure the wrong path.';

  @override
  String get cleanIpStart => 'Start scan';

  @override
  String get cleanIpStop => 'Stop';

  @override
  String cleanIpProgress(String done, String total, String found) {
    return '$done / $total tested · $found working';
  }

  @override
  String get cleanIpNone =>
      'No working address found. Try again later or on another network.';

  @override
  String cleanIpMs(String ms) {
    return '$ms ms';
  }

  @override
  String get cleanIpUse => 'Use';

  @override
  String cleanIpAdded(String ip) {
    return 'Added as a new server with $ip.';
  }

  @override
  String get statsRefresh => 'Refresh';

  @override
  String get statsNow => 'This connection';

  @override
  String get statsFailed => 'Statistics could not be read.';

  @override
  String get statsToday => 'Today';

  @override
  String get stats7 => '7 days';

  @override
  String get stats30 => '30 days';

  @override
  String get statsDaily => 'Last 14 days';

  @override
  String get statsDailyNote =>
      'Counted by the core (all traffic through the tunnel). Traffic while the app was closed is added when it opens again.';

  @override
  String get statsServers => 'Per server (30 days)';

  @override
  String get statsEmpty => 'Nothing counted yet. Connect and use the internet.';

  @override
  String get statsAutoServer => 'Automatic';

  @override
  String get statsDeletedServer => 'Deleted server';

  @override
  String get statsSessions => 'Connections';

  @override
  String statsDuration(String minutes) {
    return '$minutes min';
  }

  @override
  String get statsRunning => 'connected now';

  @override
  String get statsReset => 'Reset statistics';

  @override
  String get statsResetConfirm =>
      'Delete all traffic statistics? This cannot be undone.';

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
      'Saves your servers, subscription links and settings in one file, encrypted with a passphrase you choose. Without the passphrase nobody (not even you) can open it. Restoring adds to what is already here.';

  @override
  String get backupCreate => 'Create encrypted backup';

  @override
  String get backupPassword => 'Passphrase';

  @override
  String get backupPassword2 => 'Passphrase again';

  @override
  String get backupPassNote =>
      'At least 8 characters. Write it down: it cannot be recovered.';

  @override
  String get backupPassShort => 'The passphrase needs at least 8 characters.';

  @override
  String get backupPassMismatch => 'The two passphrases are not the same.';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get backupCancelled => 'Not saved.';

  @override
  String get backupRestore => 'Restore';

  @override
  String get backupChooseFile => 'Choose a backup file';

  @override
  String backupRestored(int servers, int subs, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '; $failed subscriptions could not be downloaded now.',
      zero: '.',
    );
    return 'Restored: $servers servers, $subs subscriptions$_temp0';
  }

  @override
  String get backupWrongPass => 'Wrong passphrase.';

  @override
  String get backupTooNew =>
      'This backup comes from a newer app version. Update the app first.';

  @override
  String get backupNotBackup => 'This is not a backup file of this app.';

  @override
  String get backupFailed => 'Something went wrong with the backup.';

  @override
  String get secLock => 'App lock';

  @override
  String get secLockBody =>
      'Asks for your fingerprint, face or phone PIN when the app opens and after 30 seconds away.';

  @override
  String get secLockTitle => 'Unlock the VPN app';

  @override
  String get secLockFailed =>
      'Could not turn it on: the phone needs a screen lock, and the check must succeed.';

  @override
  String get secScreen => 'Block screenshots';

  @override
  String get secScreenBody =>
      'No screenshots or screen recording of the app, and its preview in recent apps stays blank (protects links and card numbers).';

  @override
  String get secBoot => 'Connect when the phone starts';

  @override
  String get secBootBody =>
      'Uses the last connection. Needs one normal connection first. \"Always-on VPN\" in Android is the stronger option.';

  @override
  String get secLocked => 'The app is locked';

  @override
  String get secUnlock => 'Unlock';

  @override
  String get settingsRoutingBody => 'Smart mode, rules, ad blocking';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get subsEdit => 'Edit';

  @override
  String get subsEditTitle => 'Edit subscription';

  @override
  String get subsName => 'Name';

  @override
  String subsNameHint(String name) {
    return 'Leave empty to use the panel name: $name';
  }

  @override
  String get subsLink => 'Subscription link';

  @override
  String get subsLinkBody =>
      'A new link is downloaded first. If it does not work, nothing is changed.';

  @override
  String get subsSaved => 'Saved';

  @override
  String subsDeleteConfirm(String name) {
    return 'Delete the subscription “$name” and all its servers?';
  }

  @override
  String get subsDuplicate => 'This link is already added.';

  @override
  String get serversManage => 'Manage';

  @override
  String get serverRename => 'Rename';

  @override
  String serverDeleteConfirm(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get profilesTitle => 'OpenVPN and WireGuard';

  @override
  String get profilesIntro =>
      'Import an .ovpn (OpenVPN) or .conf (WireGuard) file. The profile you pick connects with the button on the home screen.';

  @override
  String get profilesImport => 'Import file';

  @override
  String get profilesPaste => 'Paste text or link';

  @override
  String get profilesEmpty =>
      'No profiles yet. Import the file you got from your provider or admin.';

  @override
  String profilesAdded(String name) {
    return '“$name” added and selected.';
  }

  @override
  String get profilesLogin => 'Username and password';

  @override
  String get profilesLoginBody =>
      'This OpenVPN profile asks for a username and password (the ones your provider gave you).';

  @override
  String get profilesUsername => 'Username';

  @override
  String get profilesPassword => 'Password';

  @override
  String get profilesErrNotVpn =>
      'This is not an OpenVPN or WireGuard file. Send an .ovpn or .conf file.';

  @override
  String profilesErrFileRef(String file) {
    return 'This file points to a separate file “$file”. Get a file with the certificates inside it (inline).';
  }

  @override
  String get profilesErrTap => 'TAP mode is not supported, only TUN.';

  @override
  String get profilesErrNoRemote => 'The file has no server address (remote).';

  @override
  String get profilesErrNoCa => 'The file has no server certificate (<ca>).';

  @override
  String get profilesErrPkcs12 =>
      'PKCS#12 files are not supported; get a file with text (PEM) certificates.';

  @override
  String profilesErrWgMissing(String field) {
    return 'The WireGuard file has no “$field”.';
  }

  @override
  String profilesErrWgKey(String field) {
    return 'The key “$field” in the WireGuard file is not valid.';
  }

  @override
  String get profilesErrAmnezia =>
      'This is an AmneziaWG file; it is not supported yet.';

  @override
  String get profilesErrBig => 'The file is too big for a VPN profile.';

  @override
  String get profilesHint =>
      'Files from MikroTik, panels and WireGuard apps work as they are. Certificates must be inside the file.';

  @override
  String get logsTitle => 'Connection log';

  @override
  String get logsRowBody =>
      'What happened while connecting; copy it for support';

  @override
  String get advDetailedLog => 'Detailed log';

  @override
  String get advDetailedLogBody =>
      'Writes every connection (site addresses) to the core log. Turn it on only while finding a problem; it applies from the next connection.';

  @override
  String get advBattery => 'Battery';

  @override
  String get advBackground => 'Running in the background';

  @override
  String get advBackgroundOk =>
      'Allowed: Android does not put the VPN to sleep.';

  @override
  String get advBackgroundLimited =>
      'Limited: Android may stop the VPN to save battery.';

  @override
  String get advBackgroundAllow => 'Allow';

  @override
  String get advSamsungHint =>
      'Samsung: also check Settings > Battery > Background usage limits, and keep this app out of \"Sleeping apps\" and \"Deep sleeping apps\".';

  @override
  String get advMotion => 'Home screen animation';

  @override
  String get advMotionFull => 'Full';

  @override
  String get advMotionSaver => 'Saver';

  @override
  String get advMotionOff => 'Off';

  @override
  String get advMotionFullBody => 'Everything moves, also while connected.';

  @override
  String get advMotionSaverBody =>
      'Moves only while connecting; once connected the picture stands still (less battery).';

  @override
  String get advMotionOffBody => 'No motion at all.';

  @override
  String get advOpenWifi => 'Connect on Wi-Fi without a password';

  @override
  String get advOpenWifiBody =>
      'Public Wi-Fi (cafés, airports) is easy to spy on. When the phone joins one, the last connection starts by itself, even with the app closed. Android 12 or newer, no location permission.';

  @override
  String get advOpenWifiNeedsBattery =>
      'Allow running in the background (above), otherwise Android may not let the app connect while it is closed.';

  @override
  String get logsBody =>
      'Stays on this phone. It may contain server and site addresses. Copy or save it to send it to support.';

  @override
  String get logsApp => 'App';

  @override
  String get logsCore => 'Core';

  @override
  String get logsEmpty => 'Nothing yet. Connect once, then look again.';

  @override
  String get logsRefresh => 'Refresh';

  @override
  String get logsCopy => 'Copy';

  @override
  String get logsCopied => 'Log copied';

  @override
  String get logsSave => 'Save file';

  @override
  String get logsSaved => 'Saved';

  @override
  String get logsClear => 'Clear';

  @override
  String get logsClearConfirm => 'Clear the log?';

  @override
  String get logsCrash => 'Crash';

  @override
  String get settingsProtocols => 'Protocol settings';

  @override
  String get settingsProtocolsBody => 'WireGuard, OpenVPN, Hysteria2, TUIC';

  @override
  String get settingsShare => 'Share proxy';

  @override
  String get settingsShareBody =>
      'Other devices on your Wi-Fi or hotspot use this VPN';

  @override
  String get protoIntro =>
      'These override what the file or link says, for every server of that type. \"As the file\" changes nothing. They apply from the next connection.';

  @override
  String get protoAsFile => 'As the file';

  @override
  String get protoWgMtu => 'MTU';

  @override
  String get protoWgMtuBody =>
      'Smaller (1280) helps when pages stall on mobile data.';

  @override
  String get protoWgKeepalive => 'Keepalive';

  @override
  String get protoWgKeepaliveBody =>
      'Keeps the connection open behind the operator\'s NAT; 25 s is common.';

  @override
  String get protoOff => 'Off';

  @override
  String protoSeconds(String n) {
    return '$n s';
  }

  @override
  String get protoOvpnTls => 'Minimum TLS version';

  @override
  String get protoOvpnTlsBody =>
      'Old routers (MikroTik RouterOS 6) may need TLS 1.0.';

  @override
  String get protoOvpnLegacy => 'Accept old certificates';

  @override
  String get protoOvpnLegacyBody =>
      'For routers whose certificates use SHA-1 / MD5 or short keys. Less safe; only if the connection fails because of the certificate.';

  @override
  String get protoHy2Down => 'Download speed (Mbit/s)';

  @override
  String get protoHy2Up => 'Upload speed (Mbit/s)';

  @override
  String get protoHy2Body =>
      'Your real line speed (Brutal). Too high makes it worse; \"Automatic\" uses BBR.';

  @override
  String get protoAuto => 'Automatic';

  @override
  String get protoTuicCc => 'Congestion control';

  @override
  String get protoTuicUdp => 'UDP relay mode';

  @override
  String get protoOthers =>
      'VLESS, VMess, Trojan, Shadowsocks: TLS fingerprint, fragment and mux are in Settings > Connection.';

  @override
  String get protoReset => 'Back to the files\' values';

  @override
  String get androidQuick => 'Quick access';

  @override
  String get androidTile => 'Quick Settings tile';

  @override
  String get androidTileBody =>
      'Connect / disconnect from the notification panel.';

  @override
  String get androidWidget => 'Home-screen widget';

  @override
  String get androidWidgetBody =>
      'State and a connect button on the home screen.';

  @override
  String get androidShortcut => 'Connect shortcut';

  @override
  String get androidShortcutBody =>
      'An icon on the home screen that connects or disconnects.';

  @override
  String get androidAdd => 'Add';

  @override
  String get androidAdded => 'Added';

  @override
  String get androidAlready => 'Already added';

  @override
  String get androidAsked => 'Confirm on the screen Android shows';

  @override
  String get androidUnsupported =>
      'This phone does not let apps add it; add it by hand (long-press the home screen or edit the quick panel).';

  @override
  String get androidAlwaysOnBody =>
      'Android starts the VPN by itself and can block internet without it: open the system VPN page, then this app\'s gear icon.';

  @override
  String get androidNotifications => 'Notifications';

  @override
  String get androidNotificationsBody =>
      'The connection notification (Android needs it while connected).';

  @override
  String get notifSpeeds => 'Show live speeds';

  @override
  String get notifSpeedsBody =>
      'Adds the current upload and download speed to the connection notification. The core then reports traffic in the background, every few seconds, which uses a little battery.';

  @override
  String get shareIntro =>
      'While connected, other devices on the same Wi-Fi or on this phone\'s hotspot can use this VPN as a proxy (SOCKS5 and HTTP on one port). Enter it in that device\'s Wi-Fi proxy or app settings.';

  @override
  String get shareOn => 'Share the connection';

  @override
  String get sharePort => 'Port';

  @override
  String get sharePassword => 'Username and password';

  @override
  String get sharePasswordBody =>
      'Strongly recommended: without it anyone on the network can use your VPN.';

  @override
  String get shareAddresses => 'Addresses for the other device';

  @override
  String get shareNoAddress =>
      'Connect to Wi-Fi or turn on the hotspot to see the address.';

  @override
  String get shareNewPassword => 'New password';

  @override
  String get shareReconnected => 'Reconnecting with the new settings.';

  @override
  String get shareWarn =>
      'Other devices\' traffic goes through this phone and uses your subscription\'s data.';

  @override
  String get errWgNoHandshake =>
      'The WireGuard server never answered (no handshake). Usually the network blocks WireGuard, or the file is old (server / key changed). Try the same file in the official WireGuard app on this network.';

  @override
  String get errWgNoTraffic =>
      'WireGuard connected to the server (handshake done), but no traffic comes back. Check the file\'s Address / AllowedIPs, or the server\'s own internet.';

  @override
  String get errWgNeedDetail =>
      'WireGuard did not get through. Turn on Settings > Advanced > Detailed log and connect once more: then the app can tell whether the server answers.';

  @override
  String get errOvpnAuth =>
      'The OpenVPN server refused the user name or password. Check them (edit the profile) or ask your provider.';

  @override
  String get errOvpnNoResponse =>
      'The OpenVPN server does not answer in time. The network may block OpenVPN, or the address / port in the file is wrong, or the server is down.';

  @override
  String get errOvpnTls =>
      'The secure handshake with the OpenVPN server failed (certificate, TLS version or key). The file may be old or not made for this server.';

  @override
  String get errOvpnTun =>
      'The phone could not create the VPN interface the server asked for. Disconnect other VPN apps and try again.';

  @override
  String get errOvpnCipher =>
      'The server and this profile share no data-channel cipher (the server may call it \"auth failed\"). Check the profile\'s cipher / data-ciphers lines or the server\'s settings.';

  @override
  String get errOvpnConfig =>
      'The OpenVPN engine did not accept this profile. Open the connection log for the exact reason.';

  @override
  String get errOvpnEngine =>
      'The OpenVPN engine is switched on but is not part of this app build. Install a build that includes it.';

  @override
  String get navShop => 'Shop';

  @override
  String get addSheetTitle => 'Add';

  @override
  String get addSheetClipboard => 'From clipboard';

  @override
  String get addSheetClipboardBody => 'Adds the link or config you copied';

  @override
  String get addSheetUrl => 'Add by address';

  @override
  String get addSheetUrlBody =>
      'Subscription link or a single link (vless://, wireguard://…)';

  @override
  String get addSheetQr => 'Scan QR code';

  @override
  String get addSheetQrBody => 'With the camera or from a picture';

  @override
  String get addSheetFile => 'Import a file';

  @override
  String get addSheetFileBody => '.json · .conf · .ovpn · .txt';

  @override
  String get addSheetManual => 'Build a config by hand';

  @override
  String get addSheetManualBody =>
      'Step-by-step form for the supported protocols';

  @override
  String get addClipboardEmpty => 'The clipboard is empty.';

  @override
  String get manualTitle => 'Manual config';

  @override
  String get manualIntro =>
      'What you type becomes a normal share link and is checked like a pasted one before it is saved.';

  @override
  String get manualProtocol => 'Protocol';

  @override
  String get manualName => 'Name (optional)';

  @override
  String get manualHost => 'Server address';

  @override
  String get manualPort => 'Port';

  @override
  String get manualUuid => 'UUID';

  @override
  String get manualPassword => 'Password';

  @override
  String get manualMethod => 'Encryption method';

  @override
  String get manualSecurity => 'Security';

  @override
  String get manualNone => 'None';

  @override
  String get manualSni => 'SNI (server name)';

  @override
  String get manualFingerprint => 'Fingerprint (optional)';

  @override
  String get manualPublicKey => 'REALITY public key';

  @override
  String get manualShortId => 'Short ID';

  @override
  String get manualTransport => 'Transport';

  @override
  String get manualPath => 'Path';

  @override
  String get manualHostHeader => 'Host header (optional)';

  @override
  String get manualServiceName => 'gRPC service name';

  @override
  String get manualVision => 'XTLS Vision (flow)';

  @override
  String get manualInsecure => 'Allow an invalid certificate';

  @override
  String get manualInsecureBody =>
      'Only for your own test servers: anyone in the middle could read the traffic.';

  @override
  String get manualNeedPassword => 'Enter the password.';

  @override
  String get shopSoonTitle => 'The shop is not open yet';

  @override
  String get shopSoonBody =>
      'Account sign-in, subscription management and buying will be turned on in a later update. Until then you can add your own config or subscription with +.';

  @override
  String get shopReadyTitle => 'Buy or renew';

  @override
  String get shopReadyBody =>
      'Plans and prices come from our shop server; after payment the subscription is added to the app.';

  @override
  String get shopAddOwn => 'Add my own config';

  @override
  String get shopComing => 'Coming';

  @override
  String get shopComingLogin => 'Account sign-in';

  @override
  String get shopComingLoginBody => 'With your subscription link or a username';

  @override
  String get shopComingManage => 'Manage and renew';

  @override
  String get shopComingManageBody => 'Data and days left, renew inside the app';

  @override
  String get shopComingBuy => 'Buy a plan';

  @override
  String get shopComingBuyBody => 'Card transfer with admin approval, or USDT';

  @override
  String get homeRefreshSub => 'Update subscription';

  @override
  String get serversFilesGroup => 'WG/OVPN files';

  @override
  String get serversFastestNone => 'No server in this group answered.';

  @override
  String serversFastestPicked(String name) {
    return 'Fastest: $name';
  }

  @override
  String serversSubtitle(int servers, int groups) {
    return '$servers servers · $groups groups';
  }

  @override
  String get serversSearch => 'Search name, protocol or address';

  @override
  String get commonClear => 'Clear';

  @override
  String get serversAllProtocols => 'All';

  @override
  String get serversNoMatch => 'Nothing matches.';

  @override
  String get serversUdpReady => 'UDP · ready';

  @override
  String get settingsSearch => 'Search settings, e.g. DNS';

  @override
  String get settingsModeSimple => 'Simple';

  @override
  String get settingsNoMatch => 'No setting matches.';

  @override
  String get settingsSimpleHint =>
      'Simple shows the everyday settings. Switch to Advanced to see all of them; search always finds every setting.';

  @override
  String get groupAccount => 'Account and subscription';

  @override
  String get groupAccountBody => 'Subscriptions, globe origin, server info';

  @override
  String get groupConnectionBody =>
      'Kill switch, start on boot, automatic connection, proxy sharing';

  @override
  String get groupRouting => 'Routing and DNS';

  @override
  String get groupRoutingBody => 'Routing mode, per-app tunnel, DNS, IPv6';

  @override
  String get groupCores => 'Cores and protocols';

  @override
  String get groupCoresBody =>
      'Core log, TUN options, anti-censorship, protocol options';

  @override
  String get groupAppearance => 'Appearance and language';

  @override
  String get groupAppearanceBody =>
      'Theme, language, digits, calendar, animation';

  @override
  String get groupNotifications => 'Notifications';

  @override
  String get groupNotificationsBody =>
      'Android\'s notification settings for this app';

  @override
  String get groupSecurityBody => 'App lock, screenshot protection, privacy';

  @override
  String get groupData => 'Data and backup';

  @override
  String get groupDataBody => 'Encrypted backup, restore, statistics';

  @override
  String get groupSupport => 'Support and about';

  @override
  String get groupSupportBody => 'Contact, connection log, licenses, version';

  @override
  String get settingsEmptyGroup =>
      'Everything on this page is under Advanced. Switch to Advanced at the top of Settings.';

  @override
  String get settingsMoreAdvanced => 'More options are shown in Advanced mode.';

  @override
  String get settingsPrivacyBody => 'What the app stores and sends';

  @override
  String get testUrlsTitle => 'Test addresses';

  @override
  String get testUrlsIntro =>
      'Used only for measuring: the real delay through each server and the exit IP / country after connecting. Only http and https addresses are accepted.';

  @override
  String get testUrlsDelay => 'Real delay test address';

  @override
  String get testUrlsDelayHint =>
      'Should answer quickly with an empty page (e.g. 204).';

  @override
  String get testUrlsIp => 'Exit IP and country address';

  @override
  String get testUrlsIpFallback => 'Fallback address (optional)';

  @override
  String get testUrlsIpHint =>
      'Both are asked at once; the first real answer is used. JSON (ip, country_code) or Cloudflare trace format.';

  @override
  String get testUrlsReconnect => 'Takes effect on the next connection';

  @override
  String get testUrlsDefault => 'Default';

  @override
  String get testUrlsTest => 'Try them';

  @override
  String get testUrlsTesting => 'Testing…';

  @override
  String get testUrlsSaved => 'Saved.';

  @override
  String get testUrlsSavedReconnect => 'Saved. Used from the next connection.';

  @override
  String testUrlsDelayOk(String ms) {
    return 'Delay test: answered in $ms ms';
  }

  @override
  String get testUrlsDelayFail => 'Delay test: no answer';

  @override
  String testUrlsIpOk(String ip, String country) {
    return 'Exit IP: $ip ($country)';
  }

  @override
  String get testUrlsIpFail => 'Exit IP: no answer from either address';

  @override
  String get testUrlsErrEmpty => 'Enter an address.';

  @override
  String get testUrlsErrSpaces => 'An address cannot contain spaces.';

  @override
  String get testUrlsErrScheme => 'Only http:// or https:// addresses.';

  @override
  String get testUrlsErrHost => 'The address has no server name.';

  @override
  String get announceOpenTitle => 'Open this link?';

  @override
  String get announceOpen => 'Open';

  @override
  String get announceOpenLink => 'Open the link';

  @override
  String usageDaysUnit(String n) {
    return '$n d';
  }

  @override
  String get usageUnlimited => 'Unlimited';

  @override
  String get usageRefreshed => 'Subscription updated';

  @override
  String usageRefreshFailed(String reason) {
    return 'Update failed: $reason';
  }

  @override
  String serverReplacedNotice(String name) {
    return 'The selected server was removed by the update. Selected instead: $name';
  }

  @override
  String get homeConnectedWord => 'Connected';

  @override
  String get homeDisconnectedWord => 'Disconnected';

  @override
  String get themeNote =>
      'Changing the theme recolors the rings, buttons, cards, charts and navigation together. The layout stays the same.';

  @override
  String get fabTitle => 'Floating button';

  @override
  String get fabTitleBody =>
      'Size, position and behavior of the connect button';

  @override
  String get fabSize => 'Size';

  @override
  String get fabSizeSmall => 'Small';

  @override
  String get fabSizeDefault => 'Default';

  @override
  String get fabSizeLarge => 'Large';

  @override
  String get fabFixed => 'Fixed position';

  @override
  String get fabFixedBody => 'Turns dragging off';

  @override
  String get fabSnap => 'Snap to the edge';

  @override
  String get fabSnapMargin => 'Edge margin';

  @override
  String get fabAutoDim => 'Dim when idle';

  @override
  String get fabOff => 'Off';

  @override
  String get fabShowPing => 'Show the Ping pill';

  @override
  String get fabHaptic => 'Haptic feedback';

  @override
  String get fabConfirmDisconnect => 'Confirm before disconnecting';

  @override
  String get fabConfirmDisconnectQ => 'Disconnect the VPN?';

  @override
  String get fabShowEverywhere => 'Show on all screens';

  @override
  String get fabShowEverywhereBody => 'Off: only on Home';

  @override
  String get fabReset => 'Reset position';

  @override
  String get fabLabelConnecting => 'Connecting, tap to cancel';

  @override
  String get fabLabelLocked => 'Subscription ended, tap for details';

  @override
  String get fabMoveLeft => 'Move to the left edge';

  @override
  String get fabMoveRight => 'Move to the right edge';

  @override
  String get fabPing => 'Ping';

  @override
  String get fabNoServerHint => 'Choose a server first';

  @override
  String get cfgChooseServer => 'Choose a server';

  @override
  String get cfgChooseServerBody => 'Tap to open the Servers tab';

  @override
  String get cfgExitIp => 'Exit IP';

  @override
  String get cfgCopied => 'Copied';

  @override
  String get cfgDownSpeed => 'Download';

  @override
  String get cfgUpSpeed => 'Upload';

  @override
  String cfgTotalOf(String value) {
    return 'total $value';
  }

  @override
  String cfgPerSecond(String value) {
    return '$value/s';
  }

  @override
  String get settingsShowIp => 'Show the exit IP on Home';

  @override
  String get serversConnectFastest => 'Connect fastest';

  @override
  String serversSelectedHint(String name) {
    return 'Selected: $name';
  }

  @override
  String get settingsGlobeOrigin => 'Globe origin';

  @override
  String get settingsGlobeOriginBody =>
      'The country the arcs on the home globe start from. Default: Iran (Tehran).';

  @override
  String get globeOriginSearch => 'Search country';

  @override
  String get failoverTitle => 'Automatic connection';

  @override
  String get failoverBody =>
      'When the chosen server of a subscription does not answer, the other servers of the same subscription are tried one at a time. Turn it on or off for each subscription in the Servers tab.';

  @override
  String get failoverAttempts => 'Servers to try';

  @override
  String get failoverAttemptsBody =>
      'At most this many, the chosen one included';

  @override
  String get failoverTimeout => 'Time per attempt';

  @override
  String get failoverTimeoutBody =>
      'How long one server may take to answer through the tunnel';

  @override
  String failoverSeconds(String n) {
    return '$n s';
  }

  @override
  String errFailoverAll(String n) {
    return 'None of the $n servers tried answered. Check your network or try another subscription.';
  }

  @override
  String get serversAutoConnect => 'Automatic connection';

  @override
  String serversHeaderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n servers',
      one: '1 server',
    );
    return '$_temp0';
  }

  @override
  String get serversMenu => 'More';

  @override
  String get serversUnfavorite => 'Remove from favorites';

  @override
  String get settingsShowInfoEntries => 'Show info entries';

  @override
  String get settingsShowInfoEntriesBody =>
      'Some panels add fake entries that only carry information (user code, quota, expiry). They are never servers. Off: shown only in the subscription details. On: also listed, read-only, above the servers.';

  @override
  String get subsInfoTitle => 'Information from the panel';

  @override
  String get shopDevTitle => 'Under development';

  @override
  String get shopDevBody =>
      'The shop is not open yet. You can already add your own configs and subscriptions.';

  @override
  String get aboutPrivacyBodyNoShop =>
      'Your settings, configs and subscriptions stay on this phone, and no log of your traffic is kept. The app only contacts the addresses you give it: your subscription links and the test addresses in the settings.';

  @override
  String profilesErrUnsafe(String directive) {
    return 'This file asks OpenVPN to run programs or open a control port ($directive). The app never runs scripts, so the file was not imported.';
  }

  @override
  String get serversCoreTitle => 'Core';

  @override
  String get serversSourceTitle => 'Configs & subscriptions';

  @override
  String get serversSortPing => 'Sort: ping';

  @override
  String get serversSortList => 'Sort: list order';

  @override
  String get settingsSendDevice =>
      'Send device info to the subscription provider';

  @override
  String get settingsSendDeviceBody =>
      'Lets your provider enforce its device limit. Sends a hashed device ID, the phone model and the Android version, only to your own subscription links.';

  @override
  String get sendDeviceOffTitle => 'Turn off device info?';

  @override
  String get sendDeviceOffBody =>
      'Subscriptions that limit the number of devices may stop working or refuse to update on this phone while this is off.';

  @override
  String get sendDeviceOffConfirm => 'Turn off';

  @override
  String get settingsThisDevice => 'This device';

  @override
  String thisDeviceLine(String model, String os, String id) {
    return '$model · Android $os · ID $id';
  }

  @override
  String get thisDeviceCopy => 'Copy device ID';

  @override
  String get thisDeviceCopied =>
      'Device ID copied. Send it to support if you need a slot freed.';

  @override
  String get deviceLimitTitle => 'Device limit reached';

  @override
  String get deviceLimitBody =>
      'Device limit reached for this subscription. Remove an old device in your account or contact support. Your servers are kept.';

  @override
  String get deviceLimitContact => 'Contact support';

  @override
  String get aboutPrivacyDevice =>
      'Device limit: when you add or update a subscription, the app sends your provider a hashed device ID (SHA-256 of the Android ID with a brand-specific salt, never the raw value), the phone model and the Android version, plus the app name in the User-Agent. This goes only to the address of that subscription link, never to a third party, and is never written to the log. You can turn it off in Settings > Account and subscription; subscriptions that limit devices may then stop working.';

  @override
  String get shopActBuy => 'Buy';

  @override
  String get shopActInvite => 'Invite';

  @override
  String get shopAmount => 'Amount';

  @override
  String get shopBalance => 'Balance';

  @override
  String get shopBuyAsk => 'How do you want to continue?';

  @override
  String get shopChangePassword => 'Change password';

  @override
  String get shopCheckoutTitle => 'Checkout';

  @override
  String get shopChooseMethod => 'Choose a payment method first.';

  @override
  String get shopCoupon => 'Coupon code';

  @override
  String get shopCouponApply => 'Apply';

  @override
  String shopCouponOk(String amount) {
    return 'Coupon applied: -$amount';
  }

  @override
  String get shopCryptoAddress => 'Address';

  @override
  String shopCryptoStep(String amount, String asset, String network) {
    return 'Send exactly $amount $asset on the $network network to the address below. A different amount or network is not detected.';
  }

  @override
  String get shopCurrentPassword => 'Current password';

  @override
  String shopDaysLeft(String days) {
    return '$days days left';
  }

  @override
  String get shopDeleteAccount => 'Request account deletion';

  @override
  String get shopDeleteBody =>
      'Your account and its data will be deleted after the shop team reviews the request. Subscriptions already added to this app stay on this phone.';

  @override
  String get shopDeleteSent => 'The request was sent.';

  @override
  String get shopDevices => 'Devices and sessions';

  @override
  String get shopDiscount => 'Discount';

  @override
  String get shopEmail => 'Email (optional)';

  @override
  String get shopEndSession => 'Log this device out';

  @override
  String get shopErrAnswer => 'The shop’s answer could not be understood.';

  @override
  String get shopErrBalance => 'Your wallet balance is not enough.';

  @override
  String get shopErrCode => 'The code is wrong.';

  @override
  String get shopErrCodeExpired => 'The code has expired. Ask for a new one.';

  @override
  String get shopErrCoupon => 'This coupon is not valid.';

  @override
  String get shopErrCredentials => 'Wrong email or password.';

  @override
  String get shopErrLimited =>
      'This sign-in is limited. Log in with your email and password to do this.';

  @override
  String shopErrRate(int s) {
    return 'Too many tries. Wait $s seconds and try again.';
  }

  @override
  String get shopErrSession => 'Your session ended. Please log in again.';

  @override
  String get shopErrValidation => 'Please check the fields and try again.';

  @override
  String get shopFromStaff => 'Support';

  @override
  String get shopFromYou => 'You';

  @override
  String get shopGatewayCheck => 'I paid: check now';

  @override
  String get shopGatewayOpen => 'Open the payment page';

  @override
  String get shopGatewayStep =>
      'Open the payment page and pay. When you come back, this page updates by itself.';

  @override
  String get shopGuestNote =>
      'New customer: your account and subscription are created after the payment. Tell us how to reach you.';

  @override
  String get shopGuestPhone => 'Phone number';

  @override
  String get shopGuestTelegram => 'Telegram username';

  @override
  String get shopHaveSub => 'I already have a subscription';

  @override
  String get shopHaveSubBody =>
      'Sign in with a subscription that is already in this app.';

  @override
  String shopHello(String name) {
    return 'Hello, $name';
  }

  @override
  String shopLastSeen(String date) {
    return 'Last seen $date';
  }

  @override
  String shopLastUpdated(String date) {
    return 'Last updated: $date. The server could not be reached.';
  }

  @override
  String get shopLimitedBanner =>
      'Limited sign-in (from your subscription). Log in with your phone number to buy or change settings.';

  @override
  String get shopLockPrompt => 'Open your account';

  @override
  String get shopLockedBody =>
      'The account area is locked. Confirm with your fingerprint, face or phone PIN.';

  @override
  String get shopLogin => 'Log in';

  @override
  String get shopLoginBody => 'With your email and password.';

  @override
  String get shopLoginCode => 'Code';

  @override
  String get shopLoginEmail => 'Email';

  @override
  String get shopLoginEmailInvalid => 'Enter a valid email address.';

  @override
  String get shopLoginForgot => 'Forgot your password?';

  @override
  String get shopLoginHidePassword => 'Hide password';

  @override
  String get shopLoginOr => 'Or';

  @override
  String get shopLoginPassword => 'Password';

  @override
  String get shopLoginPasswordEmpty => 'Enter your password.';

  @override
  String get shopLoginPhone => 'Phone number';

  @override
  String shopLoginResend(int s) {
    return 'Send again in $s s';
  }

  @override
  String get shopLoginSendCode => 'Send code';

  @override
  String get shopLoginSubFail =>
      'The shop did not recognize a subscription in this app.';

  @override
  String get shopLoginSubNone => 'There is no subscription in this app yet.';

  @override
  String get shopLoginShowPassword => 'Show password';

  @override
  String get shopLoginTelegram => 'Log in with Telegram';

  @override
  String get shopLoginTelegramWait => 'Waiting for Telegram…';

  @override
  String get shopLoginTitle => 'Log in';

  @override
  String get shopLoginVerify => 'Log in';

  @override
  String get shopLoginWithCode => 'SMS code';

  @override
  String get shopLoginWithPassword => 'Email and password';

  @override
  String get shopLogout => 'Log out';

  @override
  String get shopLogoutBody =>
      'You will be logged out of your account. Subscriptions already added to the app stay in the app.';

  @override
  String get shopMethodCard => 'Card to card';

  @override
  String get shopMethodCrypto => 'Crypto';

  @override
  String get shopMethodGateway => 'Online payment';

  @override
  String get shopMethodGatewayHint => 'Pay on the bank or gateway page.';

  @override
  String get shopMethodWallet => 'Wallet balance';

  @override
  String get shopMethodWalletHint => 'Pay from your balance at once.';

  @override
  String get shopMore => 'More';

  @override
  String get shopName => 'Name';

  @override
  String get shopNewCustomer => 'I am a new customer';

  @override
  String get shopNewCustomerBody =>
      'Pay first; your account is created for you.';

  @override
  String get shopNewPassword => 'New password (at least 8 characters)';

  @override
  String get shopNewTicket => 'New ticket';

  @override
  String get shopNoSessions => 'No other devices are logged in.';

  @override
  String get shopNoSubs => 'No subscription yet. Buy a plan to start.';

  @override
  String get shopNoTickets => 'No tickets yet.';

  @override
  String get shopNoTransactions => 'No transactions yet.';

  @override
  String get shopOpenWeb => 'Open on the website';

  @override
  String get shopPay => 'Pay';

  @override
  String get shopPlansTitle => 'Plans';

  @override
  String get shopProfile => 'Profile';

  @override
  String get shopPublicBody =>
      'Plans and prices come from the website. Log in to see your account, or buy as a new customer.';

  @override
  String get shopPublicTitle => 'Buy a subscription';

  @override
  String get shopRecommended => 'Recommended';

  @override
  String get shopReferral => 'Invite friends';

  @override
  String get shopReferralCode => 'Your code';

  @override
  String shopReferralEarned(String amount) {
    return 'Earned: $amount';
  }

  @override
  String shopReferralInvited(String n) {
    return 'Invited friends: $n';
  }

  @override
  String get shopReferralLink => 'Your link';

  @override
  String get shopSaved => 'Saved';

  @override
  String get shopSessions => 'Logged-in devices';

  @override
  String get shopSubActive => 'Active';

  @override
  String get shopSubExpired => 'Expired';

  @override
  String get shopSubsTitle => 'Your subscriptions';

  @override
  String get shopSuccessAdded => 'It was added to the Servers screen.';

  @override
  String shopSuccessExpiry(String date) {
    return 'Valid until $date';
  }

  @override
  String get shopTicketAnswered => 'Answered';

  @override
  String get shopTicketClosed => 'Closed';

  @override
  String get shopTicketMessage => 'Your message';

  @override
  String get shopTicketOpen => 'Open';

  @override
  String get shopTicketReply => 'Write a reply';

  @override
  String get shopTicketSend => 'Send';

  @override
  String get shopTicketSubject => 'Subject';

  @override
  String get shopTickets => 'Support tickets';

  @override
  String get shopTopUp => 'Top up wallet';

  @override
  String get shopTopUpAmount => 'Amount to add';

  @override
  String get shopTopUpDone => 'Wallet topped up!';

  @override
  String get shopTotal => 'Total';

  @override
  String get shopTransactions => 'Transactions';

  @override
  String get shopTxPurchase => 'Purchase';

  @override
  String get shopTxRefund => 'Refund';

  @override
  String get shopTxReward => 'Reward';

  @override
  String get shopTxTopup => 'Top-up';

  @override
  String get shopUnlock => 'Unlock';

  @override
  String get shopUpgrade => 'Upgrade';

  @override
  String shopUsage(String used, String total) {
    return '$used of $total used';
  }

  @override
  String get shopWallet => 'Wallet';

  @override
  String get shopWebBlocked =>
      'This address is not allowed here, so it was not opened.';

  @override
  String get shopSecureScreens => 'Block screenshots in the shop';

  @override
  String get shopSecureScreensBody =>
      'No screenshots on the shop’s login and payment screens.';

  @override
  String get shopLockAccount => 'Lock the shop account';

  @override
  String get shopLockAccountBody =>
      'Asks for your fingerprint, face or phone PIN before showing your shop account.';
}
