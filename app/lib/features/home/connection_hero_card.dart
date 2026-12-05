import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/fab/fab_logic.dart' show PingClass, pingClassOf;
import '../../core/flags/country.dart';
import '../../core/format/formatters.dart';
import '../../core/probe/live_ping.dart';
import '../../core/servers/openvpn_core.dart';
import '../../core/servers/server_name.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/home_settings.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart' show tabular;
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';
import '../servers/server_badges.dart' show coreLabelFor;
import 'config_box.dart' show configBoxCountry;
import 'quick_server_sheet.dart';

/// Compact flat-flag server card matching the NOX flat-map design:
/// - Sharp flat real SVG country flag anchored on the end 66% of the card (all 250+ countries)
/// - Directional dark navy readability scrim (`#080D18` 96% -> 22%) for crisp text contrast
/// - Start side: glowing status dot + bold server name + protocol/core chip + copyable Exit IP
/// - End side: live frosted ping badge (synced with [activePingProvider]) + quick-switch chevron
/// - Tap anywhere on the card to open [showQuickServerSheet]
class ConnectionHeroCard extends ConsumerWidget {
  const ConnectionHeroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final status = ref.watch(tunnelProvider);
    final s = ref.watch(serversProvider);
    final activePing = ref.watch(activePingProvider);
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
    const dash = '—';

    final rowMs = (row?.lastDelayMs != null && row!.lastDelayMs! > 0)
        ? row.lastDelayMs
        : ((row?.lastTcpMs != null && row!.lastTcpMs! > 0) ? row.lastTcpMs : null);
    final ms = activePing.failed ? null : (activePing.validMs ?? rowMs);
    final pingText = activePing.busy
        ? '…'
        : activePing.failed
        ? dash
        : ms == null
        ? dash
        : l.serversMs(localizeDigits('$ms', lang, digits));
    final pingColor = activePing.busy
        ? const Color(0xFF7DD3FC)
        : activePing.failed
        ? ThemeTokens.err
        : ms == null
        ? const Color(0xFF94A3B8)
        : switch (pingClassOf(ms)) {
            PingClass.good => const Color(0xFF34D399),
            PingClass.medium => ThemeTokens.warn,
            PingClass.bad => ThemeTokens.err,
          };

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
          BoxShadow(color: Color(0xD9000000), blurRadius: 28, offset: Offset(0, 12)),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Material(
          color: const Color(0xFF0A101E),
          child: InkWell(
            borderRadius: r,
            onTap: () => unawaited(showQuickServerSheet(context)),
            child: Stack(
              children: [
                // Flat real vector country flag layer anchored on the end 66% (left in RTL, right in LTR)
                if (cc != null)
                  Positioned.fill(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FractionallySizedBox(
                        widthFactor: 0.66,
                        heightFactor: 1,
                        child: Opacity(
                          opacity: 0.92,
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
                // Directional dark readability scrim over the flag
                const Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: [
                            Color(0xF5080D18),
                            Color(0xE0080D18),
                            Color(0x8F080D18),
                            Color(0x38080D18),
                          ],
                          stops: [0.0, 0.44, 0.72, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                // Crisp outer glass hairline border
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: r,
                        border: Border.all(
                          color: connected ? const Color(0x4710B981) : const Color(0x1FFFFFFF),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ),
                // Foreground content
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 13, 12, 13),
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
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      height: 1.25,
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
                                      color: const Color(0x8C000000),
                                      borderRadius: BorderRadius.circular(7),
                                      border: Border.all(color: const Color(0x1AFFFFFF)),
                                    ),
                                    child: Text(
                                      proto,
                                      maxLines: 1,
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
                                    child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            ip,
                                            style: const TextStyle(
                                              color: Color(0xE66EE7B7),
                                              fontSize: 10.5,
                                              height: 1.2,
                                              fontWeight: FontWeight.w600,
                                              fontFeatures: tabular,
                                            ),
                                          ),
                                          const SizedBox(width: 3),
                                          const Icon(Icons.copy_rounded, size: 10.5, color: Color(0xB36EE7B7)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // End controls: live ping badge + quick-switch chevron
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            key: const Key('hero-ping-cell'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => unawaited(ref.read(activePingProvider.notifier).measure()),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xA6000000),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: pingColor.withValues(alpha: .35)),
                              ),
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  pingText,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: pingColor,
                                    fontSize: 11.5,
                                    height: 1.15,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: tabular,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0x80000000),
                              border: Border.all(color: const Color(0x26FFFFFF)),
                            ),
                            child: Icon(
                              rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
