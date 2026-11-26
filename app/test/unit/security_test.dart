import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vpn_app/core/security/device_security.dart';
import 'package:vpn_app/core/settings/providers.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';

import '../helpers.dart';

class FakeDevice implements DevicePlatform {
  bool secure = true;
  bool answer = true;
  final calls = <String>[];

  @override
  Future<bool> authenticate(String title) async {
    calls.add('auth');
    return answer;
  }

  @override
  Future<bool> deviceSecure() async => secure;

  @override
  Future<void> secureScreen(bool on) async => calls.add('screen:$on');

  @override
  Future<void> setConnectOnBoot(bool on) async => calls.add('boot:$on');
}

void main() {
  Future<(ProviderContainer, FakeDevice)> make([Map<String, String> s = const {}]) async {
    final dev = FakeDevice();
    final c = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(await memorySettings(s)),
        devicePlatformProvider.overrideWithValue(dev),
      ],
    );
    addTearDown(c.dispose);
    return (c, dev);
  }

  test('app lock needs a phone screen lock and one successful check', () async {
    final (c, dev) = await make();
    final ctl = c.read(securityProvider.notifier);
    dev.secure = false;
    expect(await ctl.setAppLock(true, 't'), isFalse);
    dev.secure = true;
    dev.answer = false;
    expect(await ctl.setAppLock(true, 't'), isFalse);
    expect(c.read(securityProvider).appLock, isFalse);
    dev.answer = true;
    expect(await ctl.setAppLock(true, 't'), isTrue);
    expect(c.read(securityProvider).appLock, isTrue);
    expect(await ctl.setAppLock(false, 't'), isTrue); // turning off needs no check
  });

  test('screenshot blocking and boot connect reach the phone and are kept', () async {
    final (c, dev) = await make();
    await c.read(securityProvider.notifier).setSecureScreen(true);
    await c.read(securityProvider.notifier).setConnectOnBoot(true);
    expect(dev.calls, ['screen:true', 'boot:true']);
    final settings = c.read(settingsRepositoryProvider);
    final (c2, dev2) = await make({'sec.screen': settings.get('sec.screen')!, 'sec.boot': settings.get('sec.boot')!});
    expect(c2.read(securityProvider).secureScreen, isTrue);
    expect(c2.read(securityProvider).connectOnBoot, isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(dev2.calls, ['screen:true']); // re-applied at start
  });

  testWidgets('locked app shows only the lock screen until the check passes', (tester) async {
    final dev = FakeDevice()..answer = false;
    final s = await tester.runAsync(
      () => memorySettings({SettingsRepository.kLocale: 'en', SettingsRepository.kOnboarded: '1', 'sec.lock': '1'}),
    );
    await tester.pumpWidget(
      testApp(
        s!,
        repo: (await tester.runAsync(memoryRepo))!,
        overrides: [devicePlatformProvider.overrideWithValue(dev)],
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('The app is locked'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    dev.answer = true;
    await tester.tap(find.text('Unlock'));
    await tester.pump();
    await tester.pump();
    expect(find.text('The app is locked'), findsNothing);
    expect(dev.calls.where((c) => c == 'auth'), hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });
}
