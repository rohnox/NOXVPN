import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/flags/country.dart';
import '../../core/servers/openvpn_core.dart';
import '../../core/servers/server_name.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/home_settings.dart';
import '../../core/theme/app_theme.dart' show tabular;
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';
import '../servers/server_badges.dart' show coreLabelFor;
import 'config_box.dart' show configBoxCountry;
import 'quick_server_sheet.dart';

/// Polished NOX flat-flag config card:
/// - Real bundled SVG flag smoothly feathered via [ShaderMask] on the end 62% (zero harsh cut)
/// - Balanced dark readability scrim so both flag colors and foreground text pop cleanly
/// - Single-line server title + single-line protocol/IP metadata (ping lives in the telemetry bar below)
/// - Prominent Indigo-glass server-switcher icon button (`Icons.swap_horiz_rounded`) opening
///   [showQuickServerSheet]
class ConnectionHeroCard extends ConsumerWidget {
  const ConnectionHeroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final status = ref.watch(tunnelProvider);
    final s = ref.watch(serversProvider);
    final showIp = ref.watch(showExitIpProvider);
    final row = s.selected ?? s.liveAuto;
    final connected = status.state == TunnelState.connected;
    final connecting = status.state == TunnelState.connecting || status.state == TunnelState.disconnecting;
    final checked = connected && status.verified;
    final country = configBoxCountry(serverName: row?.name, checked: checked, exitCountry: status.countryAfter);
    final cc = flagCode(country);

    final groupName = switch (s.group) {
      AllGroup() => l.serversAllGroup,
      ManualGroup() => l.serversManualGroup,
      ProfilesGroup() => l.serversFilesGroup,
      SubscriptionGroup() => s.activeSubscription?.name ?? l.serversManualGroup,
    };

    final title = row != null ? cleanServerName(row.name) : l.homeAutoServer(groupName);
    final proto = row == null
        ? l.serversAuto
        : [
            row.protocol.toUpperCase(),
            coreLabelFor(row, openvpnCore: ref.watch(openVpnCoreVisibleProvider)),
          ].join(' · ');

    final ip = checked ? status.ipAfter : null;

    final dotColor = connected
        ? const Color(0xFF34D399)
        : connecting
        ? const Color(0xFF818CF8)
        : const Color(0xFF34D399);

    final rtl = Directionality.of(context) == TextDirection.rtl;
    final r = BorderRadius.circular(22);

    return DecoratedBox(
      key: const Key('home-hero-card'),
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [
          BoxShadow(color: Color(0xD9000000), blurRadius: 28, offset: Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Material(
          color: const Color(0xFF0B111E),
          child: InkWell(
            borderRadius: r,
            onTap: () => unawaited(showQuickServerSheet(context)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 74),
              child: Stack(
                children: [
                  // Smoothly feathered real SVG flag on the end 62% (zero harsh seam)
                  if (cc != null)
                    Positioned.fill(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FractionallySizedBox(
                          widthFactor: 0.62,
                          heightFactor: 1,
                          child: ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (bounds) => LinearGradient(
                              begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
                              end: rtl ? Alignment.centerLeft : Alignment.centerRight,
                              colors: const [
                                Color(0x00FFFFFF),
                                Color(0x47FFFFFF),
                                Color(0xB8FFFFFF),
                                Color(0xEBFFFFFF),
                              ],
                              stops: const [0.0, 0.28, 0.68, 1.0],
                            ).createShader(bounds),
                            child: SvgPicture.asset(
                              'assets/flags/${cc.toLowerCase()}.svg',
                              fit: BoxFit.cover,
                              placeholderBuilder: (_) => const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.centerStart,
                            end: AlignmentDirectional.centerEnd,
                            colors: [Color(0xFF0B111E), Color(0xFF151C36)],
                          ),
                        ),
                      ),
                    ),
                  // Subtle dark glass readability veil keeping both text and flag crisp
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.centerStart,
                            end: AlignmentDirectional.centerEnd,
                            colors: [
                              Color(0xD9080D18),
                              Color(0xB3080D18),
                              Color(0x59080D18),
                              Color(0x38080D18),
                            ],
                            stops: [0.0, 0.45, 0.78, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Crisp outer hairline border
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: r,
                          border: Border.all(
                            color: connected ? const Color(0x5210B981) : const Color(0x22FFFFFF),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Foreground content: server title & metadata + clean Indigo server-switch icon
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: dotColor,
                                      boxShadow: [BoxShadow(color: dotColor.withValues(alpha: .85), blurRadius: 8)],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      title,
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        height: 1.2,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0x99050812),
                                        borderRadius: BorderRadius.circular(7),
                                        border: Border.all(color: const Color(0x1FFFFFFF)),
                                      ),
                                      child: Text(
                                        proto,
                                        maxLines: 1,
                                        softWrap: false,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0xFFE2E8F0),
                                          fontSize: 10,
                                          height: 1.2,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (showIp && ip != null) ...[
                                    const SizedBox(width: 7),
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        unawaited(Clipboard.setData(ClipboardData(text: ip)));
                                        ScaffoldMessenger.maybeOf(context)
                                          ?..hideCurrentSnackBar()
                                          ..showSnackBar(SnackBar(content: Text(l.cfgCopied)));
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: const Color(0x8C050812),
                                          borderRadius: BorderRadius.circular(7),
                                          border: Border.all(color: const Color(0x3310B981)),
                                        ),
                                        child: Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                ip,
                                                maxLines: 1,
                                                softWrap: false,
                                                style: const TextStyle(
                                                  color: Color(0xFF6EE7B7),
                                                  fontSize: 10,
                                                  height: 1.2,
                                                  fontWeight: FontWeight.w700,
                                                  fontFeatures: tabular,
                                                ),
                                              ),
                                              const SizedBox(width: 3),
                                              const Icon(Icons.copy_rounded, size: 10, color: Color(0xCC6EE7B7)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xC24F46E5), Color(0xC26D5CE8)],
                            ),
                            border: Border.all(color: const Color(0x99818CF8), width: 1.1),
                            boxShadow: const [
                              BoxShadow(color: Color(0x594F46E5), blurRadius: 10, offset: Offset(0, 2)),
                            ],
                          ),
                          child: const Icon(
                            Icons.swap_horiz_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
