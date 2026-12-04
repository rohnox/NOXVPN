import 'dart:async';
import 'dart:ui' show ImageFilter;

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
import '../servers/server_badges.dart';
import 'config_box.dart' show LiveDuration, configBoxCountry, formatDuration;
import 'details_screen.dart';

/// Flag stripe palette for the blurred hero backdrop (ISO 3166-1 alpha-2).
List<Color>? _flagStripes(String? code) => switch (code?.toUpperCase()) {
  'DE' => const [Color(0xFF101218), Color(0xFFDC2626), Color(0xFFFACC15)],
  'NL' => const [Color(0xFFAE1C28), Color(0xFFF8FAFC), Color(0xFF21468B)],
  'SE' => const [Color(0xFF006AA7), Color(0xFFFECC02), Color(0xFF006AA7)],
  'GB' => const [Color(0xFF012169), Color(0xFFC8102E), Color(0xFF012169)],
  'CH' => const [Color(0xFFD52B1E), Color(0xFFF8FAFC), Color(0xFFD52B1E)],
  'US' => const [Color(0xFF1D4ED8), Color(0xFFB91C1C), Color(0xFF0F172A)],
  'FI' => const [Color(0xFFF8FAFC), Color(0xFF003580), Color(0xFFF8FAFC)],
  'FR' => const [Color(0xFF0055A4), Color(0xFFF8FAFC), Color(0xFFEF4135)],
  'TR' => const [Color(0xFFE30A17), Color(0xFFB91C1C), Color(0xFF7F1D1D)],
  'AT' => const [Color(0xFFED2939), Color(0xFFF8FAFC), Color(0xFFED2939)],
  'CA' => const [Color(0xFFFF0000), Color(0xFFF8FAFC), Color(0xFFFF0000)],
  'JP' => const [Color(0xFF1E3A8A), Color(0xFFDC2626), Color(0xFF0F172A)],
  'SG' => const [Color(0xFFEF3340), Color(0xFFF8FAFC), Color(0xFF0F172A)],
  'UA' => const [Color(0xFF005BBB), Color(0xFF005BBB), Color(0xFFFFD500)],
  'PL' => const [Color(0xFFF8FAFC), Color(0xFFDC143C), Color(0xFF991B1B)],
  'IT' => const [Color(0xFF009246), Color(0xFFF8FAFC), Color(0xFFCE2B37)],
  'ES' => const [Color(0xFFAA151B), Color(0xFFF1BF00), Color(0xFFAA151B)],
  'IR' => const [Color(0xFF239F40), Color(0xFFF8FAFC), Color(0xFFDA0000)],
  'AE' => const [Color(0xFF00732F), Color(0xFFF8FAFC), Color(0xFFDC2626)],
  'NO' => const [Color(0xFFBA0C2F), Color(0xFF00205B), Color(0xFFBA0C2F)],
  _ => null,
};

/// Calm-inspired Connection Hero Card (252 dp, 28 dp radius) styled in NOX Deep Blue Dark Glass:
/// blurred country flag backdrop + dark scrim when connected, status chip & live timer on top,
/// big city/server title + protocol subtitle + tappable IP chip in the middle, and a 3-column
/// frosted telemetry bar (Ping | Download | Upload) at the bottom.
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
    try {
      final ms = await ref.read(delayProbeProvider)(ref.read(probeSettingsProvider).delayUrl);
      if (mounted) setState(() => _livePingMs = ms);
    } finally {
      if (mounted) setState(() => _pingBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final fa = lang == 'fa';
    final digits = ref.watch(digitsProvider);
    final s = ref.watch(serversProvider);
    final status = ref.watch(tunnelProvider);
    final showIp = ref.watch(showExitIpProvider);
    final row = s.selected ?? s.liveAuto;
    final connected = status.state == TunnelState.connected;
    final connecting = status.state == TunnelState.connecting || status.state == TunnelState.disconnecting;
    final checked = connected && status.verified;
    final country = configBoxCountry(serverName: row?.name, checked: connected, exitCountry: status.countryAfter);
    final stripes = connected ? _flagStripes(country) : null;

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

    final r = BorderRadius.circular(28);
    return DecoratedBox(
      key: const Key('home-hero-card'),
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: (connected ? const Color(0xFF0EA5E9) : t.glow).withValues(alpha: connected ? .24 : .18),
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
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DetailsScreen())),
            child: SizedBox(
              height: 252,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Background: blurred country flag when connected, deep blue ocean gradient otherwise
                  if (stripes != null)
                    ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: stripes,
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      ),
                    )
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topStart,
                          end: AlignmentDirectional.bottomEnd,
                          colors: [Color.alphaBlend(t.hi.withValues(alpha: .72), t.base2), t.base2, t.base],
                          stops: const [0, .52, 1],
                        ),
                      ),
                    ),
                  // Dark scrim ensuring >= 7:1 white text contrast on any flag
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(stripes != null ? 0xA6040A18 : 0x33040A18),
                          Color(stripes != null ? 0xC4040A18 : 0x55040A18),
                        ],
                      ),
                    ),
                  ),
                  // Hairline glass border on top
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: r,
                        border: Border.all(
                          color: connected ? ThemeTokens.aqua.withValues(alpha: .42) : t.line2.withValues(alpha: .65),
                          width: 1.1,
                        ),
                      ),
                    ),
                  ),
                  // Foreground content
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: status glass chip (start) + live timer (end)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0x29FFFFFF),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(color: const Color(0x2EFFFFFF)),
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
                                            ? [BoxShadow(color: statusDot.withValues(alpha: .75), blurRadius: 8)]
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
                                          fontSize: 12.5,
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
                            DefaultTextStyle.merge(
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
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
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Row 2: large server/city name
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            height: 1.12,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        // Row 3: country & protocol subtitle + IP glass chip
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xE0F8FAFC),
                                  fontSize: 13,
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
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0x26FFFFFF),
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(color: const Color(0x29FFFFFF)),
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
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: tabular,
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        const Icon(Icons.copy_rounded, size: 12, color: Color(0xCCF8FAFC)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const Spacer(),
                        // Row 4: 3-column frosted telemetry panel (Ping | Download | Upload)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0x24FFFFFF),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0x26FFFFFF)),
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
                              Container(width: 1, height: 28, color: const Color(0x3DFFFFFF)),
                              Expanded(
                                child: _MetricCell(
                                  label: fa ? '↓ دانلود' : '↓ Down',
                                  value: live ? rate(status.downlink) : (checked ? dash : rate(0)),
                                  valueColor: Colors.white,
                                ),
                              ),
                              Container(width: 1, height: 28, color: const Color(0x3DFFFFFF)),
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
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              color: valueColor,
              fontSize: 14.5,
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
