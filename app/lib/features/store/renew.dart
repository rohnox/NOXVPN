import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/servers/server_repository.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/store/store_controller.dart';
import 'store_screen.dart';

/// "Renew" for a subscription that our shop sold; null for any other subscription.
VoidCallback? renewAction(BuildContext context, WidgetRef ref, SubscriptionRow sub) {
  final group = ref.watch(renewableProvider).value?[sub.id];
  if (group == null) return null;
  return () async {
    final url = await ref.read(serverRepositoryProvider).subscriptionUrl(sub.id);
    if (url != null && context.mounted) {
      await StoreScreen.open(context, renewUrl: url, renewGroup: group, renewName: sub.name);
    }
  };
}
