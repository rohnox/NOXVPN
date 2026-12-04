import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/probe/live_ping.dart';
import '../../core/probe/probe_controller.dart';
import '../../core/servers/openvpn_core.dart';
import '../../core/servers/server_name.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/home_settings.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';
import '../flags/country_flag.dart';
import '../servers/server_badges.dart' show coreLabelFor;
import 'config_box.dart' show LiveDuration, configBoxCountry, formatDuration;
import 'quick_server_sheet.dart';

/// Refined NOX Connection Hero Card (252 dp tall, 26 dp radius):
/// - Real bundled SVG country flag blurred backdrop (for both connected exit country & selected server)
/// - Crisp directional deep-navy glass scrim ensuring >= 7:1 contrast on any flag
/// - Top row: frosted status pill + live tabular duration pill
/// - Middle: real SVG flag tile + bold server name + protocol/engine subtitle + copyable IP chip
/// - Bottom: 3-column frosted telemetry strip (Ping | Download | Upload)
class ConnectionHeroCard extends ConsumerStatefulWidget {
  const ConnectionHeroCard({super.key});

  @override
  ConsumerState<ConnectionHeroCard> createState() => _ConnectionHeroCardState();
}

class _ConnectionHeroCardState extends ConsumerState<ConnectionHeroCard> {
  int? _livePingMs;
  bool _pingBusy = false;

  Future<void> _measurePing() async {
    if (_pingBusy) return;
    setState(() => _pingBusy = true);
    final url = ref.read(probeSettingsProvider).delayUrl;
    final ms = await ref.read(delayProbeProvider)(url);
    if (!mounted) return;
    setState(() {
      _pingBusy = false;
      _livePingMs = ms ?? -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final status = ref.watch(tunnelProvider);
    final s = ref.watch(serversProvider);
    final showIp = ref.watch(showExitIpProvider);
    final row = s.selected ?? s.liveAuto;
    final connected = status.state == TunnelState.connected;
    final connecting = status.state == TunnelState.connecting || status.state == TunnelState.disconnecting;
    final checked = connected && status.verified;
    final country = configBoxCountry(serverName: row?.name, checked: checked, exitCountry: status.countryAfter);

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
    final subtitle = [?country, proto].join(' · ');

    final statusLabel = connected
        ? l.homeConnectedWord
        : connecting
        ? l.homeConnecting
        : l.homeDisconnectedWord;
    final statusDot = connected
        ? const Color(0xFF6EE7A8)
        : connecting
        ? ThemeTokens.aqua
        : const Color(0xFF94A3B8);

    final ip = checked ? status.ipAfter : null;
    const dash = '—';
    final live = checked && status.trafficAvailable;
    String rate(int v) => l.cfgPerSecond(formatBytes(v, lang: lang, digits: digits));

    final ms = connected ? (_livePingMs ?? row?.lastDelayMs ?? row?.lastTcpMs) : (row?.lastDelayMs ?? row?.lastTcpMs);
    final pingText = _pingBusy
        ? '…'
        : ms == null
        ? dash
        : ms < 0
        ? dash
        : l.serversMs(localizeDigits('$ms', lang, digits));
    final pingColor = ms == null || ms < 0
        ? ThemeTokens.muted
        : ms < 150
        ? ThemeTokens.ok
        : ms < 300
        ? ThemeTokens.warn
        : ThemeTokens.err;

    final r = BorderRadius.circular(26);
    return DecoratedBox(
      key: const Key('home-hero-card'),
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: (connected ? const Color(0xFF0EA5E9) : t.glow).withValues(alpha: connected ? .26 : .16),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          const BoxShadow(color: Color(0x66020614), blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: r,
            onTap: () => unawaited(showQuickServerSheet(context)),
            child: SizedBox(
              height: 252,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Real blurred SVG country flag backdrop + directional deep-blue glass scrim
                  CountryFlagBackdrop(countryCode: country, connected: connected),
                  // Crisp luminous glass border
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: r,
                        border: Border.all(
                          color: connected ? ThemeTokens.aqua.withValues(alpha: .5) : t.line2.withValues(alpha: .65),
                          width: 1.15,
                        ),
                      ),
                    ),
                  ),
                  // Foreground content
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: status glass pill (start) + duration pill (end)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                                decoration: BoxDecoration(
                                  color: connected ? const Color(0x3010B981) : const Color(0x24FFFFFF),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: connected ? const Color(0x666EE7A8) : const Color(0x2EFFFFFF),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: statusDot,
                                        boxShadow: connected
                                            ? [BoxShadow(color: statusDot.withValues(alpha: .8), blurRadius: 8)]
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        statusLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          height: 1.2,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0x1EFFFFFF),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: const Color(0x24FFFFFF)),
                              ),
                              child: DefaultTextStyle.merge(
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: tabular,
                                ),
                                child: LiveDuration(
                                  since: connected ? status.connectedAt : null,
                                  now: ref.watch(clockProvider),
                                  format: (d) => localizeDigits(formatDuration(d), lang, digits),
                                  placeholder: localizeDigits('00:00:00', lang, digits),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Row 2: Real flag tile + Server title + Protocol & IP
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CountryFlagTile(
                              countryCode: country,
                              width: 44,
                              height: 32,
                              radius: 10,
                              borderColor: connected ? ThemeTokens.aqua.withValues(alpha: .6) : const Color(0x40FFFFFF),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            height: 1.15,
                                            letterSpacing: -0.4,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0x24FFFFFF),
                                          border: Border.all(color: const Color(0x33FFFFFF)),
                                        ),
                                        child: const Icon(
                                          Icons.unfold_more_rounded,
                                          size: 17,
                                          color: Color(0xE6FFFFFF),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xD9F8FAFC),
                                            fontSize: 12.5,
                                            height: 1.2,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      if (showIp && ip != null) ...[
                                        const SizedBox(width: 8),
                                        GestureDetector(
                                          onTap: () {
                                            unawaited(Clipboard.setData(ClipboardData(text: ip)));
                                            ScaffoldMessenger.maybeOf(context)
                                              ?..hideCurrentSnackBar()
                                              ..showSnackBar(SnackBar(content: Text(l.cfgCopied)));
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0x28FFFFFF),
                                              borderRadius: BorderRadius.circular(99),
                                              border: Border.all(color: const Color(0x33FFFFFF)),
                                            ),
                                            child: Directionality(
                                              textDirection: TextDirection.ltr,
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    ip,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 11.5,
                                                      height: 1.2,
                                                      fontWeight: FontWeight.w700,
                                                      fontFeatures: tabular,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  const Icon(Icons.copy_rounded, size: 11.5, color: Color(0xCCF8FAFC)),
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
                          ],
                        ),
                        const Spacer(),
                        // Row 3: 3-column frosted telemetry strip (Ping | Download | Upload)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                          decoration: BoxDecoration(
                            color: const Color(0x22040A18),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0x29FFFFFF)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: connected ? _measurePing : null,
                                  child: _MetricCell(
                                    label: fa ? 'پینگ' : 'Ping',
                                    value: pingText,
                                    valueColor: connected ? pingColor : Colors.white,
                                  ),
                                ),
                              ),
                              Container(width: 1, height: 26, color: const Color(0x33FFFFFF)),
                              Expanded(
                                child: _MetricCell(
                                  label: fa ? '↓ دانلود' : '↓ Down',
                                  value: live ? rate(status.downlink) : (checked ? dash : rate(0)),
                                  valueColor: Colors.white,
                                ),
                              ),
                              Container(width: 1, height: 26, color: const Color(0x33FFFFFF)),
                              Expanded(
                                child: _MetricCell(
                                  label: fa ? '↑ آپلود' : '↑ Up',
                                  value: live ? rate(status.uplink) : (checked ? dash : rate(0)),
                                  valueColor: Colors.white,
                                ),
                              ),
                            ],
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

class _MetricCell extends StatelessWidget {
  const _MetricCell({required this.label, required this.value, required this.valueColor});

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xCCF8FAFC), fontSize: 11, height: 1.2, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              color: valueColor,
              fontSize: 14,
              height: 1.2,
              fontWeight: FontWeight.w800,
              fontFeatures: tabular,
            ),
          ),
        ),
      ],
    ),
  );
}
