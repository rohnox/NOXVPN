import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/scanner/clean_ip.dart';
import '../../core/servers/server_tester.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/dialogs.dart';
import '../../ui/widgets.dart';
import 'clean_ip_screen.dart';
import 'servers_screen.dart';

/// Design boards 07 + 08: one server, its real measurements, speed test, favorite, delete.
class ServerDetailScreen extends ConsumerStatefulWidget {
  const ServerDetailScreen({super.key, required this.serverId});

  final int serverId;

  @override
  ConsumerState<ServerDetailScreen> createState() => _ServerDetailScreenState();
}

class _ServerDetailScreenState extends ConsumerState<ServerDetailScreen> {
  bool _speedRunning = false;
  SpeedResult? _speed;

  Future<void> _runSpeed() async {
    setState(() => _speedRunning = true);
    final r = await runSpeedTest();
    if (!mounted) return;
    setState(() {
      _speed = r;
      _speedRunning = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final s = ref.watch(serversProvider);
    final ctl = ref.read(serversProvider.notifier);
    final row = s.groupServers.where((r) => r.id == widget.serverId).firstOrNull;
    final connected = ref.watch(tunnelProvider).shown == TunnelState.connected;
    if (row == null) return SubPage(title: l.serverDetailsTitle, children: const []);
    final (tcpText, tcpColor) = measureText(l, row.lastTcpMs, lang, digits, t);
    final (delayText, delayColor) = measureText(l, row.lastDelayMs, lang, digits, t);
    String mbps(double? bps) =>
        bps == null ? l.speedFailed : l.speedMbps(formatNumber(bps / 1e6, lang: lang, digits: digits, decimals: 1));

    Widget kv(String k, String v, {Color? color, bool ltr = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(child: Text(k, style: Theme.of(context).textTheme.bodySmall)),
          Text(
            v,
            textDirection: ltr ? TextDirection.ltr : null,
            style: TextStyle(fontWeight: FontWeight.w600, color: color ?? t.tx2),
          ),
        ],
      ),
    );

    return SubPage(
      title: l.serverDetailsTitle,
      children: [
        Text(row.name, style: Theme.of(context).textTheme.titleMedium),
        ListGroup(
          children: [
            kv(l.detailsProtocol, row.label, ltr: true),
            kv(l.addServer, row.hostHint, ltr: true),
            kv(l.serversTcpLabel, tcpText, color: tcpColor),
            kv(l.serversDelayLabel, delayText, color: delayColor),
          ],
        ),
        if (row.id == s.selectedId)
          AppBadge(l.serverInUse, tone: BadgeTone.ok)
        else
          PrimaryButton(label: l.serverUse, onPressed: () => ctl.selectServer(row.id)),
        GhostButton(
          label: s.testing ? l.serversTesting : l.serverTestNow,
          icon: Icons.speed_rounded,
          onPressed: s.testing ? null : ctl.testGroup,
        ),
        FutureBuilder<bool>(
          future: ref.read(serverRepositoryProvider).spec(row.id).then(cleanIpScannable, onError: (_) => false),
          builder: (context, snap) => snap.data == true
              ? GhostButton(
                  label: l.cleanIpTitle,
                  icon: Icons.radar_rounded,
                  onPressed: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => CleanIpScreen(serverId: row.id))),
                )
              : const SizedBox.shrink(),
        ),
        SectionLabel(l.speedTest),
        if (!connected)
          Text(l.speedNeedConnect, style: Theme.of(context).textTheme.bodySmall)
        else ...[
          GhostButton(
            label: _speedRunning ? l.speedRunning : l.speedTest,
            icon: Icons.network_check_rounded,
            onPressed: _speedRunning ? null : _runSpeed,
          ),
          if (_speed != null)
            ListGroup(
              children: [kv(l.speedDownload, mbps(_speed!.downloadBps)), kv(l.speedUpload, mbps(_speed!.uploadBps))],
            ),
        ],
        Row(
          children: [
            Expanded(
              child: GhostButton(
                small: true,
                icon: row.favorite ? Icons.star_rounded : Icons.star_border_rounded,
                label: l.serverFavorite,
                onPressed: () => ctl.setFavorite(row.id, !row.favorite),
              ),
            ),
            // a subscription's servers are renamed / deleted by the panel at every update
            if (row.subscriptionId == null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: GhostButton(
                  small: true,
                  icon: Icons.edit_outlined,
                  label: l.serverRename,
                  onPressed: () async {
                    final name = await askText(context, title: l.serverRename, initial: row.name);
                    if (name != null && name.isNotEmpty) await ctl.renameServer(row.id, name);
                  },
                ),
              ),
            ],
            const SizedBox(width: 10),
            Expanded(
              child: GhostButton(
                small: true,
                icon: Icons.delete_outline_rounded,
                label: l.serverDelete,
                onPressed: () async {
                  if (!await confirmDelete(context, l.serverDeleteConfirm(row.name))) return;
                  await ctl.deleteServer(row.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
