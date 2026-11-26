import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';

/// "Reconnect to apply": shown while connected with settings that changed since connecting.
class ReconnectBanner extends ConsumerWidget {
  const ReconnectBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final status = ref.watch(tunnelProvider);
    final applied = ref.watch(appliedNetProvider);
    final now = ref.watch(netSettingsProvider).encode();
    if (status.state != TunnelState.connected || applied == null || applied == now) return const SizedBox.shrink();
    return AppCard(
      highlighted: true,
      child: Row(
        children: [
          Icon(Icons.sync_problem_rounded, color: context.tokens.tx),
          const SizedBox(width: 10),
          Expanded(child: Text(l.netReconnectNeeded)),
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            child: PrimaryButton(
              small: true,
              label: l.netReconnect,
              onPressed: () => ref.read(tunnelProvider.notifier).reconnect(),
            ),
          ),
        ],
      ),
    );
  }
}

String modeTitle(AppLocalizations l, RoutingMode m) => switch (m) {
  RoutingMode.global => l.routingGlobal,
  RoutingMode.smart => l.routingSmart,
  RoutingMode.direct => l.routingDirect,
};

String modeBody(AppLocalizations l, RoutingMode m) => switch (m) {
  RoutingMode.global => l.routingGlobalBody,
  RoutingMode.smart => l.routingSmartBody,
  RoutingMode.direct => l.routingDirectBody,
};

String actionText(AppLocalizations l, RuleAction a) => switch (a) {
  RuleAction.proxy => l.ruleProxy,
  RuleAction.direct => l.ruleDirect,
  RuleAction.block => l.ruleBlock,
};

String ruleTypeText(AppLocalizations l, RuleType t) => switch (t) {
  RuleType.domain => l.ruleTypeDomain,
  RuleType.suffix => l.ruleTypeSuffix,
  RuleType.keyword => l.ruleTypeKeyword,
  RuleType.cidr => l.ruleTypeCidr,
  RuleType.iran => l.ruleTypeIran,
  RuleType.ads => l.ruleTypeAds,
};

String ruleTypeHint(AppLocalizations l, RuleType t) => switch (t) {
  RuleType.domain => 'example.com',
  RuleType.suffix => 'example.com',
  RuleType.keyword => 'google',
  RuleType.cidr => '5.160.0.0/14',
  RuleType.iran || RuleType.ads => '',
};

String ruleLabel(AppLocalizations l, RouteRule r) =>
    r.isList ? ruleTypeText(l, r.type) : '${ruleTypeText(l, r.type)}: ${r.value}';

BadgeTone actionTone(RuleAction a) => switch (a) {
  RuleAction.proxy => BadgeTone.accent,
  RuleAction.direct => BadgeTone.ok,
  RuleAction.block => BadgeTone.warn,
};

String profileName(AppLocalizations l, RoutingProfile p) => p.name.isEmpty ? l.routingDefaultProfile : p.name;
