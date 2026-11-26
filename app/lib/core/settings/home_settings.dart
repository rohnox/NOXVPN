import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

const _kShowIp = 'home.showIp';
const _kGlobeStyle = 'home.globeStyle';

/// Whether Home's config box shows the exit IP (default on). The IP is tap-to-copy.
class ShowExitIp extends Notifier<bool> {
  @override
  bool build() => ref.read(settingsRepositoryProvider).get(_kShowIp) != '0';

  Future<void> set({required bool on}) async {
    state = on;
    await ref.read(settingsRepositoryProvider).set(_kShowIp, on ? '1' : '0');
  }
}

final showExitIpProvider = NotifierProvider<ShowExitIp, bool>(ShowExitIp.new);

/// The look of the globe. Only "dots" exists today; "night" (a realistic night-satellite style) is a
/// planned option. The value is stored so the setting is ready, there is no switch for it yet.
enum GlobeStyle { dots }

class GlobeStyleController extends Notifier<GlobeStyle> {
  @override
  GlobeStyle build() =>
      GlobeStyle.values.where((s) => s.name == ref.read(settingsRepositoryProvider).get(_kGlobeStyle)).firstOrNull ??
      GlobeStyle.dots;

  Future<void> set(GlobeStyle style) async {
    state = style;
    await ref.read(settingsRepositoryProvider).set(_kGlobeStyle, style.name);
  }
}

final globeStyleProvider = NotifierProvider<GlobeStyleController, GlobeStyle>(GlobeStyleController.new);
