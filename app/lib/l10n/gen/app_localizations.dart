import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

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
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('fa'),
    Locale('fr'),
    Locale('ru'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navServers.
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get navServers;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navRouting.
  ///
  /// In en, this message translates to:
  /// **'Routing'**
  String get navRouting;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy subscription'**
  String get homeBuy;

  /// No description provided for @homeAddConfig.
  ///
  /// In en, this message translates to:
  /// **'Add config'**
  String get homeAddConfig;

  /// No description provided for @homeConnectLabel.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get homeConnectLabel;

  /// No description provided for @homeConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get homeConnecting;

  /// No description provided for @homeVerifying.
  ///
  /// In en, this message translates to:
  /// **'Checking the connection…'**
  String get homeVerifying;

  /// No description provided for @homeDisconnecting.
  ///
  /// In en, this message translates to:
  /// **'Disconnecting…'**
  String get homeDisconnecting;

  /// No description provided for @homeFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get homeFailed;

  /// No description provided for @homeDetails.
  ///
  /// In en, this message translates to:
  /// **'Connection details'**
  String get homeDetails;

  /// No description provided for @homeDisconnectLabel.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get homeDisconnectLabel;

  /// No description provided for @errNoProfile.
  ///
  /// In en, this message translates to:
  /// **'Add a config first.'**
  String get errNoProfile;

  /// No description provided for @errPermission.
  ///
  /// In en, this message translates to:
  /// **'VPN permission was not given.'**
  String get errPermission;

  /// No description provided for @errStart.
  ///
  /// In en, this message translates to:
  /// **'The connection could not start.'**
  String get errStart;

  /// No description provided for @errNoResponse.
  ///
  /// In en, this message translates to:
  /// **'The server does not answer. Check the config or try another server.'**
  String get errNoResponse;

  /// No description provided for @addTitle.
  ///
  /// In en, this message translates to:
  /// **'Add config'**
  String get addTitle;

  /// No description provided for @addFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'From clipboard'**
  String get addFromClipboard;

  /// No description provided for @addSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get addSave;

  /// No description provided for @addSaved.
  ///
  /// In en, this message translates to:
  /// **'Config saved'**
  String get addSaved;

  /// No description provided for @addErrUuid.
  ///
  /// In en, this message translates to:
  /// **'The user ID (UUID) in the link is not valid.'**
  String get addErrUuid;

  /// No description provided for @addErrHost.
  ///
  /// In en, this message translates to:
  /// **'The server address in the link is not valid.'**
  String get addErrHost;

  /// No description provided for @addErrPort.
  ///
  /// In en, this message translates to:
  /// **'The port in the link is not valid.'**
  String get addErrPort;

  /// No description provided for @addErrTransport.
  ///
  /// In en, this message translates to:
  /// **'The transport \"{transport}\" is not supported by this core.'**
  String addErrTransport(String transport);

  /// No description provided for @addErrSecurity.
  ///
  /// In en, this message translates to:
  /// **'The security type \"{security}\" is not supported.'**
  String addErrSecurity(String security);

  /// No description provided for @addErrReality.
  ///
  /// In en, this message translates to:
  /// **'This REALITY link has no public key (pbk).'**
  String get addErrReality;

  /// No description provided for @addErrEncryption.
  ///
  /// In en, this message translates to:
  /// **'This VLESS encryption type ({kind}) is not supported.'**
  String addErrEncryption(String kind);

  /// No description provided for @addServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get addServer;

  /// No description provided for @addTabLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get addTabLink;

  /// No description provided for @addTabQr.
  ///
  /// In en, this message translates to:
  /// **'QR'**
  String get addTabQr;

  /// No description provided for @addTabFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get addTabFile;

  /// No description provided for @addLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Subscription link or config links (one per line)'**
  String get addLinkHint;

  /// No description provided for @addScanCamera.
  ///
  /// In en, this message translates to:
  /// **'Scan with camera'**
  String get addScanCamera;

  /// No description provided for @addQrFromImage.
  ///
  /// In en, this message translates to:
  /// **'QR from a picture'**
  String get addQrFromImage;

  /// No description provided for @addPickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get addPickFile;

  /// No description provided for @addFound.
  ///
  /// In en, this message translates to:
  /// **'{count} configs found'**
  String addFound(int count);

  /// No description provided for @addIsSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription link'**
  String get addIsSubscription;

  /// No description provided for @addAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get addAdding;

  /// No description provided for @addNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing usable was found.'**
  String get addNothing;

  /// No description provided for @addErrUnknownScheme.
  ///
  /// In en, this message translates to:
  /// **'This link type is not recognised.'**
  String get addErrUnknownScheme;

  /// No description provided for @addErrLater.
  ///
  /// In en, this message translates to:
  /// **'{scheme} arrives in a later version.'**
  String addErrLater(String scheme);

  /// No description provided for @addErrMethod.
  ///
  /// In en, this message translates to:
  /// **'The Shadowsocks method \"{method}\" is not supported.'**
  String addErrMethod(String method);

  /// No description provided for @addErrPlugin.
  ///
  /// In en, this message translates to:
  /// **'The Shadowsocks plugin \"{plugin}\" is not supported.'**
  String addErrPlugin(String plugin);

  /// No description provided for @addErrBadLink.
  ///
  /// In en, this message translates to:
  /// **'The link is damaged.'**
  String get addErrBadLink;

  /// No description provided for @addNoCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened.'**
  String get addNoCamera;

  /// No description provided for @fetchBadUrl.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid subscription link.'**
  String get fetchBadUrl;

  /// No description provided for @fetchHttp.
  ///
  /// In en, this message translates to:
  /// **'The panel answered with error {code}.'**
  String fetchHttp(String code);

  /// No description provided for @fetchNetwork.
  ///
  /// In en, this message translates to:
  /// **'The panel could not be reached.'**
  String get fetchNetwork;

  /// No description provided for @fetchTimeout.
  ///
  /// In en, this message translates to:
  /// **'The panel did not answer in time.'**
  String get fetchTimeout;

  /// No description provided for @fetchEmpty.
  ///
  /// In en, this message translates to:
  /// **'The subscription is empty.'**
  String get fetchEmpty;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Add this?'**
  String get importTitle;

  /// No description provided for @importFromOtherApp.
  ///
  /// In en, this message translates to:
  /// **'Opened from another app.'**
  String get importFromOtherApp;

  /// No description provided for @importWarn.
  ///
  /// In en, this message translates to:
  /// **'Only add links from sources you trust: a config decides where your traffic goes.'**
  String get importWarn;

  /// No description provided for @importAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get importAdd;

  /// No description provided for @importCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get importCancel;

  /// No description provided for @serversAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic (fastest)'**
  String get serversAuto;

  /// No description provided for @serversAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Picks the fastest working server and switches only when another one is clearly faster.'**
  String get serversAutoHint;

  /// No description provided for @serversManualGroup.
  ///
  /// In en, this message translates to:
  /// **'My configs'**
  String get serversManualGroup;

  /// No description provided for @serversTestAll.
  ///
  /// In en, this message translates to:
  /// **'Test all'**
  String get serversTestAll;

  /// No description provided for @serversTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get serversTesting;

  /// No description provided for @serversEmpty.
  ///
  /// In en, this message translates to:
  /// **'No servers yet. Add a subscription or a config.'**
  String get serversEmpty;

  /// No description provided for @serversNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get serversNoAnswer;

  /// No description provided for @serversNotTested.
  ///
  /// In en, this message translates to:
  /// **'Not tested'**
  String get serversNotTested;

  /// No description provided for @serversMs.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String serversMs(String ms);

  /// No description provided for @serversTcpLabel.
  ///
  /// In en, this message translates to:
  /// **'TCP ping'**
  String get serversTcpLabel;

  /// No description provided for @serversDelayLabel.
  ///
  /// In en, this message translates to:
  /// **'Real delay'**
  String get serversDelayLabel;

  /// No description provided for @serversNeedDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect first to test this group.'**
  String get serversNeedDisconnect;

  /// No description provided for @serversSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} configs need a later version of the app.'**
  String serversSkipped(int count);

  /// No description provided for @serverDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Server details'**
  String get serverDetailsTitle;

  /// No description provided for @serverUse.
  ///
  /// In en, this message translates to:
  /// **'Use this server'**
  String get serverUse;

  /// No description provided for @serverInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get serverInUse;

  /// No description provided for @serverFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get serverFavorite;

  /// No description provided for @serverDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get serverDelete;

  /// No description provided for @serverTestNow.
  ///
  /// In en, this message translates to:
  /// **'Test this server'**
  String get serverTestNow;

  /// No description provided for @speedTest.
  ///
  /// In en, this message translates to:
  /// **'Speed test'**
  String get speedTest;

  /// No description provided for @speedRunning.
  ///
  /// In en, this message translates to:
  /// **'Measuring…'**
  String get speedRunning;

  /// No description provided for @speedNeedConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect first to measure the speed.'**
  String get speedNeedConnect;

  /// No description provided for @speedDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get speedDownload;

  /// No description provided for @speedUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get speedUpload;

  /// No description provided for @speedMbps.
  ///
  /// In en, this message translates to:
  /// **'{value} Mbit/s'**
  String speedMbps(String value);

  /// No description provided for @speedFailed.
  ///
  /// In en, this message translates to:
  /// **'The measurement failed.'**
  String get speedFailed;

  /// No description provided for @subsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subsTitle;

  /// No description provided for @subsUsedOf.
  ///
  /// In en, this message translates to:
  /// **'{used} of {total}'**
  String subsUsedOf(String used, String total);

  /// No description provided for @subsUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get subsUnlimited;

  /// No description provided for @subsDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Ends today} =1{1 day left} other{{days} days left}}'**
  String subsDaysLeft(int days);

  /// No description provided for @subsExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get subsExpired;

  /// No description provided for @subsNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'No expiry date'**
  String get subsNoExpiry;

  /// No description provided for @subsExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String subsExpires(String date);

  /// No description provided for @subsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated: {when}'**
  String subsUpdated(String when);

  /// No description provided for @subsUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get subsUpdateNow;

  /// No description provided for @subsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'The last update failed. The previous server list is kept.'**
  String get subsUpdateFailed;

  /// No description provided for @subsHistory.
  ///
  /// In en, this message translates to:
  /// **'Update history'**
  String get subsHistory;

  /// No description provided for @subsHistoryOk.
  ///
  /// In en, this message translates to:
  /// **'{count} servers'**
  String subsHistoryOk(int count);

  /// No description provided for @subsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete subscription'**
  String get subsDelete;

  /// No description provided for @subsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get subsSupport;

  /// No description provided for @subsServers.
  ///
  /// In en, this message translates to:
  /// **'{count} servers'**
  String subsServers(int count);

  /// No description provided for @subsRunningOut.
  ///
  /// In en, this message translates to:
  /// **'Almost used up: less than 3 days or 10% of the data left.'**
  String get subsRunningOut;

  /// No description provided for @subsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add subscription or config'**
  String get subsAdd;

  /// No description provided for @subsAnnounce.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get subsAnnounce;

  /// No description provided for @subsAutoUpdate.
  ///
  /// In en, this message translates to:
  /// **'Automatic update'**
  String get subsAutoUpdate;

  /// No description provided for @subsIntervalPanel.
  ///
  /// In en, this message translates to:
  /// **'As the panel says (every {hours} h)'**
  String subsIntervalPanel(int hours);

  /// No description provided for @subsInterval.
  ///
  /// In en, this message translates to:
  /// **'Every {hours} h'**
  String subsInterval(int hours);

  /// No description provided for @subsNextUpdate.
  ///
  /// In en, this message translates to:
  /// **'Next update: {when}'**
  String subsNextUpdate(String when);

  /// No description provided for @subsAutoOff.
  ///
  /// In en, this message translates to:
  /// **'Off. Updated only with the update button.'**
  String get subsAutoOff;

  /// No description provided for @serversAllGroup.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get serversAllGroup;

  /// No description provided for @serversUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get serversUpdate;

  /// No description provided for @serversUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get serversUpdating;

  /// No description provided for @serversUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated · {count} servers'**
  String serversUpdated(int count);

  /// No description provided for @serversAutoNow.
  ///
  /// In en, this message translates to:
  /// **'Now: {name}'**
  String serversAutoNow(String name);

  /// No description provided for @serversAutoBest.
  ///
  /// In en, this message translates to:
  /// **'Fastest in the last test: {name}'**
  String serversAutoBest(String name);

  /// No description provided for @homeAutoServer.
  ///
  /// In en, this message translates to:
  /// **'Automatic · {name}'**
  String homeAutoServer(String name);

  /// No description provided for @detailsState.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get detailsState;

  /// No description provided for @detailsServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get detailsServer;

  /// No description provided for @detailsProtocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get detailsProtocol;

  /// No description provided for @detailsDuration.
  ///
  /// In en, this message translates to:
  /// **'Connected for'**
  String get detailsDuration;

  /// No description provided for @detailsDownload.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get detailsDownload;

  /// No description provided for @detailsUpload.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get detailsUpload;

  /// No description provided for @detailsIpBefore.
  ///
  /// In en, this message translates to:
  /// **'Public IP before connecting'**
  String get detailsIpBefore;

  /// No description provided for @detailsIpAfter.
  ///
  /// In en, this message translates to:
  /// **'Public IP now'**
  String get detailsIpAfter;

  /// No description provided for @detailsCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get detailsCountry;

  /// No description provided for @detailsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get detailsUnknown;

  /// No description provided for @detailsSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String detailsSource(String source);

  /// No description provided for @detailsTrafficSource.
  ///
  /// In en, this message translates to:
  /// **'Traffic counters come from the sing-box core.'**
  String get detailsTrafficSource;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you want to start?'**
  String get welcomeTitle;

  /// No description provided for @welcomeBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy a subscription'**
  String get welcomeBuyTitle;

  /// No description provided for @welcomeBuyBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a plan and pay; the subscription is added to the app and you renew it right here.'**
  String get welcomeBuyBody;

  /// No description provided for @welcomeBuyTagUsdt.
  ///
  /// In en, this message translates to:
  /// **'USDT: instant'**
  String get welcomeBuyTagUsdt;

  /// No description provided for @welcomeBuyTagCard.
  ///
  /// In en, this message translates to:
  /// **'Card: after approval'**
  String get welcomeBuyTagCard;

  /// No description provided for @welcomeOwnTitle.
  ///
  /// In en, this message translates to:
  /// **'I have my own config'**
  String get welcomeOwnTitle;

  /// No description provided for @welcomeOwnBody.
  ///
  /// In en, this message translates to:
  /// **'From anywhere: subscription link, VLESS / VMess / Trojan / Hysteria config, WireGuard or an OpenVPN file.'**
  String get welcomeOwnBody;

  /// No description provided for @welcomeOpenVpn.
  ///
  /// In en, this message translates to:
  /// **'Have an OpenVPN or WireGuard file? Import it'**
  String get welcomeOpenVpn;

  /// No description provided for @welcomeFooter.
  ///
  /// In en, this message translates to:
  /// **'No sign-up. Without buying, the app is still a complete client.'**
  String get welcomeFooter;

  /// No description provided for @welcomeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get welcomeSkip;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get settingsConnection;

  /// No description provided for @settingsDns.
  ///
  /// In en, this message translates to:
  /// **'DNS'**
  String get settingsDns;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security and privacy'**
  String get settingsSecurity;

  /// No description provided for @settingsKillSwitch.
  ///
  /// In en, this message translates to:
  /// **'Kill switch'**
  String get settingsKillSwitch;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get settingsBackup;

  /// No description provided for @settingsAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get settingsAdvanced;

  /// No description provided for @appearanceDigits.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get appearanceDigits;

  /// No description provided for @appearanceDigitsLocal.
  ///
  /// In en, this message translates to:
  /// **'Local digits'**
  String get appearanceDigitsLocal;

  /// No description provided for @appearanceDigitsLatin.
  ///
  /// In en, this message translates to:
  /// **'Latin digits (123)'**
  String get appearanceDigitsLatin;

  /// No description provided for @appearanceCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get appearanceCalendar;

  /// No description provided for @appearanceCalendarJalali.
  ///
  /// In en, this message translates to:
  /// **'Solar Hijri (Jalali)'**
  String get appearanceCalendarJalali;

  /// No description provided for @appearanceCalendarGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get appearanceCalendarGregorian;

  /// No description provided for @appearancePreview.
  ///
  /// In en, this message translates to:
  /// **'Today: {date}'**
  String appearancePreview(String date);

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeSoftPurple.
  ///
  /// In en, this message translates to:
  /// **'Soft Purple'**
  String get themeSoftPurple;

  /// No description provided for @themeIceBlue.
  ///
  /// In en, this message translates to:
  /// **'Ice Blue'**
  String get themeIceBlue;

  /// No description provided for @themeAurora.
  ///
  /// In en, this message translates to:
  /// **'Aurora'**
  String get themeAurora;

  /// No description provided for @themeMinimalBlue.
  ///
  /// In en, this message translates to:
  /// **'Minimal Blue'**
  String get themeMinimalBlue;

  /// No description provided for @themeMinimalYellow.
  ///
  /// In en, this message translates to:
  /// **'Minimal Yellow'**
  String get themeMinimalYellow;

  /// No description provided for @themeMinimalPink.
  ///
  /// In en, this message translates to:
  /// **'Minimal Pink'**
  String get themeMinimalPink;

  /// No description provided for @themeOled.
  ///
  /// In en, this message translates to:
  /// **'Pure Black'**
  String get themeOled;

  /// No description provided for @themeOledHint.
  ///
  /// In en, this message translates to:
  /// **'Fully black background · less battery on OLED screens'**
  String get themeOledHint;

  /// No description provided for @themeSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get themeSelected;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageNeedsTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation pending'**
  String get languageNeedsTranslation;

  /// No description provided for @languageSearch.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get languageSearch;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String aboutVersion(String version, String build);

  /// No description provided for @aboutSupportEmail.
  ///
  /// In en, this message translates to:
  /// **'Support email'**
  String get aboutSupportEmail;

  /// No description provided for @aboutSupportTelegram.
  ///
  /// In en, this message translates to:
  /// **'Support on Telegram'**
  String get aboutSupportTelegram;

  /// No description provided for @aboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get aboutWebsite;

  /// No description provided for @aboutPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get aboutPrivacyTitle;

  /// No description provided for @aboutPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Your settings, configs and subscriptions stay on this phone, and no log of your traffic is kept. Only when you use the shop does the app talk to the shop’s server. It sends what you type to log in or buy (phone number or username, a contact for a new order), your orders and the receipt photo you choose, a random installation id and a hashed device id, and, if you use “I have a subscription”, that subscription’s token. It never reads your contacts and never sends your traffic. The shop screens keep a login in the phone’s secure storage until you log out.'**
  String get aboutPrivacyBody;

  /// No description provided for @aboutReportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get aboutReportProblem;

  /// No description provided for @aboutReportCopied.
  ///
  /// In en, this message translates to:
  /// **'Report copied. Send it to support. It contains no links or personal data.'**
  String get aboutReportCopied;

  /// No description provided for @aboutLicense.
  ///
  /// In en, this message translates to:
  /// **'License: GPL-3.0'**
  String get aboutLicense;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get aboutLicenses;

  /// No description provided for @storeTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy subscription'**
  String get storeTitle;

  /// No description provided for @storeRenewTitle.
  ///
  /// In en, this message translates to:
  /// **'Renew {name}'**
  String storeRenewTitle(String name);

  /// No description provided for @storeRenewHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan; its data and days are added to this same subscription.'**
  String get storeRenewHint;

  /// No description provided for @storeNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'The shop is not set up yet.'**
  String get storeNotSetUp;

  /// No description provided for @storeClosed.
  ///
  /// In en, this message translates to:
  /// **'The shop is closed right now. Please check again later.'**
  String get storeClosed;

  /// No description provided for @storeNoPlans.
  ///
  /// In en, this message translates to:
  /// **'No plans are on sale right now.'**
  String get storeNoPlans;

  /// No description provided for @storeRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get storeRetry;

  /// No description provided for @storeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get storeBuy;

  /// No description provided for @storeRenew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get storeRenew;

  /// No description provided for @storeGb.
  ///
  /// In en, this message translates to:
  /// **'{gb} GB'**
  String storeGb(String gb);

  /// No description provided for @storeUnlimitedData.
  ///
  /// In en, this message translates to:
  /// **'Unlimited data'**
  String get storeUnlimitedData;

  /// No description provided for @storeDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} day} other{{n} days}}'**
  String storeDays(int count, String n);

  /// No description provided for @storeNoTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'No time limit'**
  String get storeNoTimeLimit;

  /// No description provided for @storeUsers.
  ///
  /// In en, this message translates to:
  /// **'{n} devices'**
  String storeUsers(String n);

  /// No description provided for @storeToman.
  ///
  /// In en, this message translates to:
  /// **'{amount} Toman'**
  String storeToman(String amount);

  /// No description provided for @storeUsdt.
  ///
  /// In en, this message translates to:
  /// **'{amount} USDT'**
  String storeUsdt(String amount);

  /// No description provided for @storePayWith.
  ///
  /// In en, this message translates to:
  /// **'How do you want to pay?'**
  String get storePayWith;

  /// No description provided for @storeMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Card to card'**
  String get storeMethodCard;

  /// No description provided for @storeMethodCardHint.
  ///
  /// In en, this message translates to:
  /// **'Send a photo of the receipt; active after a quick check.'**
  String get storeMethodCardHint;

  /// No description provided for @storeMethodUsdt.
  ///
  /// In en, this message translates to:
  /// **'Tether (USDT · TRC20)'**
  String get storeMethodUsdt;

  /// No description provided for @storeMethodUsdtHint.
  ///
  /// In en, this message translates to:
  /// **'Activated automatically as soon as the payment arrives.'**
  String get storeMethodUsdtHint;

  /// No description provided for @storeMyOrders.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get storeMyOrders;

  /// No description provided for @storeNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet.'**
  String get storeNoOrders;

  /// No description provided for @storeOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Order {id}'**
  String storeOrderTitle(String id);

  /// No description provided for @storeOrderLabel.
  ///
  /// In en, this message translates to:
  /// **'Tracking code'**
  String get storeOrderLabel;

  /// No description provided for @storeCardStep.
  ///
  /// In en, this message translates to:
  /// **'Transfer exactly this amount to the card below, then send a photo of the receipt.'**
  String get storeCardStep;

  /// No description provided for @storeAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get storeAmount;

  /// No description provided for @storeCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get storeCardNumber;

  /// No description provided for @storeCardHolder.
  ///
  /// In en, this message translates to:
  /// **'Holder: {name}'**
  String storeCardHolder(String name);

  /// No description provided for @storeCardBank.
  ///
  /// In en, this message translates to:
  /// **'Bank: {bank}'**
  String storeCardBank(String bank);

  /// No description provided for @storeCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get storeCopy;

  /// No description provided for @storeCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get storeCopied;

  /// No description provided for @storeSendReceipt.
  ///
  /// In en, this message translates to:
  /// **'Choose the receipt photo'**
  String get storeSendReceipt;

  /// No description provided for @storeSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get storeSending;

  /// No description provided for @storeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get storeCancel;

  /// No description provided for @storeUsdtStep.
  ///
  /// In en, this message translates to:
  /// **'Send exactly this amount of USDT on the TRON (TRC20) network to the address below. A different amount or network is not detected.'**
  String get storeUsdtStep;

  /// No description provided for @storeWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet address (TRC20)'**
  String get storeWallet;

  /// No description provided for @storeTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left: {time}'**
  String storeTimeLeft(String time);

  /// No description provided for @storeWaitingPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your payment…'**
  String get storeWaitingPayment;

  /// No description provided for @storeReview.
  ///
  /// In en, this message translates to:
  /// **'Receipt received. It is being checked; this page updates by itself.'**
  String get storeReview;

  /// No description provided for @storePaid.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed. Creating your subscription…'**
  String get storePaid;

  /// No description provided for @storeFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed, but creating the subscription failed. Support has been told and will fix it; this page updates by itself.'**
  String get storeFailed;

  /// No description provided for @storeDone.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is active!'**
  String get storeDone;

  /// No description provided for @storeDoneBody.
  ///
  /// In en, this message translates to:
  /// **'It was added to the app and selected. Keep the link below somewhere safe: it is your subscription.'**
  String get storeDoneBody;

  /// No description provided for @storeRenewDone.
  ///
  /// In en, this message translates to:
  /// **'Renewed!'**
  String get storeRenewDone;

  /// No description provided for @storeRenewDoneBody.
  ///
  /// In en, this message translates to:
  /// **'The data and days were added to your subscription; its link did not change.'**
  String get storeRenewDoneBody;

  /// No description provided for @storeNotAddedYet.
  ///
  /// In en, this message translates to:
  /// **'It could not be added to the app yet; it will be tried again automatically.'**
  String get storeNotAddedYet;

  /// No description provided for @storeYourLink.
  ///
  /// In en, this message translates to:
  /// **'Your subscription link'**
  String get storeYourLink;

  /// No description provided for @storeGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get storeGoHome;

  /// No description provided for @storeRejected.
  ///
  /// In en, this message translates to:
  /// **'The payment was not accepted: {reason}'**
  String storeRejected(String reason);

  /// No description provided for @storeReasonReceipt.
  ///
  /// In en, this message translates to:
  /// **'the receipt is not valid.'**
  String get storeReasonReceipt;

  /// No description provided for @storeReasonAmount.
  ///
  /// In en, this message translates to:
  /// **'the amount was wrong.'**
  String get storeReasonAmount;

  /// No description provided for @storeReasonOther.
  ///
  /// In en, this message translates to:
  /// **'please contact support.'**
  String get storeReasonOther;

  /// No description provided for @storeExpired.
  ///
  /// In en, this message translates to:
  /// **'Time for this order ran out.'**
  String get storeExpired;

  /// No description provided for @storeCanceled.
  ///
  /// In en, this message translates to:
  /// **'This order was canceled.'**
  String get storeCanceled;

  /// No description provided for @storeNewOrder.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get storeNewOrder;

  /// No description provided for @storeSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get storeSupport;

  /// No description provided for @storeStPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get storeStPending;

  /// No description provided for @storeStReview.
  ///
  /// In en, this message translates to:
  /// **'Being checked'**
  String get storeStReview;

  /// No description provided for @storeStPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get storeStPaid;

  /// No description provided for @storeStDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get storeStDone;

  /// No description provided for @storeStFailed.
  ///
  /// In en, this message translates to:
  /// **'Being fixed'**
  String get storeStFailed;

  /// No description provided for @storeStRejected.
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get storeStRejected;

  /// No description provided for @storeStCanceled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get storeStCanceled;

  /// No description provided for @storeStExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get storeStExpired;

  /// No description provided for @storeErrNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the shop. Check the internet and try again.'**
  String get storeErrNetwork;

  /// No description provided for @storeErrSignature.
  ///
  /// In en, this message translates to:
  /// **'The shop\'s answer could not be verified, so it was ignored.'**
  String get storeErrSignature;

  /// No description provided for @storeErrTooMany.
  ///
  /// In en, this message translates to:
  /// **'You have too many open orders. Finish or cancel one first.'**
  String get storeErrTooMany;

  /// No description provided for @storeErrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This plan or payment method is not available any more.'**
  String get storeErrUnavailable;

  /// No description provided for @storeErrReceipt.
  ///
  /// In en, this message translates to:
  /// **'Choose a JPG or PNG photo under 5 MB.'**
  String get storeErrReceipt;

  /// No description provided for @storeErrOrderClosed.
  ///
  /// In en, this message translates to:
  /// **'This order is no longer open.'**
  String get storeErrOrderClosed;

  /// No description provided for @storeErrBlocked.
  ///
  /// In en, this message translates to:
  /// **'Buying from this device is not possible. Please contact support.'**
  String get storeErrBlocked;

  /// No description provided for @storeErrGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String storeErrGeneric(String code);

  /// No description provided for @errBlocked.
  ///
  /// In en, this message translates to:
  /// **'The server stopped answering. The kill switch is blocking the internet so nothing leaks; tap to disconnect.'**
  String get errBlocked;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @netReconnectNeeded.
  ///
  /// In en, this message translates to:
  /// **'Settings changed. Reconnect to apply them.'**
  String get netReconnectNeeded;

  /// No description provided for @netReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get netReconnect;

  /// No description provided for @routingMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get routingMode;

  /// No description provided for @routingGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get routingGlobal;

  /// No description provided for @routingGlobalBody.
  ///
  /// In en, this message translates to:
  /// **'Everything goes through the VPN (except your local network).'**
  String get routingGlobalBody;

  /// No description provided for @routingSmart.
  ///
  /// In en, this message translates to:
  /// **'Smart (Iran direct)'**
  String get routingSmart;

  /// No description provided for @routingSmartBody.
  ///
  /// In en, this message translates to:
  /// **'Iranian sites and IPs go direct, everything else through the VPN.'**
  String get routingSmartBody;

  /// No description provided for @routingDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get routingDirect;

  /// No description provided for @routingDirectBody.
  ///
  /// In en, this message translates to:
  /// **'Everything goes direct; only your \"VPN\" rules use the VPN.'**
  String get routingDirectBody;

  /// No description provided for @routingProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get routingProfile;

  /// No description provided for @routingDefaultProfile.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get routingDefaultProfile;

  /// No description provided for @routingNewProfile.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get routingNewProfile;

  /// No description provided for @routingProfileName.
  ///
  /// In en, this message translates to:
  /// **'Profile name'**
  String get routingProfileName;

  /// No description provided for @routingRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get routingRename;

  /// No description provided for @routingDeleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get routingDeleteProfile;

  /// No description provided for @routingBlockAds.
  ///
  /// In en, this message translates to:
  /// **'Block ads'**
  String get routingBlockAds;

  /// No description provided for @routingBlockAdsBody.
  ///
  /// In en, this message translates to:
  /// **'Known ad and tracker domains are blocked.'**
  String get routingBlockAdsBody;

  /// No description provided for @routingRules.
  ///
  /// In en, this message translates to:
  /// **'Rules (top = first)'**
  String get routingRules;

  /// No description provided for @routingNoRules.
  ///
  /// In en, this message translates to:
  /// **'No rules yet. Rules run before the mode; the first rule that matches decides.'**
  String get routingNoRules;

  /// No description provided for @routingWhy.
  ///
  /// In en, this message translates to:
  /// **'Why? (check an address)'**
  String get routingWhy;

  /// No description provided for @ruleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add rule'**
  String get ruleAdd;

  /// No description provided for @ruleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit rule'**
  String get ruleEdit;

  /// No description provided for @ruleType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get ruleType;

  /// No description provided for @ruleActionLabel.
  ///
  /// In en, this message translates to:
  /// **'Send it'**
  String get ruleActionLabel;

  /// No description provided for @ruleSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get ruleSave;

  /// No description provided for @ruleDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete rule'**
  String get ruleDelete;

  /// No description provided for @ruleValueInvalid.
  ///
  /// In en, this message translates to:
  /// **'This value is not valid for the chosen type.'**
  String get ruleValueInvalid;

  /// No description provided for @ruleProxy.
  ///
  /// In en, this message translates to:
  /// **'VPN'**
  String get ruleProxy;

  /// No description provided for @ruleDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get ruleDirect;

  /// No description provided for @ruleBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get ruleBlock;

  /// No description provided for @ruleTypeDomain.
  ///
  /// In en, this message translates to:
  /// **'Exact domain'**
  String get ruleTypeDomain;

  /// No description provided for @ruleTypeSuffix.
  ///
  /// In en, this message translates to:
  /// **'Domain + subdomains'**
  String get ruleTypeSuffix;

  /// No description provided for @ruleTypeKeyword.
  ///
  /// In en, this message translates to:
  /// **'Domain keyword'**
  String get ruleTypeKeyword;

  /// No description provided for @ruleTypeCidr.
  ///
  /// In en, this message translates to:
  /// **'IP / range'**
  String get ruleTypeCidr;

  /// No description provided for @ruleTypeIran.
  ///
  /// In en, this message translates to:
  /// **'Iranian sites and IPs (list)'**
  String get ruleTypeIran;

  /// No description provided for @ruleTypeAds.
  ///
  /// In en, this message translates to:
  /// **'Ads (list)'**
  String get ruleTypeAds;

  /// No description provided for @whyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. digikala.com or 8.8.8.8'**
  String get whyHint;

  /// No description provided for @whyCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get whyCheck;

  /// No description provided for @whyLan.
  ///
  /// In en, this message translates to:
  /// **'Local network: always direct.'**
  String get whyLan;

  /// No description provided for @whyIpv6Off.
  ///
  /// In en, this message translates to:
  /// **'IPv6 is turned off, so it is blocked (it never goes around the VPN).'**
  String get whyIpv6Off;

  /// No description provided for @whyRule.
  ///
  /// In en, this message translates to:
  /// **'Rule {n}: {rule}'**
  String whyRule(int n, String rule);

  /// No description provided for @whyAds.
  ///
  /// In en, this message translates to:
  /// **'On the ads list ({entry}).'**
  String whyAds(String entry);

  /// No description provided for @whyIranSite.
  ///
  /// In en, this message translates to:
  /// **'Iranian site ({entry}): smart mode sends it direct.'**
  String whyIranSite(String entry);

  /// No description provided for @whyIranIp.
  ///
  /// In en, this message translates to:
  /// **'Iranian IP ({entry}): smart mode sends it direct.'**
  String whyIranIp(String entry);

  /// No description provided for @whyGlobal.
  ///
  /// In en, this message translates to:
  /// **'No rule matched: global mode sends everything through the VPN.'**
  String get whyGlobal;

  /// No description provided for @whySmartRest.
  ///
  /// In en, this message translates to:
  /// **'Not Iranian and no rule matched: through the VPN.'**
  String get whySmartRest;

  /// No description provided for @whyDirectMode.
  ///
  /// In en, this message translates to:
  /// **'No rule matched: direct mode sends it direct.'**
  String get whyDirectMode;

  /// No description provided for @appsTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps (split tunnel)'**
  String get appsTitle;

  /// No description provided for @appsModeOff.
  ///
  /// In en, this message translates to:
  /// **'All apps use the VPN'**
  String get appsModeOff;

  /// No description provided for @appsIncludeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only 1 app uses the VPN} other{Only {count} apps use the VPN}}'**
  String appsIncludeCount(int count);

  /// No description provided for @appsExcludeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app bypasses the VPN} other{{count} apps bypass the VPN}}'**
  String appsExcludeCount(int count);

  /// No description provided for @appsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get appsOff;

  /// No description provided for @appsInclude.
  ///
  /// In en, this message translates to:
  /// **'Only these'**
  String get appsInclude;

  /// No description provided for @appsExclude.
  ///
  /// In en, this message translates to:
  /// **'All but these'**
  String get appsExclude;

  /// No description provided for @appsOffBody.
  ///
  /// In en, this message translates to:
  /// **'Every app uses the VPN (and your routing rules).'**
  String get appsOffBody;

  /// No description provided for @appsIncludeBody.
  ///
  /// In en, this message translates to:
  /// **'Only the apps you tick use the VPN; all others go direct.'**
  String get appsIncludeBody;

  /// No description provided for @appsExcludeBody.
  ///
  /// In en, this message translates to:
  /// **'The apps you tick never use the VPN (e.g. banking apps); all others do.'**
  String get appsExcludeBody;

  /// No description provided for @appsIranPreset.
  ///
  /// In en, this message translates to:
  /// **'Add Iranian apps'**
  String get appsIranPreset;

  /// No description provided for @appsIranAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No Iranian app found} =1{1 app added} other{{count} apps added}}'**
  String appsIranAdded(int count);

  /// No description provided for @appsIranNote.
  ///
  /// In en, this message translates to:
  /// **'A ready-made, editable list (known Iranian apps and packages starting with \"ir.\"). Check it and untick what you want through the VPN. Some banking apps detect any VPN even when their own traffic goes direct.'**
  String get appsIranNote;

  /// No description provided for @appsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get appsSearch;

  /// No description provided for @appsShowSystem.
  ///
  /// In en, this message translates to:
  /// **'Show system apps'**
  String get appsShowSystem;

  /// No description provided for @appsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The app list could not be read.'**
  String get appsLoadFailed;

  /// No description provided for @dnsRemote.
  ///
  /// In en, this message translates to:
  /// **'DNS server'**
  String get dnsRemote;

  /// No description provided for @dnsRemoteBody.
  ///
  /// In en, this message translates to:
  /// **'Answers every name that goes through the VPN. The question itself also goes through the VPN.'**
  String get dnsRemoteBody;

  /// No description provided for @dnsCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get dnsCustom;

  /// No description provided for @dnsCustomAddress.
  ///
  /// In en, this message translates to:
  /// **'Custom address'**
  String get dnsCustomAddress;

  /// No description provided for @dnsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use https://…, tls://… or an IP address.'**
  String get dnsInvalid;

  /// No description provided for @dnsDirect.
  ///
  /// In en, this message translates to:
  /// **'DNS for direct sites'**
  String get dnsDirect;

  /// No description provided for @dnsDirectBody.
  ///
  /// In en, this message translates to:
  /// **'Used for Iranian sites in smart mode and for your \"Direct\" rules. Empty = the phone\'s own DNS.'**
  String get dnsDirectBody;

  /// No description provided for @dnsDirectAddress.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get dnsDirectAddress;

  /// No description provided for @dnsDirectHint.
  ///
  /// In en, this message translates to:
  /// **'empty = phone\'s DNS'**
  String get dnsDirectHint;

  /// No description provided for @dnsFakeIp.
  ///
  /// In en, this message translates to:
  /// **'FakeIP'**
  String get dnsFakeIp;

  /// No description provided for @dnsFakeIpBody.
  ///
  /// In en, this message translates to:
  /// **'Answers instantly with a placeholder address and resolves on the server side. Faster, but some apps dislike it.'**
  String get dnsFakeIpBody;

  /// No description provided for @dnsCacheNote.
  ///
  /// In en, this message translates to:
  /// **'The DNS cache is emptied on every connect; reconnect to clear it.'**
  String get dnsCacheNote;

  /// No description provided for @connTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection and kill switch'**
  String get connTitle;

  /// No description provided for @killSwitchOn.
  ///
  /// In en, this message translates to:
  /// **'Kill switch on'**
  String get killSwitchOn;

  /// No description provided for @killSwitchOff.
  ///
  /// In en, this message translates to:
  /// **'Kill switch off'**
  String get killSwitchOff;

  /// No description provided for @killSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'If the server stops answering, the tunnel stays up and blocks traffic instead of letting the phone use the open internet.'**
  String get killSwitchBody;

  /// No description provided for @alwaysOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Always-on VPN (Android)'**
  String get alwaysOnTitle;

  /// No description provided for @alwaysOnBody.
  ///
  /// In en, this message translates to:
  /// **'For full protection, open Android\'s VPN settings, tap the gear next to this app and turn on \"Always-on VPN\" and \"Block connections without VPN\". Android then starts the last connection after a reboot and blocks everything while the VPN is down. Only Android can turn these on.'**
  String get alwaysOnBody;

  /// No description provided for @alwaysOnFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone did not open the VPN settings. Find them in Settings > Network > VPN.'**
  String get alwaysOnFailed;

  /// No description provided for @connIpv6.
  ///
  /// In en, this message translates to:
  /// **'IPv6'**
  String get connIpv6;

  /// No description provided for @connIpv6Allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get connIpv6Allow;

  /// No description provided for @connIpv6Prefer.
  ///
  /// In en, this message translates to:
  /// **'Prefer'**
  String get connIpv6Prefer;

  /// No description provided for @connIpv6Off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get connIpv6Off;

  /// No description provided for @connIpv6Body.
  ///
  /// In en, this message translates to:
  /// **'\"Off\" blocks IPv6 inside the tunnel; it never goes around the VPN.'**
  String get connIpv6Body;

  /// No description provided for @connStack.
  ///
  /// In en, this message translates to:
  /// **'TUN stack'**
  String get connStack;

  /// No description provided for @connStackBody.
  ///
  /// In en, this message translates to:
  /// **'mixed is the best choice for most phones; try another one only if some apps misbehave.'**
  String get connStackBody;

  /// No description provided for @connMtu.
  ///
  /// In en, this message translates to:
  /// **'MTU: {value}'**
  String connMtu(String value);

  /// No description provided for @connSniff.
  ///
  /// In en, this message translates to:
  /// **'Detect site names'**
  String get connSniff;

  /// No description provided for @connSniffBody.
  ///
  /// In en, this message translates to:
  /// **'Reads the site name from the connection so name rules always work.'**
  String get connSniffBody;

  /// No description provided for @connLan.
  ///
  /// In en, this message translates to:
  /// **'Local network direct'**
  String get connLan;

  /// No description provided for @connLanBody.
  ///
  /// In en, this message translates to:
  /// **'Router page, printers and other local devices never go through the VPN.'**
  String get connLanBody;

  /// No description provided for @connReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get connReset;

  /// No description provided for @leakTitle.
  ///
  /// In en, this message translates to:
  /// **'Leak test'**
  String get leakTitle;

  /// No description provided for @leakIntroOn.
  ///
  /// In en, this message translates to:
  /// **'Checks what websites see right now: your public IP, which DNS servers answer for you, and whether IPv6 goes around the VPN.'**
  String get leakIntroOn;

  /// No description provided for @leakIntroOff.
  ///
  /// In en, this message translates to:
  /// **'You are not connected: the test will show your normal internet, without VPN.'**
  String get leakIntroOff;

  /// No description provided for @leakRun.
  ///
  /// In en, this message translates to:
  /// **'Run the test'**
  String get leakRun;

  /// No description provided for @leakRunning.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get leakRunning;

  /// No description provided for @leakIp.
  ///
  /// In en, this message translates to:
  /// **'Public IP'**
  String get leakIp;

  /// No description provided for @leakDns.
  ///
  /// In en, this message translates to:
  /// **'DNS leak'**
  String get leakDns;

  /// No description provided for @leakIpv6.
  ///
  /// In en, this message translates to:
  /// **'IPv6 leak'**
  String get leakIpv6;

  /// No description provided for @leakOk.
  ///
  /// In en, this message translates to:
  /// **'No leak'**
  String get leakOk;

  /// No description provided for @leakFound.
  ///
  /// In en, this message translates to:
  /// **'Leak'**
  String get leakFound;

  /// No description provided for @leakNoIpv6.
  ///
  /// In en, this message translates to:
  /// **'No IPv6'**
  String get leakNoIpv6;

  /// No description provided for @leakUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown (the test service did not answer)'**
  String get leakUnknown;

  /// No description provided for @leakSources.
  ///
  /// In en, this message translates to:
  /// **'Sources: 1.1.1.1/cdn-cgi/trace (IP), bash.ws (DNS), Cloudflare over IPv6. A DNS server or IPv6 in Iran while connected counts as a leak.'**
  String get leakSources;

  /// No description provided for @homeFallback.
  ///
  /// In en, this message translates to:
  /// **'{from} did not answer; now using {to}.'**
  String homeFallback(String from, String to);

  /// No description provided for @antiTitle.
  ///
  /// In en, this message translates to:
  /// **'Anti-censorship'**
  String get antiTitle;

  /// No description provided for @antiAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic (recommended)'**
  String get antiAuto;

  /// No description provided for @antiAutoBody.
  ///
  /// In en, this message translates to:
  /// **'Fallback to another server on; everything else as the config says.'**
  String get antiAutoBody;

  /// No description provided for @antiShowOptions.
  ///
  /// In en, this message translates to:
  /// **'Show all options'**
  String get antiShowOptions;

  /// No description provided for @antiFragment.
  ///
  /// In en, this message translates to:
  /// **'TLS fragment'**
  String get antiFragment;

  /// No description provided for @antiFragmentBody.
  ///
  /// In en, this message translates to:
  /// **'Splits the first TLS message into small pieces, which gets past some SNI filters. Can be a little slower.'**
  String get antiFragmentBody;

  /// No description provided for @antiFingerprint.
  ///
  /// In en, this message translates to:
  /// **'TLS fingerprint (uTLS)'**
  String get antiFingerprint;

  /// No description provided for @antiFingerprintLink.
  ///
  /// In en, this message translates to:
  /// **'From the config'**
  String get antiFingerprintLink;

  /// No description provided for @antiMux.
  ///
  /// In en, this message translates to:
  /// **'Multiplex (Mux)'**
  String get antiMux;

  /// No description provided for @antiMuxBody.
  ///
  /// In en, this message translates to:
  /// **'Several connections in one. Only for sing-box servers: 3x-ui (Xray) servers do not support it and will not connect.'**
  String get antiMuxBody;

  /// No description provided for @cleanIpTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a clean IP'**
  String get cleanIpTitle;

  /// No description provided for @cleanIpBody.
  ///
  /// In en, this message translates to:
  /// **'For configs behind Cloudflare: tests up to 200 random Cloudflare addresses with this config\'s name (TLS + a small request) and lists the fastest. Runs only when you start it, with the VPN off; results stay on this phone.'**
  String get cleanIpBody;

  /// No description provided for @cleanIpDisconnectFirst.
  ///
  /// In en, this message translates to:
  /// **'Disconnect first: through the VPN the scan would measure the wrong path.'**
  String get cleanIpDisconnectFirst;

  /// No description provided for @cleanIpStart.
  ///
  /// In en, this message translates to:
  /// **'Start scan'**
  String get cleanIpStart;

  /// No description provided for @cleanIpStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get cleanIpStop;

  /// No description provided for @cleanIpProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} tested · {found} working'**
  String cleanIpProgress(String done, String total, String found);

  /// No description provided for @cleanIpNone.
  ///
  /// In en, this message translates to:
  /// **'No working address found. Try again later or on another network.'**
  String get cleanIpNone;

  /// No description provided for @cleanIpMs.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String cleanIpMs(String ms);

  /// No description provided for @cleanIpUse.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get cleanIpUse;

  /// No description provided for @cleanIpAdded.
  ///
  /// In en, this message translates to:
  /// **'Added as a new server with {ip}.'**
  String cleanIpAdded(String ip);

  /// No description provided for @statsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get statsRefresh;

  /// No description provided for @statsNow.
  ///
  /// In en, this message translates to:
  /// **'This connection'**
  String get statsNow;

  /// No description provided for @statsFailed.
  ///
  /// In en, this message translates to:
  /// **'Statistics could not be read.'**
  String get statsFailed;

  /// No description provided for @statsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get statsToday;

  /// No description provided for @stats7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get stats7;

  /// No description provided for @stats30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get stats30;

  /// No description provided for @statsDaily.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get statsDaily;

  /// No description provided for @statsDailyNote.
  ///
  /// In en, this message translates to:
  /// **'Counted by the core (all traffic through the tunnel). Traffic while the app was closed is added when it opens again.'**
  String get statsDailyNote;

  /// No description provided for @statsServers.
  ///
  /// In en, this message translates to:
  /// **'Per server (30 days)'**
  String get statsServers;

  /// No description provided for @statsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing counted yet. Connect and use the internet.'**
  String get statsEmpty;

  /// No description provided for @statsAutoServer.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get statsAutoServer;

  /// No description provided for @statsDeletedServer.
  ///
  /// In en, this message translates to:
  /// **'Deleted server'**
  String get statsDeletedServer;

  /// No description provided for @statsSessions.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get statsSessions;

  /// No description provided for @statsDuration.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String statsDuration(String minutes);

  /// No description provided for @statsRunning.
  ///
  /// In en, this message translates to:
  /// **'connected now'**
  String get statsRunning;

  /// No description provided for @statsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset statistics'**
  String get statsReset;

  /// No description provided for @statsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all traffic statistics? This cannot be undone.'**
  String get statsResetConfirm;

  /// No description provided for @statsDown.
  ///
  /// In en, this message translates to:
  /// **'Download {size}'**
  String statsDown(String size);

  /// No description provided for @statsUp.
  ///
  /// In en, this message translates to:
  /// **'Upload {size}'**
  String statsUp(String size);

  /// No description provided for @backupBody.
  ///
  /// In en, this message translates to:
  /// **'Saves your servers, subscription links and settings in one file, encrypted with a passphrase you choose. Without the passphrase nobody (not even you) can open it. Restoring adds to what is already here.'**
  String get backupBody;

  /// No description provided for @backupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create encrypted backup'**
  String get backupCreate;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get backupPassword;

  /// No description provided for @backupPassword2.
  ///
  /// In en, this message translates to:
  /// **'Passphrase again'**
  String get backupPassword2;

  /// No description provided for @backupPassNote.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters. Write it down: it cannot be recovered.'**
  String get backupPassNote;

  /// No description provided for @backupPassShort.
  ///
  /// In en, this message translates to:
  /// **'The passphrase needs at least 8 characters.'**
  String get backupPassShort;

  /// No description provided for @backupPassMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two passphrases are not the same.'**
  String get backupPassMismatch;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// No description provided for @backupCancelled.
  ///
  /// In en, this message translates to:
  /// **'Not saved.'**
  String get backupCancelled;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestore;

  /// No description provided for @backupChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get backupChooseFile;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored: {servers} servers, {subs} subscriptions{failed, plural, =0{.} other{; {failed} subscriptions could not be downloaded now.}}'**
  String backupRestored(int servers, int subs, int failed);

  /// No description provided for @backupWrongPass.
  ///
  /// In en, this message translates to:
  /// **'Wrong passphrase.'**
  String get backupWrongPass;

  /// No description provided for @backupTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup comes from a newer app version. Update the app first.'**
  String get backupTooNew;

  /// No description provided for @backupNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This is not a backup file of this app.'**
  String get backupNotBackup;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the backup.'**
  String get backupFailed;

  /// No description provided for @secLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get secLock;

  /// No description provided for @secLockBody.
  ///
  /// In en, this message translates to:
  /// **'Asks for your fingerprint, face or phone PIN when the app opens and after 30 seconds away.'**
  String get secLockBody;

  /// No description provided for @secLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock the VPN app'**
  String get secLockTitle;

  /// No description provided for @secLockFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not turn it on: the phone needs a screen lock, and the check must succeed.'**
  String get secLockFailed;

  /// No description provided for @secScreen.
  ///
  /// In en, this message translates to:
  /// **'Block screenshots'**
  String get secScreen;

  /// No description provided for @secScreenBody.
  ///
  /// In en, this message translates to:
  /// **'No screenshots or screen recording of the app, and its preview in recent apps stays blank (protects links and card numbers).'**
  String get secScreenBody;

  /// No description provided for @secBoot.
  ///
  /// In en, this message translates to:
  /// **'Connect when the phone starts'**
  String get secBoot;

  /// No description provided for @secBootBody.
  ///
  /// In en, this message translates to:
  /// **'Uses the last connection. Needs one normal connection first. \"Always-on VPN\" in Android is the stronger option.'**
  String get secBootBody;

  /// No description provided for @secLocked.
  ///
  /// In en, this message translates to:
  /// **'The app is locked'**
  String get secLocked;

  /// No description provided for @secUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get secUnlock;

  /// No description provided for @settingsRoutingBody.
  ///
  /// In en, this message translates to:
  /// **'Smart mode, rules, ad blocking'**
  String get settingsRoutingBody;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @subsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get subsEdit;

  /// No description provided for @subsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit subscription'**
  String get subsEditTitle;

  /// No description provided for @subsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get subsName;

  /// No description provided for @subsNameHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the panel name: {name}'**
  String subsNameHint(String name);

  /// No description provided for @subsLink.
  ///
  /// In en, this message translates to:
  /// **'Subscription link'**
  String get subsLink;

  /// No description provided for @subsLinkBody.
  ///
  /// In en, this message translates to:
  /// **'A new link is downloaded first. If it does not work, nothing is changed.'**
  String get subsLinkBody;

  /// No description provided for @subsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get subsSaved;

  /// No description provided for @subsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the subscription “{name}” and all its servers?'**
  String subsDeleteConfirm(String name);

  /// No description provided for @subsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This link is already added.'**
  String get subsDuplicate;

  /// No description provided for @serversManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get serversManage;

  /// No description provided for @serverRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get serverRename;

  /// No description provided for @serverDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String serverDeleteConfirm(String name);

  /// No description provided for @profilesTitle.
  ///
  /// In en, this message translates to:
  /// **'OpenVPN and WireGuard'**
  String get profilesTitle;

  /// No description provided for @profilesIntro.
  ///
  /// In en, this message translates to:
  /// **'Import an .ovpn (OpenVPN) or .conf (WireGuard) file. The profile you pick connects with the button on the home screen.'**
  String get profilesIntro;

  /// No description provided for @profilesImport.
  ///
  /// In en, this message translates to:
  /// **'Import file'**
  String get profilesImport;

  /// No description provided for @profilesPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste text or link'**
  String get profilesPaste;

  /// No description provided for @profilesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No profiles yet. Import the file you got from your provider or admin.'**
  String get profilesEmpty;

  /// No description provided for @profilesAdded.
  ///
  /// In en, this message translates to:
  /// **'“{name}” added and selected.'**
  String profilesAdded(String name);

  /// No description provided for @profilesLogin.
  ///
  /// In en, this message translates to:
  /// **'Username and password'**
  String get profilesLogin;

  /// No description provided for @profilesLoginBody.
  ///
  /// In en, this message translates to:
  /// **'This OpenVPN profile asks for a username and password (the ones your provider gave you).'**
  String get profilesLoginBody;

  /// No description provided for @profilesUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get profilesUsername;

  /// No description provided for @profilesPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get profilesPassword;

  /// No description provided for @profilesErrNotVpn.
  ///
  /// In en, this message translates to:
  /// **'This is not an OpenVPN or WireGuard file. Send an .ovpn or .conf file.'**
  String get profilesErrNotVpn;

  /// No description provided for @profilesErrFileRef.
  ///
  /// In en, this message translates to:
  /// **'This file points to a separate file “{file}”. Get a file with the certificates inside it (inline).'**
  String profilesErrFileRef(String file);

  /// No description provided for @profilesErrTap.
  ///
  /// In en, this message translates to:
  /// **'TAP mode is not supported, only TUN.'**
  String get profilesErrTap;

  /// No description provided for @profilesErrNoRemote.
  ///
  /// In en, this message translates to:
  /// **'The file has no server address (remote).'**
  String get profilesErrNoRemote;

  /// No description provided for @profilesErrNoCa.
  ///
  /// In en, this message translates to:
  /// **'The file has no server certificate (<ca>).'**
  String get profilesErrNoCa;

  /// No description provided for @profilesErrPkcs12.
  ///
  /// In en, this message translates to:
  /// **'PKCS#12 files are not supported; get a file with text (PEM) certificates.'**
  String get profilesErrPkcs12;

  /// No description provided for @profilesErrWgMissing.
  ///
  /// In en, this message translates to:
  /// **'The WireGuard file has no “{field}”.'**
  String profilesErrWgMissing(String field);

  /// No description provided for @profilesErrWgKey.
  ///
  /// In en, this message translates to:
  /// **'The key “{field}” in the WireGuard file is not valid.'**
  String profilesErrWgKey(String field);

  /// No description provided for @profilesErrAmnezia.
  ///
  /// In en, this message translates to:
  /// **'This is an AmneziaWG file; it is not supported yet.'**
  String get profilesErrAmnezia;

  /// No description provided for @profilesErrBig.
  ///
  /// In en, this message translates to:
  /// **'The file is too big for a VPN profile.'**
  String get profilesErrBig;

  /// No description provided for @profilesHint.
  ///
  /// In en, this message translates to:
  /// **'Files from MikroTik, panels and WireGuard apps work as they are. Certificates must be inside the file.'**
  String get profilesHint;

  /// No description provided for @logsTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection log'**
  String get logsTitle;

  /// No description provided for @logsRowBody.
  ///
  /// In en, this message translates to:
  /// **'What happened while connecting; copy it for support'**
  String get logsRowBody;

  /// No description provided for @advDetailedLog.
  ///
  /// In en, this message translates to:
  /// **'Detailed log'**
  String get advDetailedLog;

  /// No description provided for @advDetailedLogBody.
  ///
  /// In en, this message translates to:
  /// **'Writes every connection (site addresses) to the core log. Turn it on only while finding a problem; it applies from the next connection.'**
  String get advDetailedLogBody;

  /// No description provided for @advBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get advBattery;

  /// No description provided for @advBackground.
  ///
  /// In en, this message translates to:
  /// **'Running in the background'**
  String get advBackground;

  /// No description provided for @advBackgroundOk.
  ///
  /// In en, this message translates to:
  /// **'Allowed: Android does not put the VPN to sleep.'**
  String get advBackgroundOk;

  /// No description provided for @advBackgroundLimited.
  ///
  /// In en, this message translates to:
  /// **'Limited: Android may stop the VPN to save battery.'**
  String get advBackgroundLimited;

  /// No description provided for @advBackgroundAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get advBackgroundAllow;

  /// No description provided for @advSamsungHint.
  ///
  /// In en, this message translates to:
  /// **'Samsung: also check Settings > Battery > Background usage limits, and keep this app out of \"Sleeping apps\" and \"Deep sleeping apps\".'**
  String get advSamsungHint;

  /// No description provided for @advMotion.
  ///
  /// In en, this message translates to:
  /// **'Home screen animation'**
  String get advMotion;

  /// No description provided for @advMotionFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get advMotionFull;

  /// No description provided for @advMotionSaver.
  ///
  /// In en, this message translates to:
  /// **'Saver'**
  String get advMotionSaver;

  /// No description provided for @advMotionOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get advMotionOff;

  /// No description provided for @advMotionFullBody.
  ///
  /// In en, this message translates to:
  /// **'Everything moves, also while connected.'**
  String get advMotionFullBody;

  /// No description provided for @advMotionSaverBody.
  ///
  /// In en, this message translates to:
  /// **'Moves only while connecting; once connected the picture stands still (less battery).'**
  String get advMotionSaverBody;

  /// No description provided for @advMotionOffBody.
  ///
  /// In en, this message translates to:
  /// **'No motion at all.'**
  String get advMotionOffBody;

  /// No description provided for @advOpenWifi.
  ///
  /// In en, this message translates to:
  /// **'Connect on Wi-Fi without a password'**
  String get advOpenWifi;

  /// No description provided for @advOpenWifiBody.
  ///
  /// In en, this message translates to:
  /// **'Public Wi-Fi (cafés, airports) is easy to spy on. When the phone joins one, the last connection starts by itself, even with the app closed. Android 12 or newer, no location permission.'**
  String get advOpenWifiBody;

  /// No description provided for @advOpenWifiNeedsBattery.
  ///
  /// In en, this message translates to:
  /// **'Allow running in the background (above), otherwise Android may not let the app connect while it is closed.'**
  String get advOpenWifiNeedsBattery;

  /// No description provided for @logsBody.
  ///
  /// In en, this message translates to:
  /// **'Stays on this phone. It may contain server and site addresses. Copy or save it to send it to support.'**
  String get logsBody;

  /// No description provided for @logsApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get logsApp;

  /// No description provided for @logsCore.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get logsCore;

  /// No description provided for @logsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Connect once, then look again.'**
  String get logsEmpty;

  /// No description provided for @logsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get logsRefresh;

  /// No description provided for @logsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get logsCopy;

  /// No description provided for @logsCopied.
  ///
  /// In en, this message translates to:
  /// **'Log copied'**
  String get logsCopied;

  /// No description provided for @logsSave.
  ///
  /// In en, this message translates to:
  /// **'Save file'**
  String get logsSave;

  /// No description provided for @logsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get logsSaved;

  /// No description provided for @logsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get logsClear;

  /// No description provided for @logsClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear the log?'**
  String get logsClearConfirm;

  /// No description provided for @logsCrash.
  ///
  /// In en, this message translates to:
  /// **'Crash'**
  String get logsCrash;

  /// No description provided for @settingsProtocols.
  ///
  /// In en, this message translates to:
  /// **'Protocol settings'**
  String get settingsProtocols;

  /// No description provided for @settingsProtocolsBody.
  ///
  /// In en, this message translates to:
  /// **'WireGuard, OpenVPN, Hysteria2, TUIC'**
  String get settingsProtocolsBody;

  /// No description provided for @settingsShare.
  ///
  /// In en, this message translates to:
  /// **'Share proxy'**
  String get settingsShare;

  /// No description provided for @settingsShareBody.
  ///
  /// In en, this message translates to:
  /// **'Other devices on your Wi-Fi or hotspot use this VPN'**
  String get settingsShareBody;

  /// No description provided for @protoIntro.
  ///
  /// In en, this message translates to:
  /// **'These override what the file or link says, for every server of that type. \"As the file\" changes nothing. They apply from the next connection.'**
  String get protoIntro;

  /// No description provided for @protoAsFile.
  ///
  /// In en, this message translates to:
  /// **'As the file'**
  String get protoAsFile;

  /// No description provided for @protoWgMtu.
  ///
  /// In en, this message translates to:
  /// **'MTU'**
  String get protoWgMtu;

  /// No description provided for @protoWgMtuBody.
  ///
  /// In en, this message translates to:
  /// **'Smaller (1280) helps when pages stall on mobile data.'**
  String get protoWgMtuBody;

  /// No description provided for @protoWgKeepalive.
  ///
  /// In en, this message translates to:
  /// **'Keepalive'**
  String get protoWgKeepalive;

  /// No description provided for @protoWgKeepaliveBody.
  ///
  /// In en, this message translates to:
  /// **'Keeps the connection open behind the operator\'s NAT; 25 s is common.'**
  String get protoWgKeepaliveBody;

  /// No description provided for @protoOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get protoOff;

  /// No description provided for @protoSeconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String protoSeconds(String n);

  /// No description provided for @protoOvpnTls.
  ///
  /// In en, this message translates to:
  /// **'Minimum TLS version'**
  String get protoOvpnTls;

  /// No description provided for @protoOvpnTlsBody.
  ///
  /// In en, this message translates to:
  /// **'Old routers (MikroTik RouterOS 6) may need TLS 1.0.'**
  String get protoOvpnTlsBody;

  /// No description provided for @protoOvpnLegacy.
  ///
  /// In en, this message translates to:
  /// **'Accept old certificates'**
  String get protoOvpnLegacy;

  /// No description provided for @protoOvpnLegacyBody.
  ///
  /// In en, this message translates to:
  /// **'For routers whose certificates use SHA-1 / MD5 or short keys. Less safe; only if the connection fails because of the certificate.'**
  String get protoOvpnLegacyBody;

  /// No description provided for @protoHy2Down.
  ///
  /// In en, this message translates to:
  /// **'Download speed (Mbit/s)'**
  String get protoHy2Down;

  /// No description provided for @protoHy2Up.
  ///
  /// In en, this message translates to:
  /// **'Upload speed (Mbit/s)'**
  String get protoHy2Up;

  /// No description provided for @protoHy2Body.
  ///
  /// In en, this message translates to:
  /// **'Your real line speed (Brutal). Too high makes it worse; \"Automatic\" uses BBR.'**
  String get protoHy2Body;

  /// No description provided for @protoAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get protoAuto;

  /// No description provided for @protoTuicCc.
  ///
  /// In en, this message translates to:
  /// **'Congestion control'**
  String get protoTuicCc;

  /// No description provided for @protoTuicUdp.
  ///
  /// In en, this message translates to:
  /// **'UDP relay mode'**
  String get protoTuicUdp;

  /// No description provided for @protoOthers.
  ///
  /// In en, this message translates to:
  /// **'VLESS, VMess, Trojan, Shadowsocks: TLS fingerprint, fragment and mux are in Settings > Connection.'**
  String get protoOthers;

  /// No description provided for @protoReset.
  ///
  /// In en, this message translates to:
  /// **'Back to the files\' values'**
  String get protoReset;

  /// No description provided for @androidQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get androidQuick;

  /// No description provided for @androidTile.
  ///
  /// In en, this message translates to:
  /// **'Quick Settings tile'**
  String get androidTile;

  /// No description provided for @androidTileBody.
  ///
  /// In en, this message translates to:
  /// **'Connect / disconnect from the notification panel.'**
  String get androidTileBody;

  /// No description provided for @androidWidget.
  ///
  /// In en, this message translates to:
  /// **'Home-screen widget'**
  String get androidWidget;

  /// No description provided for @androidWidgetBody.
  ///
  /// In en, this message translates to:
  /// **'State and a connect button on the home screen.'**
  String get androidWidgetBody;

  /// No description provided for @androidShortcut.
  ///
  /// In en, this message translates to:
  /// **'Connect shortcut'**
  String get androidShortcut;

  /// No description provided for @androidShortcutBody.
  ///
  /// In en, this message translates to:
  /// **'An icon on the home screen that connects or disconnects.'**
  String get androidShortcutBody;

  /// No description provided for @androidAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get androidAdd;

  /// No description provided for @androidAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get androidAdded;

  /// No description provided for @androidAlready.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get androidAlready;

  /// No description provided for @androidAsked.
  ///
  /// In en, this message translates to:
  /// **'Confirm on the screen Android shows'**
  String get androidAsked;

  /// No description provided for @androidUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone does not let apps add it; add it by hand (long-press the home screen or edit the quick panel).'**
  String get androidUnsupported;

  /// No description provided for @androidAlwaysOnBody.
  ///
  /// In en, this message translates to:
  /// **'Android starts the VPN by itself and can block internet without it: open the system VPN page, then this app\'s gear icon.'**
  String get androidAlwaysOnBody;

  /// No description provided for @androidNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get androidNotifications;

  /// No description provided for @androidNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'The connection notification (Android needs it while connected).'**
  String get androidNotificationsBody;

  /// No description provided for @notifSpeeds.
  ///
  /// In en, this message translates to:
  /// **'Show live speeds'**
  String get notifSpeeds;

  /// No description provided for @notifSpeedsBody.
  ///
  /// In en, this message translates to:
  /// **'Adds the current upload and download speed to the connection notification. The core then reports traffic in the background, every few seconds, which uses a little battery.'**
  String get notifSpeedsBody;

  /// No description provided for @shareIntro.
  ///
  /// In en, this message translates to:
  /// **'While connected, other devices on the same Wi-Fi or on this phone\'s hotspot can use this VPN as a proxy (SOCKS5 and HTTP on one port). Enter it in that device\'s Wi-Fi proxy or app settings.'**
  String get shareIntro;

  /// No description provided for @shareOn.
  ///
  /// In en, this message translates to:
  /// **'Share the connection'**
  String get shareOn;

  /// No description provided for @sharePort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get sharePort;

  /// No description provided for @sharePassword.
  ///
  /// In en, this message translates to:
  /// **'Username and password'**
  String get sharePassword;

  /// No description provided for @sharePasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Strongly recommended: without it anyone on the network can use your VPN.'**
  String get sharePasswordBody;

  /// No description provided for @shareAddresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses for the other device'**
  String get shareAddresses;

  /// No description provided for @shareNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Connect to Wi-Fi or turn on the hotspot to see the address.'**
  String get shareNoAddress;

  /// No description provided for @shareNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get shareNewPassword;

  /// No description provided for @shareReconnected.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting with the new settings.'**
  String get shareReconnected;

  /// No description provided for @shareWarn.
  ///
  /// In en, this message translates to:
  /// **'Other devices\' traffic goes through this phone and uses your subscription\'s data.'**
  String get shareWarn;

  /// No description provided for @errWgNoHandshake.
  ///
  /// In en, this message translates to:
  /// **'The WireGuard server never answered (no handshake). Usually the network blocks WireGuard, or the file is old (server / key changed). Try the same file in the official WireGuard app on this network.'**
  String get errWgNoHandshake;

  /// No description provided for @errWgNoTraffic.
  ///
  /// In en, this message translates to:
  /// **'WireGuard connected to the server (handshake done), but no traffic comes back. Check the file\'s Address / AllowedIPs, or the server\'s own internet.'**
  String get errWgNoTraffic;

  /// No description provided for @errWgNeedDetail.
  ///
  /// In en, this message translates to:
  /// **'WireGuard did not get through. Turn on Settings > Advanced > Detailed log and connect once more: then the app can tell whether the server answers.'**
  String get errWgNeedDetail;

  /// No description provided for @errOvpnAuth.
  ///
  /// In en, this message translates to:
  /// **'The OpenVPN server refused the user name or password. Check them (edit the profile) or ask your provider.'**
  String get errOvpnAuth;

  /// No description provided for @errOvpnNoResponse.
  ///
  /// In en, this message translates to:
  /// **'The OpenVPN server does not answer in time. The network may block OpenVPN, or the address / port in the file is wrong, or the server is down.'**
  String get errOvpnNoResponse;

  /// No description provided for @errOvpnTls.
  ///
  /// In en, this message translates to:
  /// **'The secure handshake with the OpenVPN server failed (certificate, TLS version or key). The file may be old or not made for this server.'**
  String get errOvpnTls;

  /// No description provided for @errOvpnTun.
  ///
  /// In en, this message translates to:
  /// **'The phone could not create the VPN interface the server asked for. Disconnect other VPN apps and try again.'**
  String get errOvpnTun;

  /// No description provided for @errOvpnCipher.
  ///
  /// In en, this message translates to:
  /// **'The server and this profile share no data-channel cipher (the server may call it \"auth failed\"). Check the profile\'s cipher / data-ciphers lines or the server\'s settings.'**
  String get errOvpnCipher;

  /// No description provided for @errOvpnConfig.
  ///
  /// In en, this message translates to:
  /// **'The OpenVPN engine did not accept this profile. Open the connection log for the exact reason.'**
  String get errOvpnConfig;

  /// No description provided for @errOvpnEngine.
  ///
  /// In en, this message translates to:
  /// **'The OpenVPN engine is switched on but is not part of this app build. Install a build that includes it.'**
  String get errOvpnEngine;

  /// No description provided for @navShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get navShop;

  /// No description provided for @addSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addSheetTitle;

  /// No description provided for @addSheetClipboard.
  ///
  /// In en, this message translates to:
  /// **'From clipboard'**
  String get addSheetClipboard;

  /// No description provided for @addSheetClipboardBody.
  ///
  /// In en, this message translates to:
  /// **'Adds the link or config you copied'**
  String get addSheetClipboardBody;

  /// No description provided for @addSheetUrl.
  ///
  /// In en, this message translates to:
  /// **'Add by address'**
  String get addSheetUrl;

  /// No description provided for @addSheetUrlBody.
  ///
  /// In en, this message translates to:
  /// **'Subscription link or a single link (vless://, wireguard://…)'**
  String get addSheetUrlBody;

  /// No description provided for @addSheetQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get addSheetQr;

  /// No description provided for @addSheetQrBody.
  ///
  /// In en, this message translates to:
  /// **'With the camera or from a picture'**
  String get addSheetQrBody;

  /// No description provided for @addSheetFile.
  ///
  /// In en, this message translates to:
  /// **'Import a file'**
  String get addSheetFile;

  /// No description provided for @addSheetFileBody.
  ///
  /// In en, this message translates to:
  /// **'.json · .conf · .ovpn · .txt'**
  String get addSheetFileBody;

  /// No description provided for @addSheetManual.
  ///
  /// In en, this message translates to:
  /// **'Build a config by hand'**
  String get addSheetManual;

  /// No description provided for @addSheetManualBody.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step form for the supported protocols'**
  String get addSheetManualBody;

  /// No description provided for @addClipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'The clipboard is empty.'**
  String get addClipboardEmpty;

  /// No description provided for @manualTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual config'**
  String get manualTitle;

  /// No description provided for @manualIntro.
  ///
  /// In en, this message translates to:
  /// **'What you type becomes a normal share link and is checked like a pasted one before it is saved.'**
  String get manualIntro;

  /// No description provided for @manualProtocol.
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get manualProtocol;

  /// No description provided for @manualName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get manualName;

  /// No description provided for @manualHost.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get manualHost;

  /// No description provided for @manualPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get manualPort;

  /// No description provided for @manualUuid.
  ///
  /// In en, this message translates to:
  /// **'UUID'**
  String get manualUuid;

  /// No description provided for @manualPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get manualPassword;

  /// No description provided for @manualMethod.
  ///
  /// In en, this message translates to:
  /// **'Encryption method'**
  String get manualMethod;

  /// No description provided for @manualSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get manualSecurity;

  /// No description provided for @manualNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get manualNone;

  /// No description provided for @manualSni.
  ///
  /// In en, this message translates to:
  /// **'SNI (server name)'**
  String get manualSni;

  /// No description provided for @manualFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint (optional)'**
  String get manualFingerprint;

  /// No description provided for @manualPublicKey.
  ///
  /// In en, this message translates to:
  /// **'REALITY public key'**
  String get manualPublicKey;

  /// No description provided for @manualShortId.
  ///
  /// In en, this message translates to:
  /// **'Short ID'**
  String get manualShortId;

  /// No description provided for @manualTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get manualTransport;

  /// No description provided for @manualPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get manualPath;

  /// No description provided for @manualHostHeader.
  ///
  /// In en, this message translates to:
  /// **'Host header (optional)'**
  String get manualHostHeader;

  /// No description provided for @manualServiceName.
  ///
  /// In en, this message translates to:
  /// **'gRPC service name'**
  String get manualServiceName;

  /// No description provided for @manualVision.
  ///
  /// In en, this message translates to:
  /// **'XTLS Vision (flow)'**
  String get manualVision;

  /// No description provided for @manualInsecure.
  ///
  /// In en, this message translates to:
  /// **'Allow an invalid certificate'**
  String get manualInsecure;

  /// No description provided for @manualInsecureBody.
  ///
  /// In en, this message translates to:
  /// **'Only for your own test servers: anyone in the middle could read the traffic.'**
  String get manualInsecureBody;

  /// No description provided for @manualNeedPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter the password.'**
  String get manualNeedPassword;

  /// No description provided for @shopSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'The shop is not open yet'**
  String get shopSoonTitle;

  /// No description provided for @shopSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Account sign-in, subscription management and buying will be turned on in a later update. Until then you can add your own config or subscription with +.'**
  String get shopSoonBody;

  /// No description provided for @shopReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy or renew'**
  String get shopReadyTitle;

  /// No description provided for @shopReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Plans and prices come from our shop server; after payment the subscription is added to the app.'**
  String get shopReadyBody;

  /// No description provided for @shopAddOwn.
  ///
  /// In en, this message translates to:
  /// **'Add my own config'**
  String get shopAddOwn;

  /// No description provided for @shopComing.
  ///
  /// In en, this message translates to:
  /// **'Coming'**
  String get shopComing;

  /// No description provided for @shopComingLogin.
  ///
  /// In en, this message translates to:
  /// **'Account sign-in'**
  String get shopComingLogin;

  /// No description provided for @shopComingLoginBody.
  ///
  /// In en, this message translates to:
  /// **'With your subscription link or a username'**
  String get shopComingLoginBody;

  /// No description provided for @shopComingManage.
  ///
  /// In en, this message translates to:
  /// **'Manage and renew'**
  String get shopComingManage;

  /// No description provided for @shopComingManageBody.
  ///
  /// In en, this message translates to:
  /// **'Data and days left, renew inside the app'**
  String get shopComingManageBody;

  /// No description provided for @shopComingBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy a plan'**
  String get shopComingBuy;

  /// No description provided for @shopComingBuyBody.
  ///
  /// In en, this message translates to:
  /// **'Card transfer with admin approval, or USDT'**
  String get shopComingBuyBody;

  /// No description provided for @homeRefreshSub.
  ///
  /// In en, this message translates to:
  /// **'Update subscription'**
  String get homeRefreshSub;

  /// No description provided for @serversFilesGroup.
  ///
  /// In en, this message translates to:
  /// **'WG/OVPN files'**
  String get serversFilesGroup;

  /// No description provided for @serversFastestNone.
  ///
  /// In en, this message translates to:
  /// **'No server in this group answered.'**
  String get serversFastestNone;

  /// No description provided for @serversFastestPicked.
  ///
  /// In en, this message translates to:
  /// **'Fastest: {name}'**
  String serversFastestPicked(String name);

  /// No description provided for @serversSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{servers} servers · {groups} groups'**
  String serversSubtitle(int servers, int groups);

  /// No description provided for @serversSearch.
  ///
  /// In en, this message translates to:
  /// **'Search name, protocol or address'**
  String get serversSearch;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @serversAllProtocols.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get serversAllProtocols;

  /// No description provided for @serversNoMatch.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get serversNoMatch;

  /// No description provided for @serversUdpReady.
  ///
  /// In en, this message translates to:
  /// **'UDP · ready'**
  String get serversUdpReady;

  /// No description provided for @settingsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search settings, e.g. DNS'**
  String get settingsSearch;

  /// No description provided for @settingsModeSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get settingsModeSimple;

  /// No description provided for @settingsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No setting matches.'**
  String get settingsNoMatch;

  /// No description provided for @settingsSimpleHint.
  ///
  /// In en, this message translates to:
  /// **'Simple shows the everyday settings. Switch to Advanced to see all of them; search always finds every setting.'**
  String get settingsSimpleHint;

  /// No description provided for @groupAccount.
  ///
  /// In en, this message translates to:
  /// **'Account and subscription'**
  String get groupAccount;

  /// No description provided for @groupAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions, globe origin, server info'**
  String get groupAccountBody;

  /// No description provided for @groupConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Kill switch, start on boot, automatic connection, proxy sharing'**
  String get groupConnectionBody;

  /// No description provided for @groupRouting.
  ///
  /// In en, this message translates to:
  /// **'Routing and DNS'**
  String get groupRouting;

  /// No description provided for @groupRoutingBody.
  ///
  /// In en, this message translates to:
  /// **'Routing mode, per-app tunnel, DNS, IPv6'**
  String get groupRoutingBody;

  /// No description provided for @groupCores.
  ///
  /// In en, this message translates to:
  /// **'Cores and protocols'**
  String get groupCores;

  /// No description provided for @groupCoresBody.
  ///
  /// In en, this message translates to:
  /// **'Core log, TUN options, anti-censorship, protocol options'**
  String get groupCoresBody;

  /// No description provided for @groupAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance and language'**
  String get groupAppearance;

  /// No description provided for @groupAppearanceBody.
  ///
  /// In en, this message translates to:
  /// **'Theme, language, digits, calendar, animation'**
  String get groupAppearanceBody;

  /// No description provided for @groupNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get groupNotifications;

  /// No description provided for @groupNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Android\'s notification settings for this app'**
  String get groupNotificationsBody;

  /// No description provided for @groupSecurityBody.
  ///
  /// In en, this message translates to:
  /// **'App lock, screenshot protection, privacy'**
  String get groupSecurityBody;

  /// No description provided for @groupData.
  ///
  /// In en, this message translates to:
  /// **'Data and backup'**
  String get groupData;

  /// No description provided for @groupDataBody.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup, restore, statistics'**
  String get groupDataBody;

  /// No description provided for @groupSupport.
  ///
  /// In en, this message translates to:
  /// **'Support and about'**
  String get groupSupport;

  /// No description provided for @groupSupportBody.
  ///
  /// In en, this message translates to:
  /// **'Contact, connection log, licenses, version'**
  String get groupSupportBody;

  /// No description provided for @settingsEmptyGroup.
  ///
  /// In en, this message translates to:
  /// **'Everything on this page is under Advanced. Switch to Advanced at the top of Settings.'**
  String get settingsEmptyGroup;

  /// No description provided for @settingsMoreAdvanced.
  ///
  /// In en, this message translates to:
  /// **'More options are shown in Advanced mode.'**
  String get settingsMoreAdvanced;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'What the app stores and sends'**
  String get settingsPrivacyBody;

  /// No description provided for @testUrlsTitle.
  ///
  /// In en, this message translates to:
  /// **'Test addresses'**
  String get testUrlsTitle;

  /// No description provided for @testUrlsIntro.
  ///
  /// In en, this message translates to:
  /// **'Used only for measuring: the real delay through each server and the exit IP / country after connecting. Only http and https addresses are accepted.'**
  String get testUrlsIntro;

  /// No description provided for @testUrlsDelay.
  ///
  /// In en, this message translates to:
  /// **'Real delay test address'**
  String get testUrlsDelay;

  /// No description provided for @testUrlsDelayHint.
  ///
  /// In en, this message translates to:
  /// **'Should answer quickly with an empty page (e.g. 204).'**
  String get testUrlsDelayHint;

  /// No description provided for @testUrlsIp.
  ///
  /// In en, this message translates to:
  /// **'Exit IP and country address'**
  String get testUrlsIp;

  /// No description provided for @testUrlsIpFallback.
  ///
  /// In en, this message translates to:
  /// **'Fallback address (optional)'**
  String get testUrlsIpFallback;

  /// No description provided for @testUrlsIpHint.
  ///
  /// In en, this message translates to:
  /// **'Both are asked at once; the first real answer is used. JSON (ip, country_code) or Cloudflare trace format.'**
  String get testUrlsIpHint;

  /// No description provided for @testUrlsReconnect.
  ///
  /// In en, this message translates to:
  /// **'Takes effect on the next connection'**
  String get testUrlsReconnect;

  /// No description provided for @testUrlsDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get testUrlsDefault;

  /// No description provided for @testUrlsTest.
  ///
  /// In en, this message translates to:
  /// **'Try them'**
  String get testUrlsTest;

  /// No description provided for @testUrlsTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get testUrlsTesting;

  /// No description provided for @testUrlsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get testUrlsSaved;

  /// No description provided for @testUrlsSavedReconnect.
  ///
  /// In en, this message translates to:
  /// **'Saved. Used from the next connection.'**
  String get testUrlsSavedReconnect;

  /// No description provided for @testUrlsDelayOk.
  ///
  /// In en, this message translates to:
  /// **'Delay test: answered in {ms} ms'**
  String testUrlsDelayOk(String ms);

  /// No description provided for @testUrlsDelayFail.
  ///
  /// In en, this message translates to:
  /// **'Delay test: no answer'**
  String get testUrlsDelayFail;

  /// No description provided for @testUrlsIpOk.
  ///
  /// In en, this message translates to:
  /// **'Exit IP: {ip} ({country})'**
  String testUrlsIpOk(String ip, String country);

  /// No description provided for @testUrlsIpFail.
  ///
  /// In en, this message translates to:
  /// **'Exit IP: no answer from either address'**
  String get testUrlsIpFail;

  /// No description provided for @testUrlsErrEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter an address.'**
  String get testUrlsErrEmpty;

  /// No description provided for @testUrlsErrSpaces.
  ///
  /// In en, this message translates to:
  /// **'An address cannot contain spaces.'**
  String get testUrlsErrSpaces;

  /// No description provided for @testUrlsErrScheme.
  ///
  /// In en, this message translates to:
  /// **'Only http:// or https:// addresses.'**
  String get testUrlsErrScheme;

  /// No description provided for @testUrlsErrHost.
  ///
  /// In en, this message translates to:
  /// **'The address has no server name.'**
  String get testUrlsErrHost;

  /// No description provided for @announceOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Open this link?'**
  String get announceOpenTitle;

  /// No description provided for @announceOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get announceOpen;

  /// No description provided for @announceOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open the link'**
  String get announceOpenLink;

  /// No description provided for @usageDaysUnit.
  ///
  /// In en, this message translates to:
  /// **'{n} d'**
  String usageDaysUnit(String n);

  /// No description provided for @usageUnlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get usageUnlimited;

  /// No description provided for @usageRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Subscription updated'**
  String get usageRefreshed;

  /// No description provided for @usageRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed: {reason}'**
  String usageRefreshFailed(String reason);

  /// No description provided for @serverReplacedNotice.
  ///
  /// In en, this message translates to:
  /// **'The selected server was removed by the update. Selected instead: {name}'**
  String serverReplacedNotice(String name);

  /// No description provided for @homeConnectedWord.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get homeConnectedWord;

  /// No description provided for @homeDisconnectedWord.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get homeDisconnectedWord;

  /// No description provided for @themeNote.
  ///
  /// In en, this message translates to:
  /// **'Changing the theme recolors the rings, buttons, cards, charts and navigation together. The layout stays the same.'**
  String get themeNote;

  /// No description provided for @fabTitle.
  ///
  /// In en, this message translates to:
  /// **'Floating button'**
  String get fabTitle;

  /// No description provided for @fabTitleBody.
  ///
  /// In en, this message translates to:
  /// **'Size, position and behavior of the connect button'**
  String get fabTitleBody;

  /// No description provided for @fabSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get fabSize;

  /// No description provided for @fabSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get fabSizeSmall;

  /// No description provided for @fabSizeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get fabSizeDefault;

  /// No description provided for @fabSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get fabSizeLarge;

  /// No description provided for @fabFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed position'**
  String get fabFixed;

  /// No description provided for @fabFixedBody.
  ///
  /// In en, this message translates to:
  /// **'Turns dragging off'**
  String get fabFixedBody;

  /// No description provided for @fabSnap.
  ///
  /// In en, this message translates to:
  /// **'Snap to the edge'**
  String get fabSnap;

  /// No description provided for @fabSnapMargin.
  ///
  /// In en, this message translates to:
  /// **'Edge margin'**
  String get fabSnapMargin;

  /// No description provided for @fabAutoDim.
  ///
  /// In en, this message translates to:
  /// **'Dim when idle'**
  String get fabAutoDim;

  /// No description provided for @fabOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get fabOff;

  /// No description provided for @fabShowPing.
  ///
  /// In en, this message translates to:
  /// **'Show the Ping pill'**
  String get fabShowPing;

  /// No description provided for @fabHaptic.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get fabHaptic;

  /// No description provided for @fabConfirmDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Confirm before disconnecting'**
  String get fabConfirmDisconnect;

  /// No description provided for @fabConfirmDisconnectQ.
  ///
  /// In en, this message translates to:
  /// **'Disconnect the VPN?'**
  String get fabConfirmDisconnectQ;

  /// No description provided for @fabShowEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Show on all screens'**
  String get fabShowEverywhere;

  /// No description provided for @fabShowEverywhereBody.
  ///
  /// In en, this message translates to:
  /// **'Off: only on Home'**
  String get fabShowEverywhereBody;

  /// No description provided for @fabReset.
  ///
  /// In en, this message translates to:
  /// **'Reset position'**
  String get fabReset;

  /// No description provided for @fabLabelConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting, tap to cancel'**
  String get fabLabelConnecting;

  /// No description provided for @fabLabelLocked.
  ///
  /// In en, this message translates to:
  /// **'Subscription ended, tap for details'**
  String get fabLabelLocked;

  /// No description provided for @fabMoveLeft.
  ///
  /// In en, this message translates to:
  /// **'Move to the left edge'**
  String get fabMoveLeft;

  /// No description provided for @fabMoveRight.
  ///
  /// In en, this message translates to:
  /// **'Move to the right edge'**
  String get fabMoveRight;

  /// No description provided for @fabPing.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get fabPing;

  /// No description provided for @fabNoServerHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a server first'**
  String get fabNoServerHint;

  /// No description provided for @cfgChooseServer.
  ///
  /// In en, this message translates to:
  /// **'Choose a server'**
  String get cfgChooseServer;

  /// No description provided for @cfgChooseServerBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to open the Servers tab'**
  String get cfgChooseServerBody;

  /// No description provided for @cfgExitIp.
  ///
  /// In en, this message translates to:
  /// **'Exit IP'**
  String get cfgExitIp;

  /// No description provided for @cfgCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get cfgCopied;

  /// No description provided for @cfgDownSpeed.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get cfgDownSpeed;

  /// No description provided for @cfgUpSpeed.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get cfgUpSpeed;

  /// No description provided for @cfgTotalOf.
  ///
  /// In en, this message translates to:
  /// **'total {value}'**
  String cfgTotalOf(String value);

  /// No description provided for @cfgPerSecond.
  ///
  /// In en, this message translates to:
  /// **'{value}/s'**
  String cfgPerSecond(String value);

  /// No description provided for @settingsShowIp.
  ///
  /// In en, this message translates to:
  /// **'Show the exit IP on Home'**
  String get settingsShowIp;

  /// No description provided for @serversConnectFastest.
  ///
  /// In en, this message translates to:
  /// **'Connect fastest'**
  String get serversConnectFastest;

  /// No description provided for @serversSelectedHint.
  ///
  /// In en, this message translates to:
  /// **'Selected: {name}'**
  String serversSelectedHint(String name);

  /// No description provided for @settingsGlobeOrigin.
  ///
  /// In en, this message translates to:
  /// **'Globe origin'**
  String get settingsGlobeOrigin;

  /// No description provided for @settingsGlobeOriginBody.
  ///
  /// In en, this message translates to:
  /// **'The country the arcs on the home globe start from. Default: Iran (Tehran).'**
  String get settingsGlobeOriginBody;

  /// No description provided for @globeOriginSearch.
  ///
  /// In en, this message translates to:
  /// **'Search country'**
  String get globeOriginSearch;

  /// No description provided for @failoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic connection'**
  String get failoverTitle;

  /// No description provided for @failoverBody.
  ///
  /// In en, this message translates to:
  /// **'When the chosen server of a subscription does not answer, the other servers of the same subscription are tried one at a time. Turn it on or off for each subscription in the Servers tab.'**
  String get failoverBody;

  /// No description provided for @failoverAttempts.
  ///
  /// In en, this message translates to:
  /// **'Servers to try'**
  String get failoverAttempts;

  /// No description provided for @failoverAttemptsBody.
  ///
  /// In en, this message translates to:
  /// **'At most this many, the chosen one included'**
  String get failoverAttemptsBody;

  /// No description provided for @failoverTimeout.
  ///
  /// In en, this message translates to:
  /// **'Time per attempt'**
  String get failoverTimeout;

  /// No description provided for @failoverTimeoutBody.
  ///
  /// In en, this message translates to:
  /// **'How long one server may take to answer through the tunnel'**
  String get failoverTimeoutBody;

  /// No description provided for @failoverSeconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String failoverSeconds(String n);

  /// No description provided for @errFailoverAll.
  ///
  /// In en, this message translates to:
  /// **'None of the {n} servers tried answered. Check your network or try another subscription.'**
  String errFailoverAll(String n);

  /// No description provided for @serversAutoConnect.
  ///
  /// In en, this message translates to:
  /// **'Automatic connection'**
  String get serversAutoConnect;

  /// No description provided for @serversHeaderCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 server} other{{n} servers}}'**
  String serversHeaderCount(int n);

  /// No description provided for @serversMenu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get serversMenu;

  /// No description provided for @serversUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get serversUnfavorite;

  /// No description provided for @settingsShowInfoEntries.
  ///
  /// In en, this message translates to:
  /// **'Show info entries'**
  String get settingsShowInfoEntries;

  /// No description provided for @settingsShowInfoEntriesBody.
  ///
  /// In en, this message translates to:
  /// **'Some panels add fake entries that only carry information (user code, quota, expiry). They are never servers. Off: shown only in the subscription details. On: also listed, read-only, above the servers.'**
  String get settingsShowInfoEntriesBody;

  /// No description provided for @subsInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Information from the panel'**
  String get subsInfoTitle;

  /// No description provided for @shopDevTitle.
  ///
  /// In en, this message translates to:
  /// **'Under development'**
  String get shopDevTitle;

  /// No description provided for @shopDevBody.
  ///
  /// In en, this message translates to:
  /// **'The shop is not open yet. You can already add your own configs and subscriptions.'**
  String get shopDevBody;

  /// No description provided for @aboutPrivacyBodyNoShop.
  ///
  /// In en, this message translates to:
  /// **'Your settings, configs and subscriptions stay on this phone, and no log of your traffic is kept. The app only contacts the addresses you give it: your subscription links and the test addresses in the settings.'**
  String get aboutPrivacyBodyNoShop;

  /// No description provided for @profilesErrUnsafe.
  ///
  /// In en, this message translates to:
  /// **'This file asks OpenVPN to run programs or open a control port ({directive}). The app never runs scripts, so the file was not imported.'**
  String profilesErrUnsafe(String directive);

  /// No description provided for @serversCoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Core'**
  String get serversCoreTitle;

  /// No description provided for @serversSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Configs & subscriptions'**
  String get serversSourceTitle;

  /// No description provided for @serversSortPing.
  ///
  /// In en, this message translates to:
  /// **'Sort: ping'**
  String get serversSortPing;

  /// No description provided for @serversSortList.
  ///
  /// In en, this message translates to:
  /// **'Sort: list order'**
  String get serversSortList;

  /// No description provided for @settingsSendDevice.
  ///
  /// In en, this message translates to:
  /// **'Send device info to the subscription provider'**
  String get settingsSendDevice;

  /// No description provided for @settingsSendDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Lets your provider enforce its device limit. Sends a hashed device ID, the phone model and the Android version, only to your own subscription links.'**
  String get settingsSendDeviceBody;

  /// No description provided for @sendDeviceOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off device info?'**
  String get sendDeviceOffTitle;

  /// No description provided for @sendDeviceOffBody.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions that limit the number of devices may stop working or refuse to update on this phone while this is off.'**
  String get sendDeviceOffBody;

  /// No description provided for @sendDeviceOffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get sendDeviceOffConfirm;

  /// No description provided for @settingsThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get settingsThisDevice;

  /// No description provided for @thisDeviceLine.
  ///
  /// In en, this message translates to:
  /// **'{model} · Android {os} · ID {id}'**
  String thisDeviceLine(String model, String os, String id);

  /// No description provided for @thisDeviceCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy device ID'**
  String get thisDeviceCopy;

  /// No description provided for @thisDeviceCopied.
  ///
  /// In en, this message translates to:
  /// **'Device ID copied. Send it to support if you need a slot freed.'**
  String get thisDeviceCopied;

  /// No description provided for @deviceLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Device limit reached'**
  String get deviceLimitTitle;

  /// No description provided for @deviceLimitBody.
  ///
  /// In en, this message translates to:
  /// **'Device limit reached for this subscription. Remove an old device in your account or contact support. Your servers are kept.'**
  String get deviceLimitBody;

  /// No description provided for @deviceLimitContact.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get deviceLimitContact;

  /// No description provided for @aboutPrivacyDevice.
  ///
  /// In en, this message translates to:
  /// **'Device limit: when you add or update a subscription, the app sends your provider a hashed device ID (SHA-256 of the Android ID with a brand-specific salt, never the raw value), the phone model and the Android version, plus the app name in the User-Agent. This goes only to the address of that subscription link, never to a third party, and is never written to the log. You can turn it off in Settings > Account and subscription; subscriptions that limit devices may then stop working.'**
  String get aboutPrivacyDevice;

  /// No description provided for @shopActBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get shopActBuy;

  /// No description provided for @shopActInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get shopActInvite;

  /// No description provided for @shopAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get shopAmount;

  /// No description provided for @shopBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get shopBalance;

  /// No description provided for @shopBuyAsk.
  ///
  /// In en, this message translates to:
  /// **'How do you want to continue?'**
  String get shopBuyAsk;

  /// No description provided for @shopChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get shopChangePassword;

  /// No description provided for @shopCheckoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get shopCheckoutTitle;

  /// No description provided for @shopChooseMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose a payment method first.'**
  String get shopChooseMethod;

  /// No description provided for @shopCoupon.
  ///
  /// In en, this message translates to:
  /// **'Coupon code'**
  String get shopCoupon;

  /// No description provided for @shopCouponApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get shopCouponApply;

  /// No description provided for @shopCouponOk.
  ///
  /// In en, this message translates to:
  /// **'Coupon applied: -{amount}'**
  String shopCouponOk(String amount);

  /// No description provided for @shopCryptoAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get shopCryptoAddress;

  /// No description provided for @shopCryptoStep.
  ///
  /// In en, this message translates to:
  /// **'Send exactly {amount} {asset} on the {network} network to the address below. A different amount or network is not detected.'**
  String shopCryptoStep(String amount, String asset, String network);

  /// No description provided for @shopCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get shopCurrentPassword;

  /// No description provided for @shopDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String shopDaysLeft(String days);

  /// No description provided for @shopDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Request account deletion'**
  String get shopDeleteAccount;

  /// No description provided for @shopDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Your account and its data will be deleted after the shop team reviews the request. Subscriptions already added to this app stay on this phone.'**
  String get shopDeleteBody;

  /// No description provided for @shopDeleteSent.
  ///
  /// In en, this message translates to:
  /// **'The request was sent.'**
  String get shopDeleteSent;

  /// No description provided for @shopDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices and sessions'**
  String get shopDevices;

  /// No description provided for @shopDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get shopDiscount;

  /// No description provided for @shopEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get shopEmail;

  /// No description provided for @shopEndSession.
  ///
  /// In en, this message translates to:
  /// **'Log this device out'**
  String get shopEndSession;

  /// No description provided for @shopErrAnswer.
  ///
  /// In en, this message translates to:
  /// **'The shop’s answer could not be understood.'**
  String get shopErrAnswer;

  /// No description provided for @shopErrBalance.
  ///
  /// In en, this message translates to:
  /// **'Your wallet balance is not enough.'**
  String get shopErrBalance;

  /// No description provided for @shopErrCode.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong.'**
  String get shopErrCode;

  /// No description provided for @shopErrCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Ask for a new one.'**
  String get shopErrCodeExpired;

  /// No description provided for @shopErrCoupon.
  ///
  /// In en, this message translates to:
  /// **'This coupon is not valid.'**
  String get shopErrCoupon;

  /// No description provided for @shopErrCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get shopErrCredentials;

  /// No description provided for @shopErrLimited.
  ///
  /// In en, this message translates to:
  /// **'This sign-in is limited. Log in with your email and password to do this.'**
  String get shopErrLimited;

  /// No description provided for @shopErrRate.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait {s} seconds and try again.'**
  String shopErrRate(int s);

  /// No description provided for @shopErrSession.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please log in again.'**
  String get shopErrSession;

  /// No description provided for @shopErrValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the fields and try again.'**
  String get shopErrValidation;

  /// No description provided for @shopFromStaff.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get shopFromStaff;

  /// No description provided for @shopFromYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get shopFromYou;

  /// No description provided for @shopGatewayCheck.
  ///
  /// In en, this message translates to:
  /// **'I paid: check now'**
  String get shopGatewayCheck;

  /// No description provided for @shopGatewayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the payment page'**
  String get shopGatewayOpen;

  /// No description provided for @shopGatewayStep.
  ///
  /// In en, this message translates to:
  /// **'Open the payment page and pay. When you come back, this page updates by itself.'**
  String get shopGatewayStep;

  /// No description provided for @shopGuestNote.
  ///
  /// In en, this message translates to:
  /// **'New customer: your account and subscription are created after the payment. Tell us how to reach you.'**
  String get shopGuestNote;

  /// No description provided for @shopGuestPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get shopGuestPhone;

  /// No description provided for @shopGuestTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram username'**
  String get shopGuestTelegram;

  /// No description provided for @shopHaveSub.
  ///
  /// In en, this message translates to:
  /// **'I already have a subscription'**
  String get shopHaveSub;

  /// No description provided for @shopHaveSubBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with a subscription that is already in this app.'**
  String get shopHaveSubBody;

  /// No description provided for @shopHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String shopHello(String name);

  /// No description provided for @shopLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date}'**
  String shopLastSeen(String date);

  /// No description provided for @shopLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}. The server could not be reached.'**
  String shopLastUpdated(String date);

  /// No description provided for @shopLimitedBanner.
  ///
  /// In en, this message translates to:
  /// **'Limited sign-in (from your subscription). Log in with your phone number to buy or change settings.'**
  String get shopLimitedBanner;

  /// No description provided for @shopLockPrompt.
  ///
  /// In en, this message translates to:
  /// **'Open your account'**
  String get shopLockPrompt;

  /// No description provided for @shopLockedBody.
  ///
  /// In en, this message translates to:
  /// **'The account area is locked. Confirm with your fingerprint, face or phone PIN.'**
  String get shopLockedBody;

  /// No description provided for @shopLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get shopLogin;

  /// No description provided for @shopLoginBody.
  ///
  /// In en, this message translates to:
  /// **'With your email and password.'**
  String get shopLoginBody;

  /// No description provided for @shopLoginCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get shopLoginCode;

  /// No description provided for @shopLoginEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get shopLoginEmail;

  /// No description provided for @shopLoginEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get shopLoginEmailInvalid;

  /// No description provided for @shopLoginForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get shopLoginForgot;

  /// No description provided for @shopLoginHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get shopLoginHidePassword;

  /// No description provided for @shopLoginOr.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get shopLoginOr;

  /// No description provided for @shopLoginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get shopLoginPassword;

  /// No description provided for @shopLoginPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get shopLoginPasswordEmpty;

  /// No description provided for @shopLoginPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get shopLoginPhone;

  /// No description provided for @shopLoginResend.
  ///
  /// In en, this message translates to:
  /// **'Send again in {s} s'**
  String shopLoginResend(int s);

  /// No description provided for @shopLoginSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get shopLoginSendCode;

  /// No description provided for @shopLoginSubFail.
  ///
  /// In en, this message translates to:
  /// **'The shop did not recognize a subscription in this app.'**
  String get shopLoginSubFail;

  /// No description provided for @shopLoginSubNone.
  ///
  /// In en, this message translates to:
  /// **'There is no subscription in this app yet.'**
  String get shopLoginSubNone;

  /// No description provided for @shopLoginShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get shopLoginShowPassword;

  /// No description provided for @shopLoginTelegram.
  ///
  /// In en, this message translates to:
  /// **'Log in with Telegram'**
  String get shopLoginTelegram;

  /// No description provided for @shopLoginTelegramWait.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Telegram…'**
  String get shopLoginTelegramWait;

  /// No description provided for @shopLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get shopLoginTitle;

  /// No description provided for @shopLoginVerify.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get shopLoginVerify;

  /// No description provided for @shopLoginWithCode.
  ///
  /// In en, this message translates to:
  /// **'SMS code'**
  String get shopLoginWithCode;

  /// No description provided for @shopLoginWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Email and password'**
  String get shopLoginWithPassword;

  /// No description provided for @shopLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get shopLogout;

  /// No description provided for @shopLogoutBody.
  ///
  /// In en, this message translates to:
  /// **'You will be logged out of your account. Subscriptions already added to the app stay in the app.'**
  String get shopLogoutBody;

  /// No description provided for @shopMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Card to card'**
  String get shopMethodCard;

  /// No description provided for @shopMethodCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get shopMethodCrypto;

  /// No description provided for @shopMethodGateway.
  ///
  /// In en, this message translates to:
  /// **'Online payment'**
  String get shopMethodGateway;

  /// No description provided for @shopMethodGatewayHint.
  ///
  /// In en, this message translates to:
  /// **'Pay on the bank or gateway page.'**
  String get shopMethodGatewayHint;

  /// No description provided for @shopMethodWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet balance'**
  String get shopMethodWallet;

  /// No description provided for @shopMethodWalletHint.
  ///
  /// In en, this message translates to:
  /// **'Pay from your balance at once.'**
  String get shopMethodWalletHint;

  /// No description provided for @shopMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get shopMore;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get shopName;

  /// No description provided for @shopNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'I am a new customer'**
  String get shopNewCustomer;

  /// No description provided for @shopNewCustomerBody.
  ///
  /// In en, this message translates to:
  /// **'Pay first; your account is created for you.'**
  String get shopNewCustomerBody;

  /// No description provided for @shopNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password (at least 8 characters)'**
  String get shopNewPassword;

  /// No description provided for @shopNewTicket.
  ///
  /// In en, this message translates to:
  /// **'New ticket'**
  String get shopNewTicket;

  /// No description provided for @shopNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No other devices are logged in.'**
  String get shopNoSessions;

  /// No description provided for @shopNoSubs.
  ///
  /// In en, this message translates to:
  /// **'No subscription yet. Buy a plan to start.'**
  String get shopNoSubs;

  /// No description provided for @shopNoTickets.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet.'**
  String get shopNoTickets;

  /// No description provided for @shopNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get shopNoTransactions;

  /// No description provided for @shopOpenWeb.
  ///
  /// In en, this message translates to:
  /// **'Open on the website'**
  String get shopOpenWeb;

  /// No description provided for @shopPay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get shopPay;

  /// No description provided for @shopPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get shopPlansTitle;

  /// No description provided for @shopProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get shopProfile;

  /// No description provided for @shopPublicBody.
  ///
  /// In en, this message translates to:
  /// **'Plans and prices come from the website. Log in to see your account, or buy as a new customer.'**
  String get shopPublicBody;

  /// No description provided for @shopPublicTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy a subscription'**
  String get shopPublicTitle;

  /// No description provided for @shopRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get shopRecommended;

  /// No description provided for @shopReferral.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get shopReferral;

  /// No description provided for @shopReferralCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get shopReferralCode;

  /// No description provided for @shopReferralEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned: {amount}'**
  String shopReferralEarned(String amount);

  /// No description provided for @shopReferralInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited friends: {n}'**
  String shopReferralInvited(String n);

  /// No description provided for @shopReferralLink.
  ///
  /// In en, this message translates to:
  /// **'Your link'**
  String get shopReferralLink;

  /// No description provided for @shopSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get shopSaved;

  /// No description provided for @shopSessions.
  ///
  /// In en, this message translates to:
  /// **'Logged-in devices'**
  String get shopSessions;

  /// No description provided for @shopSubActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get shopSubActive;

  /// No description provided for @shopSubExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get shopSubExpired;

  /// No description provided for @shopSubsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your subscriptions'**
  String get shopSubsTitle;

  /// No description provided for @shopSuccessAdded.
  ///
  /// In en, this message translates to:
  /// **'It was added to the Servers screen.'**
  String get shopSuccessAdded;

  /// No description provided for @shopSuccessExpiry.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String shopSuccessExpiry(String date);

  /// No description provided for @shopTicketAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get shopTicketAnswered;

  /// No description provided for @shopTicketClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get shopTicketClosed;

  /// No description provided for @shopTicketMessage.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get shopTicketMessage;

  /// No description provided for @shopTicketOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get shopTicketOpen;

  /// No description provided for @shopTicketReply.
  ///
  /// In en, this message translates to:
  /// **'Write a reply'**
  String get shopTicketReply;

  /// No description provided for @shopTicketSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get shopTicketSend;

  /// No description provided for @shopTicketSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get shopTicketSubject;

  /// No description provided for @shopTickets.
  ///
  /// In en, this message translates to:
  /// **'Support tickets'**
  String get shopTickets;

  /// No description provided for @shopTopUp.
  ///
  /// In en, this message translates to:
  /// **'Top up wallet'**
  String get shopTopUp;

  /// No description provided for @shopTopUpAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to add'**
  String get shopTopUpAmount;

  /// No description provided for @shopTopUpDone.
  ///
  /// In en, this message translates to:
  /// **'Wallet topped up!'**
  String get shopTopUpDone;

  /// No description provided for @shopTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get shopTotal;

  /// No description provided for @shopTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get shopTransactions;

  /// No description provided for @shopTxPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get shopTxPurchase;

  /// No description provided for @shopTxRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get shopTxRefund;

  /// No description provided for @shopTxReward.
  ///
  /// In en, this message translates to:
  /// **'Reward'**
  String get shopTxReward;

  /// No description provided for @shopTxTopup.
  ///
  /// In en, this message translates to:
  /// **'Top-up'**
  String get shopTxTopup;

  /// No description provided for @shopUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get shopUnlock;

  /// No description provided for @shopUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get shopUpgrade;

  /// No description provided for @shopUsage.
  ///
  /// In en, this message translates to:
  /// **'{used} of {total} used'**
  String shopUsage(String used, String total);

  /// No description provided for @shopWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get shopWallet;

  /// No description provided for @shopWebBlocked.
  ///
  /// In en, this message translates to:
  /// **'This address is not allowed here, so it was not opened.'**
  String get shopWebBlocked;

  /// No description provided for @shopSecureScreens.
  ///
  /// In en, this message translates to:
  /// **'Block screenshots in the shop'**
  String get shopSecureScreens;

  /// No description provided for @shopSecureScreensBody.
  ///
  /// In en, this message translates to:
  /// **'No screenshots on the shop’s login and payment screens.'**
  String get shopSecureScreensBody;

  /// No description provided for @shopLockAccount.
  ///
  /// In en, this message translates to:
  /// **'Lock the shop account'**
  String get shopLockAccount;

  /// No description provided for @shopLockAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Asks for your fingerprint, face or phone PIN before showing your shop account.'**
  String get shopLockAccountBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'fa',
    'fr',
    'ru',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
