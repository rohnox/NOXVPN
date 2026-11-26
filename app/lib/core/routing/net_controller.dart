import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';
import '../tunnel/tunnel_platform.dart';
import 'net_settings.dart';
import 'route_config.dart';
import 'rule_lists.dart';

const _kNet = 'net.v1';

/// Routing / DNS / connection settings, saved on every change.
class NetSettingsController extends Notifier<NetSettings> {
  @override
  NetSettings build() => NetSettings.decode(ref.read(settingsRepositoryProvider).get(_kNet));

  Future<void> update(NetSettings Function(NetSettings) change) async {
    state = change(state);
    await ref.read(settingsRepositoryProvider).set(_kNet, state.encode());
  }

  Future<void> updateProfile(RoutingProfile Function(RoutingProfile) change) =>
      update((s) => s.withProfile(change(s.profile)));

  Future<void> reset() => update((_) => const NetSettings());
}

final netSettingsProvider = NotifierProvider<NetSettingsController, NetSettings>(NetSettingsController.new);

/// The settings the running tunnel was started with (null = not connected). When they differ from
/// the current ones the UI offers "reconnect to apply".
class AppliedNet extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? v) => state = v;
}

final appliedNetProvider = NotifierProvider<AppliedNet, String?>(AppliedNet.new);

/// The lists shipped in assets/rules, parsed for "why?".
final ruleListsProvider = FutureProvider<RuleLists>((ref) async {
  final out = <String, RuleList>{};
  for (final tag in ruleSetFiles) {
    out[tag] = RuleList.parse(await rootBundle.loadString('assets/rules/$tag.json'));
  }
  return RuleLists(out);
});

/// Copies the rule lists to the app's files folder for the core (once per list version).
/// Returns the folder, or null when there is no native side (tests, desktop).
Future<String?> prepareRuleFiles(TunnelPlatform platform, {AssetBundle? bundle}) async {
  final base = await platform.filesDir();
  if (base == null) return null;
  final dir = Directory('$base/rules');
  final marker = File('${dir.path}/VERSION');
  final ok =
      marker.existsSync() &&
      marker.readAsStringSync() == ruleListsVersion &&
      ruleSetFiles.every((t) => File('${dir.path}/$t.json').existsSync());
  if (!ok) {
    dir.createSync(recursive: true);
    final b = bundle ?? rootBundle;
    for (final t in ruleSetFiles) {
      final tmp = File('${dir.path}/$t.json.tmp');
      tmp.writeAsBytesSync((await b.load('assets/rules/$t.json')).buffer.asUint8List());
      tmp.renameSync('${dir.path}/$t.json');
    }
    marker.writeAsStringSync(ruleListsVersion);
  }
  return dir.path;
}
