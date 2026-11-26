import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/share/proxy_share.dart';
import '../../core/share/share_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/dialogs.dart';
import '../../ui/widgets.dart';

/// Settings > Share proxy: other devices on the same Wi-Fi / this phone's hotspot use the VPN
/// through a SOCKS5 + HTTP port. Changes reconnect the tunnel when it is on.
class ProxyShareScreen extends ConsumerStatefulWidget {
  const ProxyShareScreen({super.key});

  @override
  ConsumerState<ProxyShareScreen> createState() => _ProxyShareScreenState();
}

class _ProxyShareScreenState extends ConsumerState<ProxyShareScreen> {
  List<String>? _addresses;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    final a = await lanAddresses();
    if (mounted) setState(() => _addresses = a);
  }

  Future<void> _apply(ShareSettings next) async {
    await ref.read(shareProvider.notifier).set(next);
    if (ref.read(tunnelProvider).state == TunnelState.connected) {
      await ref.read(tunnelProvider.notifier).reconnect();
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(context.l10n.shareReconnected)));
      }
    }
  }

  Future<void> _editPort(ShareSettings s) async {
    final v = await askText(context, title: context.l10n.sharePort, initial: '${s.port}');
    final port = int.tryParse(v ?? '');
    if (port != null && port >= 1024 && port <= 65535 && port != s.port) await _apply(s.copyWith(port: port));
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(context.l10n.logsCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final s = ref.watch(shareProvider);
    final small = Theme.of(context).textTheme.bodySmall;
    final login = s.auth && s.user.isNotEmpty ? '${s.user}:${s.pass}@' : '';
    final addresses = _addresses;
    return SubPage(
      title: l.settingsShare,
      children: [
        Text(l.shareIntro, style: small),
        ListGroup(
          children: [
            ListRow(
              leading: Icons.share_rounded,
              title: l.shareOn,
              trailing: Switch(
                value: s.enabled,
                onChanged: (v) => _apply(s.copyWith(enabled: v)),
              ),
            ),
            ListRow(
              leading: Icons.numbers_rounded,
              title: l.sharePort,
              subtitle: '${s.port}',
              onTap: () => _editPort(s),
            ),
            ListRow(
              leading: Icons.password_rounded,
              title: l.sharePassword,
              subtitle: l.sharePasswordBody,
              trailing: Switch(
                value: s.auth,
                onChanged: (v) => _apply(s.copyWith(auth: v)),
              ),
            ),
          ],
        ),
        if (!s.auth) Text(l.sharePasswordBody, style: const TextStyle(color: ThemeTokens.warn, fontSize: 12.5)),
        if (s.enabled) ...[
          SectionLabel(l.shareAddresses),
          if (addresses == null)
            const Center(child: CircularProgressIndicator())
          else if (addresses.isEmpty)
            Text(l.shareNoAddress, style: small)
          else
            for (final a in addresses)
              for (final scheme in ['socks5', 'http'])
                AppCard(
                  onTap: () => _copy('$scheme://$login$a:${s.port}'),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          '$scheme://$login$a:${s.port}',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: t.tx2),
                        ),
                      ),
                      Icon(Icons.copy_rounded, size: 18, color: t.tx),
                    ],
                  ),
                ),
          if (s.auth)
            GhostButton(
              small: true,
              icon: Icons.refresh_rounded,
              label: l.shareNewPassword,
              onPressed: () => _apply(s.copyWith(pass: randomToken(10))),
            ),
          GhostButton(small: true, icon: Icons.wifi_find_rounded, label: l.logsRefresh, onPressed: _loadAddresses),
          Text(l.shareWarn, style: small),
        ],
      ],
    );
  }
}
