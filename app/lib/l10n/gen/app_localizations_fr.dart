// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navHome => 'Accueil';

  @override
  String get navServers => 'Serveurs';

  @override
  String get navStats => 'Stats';

  @override
  String get navRouting => 'Routage';

  @override
  String get navSettings => 'Réglages';

  @override
  String get homeBuy => 'Acheter un abonnement';

  @override
  String get homeAddConfig => 'Ajouter une config';

  @override
  String get homeConnectLabel => 'Se connecter';

  @override
  String get homeConnecting => 'Connexion…';

  @override
  String get homeVerifying => 'Vérification de la connexion…';

  @override
  String get homeDisconnecting => 'Déconnexion…';

  @override
  String get homeFailed => 'Échec de la connexion';

  @override
  String get homeDetails => 'Détails de la connexion';

  @override
  String get homeDisconnectLabel => 'Se déconnecter';

  @override
  String get errNoProfile => 'Ajoute d’abord une config.';

  @override
  String get errPermission => 'L’autorisation VPN n’a pas été donnée.';

  @override
  String get errStart => 'La connexion n’a pas pu démarrer.';

  @override
  String get errNoResponse =>
      'Le serveur ne répond pas. Vérifie la config ou essaie un autre serveur.';

  @override
  String get addTitle => 'Ajouter une config';

  @override
  String get addFromClipboard => 'Depuis le presse-papiers';

  @override
  String get addSave => 'Enregistrer';

  @override
  String get addSaved => 'Config enregistrée';

  @override
  String get addErrUuid => 'L’ID utilisateur (UUID) du lien n’est pas valide.';

  @override
  String get addErrHost =>
      'L’adresse du serveur dans le lien n’est pas valide.';

  @override
  String get addErrPort => 'Le port du lien n’est pas valide.';

  @override
  String addErrTransport(String transport) {
    return 'Le transport « $transport » n’est pas pris en charge par ce cœur.';
  }

  @override
  String addErrSecurity(String security) {
    return 'Le type de sécurité « $security » n’est pas pris en charge.';
  }

  @override
  String get addErrReality => 'Ce lien REALITY n’a pas de clé publique (pbk).';

  @override
  String addErrEncryption(String kind) {
    return 'Ce type de chiffrement VLESS ($kind) n’est pas pris en charge.';
  }

  @override
  String get addServer => 'Serveur';

  @override
  String get addTabLink => 'Lien';

  @override
  String get addTabQr => 'QR';

  @override
  String get addTabFile => 'Fichier';

  @override
  String get addLinkHint =>
      'Lien d’abonnement ou liens de config (un par ligne)';

  @override
  String get addScanCamera => 'Scanner avec la caméra';

  @override
  String get addQrFromImage => 'QR depuis une image';

  @override
  String get addPickFile => 'Choisir un fichier';

  @override
  String addFound(int count) {
    return '$count configs trouvées';
  }

  @override
  String get addIsSubscription => 'Lien d’abonnement';

  @override
  String get addAdding => 'Ajout…';

  @override
  String get addNothing => 'Rien d’utilisable n’a été trouvé.';

  @override
  String get addErrUnknownScheme => 'Ce type de lien n’est pas reconnu.';

  @override
  String addErrLater(String scheme) {
    return '$scheme arrivera dans une prochaine version.';
  }

  @override
  String addErrMethod(String method) {
    return 'La méthode Shadowsocks « $method » n’est pas prise en charge.';
  }

  @override
  String addErrPlugin(String plugin) {
    return 'Le plugin Shadowsocks « $plugin » n’est pas pris en charge.';
  }

  @override
  String get addErrBadLink => 'Le lien est endommagé.';

  @override
  String get addNoCamera => 'Impossible d’ouvrir la caméra.';

  @override
  String get fetchBadUrl => 'Ce n’est pas un lien d’abonnement valide.';

  @override
  String fetchHttp(String code) {
    return 'Le panel a répondu avec l’erreur $code.';
  }

  @override
  String get fetchNetwork => 'Impossible de joindre le panel.';

  @override
  String get fetchTimeout => 'Le panel n’a pas répondu à temps.';

  @override
  String get fetchEmpty => 'L’abonnement est vide.';

  @override
  String get importTitle => 'Ajouter ceci ?';

  @override
  String get importFromOtherApp => 'Ouvert depuis une autre app.';

  @override
  String get importWarn =>
      'N’ajoute que des liens de sources de confiance : une config décide où passe ton trafic.';

  @override
  String get importAdd => 'Ajouter';

  @override
  String get importCancel => 'Annuler';

  @override
  String get serversAuto => 'Automatique (le plus rapide)';

  @override
  String get serversAutoHint =>
      'Choisit le serveur fonctionnel le plus rapide et ne change que si un autre est nettement plus rapide.';

  @override
  String get serversManualGroup => 'Mes configs';

  @override
  String get serversTestAll => 'Tout tester';

  @override
  String get serversTesting => 'Test en cours…';

  @override
  String get serversEmpty =>
      'Pas encore de serveurs. Ajoute un abonnement ou une config.';

  @override
  String get serversNoAnswer => 'Pas de réponse';

  @override
  String get serversNotTested => 'Non testé';

  @override
  String serversMs(String ms) {
    return '$ms ms';
  }

  @override
  String get serversTcpLabel => 'Ping TCP';

  @override
  String get serversDelayLabel => 'Délai réel';

  @override
  String get serversNeedDisconnect =>
      'Déconnecte-toi d’abord pour tester ce groupe.';

  @override
  String serversSkipped(int count) {
    return '$count configs nécessitent une version plus récente de l’app.';
  }

  @override
  String get serverDetailsTitle => 'Détails du serveur';

  @override
  String get serverUse => 'Utiliser ce serveur';

  @override
  String get serverInUse => 'Utilisé';

  @override
  String get serverFavorite => 'Favori';

  @override
  String get serverDelete => 'Supprimer';

  @override
  String get serverTestNow => 'Tester ce serveur';

  @override
  String get speedTest => 'Test de vitesse';

  @override
  String get speedRunning => 'Mesure en cours…';

  @override
  String get speedNeedConnect =>
      'Connecte-toi d’abord pour mesurer la vitesse.';

  @override
  String get speedDownload => 'Téléchargement';

  @override
  String get speedUpload => 'Envoi';

  @override
  String speedMbps(String value) {
    return '$value Mbit/s';
  }

  @override
  String get speedFailed => 'La mesure a échoué.';

  @override
  String get subsTitle => 'Abonnements';

  @override
  String subsUsedOf(String used, String total) {
    return '$used sur $total';
  }

  @override
  String get subsUnlimited => 'Illimité';

  @override
  String subsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: '1 jour restant',
      zero: 'Se termine aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get subsExpired => 'Expiré';

  @override
  String get subsNoExpiry => 'Pas de date d’expiration';

  @override
  String subsExpires(String date) {
    return 'Expire le : $date';
  }

  @override
  String subsUpdated(String when) {
    return 'Mis à jour : $when';
  }

  @override
  String get subsUpdateNow => 'Mettre à jour';

  @override
  String get subsUpdateFailed =>
      'La dernière mise à jour a échoué. L’ancienne liste de serveurs est conservée.';

  @override
  String get subsHistory => 'Historique des mises à jour';

  @override
  String subsHistoryOk(int count) {
    return '$count serveurs';
  }

  @override
  String get subsDelete => 'Supprimer l’abonnement';

  @override
  String get subsSupport => 'Support';

  @override
  String subsServers(int count) {
    return '$count serveurs';
  }

  @override
  String get subsRunningOut =>
      'Presque épuisé : moins de 3 jours ou 10 % des données restants.';

  @override
  String get subsAdd => 'Ajouter un abonnement ou une config';

  @override
  String get subsAnnounce => 'Annonce';

  @override
  String get subsAutoUpdate => 'Mise à jour automatique';

  @override
  String subsIntervalPanel(int hours) {
    return 'Selon le panel (toutes les $hours h)';
  }

  @override
  String subsInterval(int hours) {
    return 'Toutes les $hours h';
  }

  @override
  String subsNextUpdate(String when) {
    return 'Prochaine mise à jour : $when';
  }

  @override
  String get subsAutoOff => 'Désactivée. Mise à jour seulement avec le bouton.';

  @override
  String get serversAllGroup => 'Tous';

  @override
  String get serversUpdate => 'Mettre à jour';

  @override
  String get serversUpdating => 'Mise à jour…';

  @override
  String serversUpdated(int count) {
    return 'Mis à jour · $count serveurs';
  }

  @override
  String serversAutoNow(String name) {
    return 'Actuel : $name';
  }

  @override
  String serversAutoBest(String name) {
    return 'Le plus rapide au dernier test : $name';
  }

  @override
  String homeAutoServer(String name) {
    return 'Automatique · $name';
  }

  @override
  String get detailsState => 'État';

  @override
  String get detailsServer => 'Serveur';

  @override
  String get detailsProtocol => 'Protocole';

  @override
  String get detailsDuration => 'Connecté depuis';

  @override
  String get detailsDownload => 'Reçu';

  @override
  String get detailsUpload => 'Envoyé';

  @override
  String get detailsIpBefore => 'IP publique avant connexion';

  @override
  String get detailsIpAfter => 'IP publique actuelle';

  @override
  String get detailsCountry => 'Pays';

  @override
  String get detailsUnknown => 'Inconnu';

  @override
  String detailsSource(String source) {
    return 'Source : $source';
  }

  @override
  String get detailsTrafficSource =>
      'Les compteurs de trafic viennent du cœur sing-box.';

  @override
  String get welcomeTitle => 'Comment veux-tu commencer ?';

  @override
  String get welcomeBuyTitle => 'Acheter un abonnement';

  @override
  String get welcomeBuyBody =>
      'Choisis une offre et paie ; l’abonnement est ajouté à l’app et tu le renouvelles directement ici.';

  @override
  String get welcomeBuyTagUsdt => 'USDT : immédiat';

  @override
  String get welcomeBuyTagCard => 'Carte : après validation';

  @override
  String get welcomeOwnTitle => 'J’ai ma propre config';

  @override
  String get welcomeOwnBody =>
      'D’où que ce soit : lien d’abonnement, config VLESS / VMess / Trojan / Hysteria, fichier WireGuard ou OpenVPN.';

  @override
  String get welcomeOpenVpn => 'Un fichier OpenVPN ou WireGuard ? Importez-le';

  @override
  String get welcomeFooter =>
      'Sans inscription. Même sans achat, l’app reste un client complet.';

  @override
  String get welcomeSkip => 'Passer';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsConnection => 'Connexion';

  @override
  String get settingsDns => 'DNS';

  @override
  String get settingsSecurity => 'Sécurité et confidentialité';

  @override
  String get settingsKillSwitch => 'Kill switch';

  @override
  String get settingsBackup => 'Sauvegarde et restauration';

  @override
  String get settingsAdvanced => 'Avancé';

  @override
  String get appearanceDigits => 'Chiffres';

  @override
  String get appearanceDigitsLocal => 'Chiffres locaux';

  @override
  String get appearanceDigitsLatin => 'Chiffres latins (123)';

  @override
  String get appearanceCalendar => 'Calendrier';

  @override
  String get appearanceCalendarJalali => 'Hégirien solaire (Jalali)';

  @override
  String get appearanceCalendarGregorian => 'Grégorien';

  @override
  String appearancePreview(String date) {
    return 'Aujourd’hui : $date';
  }

  @override
  String get themeTitle => 'Thème';

  @override
  String get themeSoftPurple => 'Violet doux';

  @override
  String get themeIceBlue => 'Bleu glacier';

  @override
  String get themeAurora => 'Aurore';

  @override
  String get themeMinimalBlue => 'Bleu minimal';

  @override
  String get themeMinimalYellow => 'Jaune minimal';

  @override
  String get themeMinimalPink => 'Rose minimal';

  @override
  String get themeOled => 'Noir pur';

  @override
  String get themeOledHint =>
      'Fond entièrement noir · moins de batterie sur écran OLED';

  @override
  String get themeSelected => 'Sélectionné';

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageSystem => 'Langue du système';

  @override
  String get languageNeedsTranslation => 'Traduction en attente';

  @override
  String get languageSearch => 'Rechercher une langue';

  @override
  String get aboutTitle => 'À propos';

  @override
  String aboutVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get aboutSupportEmail => 'E-mail du support';

  @override
  String get aboutSupportTelegram => 'Support sur Telegram';

  @override
  String get aboutWebsite => 'Site web';

  @override
  String get aboutPrivacyTitle => 'Confidentialité';

  @override
  String get aboutPrivacyBody =>
      'Vos réglages, configurations et abonnements restent sur ce téléphone, et aucun journal de votre trafic n’est conservé. L’application ne parle au serveur de la boutique que lorsque vous utilisez la boutique. Elle envoie ce que vous saisissez pour vous connecter ou acheter (numéro ou identifiant, un contact pour une nouvelle commande), vos commandes et la photo du reçu que vous choisissez, un identifiant d’installation aléatoire et un identifiant d’appareil haché, et, si vous utilisez « J’ai déjà un abonnement », le jeton de cet abonnement. Elle ne lit jamais vos contacts et n’envoie jamais votre trafic. Les écrans de la boutique gardent votre connexion dans le stockage sécurisé du téléphone jusqu’à la déconnexion.';

  @override
  String get aboutReportProblem => 'Signaler un problème';

  @override
  String get aboutReportCopied =>
      'Rapport copié. Envoie-le au support. Il ne contient ni liens ni données personnelles.';

  @override
  String get aboutLicense => 'Licence : GPL-3.0';

  @override
  String get aboutLicenses => 'Licences open source';

  @override
  String get storeTitle => 'Acheter un abonnement';

  @override
  String storeRenewTitle(String name) {
    return 'Renouveler $name';
  }

  @override
  String get storeRenewHint =>
      'Choisis une offre ; ses données et ses jours sont ajoutés à ce même abonnement.';

  @override
  String get storeNotSetUp => 'La boutique n’est pas encore configurée.';

  @override
  String get storeClosed =>
      'La boutique est fermée pour le moment. Reviens un peu plus tard.';

  @override
  String get storeNoPlans => 'Aucune offre en vente pour le moment.';

  @override
  String get storeRetry => 'Réessayer';

  @override
  String get storeBuy => 'Acheter';

  @override
  String get storeRenew => 'Renouveler';

  @override
  String storeGb(String gb) {
    return '$gb Go';
  }

  @override
  String get storeUnlimitedData => 'Données illimitées';

  @override
  String storeDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n jours',
      one: '$n jour',
    );
    return '$_temp0';
  }

  @override
  String get storeNoTimeLimit => 'Sans limite de durée';

  @override
  String storeUsers(String n) {
    return '$n appareils';
  }

  @override
  String storeToman(String amount) {
    return '$amount tomans';
  }

  @override
  String storeUsdt(String amount) {
    return '$amount USDT';
  }

  @override
  String get storePayWith => 'Comment veux-tu payer ?';

  @override
  String get storeMethodCard => 'Virement carte à carte';

  @override
  String get storeMethodCardHint =>
      'Envoie une photo du reçu ; activé après une vérification rapide.';

  @override
  String get storeMethodUsdt => 'Tether (USDT · TRC20)';

  @override
  String get storeMethodUsdtHint =>
      'Activé automatiquement dès réception du paiement.';

  @override
  String get storeMyOrders => 'Mes commandes';

  @override
  String get storeNoOrders => 'Pas encore de commandes.';

  @override
  String storeOrderTitle(String id) {
    return 'Commande $id';
  }

  @override
  String get storeOrderLabel => 'Code de suivi';

  @override
  String get storeCardStep =>
      'Vire exactement ce montant sur la carte ci-dessous, puis envoie une photo du reçu.';

  @override
  String get storeAmount => 'Montant';

  @override
  String get storeCardNumber => 'Numéro de carte';

  @override
  String storeCardHolder(String name) {
    return 'Titulaire : $name';
  }

  @override
  String storeCardBank(String bank) {
    return 'Banque : $bank';
  }

  @override
  String get storeCopy => 'Copier';

  @override
  String get storeCopied => 'Copié';

  @override
  String get storeSendReceipt => 'Choisir la photo du reçu';

  @override
  String get storeSending => 'Envoi…';

  @override
  String get storeCancel => 'Annuler la commande';

  @override
  String get storeUsdtStep =>
      'Envoie exactement ce montant en USDT sur le réseau TRON (TRC20) à l’adresse ci-dessous. Un autre montant ou un autre réseau ne sera pas détecté.';

  @override
  String get storeWallet => 'Adresse du portefeuille (TRC20)';

  @override
  String storeTimeLeft(String time) {
    return 'Temps restant : $time';
  }

  @override
  String get storeWaitingPayment => 'En attente de ton paiement…';

  @override
  String get storeReview =>
      'Reçu bien reçu. Il est en cours de vérification ; cette page se met à jour toute seule.';

  @override
  String get storePaid => 'Paiement confirmé. Création de ton abonnement…';

  @override
  String get storeFailed =>
      'Paiement confirmé, mais la création de l’abonnement a échoué. Le support est prévenu et va corriger ça ; cette page se met à jour toute seule.';

  @override
  String get storeDone => 'Ton abonnement est actif !';

  @override
  String get storeDoneBody =>
      'Il a été ajouté à l’app et sélectionné. Garde le lien ci-dessous en lieu sûr : c’est ton abonnement.';

  @override
  String get storeRenewDone => 'Renouvelé !';

  @override
  String get storeRenewDoneBody =>
      'Les données et les jours ont été ajoutés à ton abonnement ; son lien n’a pas changé.';

  @override
  String get storeNotAddedYet =>
      'Il n’a pas encore pu être ajouté à l’app ; un nouvel essai sera fait automatiquement.';

  @override
  String get storeYourLink => 'Ton lien d’abonnement';

  @override
  String get storeGoHome => 'Aller à l’accueil';

  @override
  String storeRejected(String reason) {
    return 'Le paiement n’a pas été accepté : $reason';
  }

  @override
  String get storeReasonReceipt => 'le reçu n’est pas valide.';

  @override
  String get storeReasonAmount => 'le montant était incorrect.';

  @override
  String get storeReasonOther => 'contacte le support.';

  @override
  String get storeExpired => 'Le délai de cette commande est écoulé.';

  @override
  String get storeCanceled => 'Cette commande a été annulée.';

  @override
  String get storeNewOrder => 'Nouvelle commande';

  @override
  String get storeSupport => 'Support';

  @override
  String get storeStPending => 'En attente de paiement';

  @override
  String get storeStReview => 'En vérification';

  @override
  String get storeStPaid => 'Payée';

  @override
  String get storeStDone => 'Terminée';

  @override
  String get storeStFailed => 'En cours de correction';

  @override
  String get storeStRejected => 'Refusée';

  @override
  String get storeStCanceled => 'Annulée';

  @override
  String get storeStExpired => 'Expirée';

  @override
  String get storeErrNetwork =>
      'Impossible de joindre la boutique. Vérifie ta connexion Internet et réessaie.';

  @override
  String get storeErrSignature =>
      'La réponse de la boutique n’a pas pu être vérifiée, elle a donc été ignorée.';

  @override
  String get storeErrTooMany =>
      'Tu as trop de commandes ouvertes. Termine ou annule-en une d’abord.';

  @override
  String get storeErrUnavailable =>
      'Cette offre ou ce moyen de paiement n’est plus disponible.';

  @override
  String get storeErrReceipt =>
      'Choisis une photo JPG ou PNG de moins de 5 Mo.';

  @override
  String get storeErrOrderClosed => 'Cette commande n’est plus ouverte.';

  @override
  String get storeErrBlocked =>
      'L’achat n’est pas possible depuis cet appareil. Contacte le support.';

  @override
  String storeErrGeneric(String code) {
    return 'Un problème est survenu ($code).';
  }

  @override
  String get errBlocked =>
      'Le serveur ne répond plus. Le kill switch bloque Internet pour éviter toute fuite ; touche pour te déconnecter.';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get netReconnectNeeded =>
      'Réglages modifiés. Reconnecte-toi pour les appliquer.';

  @override
  String get netReconnect => 'Se reconnecter';

  @override
  String get routingMode => 'Mode';

  @override
  String get routingGlobal => 'Global';

  @override
  String get routingGlobalBody =>
      'Tout passe par le VPN (sauf ton réseau local).';

  @override
  String get routingSmart => 'Intelligent (Iran en direct)';

  @override
  String get routingSmartBody =>
      'Les sites et IP iraniens passent en direct, tout le reste par le VPN.';

  @override
  String get routingDirect => 'Direct';

  @override
  String get routingDirectBody =>
      'Tout passe en direct ; seules tes règles « VPN » utilisent le VPN.';

  @override
  String get routingProfile => 'Profil';

  @override
  String get routingDefaultProfile => 'Par défaut';

  @override
  String get routingNewProfile => 'Nouveau profil';

  @override
  String get routingProfileName => 'Nom du profil';

  @override
  String get routingRename => 'Renommer';

  @override
  String get routingDeleteProfile => 'Supprimer le profil';

  @override
  String get routingBlockAds => 'Bloquer les pubs';

  @override
  String get routingBlockAdsBody =>
      'Les domaines connus de pub et de pistage sont bloqués.';

  @override
  String get routingRules => 'Règles (haut = en premier)';

  @override
  String get routingNoRules =>
      'Pas encore de règles. Les règles passent avant le mode ; la première qui correspond décide.';

  @override
  String get routingWhy => 'Pourquoi ? (tester une adresse)';

  @override
  String get ruleAdd => 'Ajouter une règle';

  @override
  String get ruleEdit => 'Modifier la règle';

  @override
  String get ruleType => 'Type';

  @override
  String get ruleActionLabel => 'Envoyer via';

  @override
  String get ruleSave => 'Enregistrer';

  @override
  String get ruleDelete => 'Supprimer la règle';

  @override
  String get ruleValueInvalid =>
      'Cette valeur n’est pas valide pour le type choisi.';

  @override
  String get ruleProxy => 'VPN';

  @override
  String get ruleDirect => 'Direct';

  @override
  String get ruleBlock => 'Bloquer';

  @override
  String get ruleTypeDomain => 'Domaine exact';

  @override
  String get ruleTypeSuffix => 'Domaine + sous-domaines';

  @override
  String get ruleTypeKeyword => 'Mot-clé de domaine';

  @override
  String get ruleTypeCidr => 'IP / plage';

  @override
  String get ruleTypeIran => 'Sites et IP iraniens (liste)';

  @override
  String get ruleTypeAds => 'Pubs (liste)';

  @override
  String get whyHint => 'ex. digikala.com ou 8.8.8.8';

  @override
  String get whyCheck => 'Tester';

  @override
  String get whyLan => 'Réseau local : toujours en direct.';

  @override
  String get whyIpv6Off =>
      'L’IPv6 est désactivé, il est donc bloqué (il ne contourne jamais le VPN).';

  @override
  String whyRule(int n, String rule) {
    return 'Règle $n : $rule';
  }

  @override
  String whyAds(String entry) {
    return 'Dans la liste des pubs ($entry).';
  }

  @override
  String whyIranSite(String entry) {
    return 'Site iranien ($entry) : le mode intelligent l’envoie en direct.';
  }

  @override
  String whyIranIp(String entry) {
    return 'IP iranienne ($entry) : le mode intelligent l’envoie en direct.';
  }

  @override
  String get whyGlobal =>
      'Aucune règle ne correspond : le mode global envoie tout par le VPN.';

  @override
  String get whySmartRest =>
      'Pas iranien et aucune règle ne correspond : par le VPN.';

  @override
  String get whyDirectMode =>
      'Aucune règle ne correspond : le mode direct l’envoie en direct.';

  @override
  String get appsTitle => 'Apps (split tunnel)';

  @override
  String get appsModeOff => 'Toutes les apps utilisent le VPN';

  @override
  String appsIncludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seules $count apps utilisent le VPN',
      one: 'Seule 1 app utilise le VPN',
    );
    return '$_temp0';
  }

  @override
  String appsExcludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps contournent le VPN',
      one: '1 app contourne le VPN',
    );
    return '$_temp0';
  }

  @override
  String get appsOff => 'Désactivé';

  @override
  String get appsInclude => 'Seulement celles-ci';

  @override
  String get appsExclude => 'Toutes sauf celles-ci';

  @override
  String get appsOffBody =>
      'Chaque app utilise le VPN (et tes règles de routage).';

  @override
  String get appsIncludeBody =>
      'Seules les apps cochées utilisent le VPN ; toutes les autres passent en direct.';

  @override
  String get appsExcludeBody =>
      'Les apps cochées n’utilisent jamais le VPN (ex. apps bancaires) ; toutes les autres l’utilisent.';

  @override
  String get appsIranPreset => 'Ajouter les apps iraniennes';

  @override
  String appsIranAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps ajoutées',
      one: '1 app ajoutée',
      zero: 'Aucune app iranienne trouvée',
    );
    return '$_temp0';
  }

  @override
  String get appsIranNote =>
      'Une liste toute prête et modifiable (apps iraniennes connues et paquets commençant par « ir. »). Vérifie-la et décoche ce que tu veux faire passer par le VPN. Certaines apps bancaires détectent n’importe quel VPN, même quand leur propre trafic passe en direct.';

  @override
  String get appsSearch => 'Rechercher une app';

  @override
  String get appsShowSystem => 'Afficher les apps système';

  @override
  String get appsLoadFailed => 'Impossible de lire la liste des apps.';

  @override
  String get dnsRemote => 'Serveur DNS';

  @override
  String get dnsRemoteBody =>
      'Répond à chaque nom qui passe par le VPN. La requête elle-même passe aussi par le VPN.';

  @override
  String get dnsCustom => 'Personnalisé';

  @override
  String get dnsCustomAddress => 'Adresse personnalisée';

  @override
  String get dnsInvalid => 'Utilise https://…, tls://… ou une adresse IP.';

  @override
  String get dnsDirect => 'DNS pour les sites en direct';

  @override
  String get dnsDirectBody =>
      'Utilisé pour les sites iraniens en mode intelligent et pour tes règles « Direct ». Vide = le DNS du téléphone.';

  @override
  String get dnsDirectAddress => 'Adresse (facultatif)';

  @override
  String get dnsDirectHint => 'vide = DNS du téléphone';

  @override
  String get dnsFakeIp => 'FakeIP';

  @override
  String get dnsFakeIpBody =>
      'Répond tout de suite avec une adresse provisoire et résout côté serveur. Plus rapide, mais certaines apps n’aiment pas ça.';

  @override
  String get dnsCacheNote =>
      'Le cache DNS est vidé à chaque connexion ; reconnecte-toi pour le vider.';

  @override
  String get connTitle => 'Connexion et kill switch';

  @override
  String get killSwitchOn => 'Kill switch activé';

  @override
  String get killSwitchOff => 'Kill switch désactivé';

  @override
  String get killSwitchBody =>
      'Si le serveur ne répond plus, le tunnel reste ouvert et bloque le trafic au lieu de laisser le téléphone utiliser Internet à découvert.';

  @override
  String get alwaysOnTitle => 'VPN permanent (Android)';

  @override
  String get alwaysOnBody =>
      'Pour une protection complète, ouvre les réglages VPN d’Android, touche l’engrenage à côté de cette app et active « VPN permanent » et « Bloquer les connexions sans VPN ». Android relancera alors la dernière connexion après un redémarrage et bloquera tout tant que le VPN est coupé. Seul Android peut activer ces options.';

  @override
  String get alwaysOnFailed =>
      'Ce téléphone n’a pas ouvert les réglages VPN. Tu les trouveras dans Paramètres > Réseau > VPN.';

  @override
  String get connIpv6 => 'IPv6';

  @override
  String get connIpv6Allow => 'Autoriser';

  @override
  String get connIpv6Prefer => 'Préférer';

  @override
  String get connIpv6Off => 'Désactivé';

  @override
  String get connIpv6Body =>
      '« Désactivé » bloque l’IPv6 dans le tunnel ; il ne contourne jamais le VPN.';

  @override
  String get connStack => 'Pile TUN';

  @override
  String get connStackBody =>
      'mixed est le meilleur choix pour la plupart des téléphones ; n’en essaie une autre que si certaines apps fonctionnent mal.';

  @override
  String connMtu(String value) {
    return 'MTU : $value';
  }

  @override
  String get connSniff => 'Détecter les noms de sites';

  @override
  String get connSniffBody =>
      'Lit le nom du site dans la connexion pour que les règles par nom fonctionnent toujours.';

  @override
  String get connLan => 'Réseau local en direct';

  @override
  String get connLanBody =>
      'La page du routeur, les imprimantes et les autres appareils locaux ne passent jamais par le VPN.';

  @override
  String get connReset => 'Rétablir les valeurs par défaut';

  @override
  String get leakTitle => 'Test de fuite';

  @override
  String get leakIntroOn =>
      'Vérifie ce que les sites voient en ce moment : ton IP publique, quels serveurs DNS répondent pour toi, et si l’IPv6 contourne le VPN.';

  @override
  String get leakIntroOff =>
      'Tu n’es pas connecté : le test montrera ton Internet normal, sans VPN.';

  @override
  String get leakRun => 'Lancer le test';

  @override
  String get leakRunning => 'Test en cours…';

  @override
  String get leakIp => 'IP publique';

  @override
  String get leakDns => 'Fuite DNS';

  @override
  String get leakIpv6 => 'Fuite IPv6';

  @override
  String get leakOk => 'Aucune fuite';

  @override
  String get leakFound => 'Fuite';

  @override
  String get leakNoIpv6 => 'Pas d’IPv6';

  @override
  String get leakUnknown => 'Inconnu (le service de test n’a pas répondu)';

  @override
  String get leakSources =>
      'Sources : 1.1.1.1/cdn-cgi/trace (IP), bash.ws (DNS), Cloudflare en IPv6. Un serveur DNS ou une IPv6 en Iran pendant la connexion compte comme une fuite.';

  @override
  String homeFallback(String from, String to) {
    return '$from n’a pas répondu ; $to est utilisé à la place.';
  }

  @override
  String get antiTitle => 'Anti-censure';

  @override
  String get antiAuto => 'Automatique (recommandé)';

  @override
  String get antiAutoBody =>
      'Bascule vers un autre serveur activée ; tout le reste selon la config.';

  @override
  String get antiShowOptions => 'Afficher toutes les options';

  @override
  String get antiFragment => 'Fragment TLS';

  @override
  String get antiFragmentBody =>
      'Découpe le premier message TLS en petits morceaux, ce qui passe certains filtres SNI. Peut être un peu plus lent.';

  @override
  String get antiFingerprint => 'Empreinte TLS (uTLS)';

  @override
  String get antiFingerprintLink => 'Selon la config';

  @override
  String get antiMux => 'Multiplexage (Mux)';

  @override
  String get antiMuxBody =>
      'Plusieurs connexions en une seule. Uniquement pour les serveurs sing-box : les serveurs 3x-ui (Xray) ne le prennent pas en charge et ne se connecteront pas.';

  @override
  String get cleanIpTitle => 'Trouver une IP propre';

  @override
  String get cleanIpBody =>
      'Pour les configs derrière Cloudflare : teste jusqu’à 200 adresses Cloudflare au hasard avec le nom de cette config (TLS + une petite requête) et liste les plus rapides. Ne tourne que quand tu le lances, VPN coupé ; les résultats restent sur ce téléphone.';

  @override
  String get cleanIpDisconnectFirst =>
      'Déconnecte-toi d’abord : à travers le VPN, le scan mesurerait le mauvais chemin.';

  @override
  String get cleanIpStart => 'Lancer le scan';

  @override
  String get cleanIpStop => 'Arrêter';

  @override
  String cleanIpProgress(String done, String total, String found) {
    return '$done / $total testées · $found fonctionnent';
  }

  @override
  String get cleanIpNone =>
      'Aucune adresse fonctionnelle trouvée. Réessaie plus tard ou sur un autre réseau.';

  @override
  String cleanIpMs(String ms) {
    return '$ms ms';
  }

  @override
  String get cleanIpUse => 'Utiliser';

  @override
  String cleanIpAdded(String ip) {
    return 'Ajouté comme nouveau serveur avec $ip.';
  }

  @override
  String get statsRefresh => 'Actualiser';

  @override
  String get statsNow => 'Cette connexion';

  @override
  String get statsFailed => 'Impossible de lire les statistiques.';

  @override
  String get statsToday => 'Aujourd’hui';

  @override
  String get stats7 => '7 jours';

  @override
  String get stats30 => '30 jours';

  @override
  String get statsDaily => '14 derniers jours';

  @override
  String get statsDailyNote =>
      'Compté par le cœur (tout le trafic dans le tunnel). Le trafic pendant que l’app était fermée est ajouté à sa prochaine ouverture.';

  @override
  String get statsServers => 'Par serveur (30 jours)';

  @override
  String get statsEmpty =>
      'Rien de compté pour l’instant. Connecte-toi et utilise Internet.';

  @override
  String get statsAutoServer => 'Automatique';

  @override
  String get statsDeletedServer => 'Serveur supprimé';

  @override
  String get statsSessions => 'Connexions';

  @override
  String statsDuration(String minutes) {
    return '$minutes min';
  }

  @override
  String get statsRunning => 'connecté maintenant';

  @override
  String get statsReset => 'Réinitialiser les statistiques';

  @override
  String get statsResetConfirm =>
      'Supprimer toutes les statistiques de trafic ? C’est irréversible.';

  @override
  String statsDown(String size) {
    return 'Reçu $size';
  }

  @override
  String statsUp(String size) {
    return 'Envoyé $size';
  }

  @override
  String get backupBody =>
      'Enregistre tes serveurs, liens d’abonnement et réglages dans un seul fichier, chiffré avec une phrase secrète de ton choix. Sans elle, personne (pas même toi) ne peut l’ouvrir. La restauration s’ajoute à ce qui est déjà là.';

  @override
  String get backupCreate => 'Créer une sauvegarde chiffrée';

  @override
  String get backupPassword => 'Phrase secrète';

  @override
  String get backupPassword2 => 'Phrase secrète (encore)';

  @override
  String get backupPassNote =>
      'Au moins 8 caractères. Note-la : elle ne peut pas être récupérée.';

  @override
  String get backupPassShort =>
      'La phrase secrète doit faire au moins 8 caractères.';

  @override
  String get backupPassMismatch =>
      'Les deux phrases secrètes ne sont pas identiques.';

  @override
  String get backupSaved => 'Sauvegarde enregistrée.';

  @override
  String get backupCancelled => 'Non enregistrée.';

  @override
  String get backupRestore => 'Restaurer';

  @override
  String get backupChooseFile => 'Choisir un fichier de sauvegarde';

  @override
  String backupRestored(int servers, int subs, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other:
          ' ; $failed abonnements n’ont pas pu être téléchargés pour l’instant.',
      zero: '.',
    );
    return 'Restauré : $servers serveurs, $subs abonnements$_temp0';
  }

  @override
  String get backupWrongPass => 'Phrase secrète incorrecte.';

  @override
  String get backupTooNew =>
      'Cette sauvegarde vient d’une version plus récente de l’app. Mets d’abord l’app à jour.';

  @override
  String get backupNotBackup =>
      'Ce n’est pas un fichier de sauvegarde de cette app.';

  @override
  String get backupFailed => 'Un problème est survenu avec la sauvegarde.';

  @override
  String get secLock => 'Verrouillage de l’app';

  @override
  String get secLockBody =>
      'Demande ton empreinte, ton visage ou le code du téléphone à l’ouverture de l’app et après 30 secondes d’absence.';

  @override
  String get secLockTitle => 'Déverrouiller l’app VPN';

  @override
  String get secLockFailed =>
      'Impossible de l’activer : le téléphone doit avoir un verrouillage d’écran, et la vérification doit réussir.';

  @override
  String get secScreen => 'Bloquer les captures d’écran';

  @override
  String get secScreenBody =>
      'Pas de capture ni d’enregistrement d’écran de l’app, et son aperçu dans les apps récentes reste vide (protège les liens et les numéros de carte).';

  @override
  String get secBoot => 'Se connecter au démarrage du téléphone';

  @override
  String get secBootBody =>
      'Utilise la dernière connexion. Il faut d’abord une connexion normale. « VPN permanent » d’Android est l’option la plus solide.';

  @override
  String get secLocked => 'L’app est verrouillée';

  @override
  String get secUnlock => 'Déverrouiller';

  @override
  String get settingsRoutingBody =>
      'Mode intelligent, règles, blocage des pubs';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get subsEdit => 'Modifier';

  @override
  String get subsEditTitle => 'Modifier l\'abonnement';

  @override
  String get subsName => 'Nom';

  @override
  String subsNameHint(String name) {
    return 'Laisser vide pour garder le nom du panneau : $name';
  }

  @override
  String get subsLink => 'Lien d\'abonnement';

  @override
  String get subsLinkBody =>
      'Le nouveau lien est d\'abord téléchargé. S\'il ne fonctionne pas, rien ne change.';

  @override
  String get subsSaved => 'Enregistré';

  @override
  String subsDeleteConfirm(String name) {
    return 'Supprimer l\'abonnement « $name » et tous ses serveurs ?';
  }

  @override
  String get subsDuplicate => 'Ce lien est déjà ajouté.';

  @override
  String get serversManage => 'Gérer';

  @override
  String get serverRename => 'Renommer';

  @override
  String serverDeleteConfirm(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get profilesTitle => 'OpenVPN et WireGuard';

  @override
  String get profilesIntro =>
      'Importez un fichier .ovpn (OpenVPN) ou .conf (WireGuard). Le profil choisi se connecte avec le bouton de l\'accueil.';

  @override
  String get profilesImport => 'Importer un fichier';

  @override
  String get profilesPaste => 'Coller un texte ou un lien';

  @override
  String get profilesEmpty =>
      'Aucun profil pour l\'instant. Importez le fichier reçu de votre fournisseur ou administrateur.';

  @override
  String profilesAdded(String name) {
    return '« $name » ajouté et sélectionné.';
  }

  @override
  String get profilesLogin => 'Nom d\'utilisateur et mot de passe';

  @override
  String get profilesLoginBody =>
      'Ce profil OpenVPN demande un nom d\'utilisateur et un mot de passe (fournis par votre fournisseur).';

  @override
  String get profilesUsername => 'Nom d\'utilisateur';

  @override
  String get profilesPassword => 'Mot de passe';

  @override
  String get profilesErrNotVpn =>
      'Ce n\'est pas un fichier OpenVPN ou WireGuard. Il faut un fichier .ovpn ou .conf.';

  @override
  String profilesErrFileRef(String file) {
    return 'Ce fichier renvoie à un fichier séparé « $file ». Procurez-vous un fichier avec les certificats intégrés (inline).';
  }

  @override
  String get profilesErrTap =>
      'Le mode TAP n\'est pas pris en charge, seulement TUN.';

  @override
  String get profilesErrNoRemote =>
      'Le fichier n\'a pas d\'adresse de serveur (remote).';

  @override
  String get profilesErrNoCa =>
      'Le fichier n\'a pas de certificat de serveur (<ca>).';

  @override
  String get profilesErrPkcs12 =>
      'Les fichiers PKCS#12 ne sont pas pris en charge ; utilisez des certificats texte (PEM).';

  @override
  String profilesErrWgMissing(String field) {
    return 'Le fichier WireGuard ne contient pas « $field ».';
  }

  @override
  String profilesErrWgKey(String field) {
    return 'La clé « $field » du fichier WireGuard est invalide.';
  }

  @override
  String get profilesErrAmnezia =>
      'C\'est un fichier AmneziaWG ; il n\'est pas encore pris en charge.';

  @override
  String get profilesErrBig => 'Le fichier est trop gros pour un profil VPN.';

  @override
  String get profilesHint =>
      'Les fichiers MikroTik, des panneaux et des apps WireGuard fonctionnent tels quels. Les certificats doivent être dans le fichier.';

  @override
  String get logsTitle => 'Journal de connexion';

  @override
  String get logsRowBody =>
      'Ce qui s\'est passé à la connexion ; à copier pour le support';

  @override
  String get advDetailedLog => 'Journal détaillé';

  @override
  String get advDetailedLogBody =>
      'Écrit chaque connexion (adresses des sites) dans le journal du cœur. À activer seulement pour chercher un problème ; effet à la prochaine connexion.';

  @override
  String get advBattery => 'Batterie';

  @override
  String get advBackground => 'Fonctionnement en arrière-plan';

  @override
  String get advBackgroundOk =>
      'Autorisé : Android ne met pas le VPN en veille.';

  @override
  String get advBackgroundLimited =>
      'Limité : Android peut arrêter le VPN pour économiser la batterie.';

  @override
  String get advBackgroundAllow => 'Autoriser';

  @override
  String get advSamsungHint =>
      'Samsung : vérifiez aussi Paramètres > Batterie > Limites d\'utilisation en arrière-plan, et gardez l\'app hors des « Applications en veille » et « en veille prolongée ».';

  @override
  String get advMotion => 'Animation de l\'accueil';

  @override
  String get advMotionFull => 'Complète';

  @override
  String get advMotionSaver => 'Économie';

  @override
  String get advMotionOff => 'Désactivée';

  @override
  String get advMotionFullBody => 'Tout bouge, même une fois connecté.';

  @override
  String get advMotionSaverBody =>
      'Animé seulement pendant la connexion ; ensuite l\'image reste fixe (moins de batterie).';

  @override
  String get advMotionOffBody => 'Aucun mouvement.';

  @override
  String get advOpenWifi => 'Se connecter sur un Wi-Fi sans mot de passe';

  @override
  String get advOpenWifiBody =>
      'Le Wi-Fi public (cafés, aéroports) est facile à espionner. Quand le téléphone s\'y connecte, la dernière connexion démarre seule, même app fermée. Android 12 ou plus, sans autorisation de localisation.';

  @override
  String get advOpenWifiNeedsBattery =>
      'Autorisez le fonctionnement en arrière-plan (ci-dessus), sinon Android peut empêcher l\'app fermée de se connecter.';

  @override
  String get logsBody =>
      'Reste sur ce téléphone. Peut contenir des adresses de serveurs et de sites. Copiez-le ou enregistrez-le pour l\'envoyer au support.';

  @override
  String get logsApp => 'App';

  @override
  String get logsCore => 'Cœur';

  @override
  String get logsEmpty =>
      'Rien pour l\'instant. Connectez-vous une fois puis revenez.';

  @override
  String get logsRefresh => 'Actualiser';

  @override
  String get logsCopy => 'Copier';

  @override
  String get logsCopied => 'Journal copié';

  @override
  String get logsSave => 'Enregistrer';

  @override
  String get logsSaved => 'Enregistré';

  @override
  String get logsClear => 'Effacer';

  @override
  String get logsClearConfirm => 'Effacer le journal ?';

  @override
  String get logsCrash => 'Plantage';

  @override
  String get settingsProtocols => 'Réglages des protocoles';

  @override
  String get settingsProtocolsBody => 'WireGuard, OpenVPN, Hysteria2, TUIC';

  @override
  String get settingsShare => 'Partager le proxy';

  @override
  String get settingsShareBody =>
      'Les autres appareils de votre Wi-Fi ou point d\'accès utilisent ce VPN';

  @override
  String get protoIntro =>
      'Remplacent ce que dit le fichier ou le lien, pour tous les serveurs de ce type. « Comme le fichier » ne change rien. S\'applique à la prochaine connexion.';

  @override
  String get protoAsFile => 'Comme le fichier';

  @override
  String get protoWgMtu => 'MTU';

  @override
  String get protoWgMtuBody =>
      'Plus petit (1280) aide quand les pages bloquent en données mobiles.';

  @override
  String get protoWgKeepalive => 'Keepalive';

  @override
  String get protoWgKeepaliveBody =>
      'Garde la connexion ouverte derrière le NAT de l\'opérateur ; 25 s est courant.';

  @override
  String get protoOff => 'Désactivé';

  @override
  String protoSeconds(String n) {
    return '$n s';
  }

  @override
  String get protoOvpnTls => 'Version TLS minimale';

  @override
  String get protoOvpnTlsBody =>
      'Les vieux routeurs (MikroTik RouterOS 6) peuvent exiger TLS 1.0.';

  @override
  String get protoOvpnLegacy => 'Accepter les anciens certificats';

  @override
  String get protoOvpnLegacyBody =>
      'Pour les routeurs dont les certificats utilisent SHA-1 / MD5 ou des clés courtes. Moins sûr ; seulement si la connexion échoue à cause du certificat.';

  @override
  String get protoHy2Down => 'Débit descendant (Mbit/s)';

  @override
  String get protoHy2Up => 'Débit montant (Mbit/s)';

  @override
  String get protoHy2Body =>
      'La vraie vitesse de votre ligne (Brutal). Trop haut empire les choses ; « Automatique » utilise BBR.';

  @override
  String get protoAuto => 'Automatique';

  @override
  String get protoTuicCc => 'Contrôle de congestion';

  @override
  String get protoTuicUdp => 'Mode de relais UDP';

  @override
  String get protoOthers =>
      'VLESS, VMess, Trojan, Shadowsocks : empreinte TLS, fragment et mux sont dans Réglages > Connexion.';

  @override
  String get protoReset => 'Revenir aux valeurs des fichiers';

  @override
  String get androidQuick => 'Accès rapide';

  @override
  String get androidTile => 'Tuile des réglages rapides';

  @override
  String get androidTileBody =>
      'Connecter / déconnecter depuis le volet des notifications.';

  @override
  String get androidWidget => 'Widget d\'écran d\'accueil';

  @override
  String get androidWidgetBody =>
      'État et bouton de connexion sur l\'écran d\'accueil.';

  @override
  String get androidShortcut => 'Raccourci de connexion';

  @override
  String get androidShortcutBody =>
      'Une icône sur l\'écran d\'accueil qui connecte ou déconnecte.';

  @override
  String get androidAdd => 'Ajouter';

  @override
  String get androidAdded => 'Ajouté';

  @override
  String get androidAlready => 'Déjà ajouté';

  @override
  String get androidAsked => 'Confirmez dans la fenêtre d\'Android';

  @override
  String get androidUnsupported =>
      'Ce téléphone ne permet pas aux apps de l\'ajouter ; ajoutez-le à la main (appui long sur l\'accueil ou modifier le volet rapide).';

  @override
  String get androidAlwaysOnBody =>
      'Android lance le VPN tout seul et peut bloquer Internet sans lui : ouvrez la page VPN du système puis la roue dentée de cette app.';

  @override
  String get androidNotifications => 'Notifications';

  @override
  String get androidNotificationsBody =>
      'La notification de connexion (Android en a besoin pendant la connexion).';

  @override
  String get notifSpeeds => 'Afficher les débits en direct';

  @override
  String get notifSpeedsBody =>
      'Ajoute les débits d’envoi et de réception actuels à la notification de connexion. Le cœur signale alors le trafic en arrière-plan toutes les quelques secondes, ce qui consomme un peu de batterie.';

  @override
  String get shareIntro =>
      'Pendant la connexion, les autres appareils du même Wi-Fi ou du point d\'accès de ce téléphone peuvent utiliser ce VPN comme proxy (SOCKS5 et HTTP sur un port). Saisissez-le dans le proxy Wi-Fi ou l\'app de cet appareil.';

  @override
  String get shareOn => 'Partager la connexion';

  @override
  String get sharePort => 'Port';

  @override
  String get sharePassword => 'Nom d\'utilisateur et mot de passe';

  @override
  String get sharePasswordBody =>
      'Fortement recommandé : sans cela, n\'importe qui sur le réseau peut utiliser votre VPN.';

  @override
  String get shareAddresses => 'Adresses pour l\'autre appareil';

  @override
  String get shareNoAddress =>
      'Connectez-vous au Wi-Fi ou activez le point d\'accès pour voir l\'adresse.';

  @override
  String get shareNewPassword => 'Nouveau mot de passe';

  @override
  String get shareReconnected => 'Reconnexion avec les nouveaux réglages.';

  @override
  String get shareWarn =>
      'Le trafic des autres appareils passe par ce téléphone et consomme les données de votre abonnement.';

  @override
  String get errWgNoHandshake =>
      'Le serveur WireGuard n\'a jamais répondu (pas de handshake). Souvent le réseau bloque WireGuard, ou le fichier est périmé (serveur / clé changés). Essayez le même fichier dans l\'app WireGuard officielle sur ce réseau.';

  @override
  String get errWgNoTraffic =>
      'WireGuard a joint le serveur (handshake fait), mais aucun trafic ne revient. Vérifiez Address / AllowedIPs du fichier ou l\'Internet du serveur.';

  @override
  String get errWgNeedDetail =>
      'WireGuard n\'est pas passé. Activez Réglages > Avancé > Journal détaillé et reconnectez-vous : l\'app pourra dire si le serveur répond.';

  @override
  String get errOvpnAuth =>
      'Le serveur OpenVPN a refusé le nom d\'utilisateur ou le mot de passe. Vérifie-les (modifie le profil) ou demande à ton fournisseur.';

  @override
  String get errOvpnNoResponse =>
      'Le serveur OpenVPN ne répond pas à temps. Le réseau bloque peut-être OpenVPN, ou l\'adresse / le port du fichier est faux, ou le serveur est arrêté.';

  @override
  String get errOvpnTls =>
      'La négociation sécurisée avec le serveur OpenVPN a échoué (certificat, version TLS ou clé). Le fichier est peut-être ancien ou pas fait pour ce serveur.';

  @override
  String get errOvpnTun =>
      'Le téléphone n\'a pas pu créer l\'interface VPN demandée par le serveur. Déconnecte les autres applications VPN et réessaie.';

  @override
  String get errOvpnCipher =>
      'Le serveur et ce profil n\'ont aucun chiffrement de canal de données en commun (le serveur peut parler d\'« échec d\'authentification »). Vérifie les lignes cipher / data-ciphers du profil ou les réglages du serveur.';

  @override
  String get errOvpnConfig =>
      'Le moteur OpenVPN n\'a pas accepté ce profil. Ouvre le journal de connexion pour la raison exacte.';

  @override
  String get errOvpnEngine =>
      'Le moteur OpenVPN est activé mais absent de cette version de l\'application. Installe une version qui l\'inclut.';

  @override
  String get navShop => 'Boutique';

  @override
  String get addSheetTitle => 'Ajouter';

  @override
  String get addSheetClipboard => 'Depuis le presse-papiers';

  @override
  String get addSheetClipboardBody => 'Ajoute le lien ou la config copiés';

  @override
  String get addSheetUrl => 'Ajouter par adresse';

  @override
  String get addSheetUrlBody =>
      'Lien d’abonnement ou lien unique (vless://, wireguard://…)';

  @override
  String get addSheetQr => 'Scanner un QR code';

  @override
  String get addSheetQrBody => 'Avec l’appareil photo ou depuis une image';

  @override
  String get addSheetFile => 'Importer un fichier';

  @override
  String get addSheetFileBody => '.json · .conf · .ovpn · .txt';

  @override
  String get addSheetManual => 'Créer une config à la main';

  @override
  String get addSheetManualBody =>
      'Formulaire pas à pas pour les protocoles pris en charge';

  @override
  String get addClipboardEmpty => 'Le presse-papiers est vide.';

  @override
  String get manualTitle => 'Config manuelle';

  @override
  String get manualIntro =>
      'Ta saisie devient un lien normal, vérifié comme un lien collé avant l’enregistrement.';

  @override
  String get manualProtocol => 'Protocole';

  @override
  String get manualName => 'Nom (facultatif)';

  @override
  String get manualHost => 'Adresse du serveur';

  @override
  String get manualPort => 'Port';

  @override
  String get manualUuid => 'UUID';

  @override
  String get manualPassword => 'Mot de passe';

  @override
  String get manualMethod => 'Méthode de chiffrement';

  @override
  String get manualSecurity => 'Sécurité';

  @override
  String get manualNone => 'Aucune';

  @override
  String get manualSni => 'SNI (nom du serveur)';

  @override
  String get manualFingerprint => 'Empreinte (facultatif)';

  @override
  String get manualPublicKey => 'Clé publique REALITY';

  @override
  String get manualShortId => 'Short ID';

  @override
  String get manualTransport => 'Transport';

  @override
  String get manualPath => 'Chemin';

  @override
  String get manualHostHeader => 'En-tête Host (facultatif)';

  @override
  String get manualServiceName => 'Nom du service gRPC';

  @override
  String get manualVision => 'XTLS Vision (flow)';

  @override
  String get manualInsecure => 'Autoriser un certificat invalide';

  @override
  String get manualInsecureBody =>
      'Seulement pour tes serveurs de test : un intermédiaire pourrait lire le trafic.';

  @override
  String get manualNeedPassword => 'Saisis le mot de passe.';

  @override
  String get shopSoonTitle => 'La boutique n’est pas encore ouverte';

  @override
  String get shopSoonBody =>
      'Connexion, gestion d’abonnement et achat arriveront dans une prochaine mise à jour. En attendant, ajoute ta config ou ton abonnement avec +.';

  @override
  String get shopReadyTitle => 'Acheter ou renouveler';

  @override
  String get shopReadyBody =>
      'Les offres et prix viennent de notre serveur ; après paiement, l’abonnement est ajouté à l’app.';

  @override
  String get shopAddOwn => 'Ajouter ma config';

  @override
  String get shopComing => 'À venir';

  @override
  String get shopComingLogin => 'Connexion';

  @override
  String get shopComingLoginBody =>
      'Avec ton lien d’abonnement ou un identifiant';

  @override
  String get shopComingManage => 'Gérer et renouveler';

  @override
  String get shopComingManageBody =>
      'Données et jours restants, renouvellement dans l’app';

  @override
  String get shopComingBuy => 'Acheter une offre';

  @override
  String get shopComingBuyBody => 'Virement carte validé par l’admin, ou USDT';

  @override
  String get homeRefreshSub => 'Mettre à jour l’abonnement';

  @override
  String get serversFilesGroup => 'Fichiers WG/OVPN';

  @override
  String get serversFastestNone => 'Aucun serveur de ce groupe n’a répondu.';

  @override
  String serversFastestPicked(String name) {
    return 'Le plus rapide : $name';
  }

  @override
  String serversSubtitle(int servers, int groups) {
    return '$servers serveurs · $groups groupes';
  }

  @override
  String get serversSearch => 'Rechercher nom, protocole ou adresse';

  @override
  String get commonClear => 'Effacer';

  @override
  String get serversAllProtocols => 'Tous';

  @override
  String get serversNoMatch => 'Aucun résultat.';

  @override
  String get serversUdpReady => 'UDP · prêt';

  @override
  String get settingsSearch => 'Rechercher, ex. DNS';

  @override
  String get settingsModeSimple => 'Simple';

  @override
  String get settingsNoMatch => 'Aucun réglage trouvé.';

  @override
  String get settingsSimpleHint =>
      '« Simple » montre les réglages courants. Passez en « Avancé » pour tous les voir ; la recherche trouve toujours chaque réglage.';

  @override
  String get groupAccount => 'Compte et abonnement';

  @override
  String get groupAccountBody => 'Abonnements, origine du globe, infos serveur';

  @override
  String get groupConnectionBody =>
      'Kill switch, connexion au démarrage, connexion automatique, partage du proxy';

  @override
  String get groupRouting => 'Routage et DNS';

  @override
  String get groupRoutingBody =>
      'Mode de routage, tunnel par application, DNS, IPv6';

  @override
  String get groupCores => 'Cœurs et protocoles';

  @override
  String get groupCoresBody =>
      'Journal du cœur, options TUN, anti-censure, options de protocole';

  @override
  String get groupAppearance => 'Apparence et langue';

  @override
  String get groupAppearanceBody =>
      'Thème, langue, chiffres, calendrier, animation';

  @override
  String get groupNotifications => 'Notifications';

  @override
  String get groupNotificationsBody =>
      'Réglages de notification Android pour cette application';

  @override
  String get groupSecurityBody =>
      'Verrouillage de l\'app, blocage des captures, confidentialité';

  @override
  String get groupData => 'Données et sauvegarde';

  @override
  String get groupDataBody => 'Sauvegarde chiffrée, restauration, statistiques';

  @override
  String get groupSupport => 'Assistance et à propos';

  @override
  String get groupSupportBody =>
      'Contact, journal de connexion, licences, version';

  @override
  String get settingsEmptyGroup =>
      'Tout sur cette page est en mode Avancé. Passez en Avancé en haut des réglages.';

  @override
  String get settingsMoreAdvanced =>
      'D\'autres options apparaissent en mode Avancé.';

  @override
  String get settingsPrivacyBody => 'Ce que l\'app stocke et envoie';

  @override
  String get testUrlsTitle => 'Adresses de test';

  @override
  String get testUrlsIntro =>
      'Utilisées seulement pour mesurer : délai réel via chaque serveur et IP / pays de sortie après connexion. Seuls http et https sont acceptés.';

  @override
  String get testUrlsDelay => 'Adresse du test de délai réel';

  @override
  String get testUrlsDelayHint =>
      'Doit répondre vite avec une page vide (ex. 204).';

  @override
  String get testUrlsIp => 'Adresse IP de sortie et pays';

  @override
  String get testUrlsIpFallback => 'Adresse de secours (facultatif)';

  @override
  String get testUrlsIpHint =>
      'Les deux sont interrogées en même temps ; la première vraie réponse est utilisée. JSON (ip, country_code) ou trace Cloudflare.';

  @override
  String get testUrlsReconnect => 'S’applique à la prochaine connexion';

  @override
  String get testUrlsDefault => 'Par défaut';

  @override
  String get testUrlsTest => 'Essayer';

  @override
  String get testUrlsTesting => 'Test…';

  @override
  String get testUrlsSaved => 'Enregistré.';

  @override
  String get testUrlsSavedReconnect =>
      'Enregistré. Utilisé dès la prochaine connexion.';

  @override
  String testUrlsDelayOk(String ms) {
    return 'Test de délai : réponse en $ms ms';
  }

  @override
  String get testUrlsDelayFail => 'Test de délai : pas de réponse';

  @override
  String testUrlsIpOk(String ip, String country) {
    return 'IP de sortie : $ip ($country)';
  }

  @override
  String get testUrlsIpFail => 'IP de sortie : aucune adresse n’a répondu';

  @override
  String get testUrlsErrEmpty => 'Saisis une adresse.';

  @override
  String get testUrlsErrSpaces => 'Une adresse ne peut pas contenir d’espaces.';

  @override
  String get testUrlsErrScheme => 'Uniquement http:// ou https://.';

  @override
  String get testUrlsErrHost => 'L’adresse n’a pas de nom de serveur.';

  @override
  String get announceOpenTitle => 'Ouvrir ce lien ?';

  @override
  String get announceOpen => 'Ouvrir';

  @override
  String get announceOpenLink => 'Ouvrir le lien';

  @override
  String usageDaysUnit(String n) {
    return '$n j';
  }

  @override
  String get usageUnlimited => 'Illimité';

  @override
  String get usageRefreshed => 'Abonnement mis à jour';

  @override
  String usageRefreshFailed(String reason) {
    return 'Échec de la mise à jour : $reason';
  }

  @override
  String serverReplacedNotice(String name) {
    return 'Le serveur choisi a été supprimé par la mise à jour. Sélectionné à la place : $name';
  }

  @override
  String get homeConnectedWord => 'Connecté';

  @override
  String get homeDisconnectedWord => 'Déconnecté';

  @override
  String get themeNote =>
      'Changer de thème recolore ensemble les anneaux, boutons, cartes, graphiques et la navigation. La mise en page reste la même.';

  @override
  String get fabTitle => 'Bouton flottant';

  @override
  String get fabTitleBody =>
      'Taille, position et comportement du bouton de connexion';

  @override
  String get fabSize => 'Taille';

  @override
  String get fabSizeSmall => 'Petit';

  @override
  String get fabSizeDefault => 'Par défaut';

  @override
  String get fabSizeLarge => 'Grand';

  @override
  String get fabFixed => 'Position fixe';

  @override
  String get fabFixedBody => 'Désactive le glisser';

  @override
  String get fabSnap => 'Aimanter au bord';

  @override
  String get fabSnapMargin => 'Marge du bord';

  @override
  String get fabAutoDim => 'Atténuer au repos';

  @override
  String get fabOff => 'Désactivé';

  @override
  String get fabShowPing => 'Afficher la pastille Ping';

  @override
  String get fabHaptic => 'Retour haptique';

  @override
  String get fabConfirmDisconnect => 'Confirmer avant de déconnecter';

  @override
  String get fabConfirmDisconnectQ => 'Déconnecter le VPN ?';

  @override
  String get fabShowEverywhere => 'Afficher sur tous les écrans';

  @override
  String get fabShowEverywhereBody => 'Désactivé : seulement sur Accueil';

  @override
  String get fabReset => 'Réinitialiser la position';

  @override
  String get fabLabelConnecting => 'Connexion, touchez pour annuler';

  @override
  String get fabLabelLocked => 'Abonnement terminé, touchez pour les détails';

  @override
  String get fabMoveLeft => 'Aller au bord gauche';

  @override
  String get fabMoveRight => 'Aller au bord droit';

  @override
  String get fabPing => 'Ping';

  @override
  String get fabNoServerHint => 'Choisis d\'abord un serveur';

  @override
  String get cfgChooseServer => 'Choisis un serveur';

  @override
  String get cfgChooseServerBody => 'Touche pour ouvrir les serveurs';

  @override
  String get cfgExitIp => 'IP de sortie';

  @override
  String get cfgCopied => 'Copié';

  @override
  String get cfgDownSpeed => 'Téléchargement';

  @override
  String get cfgUpSpeed => 'Envoi';

  @override
  String cfgTotalOf(String value) {
    return 'total $value';
  }

  @override
  String cfgPerSecond(String value) {
    return '$value/s';
  }

  @override
  String get settingsShowIp => 'Afficher l\'IP de sortie sur Accueil';

  @override
  String get serversConnectFastest => 'Connecter le plus rapide';

  @override
  String serversSelectedHint(String name) {
    return 'Sélectionné : $name';
  }

  @override
  String get settingsGlobeOrigin => 'Origine du globe';

  @override
  String get settingsGlobeOriginBody =>
      'Le pays d\'où partent les arcs du globe de l\'accueil. Par défaut : Iran (Téhéran).';

  @override
  String get globeOriginSearch => 'Rechercher un pays';

  @override
  String get failoverTitle => 'Connexion automatique';

  @override
  String get failoverBody =>
      'Quand le serveur choisi d\'un abonnement ne répond pas, les autres serveurs du même abonnement sont essayés un par un. À activer ou désactiver pour chaque abonnement dans l\'onglet Serveurs.';

  @override
  String get failoverAttempts => 'Serveurs à essayer';

  @override
  String get failoverAttemptsBody => 'Au plus ce nombre, serveur choisi inclus';

  @override
  String get failoverTimeout => 'Durée par essai';

  @override
  String get failoverTimeoutBody =>
      'Temps laissé à un serveur pour répondre à travers le tunnel';

  @override
  String failoverSeconds(String n) {
    return '$n s';
  }

  @override
  String errFailoverAll(String n) {
    return 'Aucun des $n serveurs essayés n\'a répondu. Vérifiez votre réseau ou essayez un autre abonnement.';
  }

  @override
  String get serversAutoConnect => 'Connexion automatique';

  @override
  String serversHeaderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n serveurs',
      one: '1 serveur',
      zero: 'aucun serveur',
    );
    return '$_temp0';
  }

  @override
  String get serversMenu => 'Plus';

  @override
  String get serversUnfavorite => 'Retirer des favoris';

  @override
  String get settingsShowInfoEntries => 'Afficher les entrées d\'information';

  @override
  String get settingsShowInfoEntriesBody =>
      'Certains panneaux ajoutent de fausses entrées qui ne portent que de l\'information (code utilisateur, quota, expiration). Ce ne sont jamais des serveurs. Désactivé : uniquement dans les détails de l\'abonnement. Activé : aussi listées, en lecture seule, au-dessus des serveurs.';

  @override
  String get subsInfoTitle => 'Informations du panneau';

  @override
  String get shopDevTitle => 'En développement';

  @override
  String get shopDevBody =>
      'La boutique n\'est pas encore ouverte. Vous pouvez déjà ajouter vos propres configurations et abonnements.';

  @override
  String get aboutPrivacyBodyNoShop =>
      'Vos réglages, configurations et abonnements restent sur ce téléphone et aucun journal de votre trafic n\'est conservé. L\'application ne contacte que les adresses que vous lui donnez : vos liens d\'abonnement et les adresses de test des réglages.';

  @override
  String profilesErrUnsafe(String directive) {
    return 'Ce fichier demande à OpenVPN d\'exécuter des programmes ou d\'ouvrir un port de contrôle ($directive). L\'application n\'exécute jamais de scripts, le fichier n\'a donc pas été importé.';
  }

  @override
  String get serversCoreTitle => 'Cœur';

  @override
  String get serversSourceTitle => 'Configs et abonnements';

  @override
  String get serversSortPing => 'Tri : ping';

  @override
  String get serversSortList => 'Tri : ordre de la liste';

  @override
  String get settingsSendDevice =>
      'Envoyer les infos de l\'appareil au fournisseur d\'abonnement';

  @override
  String get settingsSendDeviceBody =>
      'Permet à votre fournisseur d\'appliquer sa limite d\'appareils. Un identifiant d\'appareil haché, le modèle du téléphone et la version d\'Android sont envoyés uniquement à vos propres liens d\'abonnement.';

  @override
  String get sendDeviceOffTitle =>
      'Désactiver l\'envoi des infos de l\'appareil ?';

  @override
  String get sendDeviceOffBody =>
      'Les abonnements qui limitent le nombre d\'appareils peuvent cesser de fonctionner ou refuser la mise à jour sur ce téléphone tant que c\'est désactivé.';

  @override
  String get sendDeviceOffConfirm => 'Désactiver';

  @override
  String get settingsThisDevice => 'Cet appareil';

  @override
  String thisDeviceLine(String model, String os, String id) {
    return '$model · Android $os · ID $id';
  }

  @override
  String get thisDeviceCopy => 'Copier l\'ID de l\'appareil';

  @override
  String get thisDeviceCopied =>
      'ID de l\'appareil copié. Envoyez-le au support si vous devez libérer une place.';

  @override
  String get deviceLimitTitle => 'Limite d\'appareils atteinte';

  @override
  String get deviceLimitBody =>
      'Limite d\'appareils atteinte pour cet abonnement. Retirez un ancien appareil dans votre compte ou contactez le support. Vos serveurs sont conservés.';

  @override
  String get deviceLimitContact => 'Contacter le support';

  @override
  String get aboutPrivacyDevice =>
      'Limite d\'appareils : quand vous ajoutez ou mettez à jour un abonnement, l\'application envoie à votre fournisseur un identifiant d\'appareil haché (SHA-256 de l\'Android ID avec un sel propre à la marque, jamais la valeur brute), le modèle du téléphone et la version d\'Android, ainsi que le nom de l\'application dans le User-Agent. Cela part uniquement vers l\'adresse de ce lien d\'abonnement, jamais vers un tiers, et n\'est jamais écrit dans le journal. Vous pouvez le désactiver dans Réglages > Compte et abonnement ; les abonnements limitant les appareils peuvent alors cesser de fonctionner.';

  @override
  String get shopActBuy => 'Acheter';

  @override
  String get shopActInvite => 'Inviter';

  @override
  String get shopAmount => 'Montant';

  @override
  String get shopBalance => 'Solde';

  @override
  String get shopBuyAsk => 'Comment souhaitez-vous continuer ?';

  @override
  String get shopChangePassword => 'Changer le mot de passe';

  @override
  String get shopCheckoutTitle => 'Paiement';

  @override
  String get shopChooseMethod => 'Choisissez d’abord un moyen de paiement.';

  @override
  String get shopCoupon => 'Code promo';

  @override
  String get shopCouponApply => 'Appliquer';

  @override
  String shopCouponOk(String amount) {
    return 'Code promo appliqué : -$amount';
  }

  @override
  String get shopCryptoAddress => 'Adresse';

  @override
  String shopCryptoStep(String amount, String asset, String network) {
    return 'Envoyez exactement $amount $asset sur le réseau $network à l’adresse ci-dessous. Un autre montant ou réseau n’est pas détecté.';
  }

  @override
  String get shopCurrentPassword => 'Mot de passe actuel';

  @override
  String shopDaysLeft(String days) {
    return '$days jours restants';
  }

  @override
  String get shopDeleteAccount => 'Demander la suppression du compte';

  @override
  String get shopDeleteBody =>
      'Votre compte et ses données seront supprimés après examen de la demande par l’équipe de la boutique. Les abonnements déjà ajoutés à cette application restent sur ce téléphone.';

  @override
  String get shopDeleteSent => 'La demande a été envoyée.';

  @override
  String get shopDevices => 'Appareils et sessions';

  @override
  String get shopDiscount => 'Remise';

  @override
  String get shopEmail => 'E-mail (facultatif)';

  @override
  String get shopEndSession => 'Déconnecter cet appareil';

  @override
  String get shopErrAnswer =>
      'La réponse de la boutique n’a pas pu être comprise.';

  @override
  String get shopErrBalance =>
      'Le solde de votre portefeuille est insuffisant.';

  @override
  String get shopErrCode => 'Le code est incorrect.';

  @override
  String get shopErrCodeExpired => 'Le code a expiré. Demandez-en un nouveau.';

  @override
  String get shopErrCoupon => 'Ce code promo n’est pas valide.';

  @override
  String get shopErrCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get shopErrLimited =>
      'Cette connexion est limitée. Connectez-vous avec votre e-mail et votre mot de passe.';

  @override
  String shopErrRate(int s) {
    return 'Trop de tentatives. Attendez $s secondes puis réessayez.';
  }

  @override
  String get shopErrSession =>
      'Votre session a pris fin. Veuillez vous reconnecter.';

  @override
  String get shopErrValidation => 'Vérifiez les champs et réessayez.';

  @override
  String get shopFromStaff => 'Support';

  @override
  String get shopFromYou => 'Vous';

  @override
  String get shopGatewayCheck => 'J’ai payé : vérifier';

  @override
  String get shopGatewayOpen => 'Ouvrir la page de paiement';

  @override
  String get shopGatewayStep =>
      'Ouvrez la page de paiement et payez. À votre retour, cette page se met à jour toute seule.';

  @override
  String get shopGuestNote =>
      'Nouveau client : votre compte et votre abonnement sont créés après le paiement. Indiquez comment vous joindre.';

  @override
  String get shopGuestPhone => 'Numéro de téléphone';

  @override
  String get shopGuestTelegram => 'Nom d’utilisateur Telegram';

  @override
  String get shopHaveSub => 'J’ai déjà un abonnement';

  @override
  String get shopHaveSubBody =>
      'Connectez-vous avec un abonnement déjà présent dans cette application.';

  @override
  String shopHello(String name) {
    return 'Bonjour, $name';
  }

  @override
  String shopLastSeen(String date) {
    return 'Dernière activité $date';
  }

  @override
  String shopLastUpdated(String date) {
    return 'Dernière mise à jour : $date. Le serveur est inaccessible.';
  }

  @override
  String get shopLimitedBanner =>
      'Connexion limitée (via votre abonnement). Connectez-vous avec votre numéro pour acheter ou modifier les réglages.';

  @override
  String get shopLockPrompt => 'Ouvrir votre compte';

  @override
  String get shopLockedBody =>
      'L’espace compte est verrouillé. Confirmez avec votre empreinte, votre visage ou le code du téléphone.';

  @override
  String get shopLogin => 'Se connecter';

  @override
  String get shopLoginBody => 'Avec votre e-mail et votre mot de passe.';

  @override
  String get shopLoginCode => 'Code';

  @override
  String get shopLoginEmail => 'E-mail';

  @override
  String get shopLoginEmailInvalid => 'Saisissez une adresse e-mail valide.';

  @override
  String get shopLoginForgot => 'Mot de passe oublié ?';

  @override
  String get shopLoginHidePassword => 'Masquer le mot de passe';

  @override
  String get shopLoginOr => 'Ou';

  @override
  String get shopLoginPassword => 'Mot de passe';

  @override
  String get shopLoginPasswordEmpty => 'Saisissez votre mot de passe.';

  @override
  String get shopLoginPhone => 'Numéro de téléphone';

  @override
  String shopLoginResend(int s) {
    return 'Renvoyer dans $s s';
  }

  @override
  String get shopLoginSendCode => 'Envoyer le code';

  @override
  String get shopLoginSubFail =>
      'La boutique n’a reconnu aucun abonnement de cette application.';

  @override
  String get shopLoginSubNone =>
      'Il n’y a pas encore d’abonnement dans cette application.';

  @override
  String get shopLoginShowPassword => 'Afficher le mot de passe';

  @override
  String get shopLoginTelegram => 'Se connecter avec Telegram';

  @override
  String get shopLoginTelegramWait => 'En attente de Telegram…';

  @override
  String get shopLoginTitle => 'Connexion';

  @override
  String get shopLoginVerify => 'Se connecter';

  @override
  String get shopLoginWithCode => 'Code SMS';

  @override
  String get shopLoginWithPassword => 'E-mail et mot de passe';

  @override
  String get shopLogout => 'Se déconnecter';

  @override
  String get shopLogoutBody =>
      'Vous allez être déconnecté. Les abonnements déjà ajoutés à l’application y restent.';

  @override
  String get shopMethodCard => 'Virement carte à carte';

  @override
  String get shopMethodCrypto => 'Crypto';

  @override
  String get shopMethodGateway => 'Paiement en ligne';

  @override
  String get shopMethodGatewayHint =>
      'Payez sur la page de la banque ou de la passerelle.';

  @override
  String get shopMethodWallet => 'Solde du portefeuille';

  @override
  String get shopMethodWalletHint => 'Payez tout de suite avec votre solde.';

  @override
  String get shopMore => 'Plus';

  @override
  String get shopName => 'Nom';

  @override
  String get shopNewCustomer => 'Je suis un nouveau client';

  @override
  String get shopNewCustomerBody =>
      'Payez d’abord ; votre compte est créé pour vous.';

  @override
  String get shopNewPassword => 'Nouveau mot de passe (8 caractères minimum)';

  @override
  String get shopNewTicket => 'Nouveau ticket';

  @override
  String get shopNoSessions => 'Aucun autre appareil connecté.';

  @override
  String get shopNoSubs =>
      'Pas encore d’abonnement. Achetez une offre pour commencer.';

  @override
  String get shopNoTickets => 'Aucun ticket pour l’instant.';

  @override
  String get shopNoTransactions => 'Aucune transaction pour l’instant.';

  @override
  String get shopOpenWeb => 'Ouvrir sur le site';

  @override
  String get shopPay => 'Payer';

  @override
  String get shopPlansTitle => 'Offres';

  @override
  String get shopProfile => 'Profil';

  @override
  String get shopPublicBody =>
      'Les offres et les prix viennent du site. Connectez-vous pour voir votre compte ou achetez en tant que nouveau client.';

  @override
  String get shopPublicTitle => 'Acheter un abonnement';

  @override
  String get shopRecommended => 'Recommandé';

  @override
  String get shopReferral => 'Inviter des amis';

  @override
  String get shopReferralCode => 'Votre code';

  @override
  String shopReferralEarned(String amount) {
    return 'Gagné : $amount';
  }

  @override
  String shopReferralInvited(String n) {
    return 'Amis invités : $n';
  }

  @override
  String get shopReferralLink => 'Votre lien';

  @override
  String get shopSaved => 'Enregistré';

  @override
  String get shopSessions => 'Appareils connectés';

  @override
  String get shopSubActive => 'Actif';

  @override
  String get shopSubExpired => 'Expiré';

  @override
  String get shopSubsTitle => 'Vos abonnements';

  @override
  String get shopSuccessAdded => 'Il a été ajouté à l’écran Serveurs.';

  @override
  String shopSuccessExpiry(String date) {
    return 'Valable jusqu’au $date';
  }

  @override
  String get shopTicketAnswered => 'Répondu';

  @override
  String get shopTicketClosed => 'Fermé';

  @override
  String get shopTicketMessage => 'Votre message';

  @override
  String get shopTicketOpen => 'Ouvert';

  @override
  String get shopTicketReply => 'Écrire une réponse';

  @override
  String get shopTicketSend => 'Envoyer';

  @override
  String get shopTicketSubject => 'Objet';

  @override
  String get shopTickets => 'Tickets d’assistance';

  @override
  String get shopTopUp => 'Recharger le portefeuille';

  @override
  String get shopTopUpAmount => 'Montant à ajouter';

  @override
  String get shopTopUpDone => 'Portefeuille rechargé !';

  @override
  String get shopTotal => 'Total';

  @override
  String get shopTransactions => 'Transactions';

  @override
  String get shopTxPurchase => 'Achat';

  @override
  String get shopTxRefund => 'Remboursement';

  @override
  String get shopTxReward => 'Récompense';

  @override
  String get shopTxTopup => 'Recharge';

  @override
  String get shopUnlock => 'Déverrouiller';

  @override
  String get shopUpgrade => 'Améliorer';

  @override
  String shopUsage(String used, String total) {
    return '$used utilisés sur $total';
  }

  @override
  String get shopWallet => 'Portefeuille';

  @override
  String get shopWebBlocked =>
      'Cette adresse n’est pas autorisée ici, elle n’a donc pas été ouverte.';

  @override
  String get shopSecureScreens =>
      'Bloquer les captures d’écran dans la boutique';

  @override
  String get shopSecureScreensBody =>
      'Pas de captures d’écran sur les écrans de connexion et de paiement de la boutique.';

  @override
  String get shopLockAccount => 'Verrouiller le compte boutique';

  @override
  String get shopLockAccountBody =>
      'Demande votre empreinte, votre visage ou le code du téléphone avant d’afficher votre compte boutique.';
}
