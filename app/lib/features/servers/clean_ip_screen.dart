import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/scanner/clean_ip.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/widgets.dart';

/// Overridden in tests.
final cleanIpProbeProvider = Provider<CleanIpProbe>((ref) => probeCleanIp);

/// Clean-IP scanner for one CDN-fronted server: only when the user starts it, only while the
/// VPN is off (so it measures the real path), at most 200 addresses, 8 at a time.
class CleanIpScreen extends ConsumerStatefulWidget {
  const CleanIpScreen({super.key, required this.serverId});

  final int serverId;

  @override
  ConsumerState<CleanIpScreen> createState() => _CleanIpScreenState();
}

class _CleanIpScreenState extends ConsumerState<CleanIpScreen> {
  bool _running = false, _cancel = false;
  int _done = 0, _total = 0, _found = 0;
  List<CleanIpResult>? _results;

  @override
  void dispose() {
    _cancel = true;
    super.dispose();
  }

  Future<void> _scan() async {
    final spec = await ref.read(serverRepositoryProvider).spec(widget.serverId);
    setState(() {
      _running = true;
      _cancel = false;
      _results = null;
      _done = _found = 0;
      _total = 200;
    });
    final r = await scanCleanIps(
      spec,
      probe: ref.read(cleanIpProbeProvider),
      cancelled: () => _cancel,
      progress: (d, t, f) {
        if (mounted) {
          setState(() {
            _done = d;
            _total = t;
            _found = f;
          });
        }
      },
    );
    if (mounted) {
      setState(() {
        _running = false;
        _results = r.take(10).toList();
      });
    }
  }

  Future<void> _use(CleanIpResult r) async {
    final l = context.l10n;
    final spec = await ref.read(serverRepositoryProvider).spec(widget.serverId);
    await ref.read(serversProvider.notifier).addManual(specWithIp(spec, r.ip));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.cleanIpAdded(r.ip))));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final connected = ref.watch(tunnelProvider).state != TunnelState.disconnected;
    String n(Object v) => localizeDigits('$v', lang, digits);
    return SubPage(
      title: l.cleanIpTitle,
      children: [
        Text(l.cleanIpBody, style: Theme.of(context).textTheme.bodySmall),
        if (connected)
          AppCard(child: Text(l.cleanIpDisconnectFirst))
        else
          PrimaryButton(
            label: _running ? l.cleanIpStop : l.cleanIpStart,
            icon: _running ? Icons.stop_rounded : Icons.radar_rounded,
            onPressed: _running ? () => setState(() => _cancel = true) : _scan,
          ),
        if (_running || _results != null)
          Text(l.cleanIpProgress(n(_done), n(_total), n(_found)), style: Theme.of(context).textTheme.bodySmall),
        if (_running) LinearProgressIndicator(value: _total == 0 ? null : _done / _total),
        if (_results != null && _results!.isEmpty) AppCard(child: Text(l.cleanIpNone)),
        if (_results != null && _results!.isNotEmpty)
          ListGroup(
            children: [
              for (final r in _results!)
                ListRow(
                  title: r.ip,
                  subtitle: '${l.cleanIpMs(n(r.ms))}${r.colo == null ? '' : ' · ${r.colo}'}',
                  trailing: TextButton(onPressed: () => _use(r), child: Text(l.cleanIpUse)),
                ),
            ],
          ),
      ],
    );
  }
}
