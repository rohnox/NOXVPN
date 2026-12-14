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
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/nox_motion.dart';
import '../../ui/widgets.dart';
import '../servers/server_badges.dart' show coreLabelFor;
import 'config_box.dart' show configBoxCountry;
import 'quick_server_sheet.dart';

/// Compact, theme-synced config card on Home:
/// - Neat, crisp 4:3 rounded country flag tile (zero zoom/cropping so every flag is unmistakable)
/// - Single-line server title + single-line protocol/IP metadata
/// - Theme-matched server-switcher button (`Icons.swap_horiz_rounded`) opening [showQuickServerSheet]
class ConnectionHeroCard extends ConsumerWidget {
  const ConnectionHeroCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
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
        ? t.a2
        : const Color(0xFF34D399);

    final r = BorderRadius.circular(24);

    return DecoratedBox(
      key: const Key('home-hero-card'),
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          const BoxShadow(color: Color(0x99020614), blurRadius: 24, offset: Offset(0, 10)),
          if (connected) const BoxShadow(color: Color(0x2210B981), blurRadius: 20),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Material(
          color: t.card.withValues(alpha: .88),
          child: InkWell(
            borderRadius: r,
            onTap: () => unawaited(showQuickServerSheet(context)),
            child: Container(
              constraints: const BoxConstraints(minHeight: 74),
              decoration: BoxDecoration(
                borderRadius: r,
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    Color.alphaBlend(
                      (connected ? const Color(0xFF10B981) : t.a3).withValues(alpha: .11),
                      t.card,
                    ).withValues(alpha: .94),
                    t.card.withValues(alpha: .88),
                  ],
                ),
                border: Border.all(
                  color: connected ? const Color(0x6610B981) : Colors.white.withValues(alpha: .09),
                  width: 1,
                ),
              ),
              padding: const EdgeInsetsDirectional.fromSTEB(12, 11, 12, 11),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    top: -11,
                    left: 0,
                    right: 0,
                    child: NoxSpecularHighlight(opacity: 0.24),
                  ),
                  Row(
                children: [
                  // Compact, un-zoomed 4:3 country flag tile
                  _CompactFlagTile(cc: cc, tokens: t, connected: connected),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 7.5,
                              height: 7.5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: dotColor,
                                boxShadow: [BoxShadow(color: dotColor.withValues(alpha: .85), blurRadius: 7)],
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: ThemeTokens.text,
                                  fontSize: 13.8,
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
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .07),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(color: Colors.white.withValues(alpha: .09)),
                                ),
                                child: Text(
                                  proto,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: t.tx2,
                                    fontSize: 10,
                                    height: 1.2,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            if (showIp && ip != null) ...[
                              const SizedBox(width: 6),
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
                                    color: t.base.withValues(alpha: .58),
                                    borderRadius: BorderRadius.circular(7),
                                    border: Border.all(color: const Color(0x4010B981)),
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
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [t.btn1, t.btn2],
                      ),
                      border: Border.all(color: t.line2, width: 1.1),
                      boxShadow: [
                        BoxShadow(color: t.glow2, blurRadius: 10, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Icon(
                      Icons.swap_horiz_rounded,
                      size: 20,
                      color: t.btx,
                    ),
                  ),
                ],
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

class _CompactFlagTile extends StatelessWidget {
  const _CompactFlagTile({required this.cc, required this.tokens, required this.connected});

  final String? cc;
  final ThemeTokens tokens;
  final bool connected;

  @override
  Widget build(BuildContext context) {
    final code = cc;
    return Container(
      width: 48,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: tokens.base.withValues(alpha: .72),
        border: Border.all(
          color: connected ? const Color(0x6634D399) : tokens.line2,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: connected ? const Color(0x3310B981) : tokens.glow2,
            blurRadius: 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: code != null
            ? SvgPicture.asset(
                'assets/flags/${code.toLowerCase()}.svg',
                width: 48,
                height: 36,
                fit: BoxFit.cover,
                placeholderBuilder: (_) => Center(
                  child: Icon(Icons.public_rounded, size: 20, color: tokens.a2),
                ),
              )
            : Center(
                child: Icon(Icons.public_rounded, size: 20, color: tokens.a2),
              ),
      ),
    );
  }
}
