import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';
import 'protocol_settings.dart';

const _kProto = 'proto.v1';

class ProtocolSettingsController extends Notifier<ProtocolSettings> {
  @override
  ProtocolSettings build() => ProtocolSettings.decode(ref.read(settingsRepositoryProvider).get(_kProto));

  Future<void> set(ProtocolSettings p) async {
    await ref.read(settingsRepositoryProvider).set(_kProto, p.encode());
    state = p;
  }
}

final protocolSettingsProvider = NotifierProvider<ProtocolSettingsController, ProtocolSettings>(
  ProtocolSettingsController.new,
);
