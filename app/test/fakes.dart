import 'dart:async';

import 'package:vpn_app/core/device/device_identity.dart';
import 'package:vpn_app/core/security/secret_store.dart';
import 'package:vpn_app/core/servers/subscription.dart';
import 'package:vpn_app/core/tunnel/tunnel_platform.dart';

/// Test double for the native tunnel. Tests push native events with [emit].
class FakeTunnelPlatform implements TunnelPlatform {
  final _events = StreamController<Map<String, Object?>>.broadcast();
  bool allowVpn = true;
  bool failStart = false;
  final calls = <String>[];
  String? lastConfig;
  String? lastProbeConfig;

  /// tag -> delay returned by [probe].
  Map<String, int> probeResult = const {};

  void emit(String state, {String? error, int? up, int? down, String? engine, String? errorCode, bool? fullTunnel}) =>
      _events.add({
        'state': state,
        'engine': ?engine,
        'fullTunnel': ?fullTunnel,
        'errorCode': ?errorCode,
        'error': error,
        'profileName': 'test',
        'connectedAt': DateTime(2026, 11, 17, 12).millisecondsSinceEpoch,
        'uplinkTotal': ?up,
        'downlinkTotal': ?down,
        'trafficAvailable': up != null,
      });

  /// When set, [prepare] waits for it (to press disconnect while the app is still preparing).
  Completer<void>? holdPrepare;

  /// What [snapshot] reports as the native state.
  String nativeState = 'disconnected';

  @override
  Future<bool> prepare() async {
    calls.add('prepare');
    await holdPrepare?.future;
    return allowVpn;
  }

  @override
  Future<void> start({required String config, required String name, String? xray, String? engine}) async {
    calls.add('start');
    lastConfig = config;
    lastXray = xray;
    lastEngine = engine;
    if (failStart) throw Exception('boom');
  }

  /// The engine of the last start (null = the call did not name one = sing-box).
  String? lastEngine;

  /// What [engines] answers (the optional native engines of this "build").
  Map<String, bool> availableEngines = const {};

  @override
  Future<Map<String, bool>> engines() async {
    calls.add('engines');
    return availableEngines;
  }

  String? lastXray;
  String? lastProbeXray;

  /// What groupSelected answers, and the selectOutbound calls received.
  String? liveSelected;
  final selects = <String>[];

  @override
  Future<void> selectOutbound({required String group, required String tag}) async {
    calls.add('select:$group=$tag');
    selects.add('$group=$tag');
  }

  @override
  Future<String?> groupSelected(String group) async => liveSelected;

  @override
  Future<void> stop() async => calls.add('stop');

  @override
  Future<Map<String, Object?>> snapshot() async => {'state': nativeState};

  @override
  Future<Map<String, int>> probe({String? config, String? xray, required String group, int timeoutMs = 15000}) async {
    calls.add('probe:$group');
    lastProbeConfig = config;
    lastProbeXray = xray;
    return probeResult;
  }

  @override
  Stream<Map<String, Object?>> get events => _events.stream;

  /// What [filesDir] answers (null = no native side, like on desktop).
  String? files;
  List<AppInfo> apps = const [];

  @override
  Future<String?> filesDir() async => files;

  @override
  Future<List<AppInfo>> listApps() async => apps;

  @override
  Future<bool> openVpnSettings() async {
    calls.add('vpnSettings');
    return true;
  }

  /// Every pace the app asked the core to report traffic at (null = stopped), in order.
  final statsIntervals = <Duration?>[];

  @override
  Future<void> setStatsInterval(Duration? every) async => statsIntervals.add(every);
}

class FakeIpChecker implements IpChecker {
  FakeIpChecker(this.answers);

  /// Answers returned one after another; null = the request failed.
  final List<IpInfo?> answers;
  int calls = 0;

  /// The timeout of every lookup, in order.
  final timeouts = <Duration>[];

  @override
  Future<IpInfo?> lookup({Duration timeout = const Duration(seconds: 8)}) async {
    timeouts.add(timeout);
    final a = calls < answers.length ? answers[calls] : null;
    calls++;
    return a;
  }
}

/// Subscription "panel" for tests: returns [responses] one after another (an exception = failure).
class FakeFetcher implements SubscriptionFetcher {
  FakeFetcher([List<Object> responses = const []]) : _responses = List.of(responses);

  final List<Object> _responses;
  int calls = 0;

  @override
  Future<FetchedSubscription> fetch(String url) async {
    calls++;
    if (_responses.isEmpty) throw const SubscriptionFetchException('network');
    final r = _responses.length == 1 ? _responses.first : _responses.removeAt(0);
    if (r is SubscriptionFetchException) throw r;
    return r as FetchedSubscription;
  }
}

/// A phone that answers with fixed facts (no native side in tests).
class FakeDevicePlatform implements DevicePlatform {
  FakeDevicePlatform({this.rawId = 'a1b2c3d4e5f60718', this.model = 'Pixel 7', this.osVersion = '14'});

  String? rawId;
  final String model;
  final String osVersion;
  int calls = 0;

  @override
  Future<DeviceFacts> facts() async {
    calls++;
    return DeviceFacts(rawId: rawId, model: model, osVersion: osVersion);
  }
}

/// A device identity over [secrets] (a fresh in-memory store by default) and a fake phone.
DeviceIdentity testIdentity([SecretStore? secrets, FakeDevicePlatform? platform]) => DeviceIdentity(
  platform: platform ?? FakeDevicePlatform(),
  secrets: secrets ?? MemorySecretStore(),
  salt: 'test-salt',
  appVersion: () async => '1.2.3',
);
