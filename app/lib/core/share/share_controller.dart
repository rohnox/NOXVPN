import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/providers.dart';
import 'proxy_share.dart';

const _kShare = 'share.v1';

class ShareController extends Notifier<ShareSettings> {
  @override
  ShareSettings build() => ShareSettings.decode(ref.read(settingsRepositoryProvider).get(_kShare));

  Future<void> set(ShareSettings s) async {
    // a login is made the first time sharing is turned on with a password
    var next = s;
    if (next.auth && (next.user.isEmpty || next.pass.isEmpty)) {
      next = next.copyWith(user: 'u${randomToken(5)}', pass: randomToken(10));
    }
    await ref.read(settingsRepositoryProvider).set(_kShare, next.encode());
    state = next;
  }

  Future<void> newPassword() => set(state.copyWith(pass: randomToken(10)));
}

final shareProvider = NotifierProvider<ShareController, ShareSettings>(ShareController.new);
