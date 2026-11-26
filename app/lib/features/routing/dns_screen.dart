import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart';
import '../../ui/widgets.dart';
import 'routing_widgets.dart';

/// DNS: which server answers (through the VPN), DNS for direct sites, FakeIP.
class DnsScreen extends ConsumerStatefulWidget {
  const DnsScreen({super.key});

  @override
  ConsumerState<DnsScreen> createState() => _DnsScreenState();
}

class _DnsScreenState extends ConsumerState<DnsScreen> {
  late final _remote = TextEditingController(text: ref.read(netSettingsProvider).dns.customRemote);
  late final _direct = TextEditingController(text: ref.read(netSettingsProvider).dns.customDirect);
  String? _remoteErr, _directErr;

  @override
  void dispose() {
    _remote.dispose();
    _direct.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final d = ref.watch(netSettingsProvider).dns;
    final ctl = ref.read(netSettingsProvider.notifier);
    Future<void> set(DnsSettings Function(DnsSettings) f) => ctl.update((s) => s.copyWith(dns: f(s.dns)));

    return SubPage(
      title: l.settingsDns,
      children: [
        const ReconnectBanner(),
        SectionLabel(l.dnsRemote),
        Text(l.dnsRemoteBody, style: Theme.of(context).textTheme.bodySmall),
        ListGroup(
          children: [
            for (final p in dnsPresets)
              ListRow(
                title: p.label,
                trailing: Icon(d.remote == p.id ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded),
                onTap: () => set((x) => x.copyWith(remote: p.id)),
              ),
            ListRow(
              title: l.dnsCustom,
              trailing: Icon(
                d.remote == 'custom' ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              ),
              onTap: () {
                if (parseDnsAddress(_remote.text) == null) {
                  setState(() => _remoteErr = l.dnsInvalid);
                } else {
                  set((x) => x.copyWith(remote: 'custom', customRemote: _remote.text.trim()));
                }
              },
            ),
          ],
        ),
        TextField(
          controller: _remote,
          textDirection: TextDirection.ltr,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: l.dnsCustomAddress,
            hintText: 'https://dns.example/dns-query  ·  tls://1.1.1.1  ·  8.8.8.8',
            errorText: _remoteErr,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (v) {
            if (parseDnsAddress(v) == null) {
              setState(() => _remoteErr = l.dnsInvalid);
              return;
            }
            setState(() => _remoteErr = null);
            set((x) => x.copyWith(remote: 'custom', customRemote: v.trim()));
          },
        ),
        SectionLabel(l.dnsDirect),
        Text(l.dnsDirectBody, style: Theme.of(context).textTheme.bodySmall),
        TextField(
          controller: _direct,
          textDirection: TextDirection.ltr,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: l.dnsDirectAddress,
            hintText: l.dnsDirectHint,
            errorText: _directErr,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (v) {
            if (v.trim().isNotEmpty && parseDnsAddress(v) == null) {
              setState(() => _directErr = l.dnsInvalid);
              return;
            }
            setState(() => _directErr = null);
            set((x) => x.copyWith(customDirect: v.trim()));
          },
        ),
        SectionLabel(l.settingsAdvanced),
        ListGroup(
          children: [
            ListRow(
              title: l.dnsFakeIp,
              subtitle: l.dnsFakeIpBody,
              trailing: Switch(
                value: d.fakeIp,
                onChanged: (v) => set((x) => x.copyWith(fakeIp: v)),
              ),
            ),
          ],
        ),
        Text(l.dnsCacheNote, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
