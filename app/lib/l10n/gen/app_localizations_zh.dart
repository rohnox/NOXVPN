// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get navHome => '首页';

  @override
  String get navServers => '服务器';

  @override
  String get navStats => '统计';

  @override
  String get navRouting => '分流';

  @override
  String get navSettings => '设置';

  @override
  String get homeBuy => '购买订阅';

  @override
  String get homeAddConfig => '添加配置';

  @override
  String get homeConnectLabel => '连接';

  @override
  String get homeConnecting => '正在连接…';

  @override
  String get homeVerifying => '正在检查连接…';

  @override
  String get homeDisconnecting => '正在断开…';

  @override
  String get homeFailed => '连接失败';

  @override
  String get homeDetails => '连接详情';

  @override
  String get homeDisconnectLabel => '断开';

  @override
  String get errNoProfile => '请先添加配置。';

  @override
  String get errPermission => '未授予 VPN 权限。';

  @override
  String get errStart => '无法启动连接。';

  @override
  String get errNoResponse => '服务器没有响应。请检查配置或换一个服务器。';

  @override
  String get addTitle => '添加配置';

  @override
  String get addFromClipboard => '从剪贴板导入';

  @override
  String get addSave => '保存';

  @override
  String get addSaved => '配置已保存';

  @override
  String get addErrUuid => '链接中的用户 ID（UUID）无效。';

  @override
  String get addErrHost => '链接中的服务器地址无效。';

  @override
  String get addErrPort => '链接中的端口无效。';

  @override
  String addErrTransport(String transport) {
    return '当前内核不支持传输方式“$transport”。';
  }

  @override
  String addErrSecurity(String security) {
    return '不支持安全类型“$security”。';
  }

  @override
  String get addErrReality => '此 REALITY 链接缺少公钥（pbk）。';

  @override
  String addErrEncryption(String kind) {
    return '不支持此 VLESS 加密类型（$kind）。';
  }

  @override
  String get addServer => '服务器';

  @override
  String get addTabLink => '链接';

  @override
  String get addTabQr => 'QR';

  @override
  String get addTabFile => '文件';

  @override
  String get addLinkHint => '订阅链接或配置链接（每行一个）';

  @override
  String get addScanCamera => '用相机扫描';

  @override
  String get addQrFromImage => '从图片识别 QR';

  @override
  String get addPickFile => '选择文件';

  @override
  String addFound(int count) {
    return '找到 $count 个配置';
  }

  @override
  String get addIsSubscription => '订阅链接';

  @override
  String get addAdding => '正在添加…';

  @override
  String get addNothing => '没有找到可用的内容。';

  @override
  String get addErrUnknownScheme => '无法识别此链接类型。';

  @override
  String addErrLater(String scheme) {
    return '$scheme 将在后续版本中支持。';
  }

  @override
  String addErrMethod(String method) {
    return '不支持 Shadowsocks 加密方式“$method”。';
  }

  @override
  String addErrPlugin(String plugin) {
    return '不支持 Shadowsocks 插件“$plugin”。';
  }

  @override
  String get addErrBadLink => '链接已损坏。';

  @override
  String get addNoCamera => '无法打开相机。';

  @override
  String get fetchBadUrl => '这不是有效的订阅链接。';

  @override
  String fetchHttp(String code) {
    return '面板返回错误 $code。';
  }

  @override
  String get fetchNetwork => '无法连接到面板。';

  @override
  String get fetchTimeout => '面板响应超时。';

  @override
  String get fetchEmpty => '订阅为空。';

  @override
  String get importTitle => '要添加吗？';

  @override
  String get importFromOtherApp => '从其他应用打开。';

  @override
  String get importWarn => '只添加来自可信来源的链接：配置决定你的流量去向。';

  @override
  String get importAdd => '添加';

  @override
  String get importCancel => '取消';

  @override
  String get serversAuto => '自动（最快）';

  @override
  String get serversAutoHint => '自动选择最快的可用服务器，只有在其他服务器明显更快时才切换。';

  @override
  String get serversManualGroup => '我的配置';

  @override
  String get serversTestAll => '全部测试';

  @override
  String get serversTesting => '正在测试…';

  @override
  String get serversEmpty => '还没有服务器。请添加订阅或配置。';

  @override
  String get serversNoAnswer => '无响应';

  @override
  String get serversNotTested => '未测试';

  @override
  String serversMs(String ms) {
    return '$ms ms';
  }

  @override
  String get serversTcpLabel => 'TCP 延迟';

  @override
  String get serversDelayLabel => '真实延迟';

  @override
  String get serversNeedDisconnect => '请先断开连接再测试此分组。';

  @override
  String serversSkipped(int count) {
    return '$count 个配置需要更新版本的应用。';
  }

  @override
  String get serverDetailsTitle => '服务器详情';

  @override
  String get serverUse => '使用此服务器';

  @override
  String get serverInUse => '使用中';

  @override
  String get serverFavorite => '收藏';

  @override
  String get serverDelete => '删除';

  @override
  String get serverTestNow => '测试此服务器';

  @override
  String get speedTest => '测速';

  @override
  String get speedRunning => '正在测量…';

  @override
  String get speedNeedConnect => '请先连接再测速。';

  @override
  String get speedDownload => '下载';

  @override
  String get speedUpload => '上传';

  @override
  String speedMbps(String value) {
    return '$value Mbit/s';
  }

  @override
  String get speedFailed => '测量失败。';

  @override
  String get subsTitle => '订阅';

  @override
  String subsUsedOf(String used, String total) {
    return '$used / $total';
  }

  @override
  String get subsUnlimited => '无限制';

  @override
  String subsDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '剩余 $days 天',
      zero: '剩余不到 1 天',
    );
    return '$_temp0';
  }

  @override
  String get subsExpired => '已过期';

  @override
  String get subsNoExpiry => '无到期日';

  @override
  String subsExpires(String date) {
    return '到期：$date';
  }

  @override
  String subsUpdated(String when) {
    return '更新于：$when';
  }

  @override
  String get subsUpdateNow => '立即更新';

  @override
  String get subsUpdateFailed => '上次更新失败，已保留之前的服务器列表。';

  @override
  String get subsHistory => '更新记录';

  @override
  String subsHistoryOk(int count) {
    return '$count 个服务器';
  }

  @override
  String get subsDelete => '删除订阅';

  @override
  String get subsSupport => '客服';

  @override
  String subsServers(int count) {
    return '$count 个服务器';
  }

  @override
  String get subsRunningOut => '即将用完：剩余不足 3 天或流量不足 10%。';

  @override
  String get subsAdd => '添加订阅或配置';

  @override
  String get subsAnnounce => '公告';

  @override
  String get subsAutoUpdate => '自动更新';

  @override
  String subsIntervalPanel(int hours) {
    return '按面板设置（每 $hours 小时）';
  }

  @override
  String subsInterval(int hours) {
    return '每 $hours 小时';
  }

  @override
  String subsNextUpdate(String when) {
    return '下次更新：$when';
  }

  @override
  String get subsAutoOff => '已关闭。仅通过更新按钮更新。';

  @override
  String get serversAllGroup => '全部';

  @override
  String get serversUpdate => '更新';

  @override
  String get serversUpdating => '正在更新…';

  @override
  String serversUpdated(int count) {
    return '已更新 · $count 个服务器';
  }

  @override
  String serversAutoNow(String name) {
    return '当前：$name';
  }

  @override
  String serversAutoBest(String name) {
    return '上次测试最快：$name';
  }

  @override
  String homeAutoServer(String name) {
    return '自动 · $name';
  }

  @override
  String get detailsState => '状态';

  @override
  String get detailsServer => '服务器';

  @override
  String get detailsProtocol => '协议';

  @override
  String get detailsDuration => '已连接时长';

  @override
  String get detailsDownload => '已下载';

  @override
  String get detailsUpload => '已上传';

  @override
  String get detailsIpBefore => '连接前的公网 IP';

  @override
  String get detailsIpAfter => '当前公网 IP';

  @override
  String get detailsCountry => '国家/地区';

  @override
  String get detailsUnknown => '未知';

  @override
  String detailsSource(String source) {
    return '来源：$source';
  }

  @override
  String get detailsTrafficSource => '流量统计来自 sing-box 内核。';

  @override
  String get welcomeTitle => '你想怎样开始？';

  @override
  String get welcomeBuyTitle => '购买订阅';

  @override
  String get welcomeBuyBody => '选择套餐并付款；订阅会自动添加到应用中，之后也可以直接在这里续费。';

  @override
  String get welcomeBuyTagUsdt => 'USDT：即时开通';

  @override
  String get welcomeBuyTagCard => '银行卡：审核后开通';

  @override
  String get welcomeOwnTitle => '我有自己的配置';

  @override
  String get welcomeOwnBody =>
      '任何来源均可：订阅链接、VLESS / VMess / Trojan / Hysteria 配置、WireGuard 或 OpenVPN 文件。';

  @override
  String get welcomeOpenVpn => '有 OpenVPN 或 WireGuard 文件？导入';

  @override
  String get welcomeFooter => '无需注册。即使不购买，本应用也是一个完整的客户端。';

  @override
  String get welcomeSkip => '跳过';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsTheme => '主题';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsConnection => '连接';

  @override
  String get settingsDns => 'DNS';

  @override
  String get settingsSecurity => '安全与隐私';

  @override
  String get settingsKillSwitch => '断网保护';

  @override
  String get settingsBackup => '备份与恢复';

  @override
  String get settingsAdvanced => '高级';

  @override
  String get appearanceDigits => '数字';

  @override
  String get appearanceDigitsLocal => '本地数字';

  @override
  String get appearanceDigitsLatin => '拉丁数字（123）';

  @override
  String get appearanceCalendar => '日历';

  @override
  String get appearanceCalendarJalali => '伊朗太阳历（Jalali）';

  @override
  String get appearanceCalendarGregorian => '公历';

  @override
  String appearancePreview(String date) {
    return '今天：$date';
  }

  @override
  String get themeTitle => '主题';

  @override
  String get themeSoftPurple => '柔紫';

  @override
  String get themeIceBlue => '冰蓝';

  @override
  String get themeAurora => '极光';

  @override
  String get themeMinimalBlue => '极简蓝';

  @override
  String get themeMinimalYellow => '极简黄';

  @override
  String get themeMinimalPink => '极简粉';

  @override
  String get themeOled => '纯黑';

  @override
  String get themeOledHint => '全黑背景 · OLED 屏幕更省电';

  @override
  String get themeSelected => '已选择';

  @override
  String get languageTitle => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageNeedsTranslation => '翻译待完成';

  @override
  String get languageSearch => '搜索语言';

  @override
  String get aboutTitle => '关于';

  @override
  String aboutVersion(String version, String build) {
    return '版本 $version（$build）';
  }

  @override
  String get aboutSupportEmail => '客服邮箱';

  @override
  String get aboutSupportTelegram => 'Telegram 客服';

  @override
  String get aboutWebsite => '官网';

  @override
  String get aboutPrivacyTitle => '隐私';

  @override
  String get aboutPrivacyBody =>
      '您的设置、配置和订阅都保存在这台手机上，也不会记录您的流量。只有在使用商店时，应用才会与商店服务器通信。它会发送您为登录或购买而输入的内容（手机号或用户名、新订单的联系方式）、您的订单和您选择的收据照片、一个随机的安装标识和一个经过哈希的设备标识；如果使用“我已有订阅”，还会发送该订阅的令牌。它绝不会读取您的通讯录，也不会发送您的流量。商店页面会把您的登录信息保存在手机的安全存储中，直到您退出登录。';

  @override
  String get aboutReportProblem => '报告问题';

  @override
  String get aboutReportCopied => '报告已复制，请发送给客服。其中不包含任何链接或个人数据。';

  @override
  String get aboutLicense => '许可证：GPL-3.0';

  @override
  String get aboutLicenses => '开源许可证';

  @override
  String get storeTitle => '购买订阅';

  @override
  String storeRenewTitle(String name) {
    return '续费 $name';
  }

  @override
  String get storeRenewHint => '选择一个套餐，其流量和天数将添加到同一个订阅中。';

  @override
  String get storeNotSetUp => '商店尚未设置。';

  @override
  String get storeClosed => '商店目前已关闭，请稍后再来看看。';

  @override
  String get storeNoPlans => '目前没有在售的套餐。';

  @override
  String get storeRetry => '重试';

  @override
  String get storeBuy => '购买';

  @override
  String get storeRenew => '续费';

  @override
  String storeGb(String gb) {
    return '$gb GB';
  }

  @override
  String get storeUnlimitedData => '不限流量';

  @override
  String storeDays(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n 天',
    );
    return '$_temp0';
  }

  @override
  String get storeNoTimeLimit => '不限时间';

  @override
  String storeUsers(String n) {
    return '$n 台设备';
  }

  @override
  String storeToman(String amount) {
    return '$amount 托曼';
  }

  @override
  String storeUsdt(String amount) {
    return '$amount USDT';
  }

  @override
  String get storePayWith => '你想怎样付款？';

  @override
  String get storeMethodCard => '银行卡转账';

  @override
  String get storeMethodCardHint => '发送付款凭证照片，快速审核后开通。';

  @override
  String get storeMethodUsdt => '泰达币（USDT · TRC20）';

  @override
  String get storeMethodUsdtHint => '收到付款后自动开通。';

  @override
  String get storeMyOrders => '我的订单';

  @override
  String get storeNoOrders => '还没有订单。';

  @override
  String storeOrderTitle(String id) {
    return '订单 $id';
  }

  @override
  String get storeOrderLabel => '追踪码';

  @override
  String get storeCardStep => '请向下方银行卡转入准确的金额，然后发送付款凭证照片。';

  @override
  String get storeAmount => '金额';

  @override
  String get storeCardNumber => '卡号';

  @override
  String storeCardHolder(String name) {
    return '持卡人：$name';
  }

  @override
  String storeCardBank(String bank) {
    return '银行：$bank';
  }

  @override
  String get storeCopy => '复制';

  @override
  String get storeCopied => '已复制';

  @override
  String get storeSendReceipt => '选择付款凭证照片';

  @override
  String get storeSending => '正在发送…';

  @override
  String get storeCancel => '取消订单';

  @override
  String get storeUsdtStep =>
      '请通过 TRON（TRC20）网络向下方地址发送准确金额的 USDT。金额或网络不对将无法识别。';

  @override
  String get storeWallet => '钱包地址（TRC20）';

  @override
  String storeTimeLeft(String time) {
    return '剩余时间：$time';
  }

  @override
  String get storeWaitingPayment => '正在等待你的付款…';

  @override
  String get storeReview => '已收到付款凭证，正在审核；此页面会自动更新。';

  @override
  String get storePaid => '付款已确认，正在创建你的订阅…';

  @override
  String get storeFailed => '付款已确认，但订阅创建失败。客服已收到通知并会处理；此页面会自动更新。';

  @override
  String get storeDone => '你的订阅已激活！';

  @override
  String get storeDoneBody => '订阅已添加到应用并被选中。请妥善保存下方链接：它就是你的订阅。';

  @override
  String get storeRenewDone => '续费成功！';

  @override
  String get storeRenewDoneBody => '流量和天数已添加到你的订阅中，订阅链接保持不变。';

  @override
  String get storeNotAddedYet => '暂时无法添加到应用中，稍后会自动重试。';

  @override
  String get storeYourLink => '你的订阅链接';

  @override
  String get storeGoHome => '返回首页';

  @override
  String storeRejected(String reason) {
    return '付款未被接受：$reason';
  }

  @override
  String get storeReasonReceipt => '付款凭证无效。';

  @override
  String get storeReasonAmount => '金额不正确。';

  @override
  String get storeReasonOther => '请联系客服。';

  @override
  String get storeExpired => '此订单已超时。';

  @override
  String get storeCanceled => '此订单已取消。';

  @override
  String get storeNewOrder => '新订单';

  @override
  String get storeSupport => '客服';

  @override
  String get storeStPending => '等待付款';

  @override
  String get storeStReview => '审核中';

  @override
  String get storeStPaid => '已付款';

  @override
  String get storeStDone => '已完成';

  @override
  String get storeStFailed => '处理中';

  @override
  String get storeStRejected => '未通过';

  @override
  String get storeStCanceled => '已取消';

  @override
  String get storeStExpired => '已过期';

  @override
  String get storeErrNetwork => '无法连接到商店。请检查网络后重试。';

  @override
  String get storeErrSignature => '无法验证商店的响应，已忽略。';

  @override
  String get storeErrTooMany => '未完成的订单太多。请先完成或取消一个订单。';

  @override
  String get storeErrUnavailable => '此套餐或付款方式已不可用。';

  @override
  String get storeErrReceipt => '请选择小于 5 MB 的 JPG 或 PNG 照片。';

  @override
  String get storeErrOrderClosed => '此订单已关闭。';

  @override
  String get storeErrBlocked => '此设备无法购买，请联系客服。';

  @override
  String storeErrGeneric(String code) {
    return '出了点问题（$code）。';
  }

  @override
  String get errBlocked => '服务器已停止响应。断网保护正在阻断网络以防止泄露；点按即可断开。';

  @override
  String get commonCancel => '取消';

  @override
  String get netReconnectNeeded => '设置已更改，重新连接后生效。';

  @override
  String get netReconnect => '重新连接';

  @override
  String get routingMode => '模式';

  @override
  String get routingGlobal => '全局';

  @override
  String get routingGlobalBody => '所有流量都走 VPN（本地网络除外）。';

  @override
  String get routingSmart => '智能（伊朗直连）';

  @override
  String get routingSmartBody => '伊朗网站和 IP 直连，其他流量走 VPN。';

  @override
  String get routingDirect => '直连';

  @override
  String get routingDirectBody => '所有流量直连；只有你的“VPN”规则走 VPN。';

  @override
  String get routingProfile => '方案';

  @override
  String get routingDefaultProfile => '默认';

  @override
  String get routingNewProfile => '新建方案';

  @override
  String get routingProfileName => '方案名称';

  @override
  String get routingRename => '重命名';

  @override
  String get routingDeleteProfile => '删除方案';

  @override
  String get routingBlockAds => '屏蔽广告';

  @override
  String get routingBlockAdsBody => '屏蔽已知的广告和跟踪域名。';

  @override
  String get routingRules => '规则（越靠上越优先）';

  @override
  String get routingNoRules => '还没有规则。规则优先于模式生效；第一条匹配的规则决定去向。';

  @override
  String get routingWhy => '为什么？（检查一个地址）';

  @override
  String get ruleAdd => '添加规则';

  @override
  String get ruleEdit => '编辑规则';

  @override
  String get ruleType => '类型';

  @override
  String get ruleActionLabel => '发送方式';

  @override
  String get ruleSave => '保存';

  @override
  String get ruleDelete => '删除规则';

  @override
  String get ruleValueInvalid => '该值不符合所选类型。';

  @override
  String get ruleProxy => 'VPN';

  @override
  String get ruleDirect => '直连';

  @override
  String get ruleBlock => '屏蔽';

  @override
  String get ruleTypeDomain => '完整域名';

  @override
  String get ruleTypeSuffix => '域名及子域名';

  @override
  String get ruleTypeKeyword => '域名关键词';

  @override
  String get ruleTypeCidr => 'IP / 网段';

  @override
  String get ruleTypeIran => '伊朗网站和 IP（列表）';

  @override
  String get ruleTypeAds => '广告（列表）';

  @override
  String get whyHint => '例如 digikala.com 或 8.8.8.8';

  @override
  String get whyCheck => '检查';

  @override
  String get whyLan => '本地网络：始终直连。';

  @override
  String get whyIpv6Off => 'IPv6 已关闭，因此被屏蔽（它绝不会绕过 VPN）。';

  @override
  String whyRule(int n, String rule) {
    return '规则 $n：$rule';
  }

  @override
  String whyAds(String entry) {
    return '在广告列表中（$entry）。';
  }

  @override
  String whyIranSite(String entry) {
    return '伊朗网站（$entry）：智能模式会直连。';
  }

  @override
  String whyIranIp(String entry) {
    return '伊朗 IP（$entry）：智能模式会直连。';
  }

  @override
  String get whyGlobal => '没有匹配的规则：全局模式下所有流量都走 VPN。';

  @override
  String get whySmartRest => '不是伊朗地址，也没有匹配的规则：走 VPN。';

  @override
  String get whyDirectMode => '没有匹配的规则：直连模式下直接连接。';

  @override
  String get appsTitle => '应用（分应用代理）';

  @override
  String get appsModeOff => '所有应用都使用 VPN';

  @override
  String appsIncludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '仅 $count 个应用使用 VPN',
    );
    return '$_temp0';
  }

  @override
  String appsExcludeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个应用绕过 VPN',
    );
    return '$_temp0';
  }

  @override
  String get appsOff => '关闭';

  @override
  String get appsInclude => '仅限这些';

  @override
  String get appsExclude => '除这些以外';

  @override
  String get appsOffBody => '每个应用都使用 VPN（以及你的分流规则）。';

  @override
  String get appsIncludeBody => '只有勾选的应用使用 VPN，其他应用全部直连。';

  @override
  String get appsExcludeBody => '勾选的应用永不使用 VPN（例如银行应用），其他应用都使用。';

  @override
  String get appsIranPreset => '添加伊朗应用';

  @override
  String appsIranAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 $count 个应用',
      zero: '找到 0 个伊朗应用',
    );
    return '$_temp0';
  }

  @override
  String get appsIranNote =>
      '一份现成、可编辑的列表（已知伊朗应用及以“ir.”开头的包名）。请检查一遍，取消勾选你想走 VPN 的应用。有些银行应用即使自身流量直连，也会检测到任何 VPN。';

  @override
  String get appsSearch => '搜索应用';

  @override
  String get appsShowSystem => '显示系统应用';

  @override
  String get appsLoadFailed => '无法读取应用列表。';

  @override
  String get dnsRemote => 'DNS 服务器';

  @override
  String get dnsRemoteBody => '解析所有走 VPN 的域名，查询本身也通过 VPN 发送。';

  @override
  String get dnsCustom => '自定义';

  @override
  String get dnsCustomAddress => '自定义地址';

  @override
  String get dnsInvalid => '请使用 https://…、tls://… 或 IP 地址。';

  @override
  String get dnsDirect => '直连网站的 DNS';

  @override
  String get dnsDirectBody => '用于智能模式下的伊朗网站以及你的“直连”规则。留空 = 使用手机自带 DNS。';

  @override
  String get dnsDirectAddress => '地址（可选）';

  @override
  String get dnsDirectHint => '留空 = 手机 DNS';

  @override
  String get dnsFakeIp => 'FakeIP';

  @override
  String get dnsFakeIpBody => '立即返回一个占位地址，由服务器端解析。速度更快，但部分应用不兼容。';

  @override
  String get dnsCacheNote => '每次连接都会清空 DNS 缓存；重新连接即可清除。';

  @override
  String get connTitle => '连接与断网保护';

  @override
  String get killSwitchOn => '断网保护已开启';

  @override
  String get killSwitchOff => '断网保护已关闭';

  @override
  String get killSwitchBody => '如果服务器停止响应，隧道会保持开启并阻断流量，而不是让手机直接使用开放的互联网。';

  @override
  String get alwaysOnTitle => '始终开启的 VPN（Android）';

  @override
  String get alwaysOnBody =>
      '要获得完整保护，请打开 Android 的 VPN 设置，点按本应用旁边的齿轮图标，开启“始终开启的 VPN”和“屏蔽未使用 VPN 的连接”。这样 Android 会在重启后自动恢复上次的连接，并在 VPN 断开时阻断所有流量。这些选项只能由 Android 开启。';

  @override
  String get alwaysOnFailed => '这部手机无法打开 VPN 设置。请在 设置 > 网络 > VPN 中找到。';

  @override
  String get connIpv6 => 'IPv6';

  @override
  String get connIpv6Allow => '允许';

  @override
  String get connIpv6Prefer => '优先';

  @override
  String get connIpv6Off => '关闭';

  @override
  String get connIpv6Body => '“关闭”会在隧道内屏蔽 IPv6；它绝不会绕过 VPN。';

  @override
  String get connStack => 'TUN 协议栈';

  @override
  String get connStackBody => 'mixed 适合大多数手机；只有在某些应用异常时才尝试其他选项。';

  @override
  String connMtu(String value) {
    return 'MTU：$value';
  }

  @override
  String get connSniff => '识别网站名称';

  @override
  String get connSniffBody => '从连接中读取网站名称，让基于域名的规则始终生效。';

  @override
  String get connLan => '本地网络直连';

  @override
  String get connLanBody => '路由器页面、打印机和其他本地设备永不走 VPN。';

  @override
  String get connReset => '恢复默认设置';

  @override
  String get leakTitle => '泄露检测';

  @override
  String get leakIntroOn =>
      '检查网站此刻看到的信息：你的公网 IP、哪些 DNS 服务器在为你解析，以及 IPv6 是否绕过了 VPN。';

  @override
  String get leakIntroOff => '你当前未连接：检测结果将显示你未使用 VPN 时的普通网络。';

  @override
  String get leakRun => '开始检测';

  @override
  String get leakRunning => '正在检测…';

  @override
  String get leakIp => '公网 IP';

  @override
  String get leakDns => 'DNS 泄露';

  @override
  String get leakIpv6 => 'IPv6 泄露';

  @override
  String get leakOk => '无泄露';

  @override
  String get leakFound => '有泄露';

  @override
  String get leakNoIpv6 => '无 IPv6';

  @override
  String get leakUnknown => '未知（检测服务没有响应）';

  @override
  String get leakSources =>
      '来源：1.1.1.1/cdn-cgi/trace（IP）、bash.ws（DNS）、通过 IPv6 访问 Cloudflare。连接期间若出现位于伊朗的 DNS 服务器或 IPv6，即视为泄露。';

  @override
  String homeFallback(String from, String to) {
    return '$from 没有响应，已改用 $to。';
  }

  @override
  String get antiTitle => '抗审查';

  @override
  String get antiAuto => '自动（推荐）';

  @override
  String get antiAutoBody => '开启切换到其他服务器；其余均按配置设置。';

  @override
  String get antiShowOptions => '显示所有选项';

  @override
  String get antiFragment => 'TLS 分片';

  @override
  String get antiFragmentBody => '将第一条 TLS 消息拆成小块，可绕过部分 SNI 过滤，速度可能稍慢。';

  @override
  String get antiFingerprint => 'TLS 指纹（uTLS）';

  @override
  String get antiFingerprintLink => '按配置';

  @override
  String get antiMux => '多路复用（Mux）';

  @override
  String get antiMuxBody =>
      '将多个连接合并为一个。仅适用于 sing-box 服务器：3x-ui（Xray）服务器不支持，开启后将无法连接。';

  @override
  String get cleanIpTitle => '寻找干净 IP';

  @override
  String get cleanIpBody =>
      '适用于套了 Cloudflare 的配置：使用此配置的域名测试最多 200 个随机 Cloudflare 地址（TLS + 一个小请求），并列出最快的。只在你手动启动且 VPN 关闭时运行；结果只保存在这部手机上。';

  @override
  String get cleanIpDisconnectFirst => '请先断开连接：通过 VPN 扫描会测错路径。';

  @override
  String get cleanIpStart => '开始扫描';

  @override
  String get cleanIpStop => '停止';

  @override
  String cleanIpProgress(String done, String total, String found) {
    return '已测试 $done / $total · $found 个可用';
  }

  @override
  String get cleanIpNone => '没有找到可用的地址。请稍后再试或换个网络。';

  @override
  String cleanIpMs(String ms) {
    return '$ms ms';
  }

  @override
  String get cleanIpUse => '使用';

  @override
  String cleanIpAdded(String ip) {
    return '已用 $ip 添加为新服务器。';
  }

  @override
  String get statsRefresh => '刷新';

  @override
  String get statsNow => '本次连接';

  @override
  String get statsFailed => '无法读取统计数据。';

  @override
  String get statsToday => '今天';

  @override
  String get stats7 => '7 天';

  @override
  String get stats30 => '30 天';

  @override
  String get statsDaily => '最近 14 天';

  @override
  String get statsDailyNote => '由内核统计（隧道内的所有流量）。应用关闭期间的流量会在下次打开时补记。';

  @override
  String get statsServers => '按服务器（30 天）';

  @override
  String get statsEmpty => '还没有统计数据。连接后使用网络即可。';

  @override
  String get statsAutoServer => '自动';

  @override
  String get statsDeletedServer => '已删除的服务器';

  @override
  String get statsSessions => '连接记录';

  @override
  String statsDuration(String minutes) {
    return '$minutes 分钟';
  }

  @override
  String get statsRunning => '当前已连接';

  @override
  String get statsReset => '重置统计';

  @override
  String get statsResetConfirm => '删除所有流量统计？此操作无法撤销。';

  @override
  String statsDown(String size) {
    return '下载 $size';
  }

  @override
  String statsUp(String size) {
    return '上传 $size';
  }

  @override
  String get backupBody =>
      '将你的服务器、订阅链接和设置保存到一个文件中，并用你设置的密码加密。没有密码，任何人（包括你自己）都无法打开。恢复时会添加到现有内容中。';

  @override
  String get backupCreate => '创建加密备份';

  @override
  String get backupPassword => '密码';

  @override
  String get backupPassword2 => '再次输入密码';

  @override
  String get backupPassNote => '至少 8 个字符。请记下来：密码无法找回。';

  @override
  String get backupPassShort => '密码至少需要 8 个字符。';

  @override
  String get backupPassMismatch => '两次输入的密码不一致。';

  @override
  String get backupSaved => '备份已保存。';

  @override
  String get backupCancelled => '未保存。';

  @override
  String get backupRestore => '恢复';

  @override
  String get backupChooseFile => '选择备份文件';

  @override
  String backupRestored(int servers, int subs, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '；$failed 个订阅暂时无法下载。',
      zero: '。',
    );
    return '已恢复：$servers 个服务器，$subs 个订阅$_temp0';
  }

  @override
  String get backupWrongPass => '密码错误。';

  @override
  String get backupTooNew => '此备份来自更新版本的应用，请先更新应用。';

  @override
  String get backupNotBackup => '这不是本应用的备份文件。';

  @override
  String get backupFailed => '备份时出了点问题。';

  @override
  String get secLock => '应用锁';

  @override
  String get secLockBody => '打开应用时以及离开 30 秒后，需要验证指纹、面容或手机锁屏密码。';

  @override
  String get secLockTitle => '解锁 VPN 应用';

  @override
  String get secLockFailed => '无法开启：手机需要设置屏幕锁，并且验证必须通过。';

  @override
  String get secScreen => '禁止截屏';

  @override
  String get secScreenBody => '禁止对应用截屏或录屏，最近任务中的预览也会显示为空白（保护链接和卡号）。';

  @override
  String get secBoot => '开机时自动连接';

  @override
  String get secBootBody => '使用上次的连接，需要先正常连接一次。Android 的“始终开启的 VPN”是更可靠的选择。';

  @override
  String get secLocked => '应用已锁定';

  @override
  String get secUnlock => '解锁';

  @override
  String get settingsRoutingBody => '智能模式、规则、广告拦截';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get subsEdit => '编辑';

  @override
  String get subsEditTitle => '编辑订阅';

  @override
  String get subsName => '名称';

  @override
  String subsNameHint(String name) {
    return '留空则使用面板名称：$name';
  }

  @override
  String get subsLink => '订阅链接';

  @override
  String get subsLinkBody => '会先下载新链接。如果无法使用，则不做任何更改。';

  @override
  String get subsSaved => '已保存';

  @override
  String subsDeleteConfirm(String name) {
    return '删除订阅“$name”及其所有服务器？';
  }

  @override
  String get subsDuplicate => '此链接已添加。';

  @override
  String get serversManage => '管理';

  @override
  String get serverRename => '重命名';

  @override
  String serverDeleteConfirm(String name) {
    return '删除“$name”？';
  }

  @override
  String get profilesTitle => 'OpenVPN 和 WireGuard';

  @override
  String get profilesIntro =>
      '导入 .ovpn（OpenVPN）或 .conf（WireGuard）文件。选中的配置用主页上的按钮连接。';

  @override
  String get profilesImport => '导入文件';

  @override
  String get profilesPaste => '粘贴文本或链接';

  @override
  String get profilesEmpty => '还没有配置。请导入从服务商或管理员处获得的文件。';

  @override
  String profilesAdded(String name) {
    return '已添加并选中“$name”。';
  }

  @override
  String get profilesLogin => '用户名和密码';

  @override
  String get profilesLoginBody => '此 OpenVPN 配置需要用户名和密码（服务商提供的）。';

  @override
  String get profilesUsername => '用户名';

  @override
  String get profilesPassword => '密码';

  @override
  String get profilesErrNotVpn =>
      '这不是 OpenVPN 或 WireGuard 文件。需要 .ovpn 或 .conf 文件。';

  @override
  String profilesErrFileRef(String file) {
    return '此文件引用了单独的文件“$file”。请获取证书内嵌（inline）的文件。';
  }

  @override
  String get profilesErrTap => '不支持 TAP 模式，仅支持 TUN。';

  @override
  String get profilesErrNoRemote => '文件中没有服务器地址（remote）。';

  @override
  String get profilesErrNoCa => '文件中没有服务器证书（<ca>）。';

  @override
  String get profilesErrPkcs12 => '不支持 PKCS#12 文件；请使用文本（PEM）证书的文件。';

  @override
  String profilesErrWgMissing(String field) {
    return 'WireGuard 文件中缺少“$field”。';
  }

  @override
  String profilesErrWgKey(String field) {
    return 'WireGuard 文件中的密钥“$field”无效。';
  }

  @override
  String get profilesErrAmnezia => '这是 AmneziaWG 文件，暂不支持。';

  @override
  String get profilesErrBig => '文件太大，不是 VPN 配置。';

  @override
  String get profilesHint => 'MikroTik、面板和 WireGuard 应用导出的文件可直接使用。证书必须在文件内。';

  @override
  String get logsTitle => '连接日志';

  @override
  String get logsRowBody => '连接时发生了什么；可复制给客服';

  @override
  String get advDetailedLog => '详细日志';

  @override
  String get advDetailedLogBody => '把每个连接（网站地址）写入内核日志。仅在排查问题时开启；下次连接起生效。';

  @override
  String get advBattery => '电池';

  @override
  String get advBackground => '后台运行';

  @override
  String get advBackgroundOk => '已允许：Android 不会让 VPN 休眠。';

  @override
  String get advBackgroundLimited => '受限：Android 可能为省电而停止 VPN。';

  @override
  String get advBackgroundAllow => '允许';

  @override
  String get advSamsungHint =>
      '三星：还请检查 设置 > 电池 > 后台使用限制，不要把本应用放进“休眠应用”和“深度休眠应用”。';

  @override
  String get advMotion => '主页动画';

  @override
  String get advMotionFull => '完整';

  @override
  String get advMotionSaver => '省电';

  @override
  String get advMotionOff => '关闭';

  @override
  String get advMotionFullBody => '全部动效，连接后也继续。';

  @override
  String get advMotionSaverBody => '仅在连接过程中动，连接后画面静止（更省电）。';

  @override
  String get advMotionOffBody => '完全不动。';

  @override
  String get advOpenWifi => '连接无密码 Wi-Fi 时自动连接';

  @override
  String get advOpenWifiBody =>
      '公共 Wi-Fi（咖啡馆、机场）很容易被窃听。手机连上这类网络时，即使应用已关闭，也会自动启动上一次的连接。需 Android 12 或更高，无需位置权限。';

  @override
  String get advOpenWifiNeedsBattery => '请允许后台运行（上方），否则 Android 可能不允许已关闭的应用连接。';

  @override
  String get logsBody => '只保存在本机，可能包含服务器和网站地址。可复制或保存后发给客服。';

  @override
  String get logsApp => '应用';

  @override
  String get logsCore => '内核';

  @override
  String get logsEmpty => '暂无内容。连接一次后再来看。';

  @override
  String get logsRefresh => '刷新';

  @override
  String get logsCopy => '复制';

  @override
  String get logsCopied => '日志已复制';

  @override
  String get logsSave => '保存文件';

  @override
  String get logsSaved => '已保存';

  @override
  String get logsClear => '清空';

  @override
  String get logsClearConfirm => '清空日志？';

  @override
  String get logsCrash => '崩溃';

  @override
  String get settingsProtocols => '协议设置';

  @override
  String get settingsProtocolsBody => 'WireGuard、OpenVPN、Hysteria2、TUIC';

  @override
  String get settingsShare => '共享代理';

  @override
  String get settingsShareBody => '同一 Wi-Fi 或热点下的其他设备使用此 VPN';

  @override
  String get protoIntro => '对该类型的所有服务器覆盖文件或链接中的值。“按文件”不做更改。下次连接时生效。';

  @override
  String get protoAsFile => '按文件';

  @override
  String get protoWgMtu => 'MTU';

  @override
  String get protoWgMtuBody => '移动网络下网页卡住时，较小的值（1280）会有帮助。';

  @override
  String get protoWgKeepalive => '保活';

  @override
  String get protoWgKeepaliveBody => '在运营商 NAT 之后保持连接；常用 25 秒。';

  @override
  String get protoOff => '关闭';

  @override
  String protoSeconds(String n) {
    return '$n 秒';
  }

  @override
  String get protoOvpnTls => '最低 TLS 版本';

  @override
  String get protoOvpnTlsBody => '旧路由器（MikroTik RouterOS 6）可能需要 TLS 1.0。';

  @override
  String get protoOvpnLegacy => '接受旧证书';

  @override
  String get protoOvpnLegacyBody =>
      '适用于证书使用 SHA-1 / MD5 或短密钥的路由器。安全性较低；仅在因证书导致连接失败时使用。';

  @override
  String get protoHy2Down => '下载速度（Mbit/s）';

  @override
  String get protoHy2Up => '上传速度（Mbit/s）';

  @override
  String get protoHy2Body => '你线路的真实速度（Brutal）。设得太高反而更差；“自动”使用 BBR。';

  @override
  String get protoAuto => '自动';

  @override
  String get protoTuicCc => '拥塞控制';

  @override
  String get protoTuicUdp => 'UDP 转发模式';

  @override
  String get protoOthers =>
      'VLESS、VMess、Trojan、Shadowsocks：TLS 指纹、分片和多路复用在 设置 > 连接 中。';

  @override
  String get protoReset => '恢复为文件中的值';

  @override
  String get androidQuick => '快速访问';

  @override
  String get androidTile => '快捷设置开关';

  @override
  String get androidTileBody => '在通知栏连接 / 断开。';

  @override
  String get androidWidget => '主屏幕小部件';

  @override
  String get androidWidgetBody => '在主屏幕显示状态和连接按钮。';

  @override
  String get androidShortcut => '连接快捷方式';

  @override
  String get androidShortcutBody => '主屏幕上用于连接或断开的图标。';

  @override
  String get androidAdd => '添加';

  @override
  String get androidAdded => '已添加';

  @override
  String get androidAlready => '已经添加过';

  @override
  String get androidAsked => '请在 Android 弹出的窗口中确认';

  @override
  String get androidUnsupported => '这台手机不允许应用自动添加；请手动添加（长按主屏幕或编辑快捷面板）。';

  @override
  String get androidAlwaysOnBody =>
      'Android 会自动启动 VPN，并可在没有 VPN 时阻止上网：打开系统 VPN 页面，再点本应用的齿轮图标。';

  @override
  String get androidNotifications => '通知';

  @override
  String get androidNotificationsBody => '连接通知（连接期间 Android 需要它）。';

  @override
  String get notifSpeeds => '显示实时速度';

  @override
  String get notifSpeedsBody => '在连接通知中加入当前上传和下载速度。此时内核会在后台每隔几秒报告一次流量，会略微增加耗电。';

  @override
  String get shareIntro =>
      '连接期间，同一 Wi-Fi 或本机热点下的其他设备可把此 VPN 当作代理使用（同一端口支持 SOCKS5 和 HTTP）。在该设备的 Wi-Fi 代理或应用设置中填写。';

  @override
  String get shareOn => '共享连接';

  @override
  String get sharePort => '端口';

  @override
  String get sharePassword => '用户名和密码';

  @override
  String get sharePasswordBody => '强烈建议开启：否则网络中的任何人都能使用你的 VPN。';

  @override
  String get shareAddresses => '给其他设备的地址';

  @override
  String get shareNoAddress => '连接 Wi-Fi 或打开热点后即可看到地址。';

  @override
  String get shareNewPassword => '新密码';

  @override
  String get shareReconnected => '正在用新设置重新连接。';

  @override
  String get shareWarn => '其他设备的流量经过本机，并消耗你订阅的流量。';

  @override
  String get errWgNoHandshake =>
      'WireGuard 服务器始终没有应答（握手未完成）。通常是网络屏蔽了 WireGuard，或文件已过期（服务器 / 密钥已变）。请在同一网络下用官方 WireGuard 应用测试同一文件。';

  @override
  String get errWgNoTraffic =>
      'WireGuard 已连上服务器（握手完成），但没有流量返回。请检查文件中的 Address / AllowedIPs，或服务器本身的网络。';

  @override
  String get errWgNeedDetail =>
      'WireGuard 未能连通。请打开 设置 > 高级 > 详细日志 后再连接一次，应用就能判断服务器是否应答。';

  @override
  String get errOvpnAuth => 'OpenVPN 服务器拒绝了用户名或密码。请检查（编辑配置），或询问你的服务商。';

  @override
  String get errOvpnNoResponse =>
      'OpenVPN 服务器没有及时应答。可能是网络屏蔽了 OpenVPN，或文件中的地址 / 端口有误，或服务器已关闭。';

  @override
  String get errOvpnTls =>
      '与 OpenVPN 服务器的安全握手失败（证书、TLS 版本或密钥）。文件可能已过期，或不是为该服务器制作的。';

  @override
  String get errOvpnTun => '手机无法创建服务器要求的 VPN 接口。请断开其他 VPN 应用后重试。';

  @override
  String get errOvpnCipher =>
      '服务器与此配置没有共同的数据通道加密算法（服务器可能报告为“认证失败”）。请检查配置中的 cipher / data-ciphers 行或服务器设置。';

  @override
  String get errOvpnConfig => 'OpenVPN 引擎不接受此配置。请在连接日志中查看确切原因。';

  @override
  String get errOvpnEngine => 'OpenVPN 引擎已启用，但此应用版本不包含它。请安装包含它的版本。';

  @override
  String get navShop => '商店';

  @override
  String get addSheetTitle => '添加';

  @override
  String get addSheetClipboard => '从剪贴板';

  @override
  String get addSheetClipboardBody => '添加你复制的链接或配置';

  @override
  String get addSheetUrl => '通过地址添加';

  @override
  String get addSheetUrlBody => '订阅链接或单个链接（vless://、wireguard://…）';

  @override
  String get addSheetQr => '扫描二维码';

  @override
  String get addSheetQrBody => '使用相机或从图片中';

  @override
  String get addSheetFile => '导入文件';

  @override
  String get addSheetFileBody => '.json · .conf · .ovpn · .txt';

  @override
  String get addSheetManual => '手动创建配置';

  @override
  String get addSheetManualBody => '受支持协议的分步表单';

  @override
  String get addClipboardEmpty => '剪贴板为空。';

  @override
  String get manualTitle => '手动配置';

  @override
  String get manualIntro => '你输入的内容会变成普通分享链接，保存前像粘贴的链接一样被检查。';

  @override
  String get manualProtocol => '协议';

  @override
  String get manualName => '名称（可选）';

  @override
  String get manualHost => '服务器地址';

  @override
  String get manualPort => '端口';

  @override
  String get manualUuid => 'UUID';

  @override
  String get manualPassword => '密码';

  @override
  String get manualMethod => '加密方式';

  @override
  String get manualSecurity => '安全';

  @override
  String get manualNone => '无';

  @override
  String get manualSni => 'SNI（服务器名）';

  @override
  String get manualFingerprint => '指纹（可选）';

  @override
  String get manualPublicKey => 'REALITY 公钥';

  @override
  String get manualShortId => 'Short ID';

  @override
  String get manualTransport => '传输';

  @override
  String get manualPath => '路径';

  @override
  String get manualHostHeader => 'Host 头（可选）';

  @override
  String get manualServiceName => 'gRPC 服务名';

  @override
  String get manualVision => 'XTLS Vision（flow）';

  @override
  String get manualInsecure => '允许无效证书';

  @override
  String get manualInsecureBody => '仅用于你自己的测试服务器：中间人可读取流量。';

  @override
  String get manualNeedPassword => '请输入密码。';

  @override
  String get shopSoonTitle => '商店尚未开放';

  @override
  String get shopSoonBody => '账户登录、订阅管理和购买将在后续更新中开放。在此之前，你可以用 + 添加自己的配置或订阅。';

  @override
  String get shopReadyTitle => '购买或续订';

  @override
  String get shopReadyBody => '套餐和价格来自我们的商店服务器；付款后订阅会添加到应用中。';

  @override
  String get shopAddOwn => '添加我自己的配置';

  @override
  String get shopComing => '即将推出';

  @override
  String get shopComingLogin => '账户登录';

  @override
  String get shopComingLoginBody => '使用订阅链接或用户名';

  @override
  String get shopComingManage => '管理和续订';

  @override
  String get shopComingManageBody => '剩余流量和天数，在应用内续订';

  @override
  String get shopComingBuy => '购买套餐';

  @override
  String get shopComingBuyBody => '银行卡转账（管理员确认）或 USDT';

  @override
  String get homeRefreshSub => '更新订阅';

  @override
  String get serversFilesGroup => 'WG/OVPN 文件';

  @override
  String get serversFastestNone => '该组中没有服务器响应。';

  @override
  String serversFastestPicked(String name) {
    return '最快：$name';
  }

  @override
  String serversSubtitle(int servers, int groups) {
    return '$servers 个服务器 · $groups 个分组';
  }

  @override
  String get serversSearch => '搜索名称、协议或地址';

  @override
  String get commonClear => '清除';

  @override
  String get serversAllProtocols => '全部';

  @override
  String get serversNoMatch => '没有匹配项。';

  @override
  String get serversUdpReady => 'UDP · 就绪';

  @override
  String get settingsSearch => '搜索设置，例如 DNS';

  @override
  String get settingsModeSimple => '简洁';

  @override
  String get settingsNoMatch => '没有匹配的设置。';

  @override
  String get settingsSimpleHint => '“简洁”只显示常用设置。切换到“高级”可查看全部；搜索始终能找到每一项设置。';

  @override
  String get groupAccount => '账户与订阅';

  @override
  String get groupAccountBody => '订阅、地球仪起点、服务器信息';

  @override
  String get groupConnectionBody => '断网保护、开机连接、自动连接、代理共享';

  @override
  String get groupRouting => '路由与 DNS';

  @override
  String get groupRoutingBody => '路由模式、分应用隧道、DNS、IPv6';

  @override
  String get groupCores => '内核与协议';

  @override
  String get groupCoresBody => '内核日志、TUN 选项、抗审查、协议选项';

  @override
  String get groupAppearance => '外观与语言';

  @override
  String get groupAppearanceBody => '主题、语言、数字、日历、动画';

  @override
  String get groupNotifications => '通知';

  @override
  String get groupNotificationsBody => '此应用的 Android 通知设置';

  @override
  String get groupSecurityBody => '应用锁、截屏保护、隐私';

  @override
  String get groupData => '数据与备份';

  @override
  String get groupDataBody => '加密备份、恢复、统计';

  @override
  String get groupSupport => '支持与关于';

  @override
  String get groupSupportBody => '联系方式、连接日志、许可证、版本';

  @override
  String get settingsEmptyGroup => '此页面的所有选项都在高级模式中。请在设置顶部切换到高级。';

  @override
  String get settingsMoreAdvanced => '更多选项会在高级模式中显示。';

  @override
  String get settingsPrivacyBody => '应用存储和发送的内容';

  @override
  String get testUrlsTitle => '测试地址';

  @override
  String get testUrlsIntro =>
      '仅用于测量：通过每个服务器的真实延迟，以及连接后的出口 IP/国家。仅接受 http 和 https 地址。';

  @override
  String get testUrlsDelay => '真实延迟测试地址';

  @override
  String get testUrlsDelayHint => '应快速返回空页面（例如 204）。';

  @override
  String get testUrlsIp => '出口 IP 和国家地址';

  @override
  String get testUrlsIpFallback => '备用地址（可选）';

  @override
  String get testUrlsIpHint =>
      '两者同时请求，使用第一个有效响应。支持 JSON（ip、country_code）或 Cloudflare trace 格式。';

  @override
  String get testUrlsReconnect => '下次连接时生效';

  @override
  String get testUrlsDefault => '默认';

  @override
  String get testUrlsTest => '试一下';

  @override
  String get testUrlsTesting => '测试中…';

  @override
  String get testUrlsSaved => '已保存。';

  @override
  String get testUrlsSavedReconnect => '已保存。下次连接时使用。';

  @override
  String testUrlsDelayOk(String ms) {
    return '延迟测试：$ms ms 内响应';
  }

  @override
  String get testUrlsDelayFail => '延迟测试：无响应';

  @override
  String testUrlsIpOk(String ip, String country) {
    return '出口 IP：$ip（$country）';
  }

  @override
  String get testUrlsIpFail => '出口 IP：两个地址都无响应';

  @override
  String get testUrlsErrEmpty => '请输入地址。';

  @override
  String get testUrlsErrSpaces => '地址不能包含空格。';

  @override
  String get testUrlsErrScheme => '仅限 http:// 或 https:// 地址。';

  @override
  String get testUrlsErrHost => '地址缺少服务器名。';

  @override
  String get announceOpenTitle => '要打开此链接吗？';

  @override
  String get announceOpen => '打开';

  @override
  String get announceOpenLink => '打开链接';

  @override
  String usageDaysUnit(String n) {
    return '$n 天';
  }

  @override
  String get usageUnlimited => '不限量';

  @override
  String get usageRefreshed => '订阅已更新';

  @override
  String usageRefreshFailed(String reason) {
    return '更新失败：$reason';
  }

  @override
  String serverReplacedNotice(String name) {
    return '所选服务器已在更新中被移除。已改选：$name';
  }

  @override
  String get homeConnectedWord => '已连接';

  @override
  String get homeDisconnectedWord => '未连接';

  @override
  String get themeNote => '更换主题会同时改变圆环、按钮、卡片、图表和导航的颜色，布局保持不变。';

  @override
  String get fabTitle => '悬浮按钮';

  @override
  String get fabTitleBody => '连接按钮的大小、位置和行为';

  @override
  String get fabSize => '大小';

  @override
  String get fabSizeSmall => '小';

  @override
  String get fabSizeDefault => '默认';

  @override
  String get fabSizeLarge => '大';

  @override
  String get fabFixed => '固定位置';

  @override
  String get fabFixedBody => '关闭拖动';

  @override
  String get fabSnap => '吸附到边缘';

  @override
  String get fabSnapMargin => '边距';

  @override
  String get fabAutoDim => '空闲时变暗';

  @override
  String get fabOff => '关';

  @override
  String get fabShowPing => '显示 Ping 标签';

  @override
  String get fabHaptic => '触感反馈';

  @override
  String get fabConfirmDisconnect => '断开前确认';

  @override
  String get fabConfirmDisconnectQ => '断开 VPN？';

  @override
  String get fabShowEverywhere => '在所有屏幕显示';

  @override
  String get fabShowEverywhereBody => '关闭：仅在主页';

  @override
  String get fabReset => '重置位置';

  @override
  String get fabLabelConnecting => '正在连接，点击取消';

  @override
  String get fabLabelLocked => '订阅已结束，点击查看详情';

  @override
  String get fabMoveLeft => '移到左边';

  @override
  String get fabMoveRight => '移到右边';

  @override
  String get fabPing => 'Ping';

  @override
  String get fabNoServerHint => '请先选择服务器';

  @override
  String get cfgChooseServer => '选择服务器';

  @override
  String get cfgChooseServerBody => '点击打开服务器页面';

  @override
  String get cfgExitIp => '出口 IP';

  @override
  String get cfgCopied => '已复制';

  @override
  String get cfgDownSpeed => '下载';

  @override
  String get cfgUpSpeed => '上传';

  @override
  String cfgTotalOf(String value) {
    return '共 $value';
  }

  @override
  String cfgPerSecond(String value) {
    return '$value/秒';
  }

  @override
  String get settingsShowIp => '在主页显示出口 IP';

  @override
  String get serversConnectFastest => '连接最快的';

  @override
  String serversSelectedHint(String name) {
    return '已选择：$name';
  }

  @override
  String get settingsGlobeOrigin => '地球起点';

  @override
  String get settingsGlobeOriginBody => '首页地球上弧线的起点国家。默认：伊朗（德黑兰）。';

  @override
  String get globeOriginSearch => '搜索国家';

  @override
  String get failoverTitle => '自动连接';

  @override
  String get failoverBody =>
      '当订阅中选定的服务器没有响应时，会依次尝试同一订阅的其他服务器。可在“服务器”页中为每个订阅单独开关。';

  @override
  String get failoverAttempts => '尝试的服务器数';

  @override
  String get failoverAttemptsBody => '最多这么多，含已选服务器';

  @override
  String get failoverTimeout => '每次尝试的时限';

  @override
  String get failoverTimeoutBody => '单个服务器通过隧道响应的最长时间';

  @override
  String failoverSeconds(String n) {
    return '$n 秒';
  }

  @override
  String errFailoverAll(String n) {
    return '已尝试的 $n 个服务器均无响应。请检查网络或尝试其他订阅。';
  }

  @override
  String get serversAutoConnect => '自动连接';

  @override
  String serversHeaderCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n 个服务器',
    );
    return '$_temp0';
  }

  @override
  String get serversMenu => '更多';

  @override
  String get serversUnfavorite => '取消收藏';

  @override
  String get settingsShowInfoEntries => '显示信息条目';

  @override
  String get settingsShowInfoEntriesBody =>
      '某些面板会添加仅含信息的虚拟条目（用户代码、流量额度、到期时间）。它们不是服务器。关闭：仅在订阅详情中显示。开启：同时以只读方式列在服务器上方。';

  @override
  String get subsInfoTitle => '面板信息';

  @override
  String get shopDevTitle => '开发中';

  @override
  String get shopDevBody => '商店尚未开放。您现在已经可以添加自己的配置和订阅。';

  @override
  String get aboutPrivacyBodyNoShop =>
      '您的设置、配置和订阅都保存在这部手机上，不记录您的流量日志。应用只会访问您提供的地址：您的订阅链接以及设置中的测试地址。';

  @override
  String profilesErrUnsafe(String directive) {
    return '此文件要求 OpenVPN 运行程序或开放控制端口（$directive）。应用从不运行脚本，因此未导入该文件。';
  }

  @override
  String get serversCoreTitle => '内核';

  @override
  String get serversSourceTitle => '配置与订阅';

  @override
  String get serversSortPing => '排序：延迟';

  @override
  String get serversSortList => '排序：列表顺序';

  @override
  String get settingsSendDevice => '向订阅提供商发送设备信息';

  @override
  String get settingsSendDeviceBody =>
      '让您的提供商能执行设备数量限制。仅向您自己的订阅链接发送经过哈希的设备 ID、手机型号和 Android 版本。';

  @override
  String get sendDeviceOffTitle => '关闭设备信息？';

  @override
  String get sendDeviceOffBody => '关闭期间，限制设备数量的订阅可能无法在此手机上使用或拒绝更新。';

  @override
  String get sendDeviceOffConfirm => '关闭';

  @override
  String get settingsThisDevice => '此设备';

  @override
  String thisDeviceLine(String model, String os, String id) {
    return '$model · Android $os · ID $id';
  }

  @override
  String get thisDeviceCopy => '复制设备 ID';

  @override
  String get thisDeviceCopied => '设备 ID 已复制。如需释放名额，请发给客服。';

  @override
  String get deviceLimitTitle => '已达设备数量上限';

  @override
  String get deviceLimitBody => '此订阅已达设备数量上限。请在您的账户中移除旧设备或联系客服。您的服务器已保留。';

  @override
  String get deviceLimitContact => '联系客服';

  @override
  String get aboutPrivacyDevice =>
      '设备数量限制：添加或更新订阅时，应用会向您的提供商发送经过哈希的设备 ID（Android ID 加品牌专属盐值的 SHA-256，绝不发送原始值）、手机型号和 Android 版本，以及 User-Agent 中的应用名称。这些内容只会发送到该订阅链接的地址，绝不发给第三方，也不会写入日志。您可以在“设置 > 账户与订阅”中关闭；限制设备数量的订阅此时可能无法使用。';

  @override
  String get shopActBuy => '购买';

  @override
  String get shopActInvite => '邀请';

  @override
  String get shopAmount => '金额';

  @override
  String get shopBalance => '余额';

  @override
  String get shopBuyAsk => '您想如何继续？';

  @override
  String get shopChangePassword => '修改密码';

  @override
  String get shopCheckoutTitle => '结算';

  @override
  String get shopChooseMethod => '请先选择支付方式。';

  @override
  String get shopCoupon => '优惠码';

  @override
  String get shopCouponApply => '应用';

  @override
  String shopCouponOk(String amount) {
    return '已使用优惠码：-$amount';
  }

  @override
  String get shopCryptoAddress => '地址';

  @override
  String shopCryptoStep(String amount, String asset, String network) {
    return '请在 $network 网络上向下方地址准确转账 $amount $asset。金额或网络不同将无法识别。';
  }

  @override
  String get shopCurrentPassword => '当前密码';

  @override
  String shopDaysLeft(String days) {
    return '剩余 $days 天';
  }

  @override
  String get shopDeleteAccount => '申请删除账户';

  @override
  String get shopDeleteBody => '商店团队审核请求后，您的账户和数据将被删除。已添加到本应用的订阅会保留在这台手机上。';

  @override
  String get shopDeleteSent => '请求已发送。';

  @override
  String get shopDevices => '设备与会话';

  @override
  String get shopDiscount => '折扣';

  @override
  String get shopEmail => '电子邮件（可选）';

  @override
  String get shopEndSession => '让此设备退出登录';

  @override
  String get shopErrAnswer => '无法理解商店的响应。';

  @override
  String get shopErrBalance => '钱包余额不足。';

  @override
  String get shopErrCode => '验证码错误。';

  @override
  String get shopErrCodeExpired => '验证码已过期，请重新获取。';

  @override
  String get shopErrCoupon => '此优惠码无效。';

  @override
  String get shopErrCredentials => '邮箱或密码错误。';

  @override
  String get shopErrLimited => '此登录权限有限。请使用邮箱和密码登录后再操作。';

  @override
  String shopErrRate(int s) {
    return '尝试次数过多，请等待 $s 秒后再试。';
  }

  @override
  String get shopErrSession => '会话已结束，请重新登录。';

  @override
  String get shopErrValidation => '请检查输入内容后重试。';

  @override
  String get shopFromStaff => '客服';

  @override
  String get shopFromYou => '您';

  @override
  String get shopGatewayCheck => '我已支付：立即检查';

  @override
  String get shopGatewayOpen => '打开支付页面';

  @override
  String get shopGatewayStep => '打开支付页面并完成支付。返回后本页会自动更新。';

  @override
  String get shopGuestNote => '新客户：支付后将为您创建账户和订阅。请留下联系方式。';

  @override
  String get shopGuestPhone => '手机号';

  @override
  String get shopGuestTelegram => 'Telegram 用户名';

  @override
  String get shopHaveSub => '我已有订阅';

  @override
  String get shopHaveSubBody => '使用本应用中已有的订阅登录。';

  @override
  String shopHello(String name) {
    return '您好，$name';
  }

  @override
  String shopLastSeen(String date) {
    return '最近活动 $date';
  }

  @override
  String shopLastUpdated(String date) {
    return '上次更新：$date。无法连接服务器。';
  }

  @override
  String get shopLimitedBanner => '受限登录（通过订阅）。请用手机号登录后再购买或修改设置。';

  @override
  String get shopLockPrompt => '打开您的账户';

  @override
  String get shopLockedBody => '账户区域已锁定。请用指纹、面部或手机 PIN 确认。';

  @override
  String get shopLogin => '登录';

  @override
  String get shopLoginBody => '使用邮箱和密码。';

  @override
  String get shopLoginCode => '验证码';

  @override
  String get shopLoginEmail => '邮箱';

  @override
  String get shopLoginEmailInvalid => '请输入有效的邮箱地址。';

  @override
  String get shopLoginForgot => '忘记密码？';

  @override
  String get shopLoginHidePassword => '隐藏密码';

  @override
  String get shopLoginOr => '或';

  @override
  String get shopLoginPassword => '密码';

  @override
  String get shopLoginPasswordEmpty => '请输入密码。';

  @override
  String get shopLoginPhone => '手机号';

  @override
  String shopLoginResend(int s) {
    return '$s 秒后可重发';
  }

  @override
  String get shopLoginSendCode => '发送验证码';

  @override
  String get shopLoginSubFail => '商店无法识别本应用中的订阅。';

  @override
  String get shopLoginSubNone => '本应用中还没有订阅。';

  @override
  String get shopLoginShowPassword => '显示密码';

  @override
  String get shopLoginTelegram => '使用 Telegram 登录';

  @override
  String get shopLoginTelegramWait => '正在等待 Telegram…';

  @override
  String get shopLoginTitle => '登录';

  @override
  String get shopLoginVerify => '登录';

  @override
  String get shopLoginWithCode => '短信验证码';

  @override
  String get shopLoginWithPassword => '邮箱和密码';

  @override
  String get shopLogout => '退出登录';

  @override
  String get shopLogoutBody => '您将退出账户。已添加到应用中的订阅会保留。';

  @override
  String get shopMethodCard => '银行卡转账';

  @override
  String get shopMethodCrypto => '加密货币';

  @override
  String get shopMethodGateway => '在线支付';

  @override
  String get shopMethodGatewayHint => '在银行或支付网关页面付款。';

  @override
  String get shopMethodWallet => '钱包余额';

  @override
  String get shopMethodWalletHint => '立即用余额支付。';

  @override
  String get shopMore => '更多';

  @override
  String get shopName => '姓名';

  @override
  String get shopNewCustomer => '我是新客户';

  @override
  String get shopNewCustomerBody => '先付款，账户将为您自动创建。';

  @override
  String get shopNewPassword => '新密码（至少 8 个字符）';

  @override
  String get shopNewTicket => '新建工单';

  @override
  String get shopNoSessions => '没有其他已登录的设备。';

  @override
  String get shopNoSubs => '还没有订阅，购买套餐即可开始。';

  @override
  String get shopNoTickets => '还没有工单。';

  @override
  String get shopNoTransactions => '还没有交易记录。';

  @override
  String get shopOpenWeb => '在网站上打开';

  @override
  String get shopPay => '支付';

  @override
  String get shopPlansTitle => '套餐';

  @override
  String get shopProfile => '个人资料';

  @override
  String get shopPublicBody => '套餐和价格来自网站。登录后查看账户，或以新客户身份购买。';

  @override
  String get shopPublicTitle => '购买订阅';

  @override
  String get shopRecommended => '推荐';

  @override
  String get shopReferral => '邀请好友';

  @override
  String get shopReferralCode => '您的邀请码';

  @override
  String shopReferralEarned(String amount) {
    return '已获得：$amount';
  }

  @override
  String shopReferralInvited(String n) {
    return '已邀请好友：$n';
  }

  @override
  String get shopReferralLink => '您的链接';

  @override
  String get shopSaved => '已保存';

  @override
  String get shopSessions => '已登录的设备';

  @override
  String get shopSubActive => '有效';

  @override
  String get shopSubExpired => '已过期';

  @override
  String get shopSubsTitle => '您的订阅';

  @override
  String get shopSuccessAdded => '已添加到“服务器”页面。';

  @override
  String shopSuccessExpiry(String date) {
    return '有效期至 $date';
  }

  @override
  String get shopTicketAnswered => '已回复';

  @override
  String get shopTicketClosed => '已关闭';

  @override
  String get shopTicketMessage => '您的消息';

  @override
  String get shopTicketOpen => '处理中';

  @override
  String get shopTicketReply => '写回复';

  @override
  String get shopTicketSend => '发送';

  @override
  String get shopTicketSubject => '主题';

  @override
  String get shopTickets => '支持工单';

  @override
  String get shopTopUp => '钱包充值';

  @override
  String get shopTopUpAmount => '充值金额';

  @override
  String get shopTopUpDone => '钱包充值成功！';

  @override
  String get shopTotal => '合计';

  @override
  String get shopTransactions => '交易记录';

  @override
  String get shopTxPurchase => '购买';

  @override
  String get shopTxRefund => '退款';

  @override
  String get shopTxReward => '奖励';

  @override
  String get shopTxTopup => '充值';

  @override
  String get shopUnlock => '解锁';

  @override
  String get shopUpgrade => '升级';

  @override
  String shopUsage(String used, String total) {
    return '已用 $used / $total';
  }

  @override
  String get shopWallet => '钱包';

  @override
  String get shopWebBlocked => '此地址不被允许，因此未打开。';

  @override
  String get shopSecureScreens => '在商店中禁止截屏';

  @override
  String get shopSecureScreensBody => '商店的登录和支付页面无法截屏。';

  @override
  String get shopLockAccount => '锁定商店账户';

  @override
  String get shopLockAccountBody => '显示商店账户前，要求指纹、面部或手机 PIN。';
}
