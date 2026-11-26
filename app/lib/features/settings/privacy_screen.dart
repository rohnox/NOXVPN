import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/store/store_controller.dart';
import '../../ui/widgets.dart';

/// Settings > Security and privacy > "What the app stores and sends". The text may only claim shop
/// traffic while the shop can actually be used.
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return SubPage(
      title: l.aboutPrivacyTitle,
      children: [
        AppCard(
          child: Text(
            ref.watch(shopEnabledProvider) ? l.aboutPrivacyBody : l.aboutPrivacyBodyNoShop,
            key: const Key('about-privacy-body'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        AppCard(
          child: Text(
            l.aboutPrivacyDevice,
            key: const Key('about-privacy-device'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
