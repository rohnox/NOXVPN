import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../advanced/advanced_settings.dart';
import '../advanced/logs.dart';
import '../probe/probe_controller.dart';
import '../protocols/protocols_controller.dart';
import '../routing/net_controller.dart';
import '../routing/route_config.dart';
import '../servers/failover.dart';
import '../servers/health_history.dart';
import '../servers/openvpn_core.dart';
import '../servers/server_repository.dart';
import '../servers/servers_controller.dart';
import '../servers/share_link.dart';
import '../share/share_controller.dart';
import '../stats/stats_controller.dart';
import '../stats/stats_policy.dart';
import 'connection_manager.dart';
import 'openvpn_engine.dart';
import 'singbox_config.dart';
import 'tunnel_platform.dart';
import 'tunnel_state.dart';
import 'windows_tunnel_platform.dart';
import 'xray_config.dart';

final tunnelPlatformProvider = Provider<TunnelPlatform>(
  (ref) => Platform.isWindows
      ? WindowsTunnelPlatform(readMode: () => ref.read(windowsVpnModeProvider))
      : ChannelTunnelPlatform(),
);

/// Exit IP + country: Settings > Test addresses (first answer of the configured URLs).
/// On Windows in System Proxy mode, routes through the local sing-box mixed proxy so the
/// health check verifies the REAL foreign exit IP instead of bypassing to Iran internet.
final ipCheckerProvider = Provider<IpChecker>(
  (ref) => UrlIpChecker(
    () => ref.read(probeSettingsProvider).ipUrls,
    proxyProvider: () => Platform.isWindows && WindowsTunnelPlatform.isLocalProxyActive
        ? 'PROXY 127.0.0.1:${WindowsTunnelPlatform.localProxyPort}'
        : null,
  ),
);

/// The app's log files (null without a native side: tests / desktop).
final appLogsProvider = FutureProvider<AppLogs?>((ref) async {
  try {
    final dir = await ref.read(tunnelPlatformProvider).filesDir();
    return dir == null ? null : AppLogs('$dir/logs');
  } on Object {
    return null;
  }
});

/// Drives the native tunnel. The state changes ONLY on real events from the service, and
/// "connected" is shown only after a health check through the tunnel succeeded.
class TunnelController extends Notifier<TunnelStatus> {
  StreamSubscription<Map<String, Object?>>? _sub;
  bool _checking = false;
  int _healthGen = 0;

  @override
  TunnelStatus build() {
    final platform = ref.read(tunnelPlatformProvider);
    _sub = platform.events.listen(_onNative);
    ref.onDispose(() {
      _sub?.cancel();
      _liveTimer?.cancel();
      _watchdog?.stop();
      _stopTimer?.cancel();
    });
    listenSelf(_watchLive);
    // If the service is already running (app reopened), sync with it.
    Future.microtask(() async {
      try {
        _onNative(await platform.snapshot());
      } on Object {
        // no native side (tests / desktop): stay disconnected
      }
    });
    return const TunnelStatus();
  }

  TunnelPlatform get _platform => ref.read(tunnelPlatformProvider);

  /// Size of core.log when this connection started (errors after it belong to it).
  int _coreLogFrom = 0;

  /// The core's own error lines for this connection, shown under "connection failed".
  Future<String?> _coreError() async {
    try {
      final logs = await ref.read(appLogsProvider.future);
      if (logs == null) return null;
      // the core writes its log a moment after the event
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return await logs.coreErrors(from: _coreLogFrom);
    } on Object {
      return null;
    }
  }

  /// One line in the app log (Settings > Advanced > Log); never throws.
  Future<void> _log(String line) async {
    try {
      await (await ref.read(appLogsProvider.future))?.add(line);
    } on Object {
      // logging must never disturb the connection
    }
  }

  void _go(TunnelStatus next) {
    if (!isLegalTransition(state.state, next.state)) return;
    state = next;
  }

  /// The engine that runs (or last ran) the tunnel: [engineSingBox] or [engineOpenVpn].
  String _engine = engineSingBox;

  /// False when the OpenVPN server sends only some networks through the tunnel (split tunnel): the health check
  /// then does not travel through the tunnel and proves nothing about the OpenVPN core.
  bool _fullTunnel = true;

  void _onNative(Map<String, Object?> m) {
    final engine = m['engine'] as String?;
    if (engine != null && engine.isNotEmpty) _engine = engine;
    _fullTunnel = m['fullTunnel'] != false;
    final native = tunnelStateFromName(m['state'] as String?);
    final traffic = state.copyWith(
      uplinkTotal: (m['uplinkTotal'] as num?)?.toInt(),
      downlinkTotal: (m['downlinkTotal'] as num?)?.toInt(),
      uplink: (m['uplink'] as num?)?.toInt(),
      downlink: (m['downlink'] as num?)?.toInt(),
      trafficAvailable: m['trafficAvailable'] as bool?,
    );
    switch (native) {
      case TunnelState.connected:
        final at = (m['connectedAt'] as num?)?.toInt();
        if (at != null && m['trafficAvailable'] == true) unawaited(_recordStats(at, m));
        if (state.state == TunnelState.connected) {
          state = traffic;
        } else {
          _go(
            traffic.copyWith(
              state: TunnelState.connected,
              verified: false,
              clearError: true,
              profileName: m['profileName'] as String?,
              connectedAt: at == null ? DateTime.now() : DateTime.fromMillisecondsSinceEpoch(at),
            ),
          );
          unawaited(_healthCheck());
        }
      case TunnelState.failed:
        if (state.state != TunnelState.failed) unawaited(_log('core stopped with an error: ${m['error'] ?? '-'}'));
        // OpenVPN 3 engine: its own failure name (auth / no response / TLS ...) instead of the generic one
        final ovpnCode = _engine == engineOpenVpn ? m['errorCode'] as String? : null;
        _go(
          TunnelStatus(
            state: TunnelState.failed,
            error: ovpnCode == null ? TunnelErrors.startFailed : openVpnFailureCode(ovpnCode, m['error'] as String?),
            errorDetail: m['error'] as String?,
            profileName: state.profileName,
            ipBefore: state.ipBefore,
          ),
        );
        if (m['error'] == null) unawaited(_attachCoreError());
      case TunnelState.disconnected:
        _stopTimer?.cancel();
        _healthGen++;
        _blocking = false; // the tunnel is really gone now
        _lastStats = null;
        resetPingClient();
        unawaited(ref.read(statsRepositoryProvider)?.endOpen());
        // Keep a failure visible until the user acts; otherwise show "disconnected".
        if (state.state == TunnelState.failed) return;
        _go(TunnelStatus(state: TunnelState.disconnected, profileName: state.profileName, ipBefore: state.ipBefore));
      case TunnelState.connecting:
        _go(state.copyWith(state: TunnelState.connecting, clearError: true));
      case TunnelState.disconnecting:
        _go(state.copyWith(state: TunnelState.disconnecting));
    }
  }

  /// The running plan has a WireGuard server (its failures get a WireGuard-specific message).
  bool _planHasWireGuard = false;

  /// Adds the core's error lines to a failure that has no detail yet; for WireGuard also says
  /// whether the server answered the handshake.
  Future<void> _attachCoreError() async {
    final detail = await _coreError();
    if (state.state != TunnelState.failed) return;
    var next = state;
    if (_planHasWireGuard && state.error == TunnelErrors.noResponse) {
      final logs = await ref.read(appLogsProvider.future);
      if (logs != null) {
        final code = wireGuardDiagnosis(await logs.coreSince(_coreLogFrom));
        unawaited(_log('wireguard: $code'));
        next = next.copyWith(error: code);
      }
    }
    if (detail != null && next.errorDetail == null) {
      unawaited(_log('core error: $detail'));
      next = next.copyWith(errorDetail: detail);
    }
    if (state.state == TunnelState.failed) state = next;
  }

  /// Traffic statistics: the core's session totals, saved at most every [statsEvery]
  /// (and always the first time, so a session that ran while the app was closed is caught up).
  static const statsEvery = Duration(seconds: 10);
  DateTime? _lastStats;

  Future<void> _recordStats(int connectedAt, Map<String, Object?> m) async {
    final repo = ref.read(statsRepositoryProvider);
    if (repo == null) return;
    final now = DateTime.now();
    if (_lastStats != null && now.difference(_lastStats!) < statsEvery) return;
    _lastStats = now;
    final s = ref.read(serversProvider);
    try {
      await repo.record(
        startedAt: DateTime.fromMillisecondsSinceEpoch(connectedAt),
        up: (m['uplinkTotal'] as num?)?.toInt() ?? 0,
        down: (m['downlinkTotal'] as num?)?.toInt() ?? 0,
        serverId: s.selected?.id ?? s.liveAutoId,
      );
    } on Object {
      // statistics must never disturb the connection
    }
  }

  /// Probes the active tunnel cleanly. On real connections ([UrlIpChecker]), gives newly created
  /// Android TUN / sing-box / Xray sockets a brief warm-up and retries fast transient socket resets
  /// within [budget] before ever declaring a server dead. For the user's explicitly chosen server
  /// ([isChosen]), also verifies real internet reachability via HTTP 204 (`generate_204`) if the
  /// IP-echo service rate-limits rapid reconnects from the same exit IP.
  Future<IpInfo?> _probeServer(
    IpChecker ip, {
    required Duration budget,
    required bool isChosen,
    required int gen,
    Duration settle = Duration.zero,
  }) async {
    if (ip is! UrlIpChecker) {
      return ip.lookup(timeout: budget);
    }
    if (settle > Duration.zero) {
      await Future<void>.delayed(settle);
      if (gen != _healthGen || state.state != TunnelState.connected) return null;
    }
    final deadline = DateTime.now().add(budget);
    final maxTries = isChosen ? 3 : 2;
    for (var attempt = 0; attempt < maxTries; attempt++) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= const Duration(milliseconds: 600)) break;
      final sw = Stopwatch()..start();
      final info = await ip.lookup(timeout: remaining);
      sw.stop();
      if (gen != _healthGen || state.state != TunnelState.connected) return null;
      if (info != null) return info;
      // Fast failure (e.g. SocketException while TUN/Xray finishes binding): back off and retry.
      // For fallback servers, skip retry if the attempt already spent most of its timeout budget.
      if (!isChosen && sw.elapsedMilliseconds >= 1800) break;
      if (attempt + 1 < maxTries) {
        final pause = Duration(milliseconds: 450 * (attempt + 1));
        if (deadline.difference(DateTime.now()) > pause + const Duration(milliseconds: 600)) {
          await Future<void>.delayed(pause);
          if (gen != _healthGen || state.state != TunnelState.connected) return null;
        }
      }
    }
    // Secondary connectivity check for the user's chosen server: if HTTP 204 succeeds through the
    // tunnel, the server is genuinely working (only the IP-echo API rate-limited/reset).
    if (isChosen) {
      final delayUrl = ref.read(probeSettingsProvider).delayUrl;
      final ms = await measureDelay(delayUrl, timeout: const Duration(seconds: 5));
      if (gen != _healthGen || state.state != TunnelState.connected) return null;
      if (ms != null) {
        unawaited(_log('check through the tunnel: HTTP 204 ok (${ms}ms); fetching exit IP in background'));
        return const IpInfo('', null);
      }
    }
    return null;
  }

  /// Post-connect check: a real request through the tunnel. With automatic connection (failover)
  /// on for the subscription, other servers of it are tried one at a time until one answers.
  /// No answer at all -> failed + stop.
  Future<void> _healthCheck() async {
    final gen = ++_healthGen;
    _checking = true;
    try {
      final ip = ref.read(ipCheckerProvider);
      await _enforceChoice();
      if (gen != _healthGen || state.state != TunnelState.connected) return;
      final plan = await _failoverPlan();
      if (gen != _healthGen || state.state != TunnelState.connected) return;
      IpInfo? info;
      _tried = 0;
      if (plan == null) {
        if (ip is UrlIpChecker) {
          info = await _probeServer(
            ip,
            budget: const Duration(seconds: 14),
            isChosen: true,
            gen: gen,
            settle: const Duration(milliseconds: 350),
          );
        } else {
          for (var i = 0; i < 2 && info == null; i++) {
            info = await ip.lookup(timeout: const Duration(seconds: 8));
            if (gen != _healthGen || state.state != TunnelState.connected) return;
          }
        }
        if (gen != _healthGen || state.state != TunnelState.connected) return;
        final sel = ref.read(serversProvider).selected;
        if (info != null && sel != null) unawaited(ref.read(healthProvider.notifier).recordOk(sel.id));
      } else {
        info = await _tryFailover(ip, plan, gen: gen, initialSettle: const Duration(milliseconds: 350));
        if (gen != _healthGen || state.state != TunnelState.connected) return;
      }
      if (info != null) {
        final hasIp = info.ip.isNotEmpty;
        unawaited(_log('check through the tunnel: ok (${info.country ?? 'via 204'})'));
        state = state.copyWith(
          verified: true,
          ipAfter: hasIp ? info.ip : null,
          countryAfter: info.country,
        );
        if (!hasIp) unawaited(refreshExit());
        // The OpenVPN core chip may show only after a REAL tunnel of that engine passed this check.
        if (_engine == engineOpenVpn && ref.read(openVpnFlagProvider)) {
          if (_fullTunnel) {
            unawaited(ref.read(openVpnVerifiedProvider.notifier).markVerified());
          } else {
            unawaited(
              _log('openvpn: split tunnel (the server routes only some networks): the check does not prove the core'),
            );
          }
        }
      } else {
        final failover = plan != null;
        final code = failover ? TunnelErrors.failoverFailed : TunnelErrors.noResponse;
        if (ref.read(netSettingsProvider).conn.killSwitch) {
          unawaited(_log('check through the tunnel: no answer (kill switch keeps the tunnel up)'));
          // Kill switch: the tunnel stays up so nothing leaks around it; traffic just has nowhere
          // to go until the user disconnects (or picks another server and connects again).
          _blocking = true;
          _go(
            TunnelStatus(
              state: TunnelState.failed,
              error: failover ? TunnelErrors.failoverFailed : TunnelErrors.blocked,
              triedCount: failover ? _tried : null,
              profileName: state.profileName,
              ipBefore: state.ipBefore,
            ),
          );
          unawaited(_attachCoreError());
        } else {
          unawaited(
            _log('check through the tunnel: no answer${failover ? ' from $_tried servers' : ''}, tunnel stopped'),
          );
          _go(
            TunnelStatus(
              state: TunnelState.failed,
              error: code,
              triedCount: failover ? _tried : null,
              profileName: state.profileName,
              ipBefore: state.ipBefore,
            ),
          );
          await _platform.stop();
          unawaited(_attachCoreError()); // what the core said is already in its log file
        }
      }
    } finally {
      if (gen == _healthGen) _checking = false;
    }
  }

  /// The user picked a server: make sure the running core's `proxy` selector really points at it. The config
  /// already says so (`default`), but a core that came up on another outbound (a log showed every connection leave
  /// through the first server whatever was picked) must never be trusted: ask it, write down the answer in the log,
  /// and move it when it is wrong. Automatic mode (no pick) is left to the core.
  Future<void> _enforceChoice() async {
    final servers = ref.read(serversProvider.notifier);
    final id = ref.read(serversProvider).selectedId;
    if (id == null) return;
    final at = servers.liveIds.indexOf(id);
    if (at < 0) return;
    final want = serverTag(at);
    try {
      final now = await _platform.groupSelected(proxyTag);
      if (now == null) return;
      unawaited(_log('core: the proxy group uses $now (expected $want)'));
      if (now != want) {
        await _platform.selectOutbound(group: proxyTag, tag: want);
        unawaited(_log('core: moved the proxy group to $want (the chosen server)'));
      }
    } on Object catch (e) {
      unawaited(_log('core: could not check the proxy group: $e'));
    }
  }

  int _exitGen = 0;

  /// The running core was switched to ANOTHER server (the user picked one, or automatic mode moved): ask again
  /// which address the world sees, so Home shows the IP and country of the server now in use. Without this the
  /// exit IP of the first connection stayed on screen whatever server was picked afterwards.
  Future<void> refreshExit() async {
    if (state.state != TunnelState.connected || !state.verified) return;
    final gen = ++_exitGen;
    state = state.copyWith(clearIpAfter: true); // never show the old server's address next to the new server
    final ip = ref.read(ipCheckerProvider);
    for (var i = 0; i < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 600)); // old connections are being closed
      final info = await ip.lookup(timeout: const Duration(seconds: 8));
      if (gen != _exitGen || state.state != TunnelState.connected) return;
      if (info != null) {
        unawaited(_log('exit after switching server: ${info.ip} (${info.country})'));
        state = state.copyWith(ipAfter: info.ip, countryAfter: info.country);
        return;
      }
    }
  }

  /// The least time the server the user chose gets to answer the first check.
  static const _chosenMinWait = Duration(seconds: 15);

  /// Servers that failed in the last 2 minutes (this session only).
  final _failures = FailureMemory();

  /// How many servers the last failover tried (shown when all of them failed).
  int _tried = 0;

  /// The servers to try, in order, when automatic connection applies: the chosen server first (in
  /// automatic mode: the one the core uses), then the other servers of ITS subscription. Null when
  /// it does not apply: a single custom config, WireGuard / OpenVPN files, a subscription with the
  /// toggle off, or nothing to switch to.
  Future<({int current, List<int> order})?> _failoverPlan() async {
    final servers = ref.read(serversProvider.notifier);
    var s = ref.read(serversProvider);
    if (s.selectedId == null) {
      await servers.refreshLiveAuto();
      s = ref.read(serversProvider);
    }
    final current = s.selectedId ?? s.liveAutoId;
    if (current == null) return null;
    final subId = s.allServers.where((r) => r.id == current).firstOrNull?.subscriptionId;
    final sub = subId == null ? null : s.subscriptions.where((x) => x.id == subId).firstOrNull;
    if (sub == null || !sub.failover) return null;
    final live = servers.liveIds.toSet();
    final others = [
      for (final r in s.bySubscription[subId] ?? const <ServerRow>[])
        if (live.contains(r.id)) r,
    ];
    if (others.length < 2) return null;
    final order = planFailover(
      chosenId: current,
      others: others,
      health: ref.read(healthProvider),
      failures: _failures,
      now: DateTime.now(),
      maxAttempts: ref.read(failoverSettingsProvider).maxAttempts,
    );
    return (current: current, order: order);
  }

  /// Tries the servers of [plan] one at a time, never in parallel. Each attempt is a real request
  /// through the tunnel with its own timeout. Stops at the first success and makes that server the
  /// chosen one, so Home shows the server that actually connected.
  Future<IpInfo?> _tryFailover(
    IpChecker ip,
    ({int current, List<int> order}) plan, {
    required int gen,
    Duration initialSettle = Duration.zero,
  }) async {
    final servers = ref.read(serversProvider.notifier);
    final health = ref.read(healthProvider.notifier);
    final timeout = ref.read(failoverSettingsProvider).attemptTimeout;
    final all = ref.read(serversProvider).allServers;
    String? nameOf(int id) => all.where((r) => r.id == id).firstOrNull?.name;
    final startName = nameOf(plan.current) ?? state.profileName;
    final liveIds = servers.liveIds;
    var inCore = plan.current; // the server the running core uses right now
    for (final id in plan.order) {
      if (gen != _healthGen || state.state != TunnelState.connected) return null;
      final switched = id != inCore;
      if (switched) {
        try {
          await _platform.selectOutbound(group: proxyTag, tag: serverTag(liveIds.indexOf(id)));
        } on Object {
          return null; // the core cannot switch: give up honestly
        }
        inCore = id;
        unawaited(_log('failover: $startName -> ${nameOf(id)}'));
        state = state.copyWith(profileName: nameOf(id), fallbackFrom: startName);
      }
      _tried++;
      // The server the user picked gets a patient first try (with transient socket-reset retries and
      // HTTP 204 connectivity fallback) so reconnecting to a working server never triggers a false failover.
      final isChosen = id == plan.current;
      final wait = isChosen && timeout < _chosenMinWait ? _chosenMinWait : timeout;
      final settle = switched ? const Duration(milliseconds: 300) : initialSettle;
      final info = await _probeServer(ip, budget: wait, isChosen: isChosen, gen: gen, settle: settle);
      if (gen != _healthGen || state.state != TunnelState.connected) return null;
      if (info != null) {
        await health.recordOk(id);
        _failures.ok(id);
        if (id != plan.current) await servers.adoptFallback(id);
        return info;
      }
      await health.recordFail(id);
      _failures.fail(id, DateTime.now());
    }
    return null;
  }

  /// True while connect() prepares (permission, IP before, rule files) and the core has not been
  /// asked to start yet: a disconnect in this window just cancels (nothing to stop natively).
  bool _preparing = false;
  bool _cancelled = false;

  Future<void> connect() async {
    if (state.state == TunnelState.connecting || state.state == TunnelState.connected) return;
    _preparing = true;
    _cancelled = false;
    try {
      await _connect();
    } finally {
      _preparing = false;
    }
  }

  /// Records the address the world saw BEFORE the tunnel. Only while still connecting: once the tunnel is up a late
  /// answer could be the tunnel's own address.
  Future<void> _rememberIpBefore(Future<IpInfo?> pending) async {
    try {
      final info = await pending;
      if (info != null && state.state == TunnelState.connecting) state = state.copyWith(ipBefore: info.ip);
    } on Object {
      // best effort
    }
  }

  /// Lets the "IP before" answer arrive if it is quick, but never holds the core back for more than a moment.
  static const _ipBeforeGrace = Duration(milliseconds: 1500);

  Future<void> _briefWait(Future<IpInfo?> pending) async {
    try {
      await pending.timeout(_ipBeforeGrace);
    } on Object {
      // slow or failed: carry on, the answer is recorded when it comes (while still connecting)
    }
  }

  /// After each wait in [_connect]: the user pressed disconnect meanwhile.
  bool _abort() {
    if (!_cancelled) return false;
    unawaited(_log('connect cancelled by the user'));
    return true;
  }

  Future<void> _connect() async {
    final plan = await ref.read(serversProvider.notifier).tunnelPlan();
    if (plan == null) {
      state = TunnelStatus(error: TunnelErrors.noProfile, ipBefore: state.ipBefore);
      return;
    }
    final name = plan.name;
    _go(TunnelStatus(state: TunnelState.connecting, profileName: name, ipBefore: state.ipBefore));
    final allowed = await _platform.prepare();
    if (_abort()) return;
    if (!allowed) {
      state = TunnelStatus(error: TunnelErrors.permissionDenied, profileName: name, ipBefore: state.ipBefore);
      return;
    }
    // Public IP BEFORE the tunnel (best effort, reported as unknown if it fails). It is asked while the rest of
    // the preparation runs and the core is never made to wait for it for long (it used to hold the start back up
    // to 4 s on a slow network).
    final beforeLookup = ref.read(ipCheckerProvider).lookup(timeout: const Duration(seconds: 4));
    unawaited(_rememberIpBefore(beforeLookup));
    final logs = await ref.read(appLogsProvider.future);
    await logs?.trim();
    _coreLogFrom = await logs?.coreLength() ?? 0;
    final kinds = plan.specs.map((s) => s.protocolLabel).toSet().take(4).join(', ');
    _planHasWireGuard = plan.specs.any((s) => s.protocol == 'wireguard');
    await _log('connect: "$name" · ${plan.specs.length} server(s): $kinds');
    final pickedAt = plan.selectedIndex;
    await _log(
      pickedAt == null
          ? 'choice: automatic (fastest of ${plan.specs.length})'
          : 'choice: ${plan.specs[pickedAt].name} (${serverTag(pickedAt)}, ${plan.specs[pickedAt].host})',
    );
    // One line per server of the plan (diagnostics: which tag is which server; secrets are cut to 4 chars)
    for (var i = 0; i < plan.specs.length && i < 16; i++) {
      unawaited(_log('plan: ${serverTag(i)}${i == pickedAt ? ' *' : ''} ${_identityOf(plan.specs[i])}'));
    }
    try {
      // Unified engine resolution: sing-box, sing-box + Xray bridge, sing-box OpenVPN, or optional OpenVPN 3.
      final ovpnFlag = ref.read(openVpnFlagProvider);
      final hasOpenVpn = plan.specs.any((s) => s.protocol == 'openvpn');
      var ovpnAvailable = false;
      if (ovpnFlag && hasOpenVpn) {
        ovpnAvailable = (await _platform.engines())[engineOpenVpn] ?? false;
        if (_abort()) return;
      }
      final decision = UnifiedConnectionManager.resolve(
        plan.specs,
        openVpnNativeFlag: ovpnFlag,
        openVpnNativeAvailable: ovpnAvailable,
      );
      await _log('engine: ${decision.label}');
      if (decision.fallbackReason != null) {
        await _log('openvpn: staying on sing-box (${decision.fallbackReason})');
      }

      if (decision.kind == VpnEngineKind.openVpnNative) {
        final net = ref.read(netSettingsProvider);
        _engine = engineOpenVpn;
        await _log('openvpn: using the OpenVPN 3 engine');
        await _briefWait(beforeLookup);
        if (_abort()) return;
        _preparing = false; // from here on the native side owns the connection
        await _platform.start(
          config: buildOpenVpnRequest(
            plan.specs.single.withEngine(engineOpenVpn),
            net: NetOptions(settings: net),
            name: name,
            detailed: ref.read(advancedProvider).detailedLog,
          ),
          name: name,
          engine: engineOpenVpn,
        );
        ref.read(appliedNetProvider.notifier).set(net.encode());
        return;
      }

      _engine = engineSingBox;
      final bridge = await XrayBridge.allocate(plan.specs);
      final net = ref.read(netSettingsProvider);
      final needsLists = RouteConfig(
        NetOptions(settings: net),
        proxyTag: proxyTag,
        directTag: 'direct',
      ).ruleSetsUsed.isNotEmpty;
      final rulesDir = needsLists ? await prepareRuleFiles(_platform) : null;
      await _briefWait(beforeLookup);
      if (_abort()) return;
      _preparing = false; // from here on the native side owns the connection
      await _platform.start(
        config: buildTunnelConfig(
          plan.specs,
          selectedIndex: plan.selectedIndex,
          xray: bridge,
          net: NetOptions(
            settings: net,
            rulesDir: rulesDir,
            protocols: ref.read(protocolSettingsProvider),
            share: ref.read(shareProvider),
            delayUrl: ref.read(probeSettingsProvider).delayUrl,
          ),
          log: logs?.coreLogConfig(detailed: ref.read(advancedProvider).detailedLog),
        ),
        xray: buildXrayConfig(plan.specs, bridge),
        name: name,
      );
      ref.read(appliedNetProvider.notifier).set(net.encode());
    } on Object catch (e) {
      unawaited(_log('could not start: $e'));
      _go(
        TunnelStatus(
          state: TunnelState.failed,
          error: TunnelErrors.startFailed,
          errorDetail: e.toString(),
          profileName: name,
          ipBefore: state.ipBefore,
        ),
      );
    }
  }

  /// "name host:port protocol sni=… sid=… id=…xxxx" for the log: enough to tell servers that share a
  /// host apart, never the whole credential.
  static String _identityOf(ServerSpec s) {
    final o = s.outbound;
    final tls = o['tls'];
    final sni = tls is Map ? tls['server_name'] : null;
    final reality = tls is Map ? tls['reality'] : null;
    final sid = reality is Map ? reality['short_id'] : null;
    final cred = '${o['uuid'] ?? o['password'] ?? ''}';
    final tail = cred.length >= 4 ? cred.substring(cred.length - 4) : '';
    return '${s.name} ${s.host}:${s.port} ${s.protocol}${s.engine == engineXray ? '/xray' : ''}'
        '${sni == null ? '' : ' sni=$sni'}${sid == null ? '' : ' sid=$sid'}${tail.isEmpty ? '' : ' id=…$tail'}';
  }

  /// Stops the tunnel and connects again with the current server choice (e.g. another group).
  Future<void> reconnect() async {
    if (state.state == TunnelState.connecting) return; // the new choice will be used next time
    if (state.state != TunnelState.connected) return;
    _reconnectPending = true;
    await disconnect();
  }

  bool _reconnectPending = false;
  Timer? _liveTimer;
  ConnectionWatchdog? _watchdog;

  /// Handles a silent mid-session drop detected by [ConnectionWatchdog]: attempts seamless
  /// subscription Auto-Failover first, otherwise triggers a clean reconnect.
  Future<void> _handleSilentDrop() async {
    if (state.state != TunnelState.connected || _checking) return;
    final gen = ++_healthGen;
    _checking = true;
    try {
      await _log('watchdog: tunnel stopped responding; starting recovery');
      final plan = await _failoverPlan();
      if (plan != null && gen == _healthGen && state.state == TunnelState.connected) {
        final info = await _tryFailover(ref.read(ipCheckerProvider), plan, gen: gen);
        if (info != null && gen == _healthGen && state.state == TunnelState.connected) {
          final hasIp = info.ip.isNotEmpty;
          await _log('watchdog: recovered via failover (${info.country ?? 'via 204'})');
          state = state.copyWith(
            verified: true,
            ipAfter: hasIp ? info.ip : null,
            countryAfter: info.country,
          );
          if (!hasIp) unawaited(refreshExit());
          return;
        }
      }
      if (gen == _healthGen && state.state == TunnelState.connected) {
        await _log('watchdog: reconnecting active tunnel');
        await reconnect();
      }
    } finally {
      if (gen == _healthGen) _checking = false;
    }
  }

  /// While connected (and verified): asks the core every few seconds which server the automatic
  /// group is using, and runs a lightweight foreground watchdog for silent-drop recovery.
  void _watchLive(TunnelStatus? prev, TunnelStatus next) {
    final servers = ref.read(serversProvider.notifier);
    if (next.state == TunnelState.connected && next.verified && !(prev?.verified ?? false)) {
      _liveTimer?.cancel();
      unawaited(servers.refreshLiveAuto());
      _liveTimer = Timer.periodic(const Duration(seconds: 15), (_) {
        // nothing to refresh for a screen nobody sees: no work while the app is in the background
        if (ref.read(appForegroundProvider)) unawaited(servers.refreshLiveAuto());
      });
      _watchdog?.stop();
      _watchdog = ConnectionWatchdog(
        shouldCheck: () =>
            ref.read(appForegroundProvider) && state.state == TunnelState.connected && state.verified && !_checking,
        probe: () async {
          final checker = ref.read(ipCheckerProvider);
          final info = await checker.lookup(timeout: const Duration(seconds: 6));
          if (info != null) {
            if (state.state == TunnelState.connected && info.ip != state.ipAfter) {
              state = state.copyWith(ipAfter: info.ip, countryAfter: info.country);
            }
            return true;
          }
          if (checker is UrlIpChecker) {
            final ms = await measureDelay(
              ref.read(probeSettingsProvider).delayUrl,
              timeout: const Duration(seconds: 5),
            );
            return ms != null;
          }
          return false;
        },
        onStalled: _handleSilentDrop,
      )..start();
    } else if (next.state != TunnelState.connected && prev?.state == TunnelState.connected) {
      _liveTimer?.cancel();
      _liveTimer = null;
      _watchdog?.stop();
      _watchdog = null;
      servers.clearLive();
    }
    if (next.state == TunnelState.failed) _reconnectPending = false;
    final stopped = next.state == TunnelState.disconnected || (next.state == TunnelState.failed && !_blocking);
    if (stopped && ref.read(appliedNetProvider) != null) ref.read(appliedNetProvider.notifier).set(null);
    if (next.state == TunnelState.disconnected && _reconnectPending) {
      _reconnectPending = false;
      Future.microtask(connect);
    }
  }

  /// True while the kill switch keeps a dead tunnel up (traffic blocked).
  bool _blocking = false;

  bool get blocking => _blocking;

  Future<void> disconnect() async {
    if (state.state == TunnelState.failed) {
      final wasBlocking = _blocking;
      _blocking = false;
      state = TunnelStatus(profileName: state.profileName, ipBefore: state.ipBefore);
      if (wasBlocking) await _platform.stop();
      return;
    }
    if (state.state != TunnelState.connected && state.state != TunnelState.connecting) return;
    if (_preparing) {
      // the core was not asked to start yet: cancel, there is nothing to stop
      _cancelled = true;
      _reconnectPending = false;
      _go(TunnelStatus(state: TunnelState.disconnected, profileName: state.profileName, ipBefore: state.ipBefore));
      return;
    }
    _healthGen++;
    resetPingClient();
    _go(state.copyWith(state: TunnelState.disconnecting));
    _armStopWatchdog();
    await _platform.stop();
  }

  /// How long "disconnecting" may last before the app asks the phone for the real state.
  static const stopWatchdog = Duration(seconds: 10);
  Timer? _stopTimer;

  void _armStopWatchdog() {
    _stopTimer?.cancel();
    _stopTimer = Timer(stopWatchdog, () => unawaited(_resync()));
  }

  /// "Disconnecting" took too long (or the user tapped again): read the real native state.
  /// Never leaves the button dead: if the tunnel is gone, show it; if not, ask it to stop again.
  Future<void> _resync() async {
    if (state.state != TunnelState.disconnecting) return;
    Map<String, Object?> snap;
    try {
      snap = await _platform.snapshot();
    } on Object {
      snap = const {'state': 'disconnected'};
    }
    final native = tunnelStateFromName(snap['state'] as String?);
    unawaited(_log('disconnect watchdog: native state is ${native.name}'));
    if (native == TunnelState.connected || native == TunnelState.connecting) {
      _armStopWatchdog();
      await _platform.stop();
    } else {
      _blocking = false;
      state = TunnelStatus(profileName: state.profileName, ipBefore: state.ipBefore);
    }
  }

  /// One tap on the floating connect button.
  Future<void> toggle() => switch (state.state) {
    TunnelState.failed when _blocking => disconnect(),
    TunnelState.disconnected || TunnelState.failed => connect(),
    TunnelState.connected || TunnelState.connecting => disconnect(),
    // a second tap while stuck: check the real state at once (the button is never dead)
    TunnelState.disconnecting => _resync(),
  };
}

final tunnelProvider = NotifierProvider<TunnelController, TunnelStatus>(TunnelController.new);
