import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/protocols/protocol_settings.dart';
import '../../core/protocols/protocols_controller.dart';
import '../../core/settings/providers.dart';
import '../../ui/widgets.dart';

/// Settings > Protocol settings: overrides per protocol for all servers of that type.
/// "As the file" changes nothing. Applies from the next connection.
class ProtocolsScreen extends ConsumerWidget {
  const ProtocolsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = ref.watch(protocolSettingsProvider);
    final ctl = ref.read(protocolSettingsProvider.notifier);
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    String n(Object v) => localizeDigits('$v', lang, digits);
    final small = Theme.of(context).textTheme.bodySmall;

    Widget title(String s) => Text(s, style: const TextStyle(fontWeight: FontWeight.w600));

    return SubPage(
      title: l.settingsProtocols,
      children: [
        Text(l.protoIntro, style: small),
        const SectionLabel('WireGuard'),
        title(l.protoWgMtu),
        _Choices<int?>(
          value: p.wgMtu,
          options: {null: l.protoAsFile, 1280: n(1280), 1380: n(1380), 1420: n(1420)},
          onChanged: (v) => ctl.set(p.change(wgMtu: v)),
        ),
        Text(l.protoWgMtuBody, style: small),
        title(l.protoWgKeepalive),
        _Choices<int?>(
          value: p.wgKeepalive,
          options: {null: l.protoAsFile, 0: l.protoOff, 15: l.protoSeconds(n(15)), 25: l.protoSeconds(n(25))},
          onChanged: (v) => ctl.set(p.change(wgKeepalive: v)),
        ),
        Text(l.protoWgKeepaliveBody, style: small),
        const SectionLabel('OpenVPN'),
        title(l.protoOvpnTls),
        _Choices<String?>(
          value: p.ovpnTlsMin,
          options: {null: l.protoAsFile, '1.0': 'TLS 1.0', '1.2': 'TLS 1.2'},
          onChanged: (v) => ctl.set(p.change(ovpnTlsMin: v)),
        ),
        Text(l.protoOvpnTlsBody, style: small),
        ListGroup(
          children: [
            ListRow(
              leading: Icons.history_edu_outlined,
              title: l.protoOvpnLegacy,
              subtitle: l.protoOvpnLegacyBody,
              trailing: Switch(
                value: p.ovpnLegacyCerts,
                onChanged: (v) => ctl.set(p.change(ovpnLegacyCerts: v)),
              ),
            ),
          ],
        ),
        const SectionLabel('Hysteria2'),
        title(l.protoHy2Down),
        _Choices<int?>(
          value: p.hy2Down,
          options: {null: l.protoAuto, 20: n(20), 50: n(50), 100: n(100), 300: n(300)},
          onChanged: (v) => ctl.set(p.change(hy2Down: v)),
        ),
        title(l.protoHy2Up),
        _Choices<int?>(
          value: p.hy2Up,
          options: {null: l.protoAuto, 10: n(10), 20: n(20), 50: n(50), 100: n(100)},
          onChanged: (v) => ctl.set(p.change(hy2Up: v)),
        ),
        Text(l.protoHy2Body, style: small),
        const SectionLabel('TUIC'),
        title(l.protoTuicCc),
        _Choices<String?>(
          value: p.tuicCongestion,
          options: {null: l.protoAsFile, for (final c in ProtocolSettings.tuicCongestions) c: c.toUpperCase()},
          onChanged: (v) => ctl.set(p.change(tuicCongestion: v)),
        ),
        title(l.protoTuicUdp),
        _Choices<String?>(
          value: p.tuicUdpRelay,
          options: {null: l.protoAsFile, 'native': 'native', 'quic': 'QUIC'},
          onChanged: (v) => ctl.set(p.change(tuicUdpRelay: v)),
        ),
        const SizedBox(height: 6),
        Text(l.protoOthers, style: small),
        if (!p.isDefault)
          GhostButton(
            icon: Icons.restart_alt_rounded,
            label: l.protoReset,
            onPressed: () => ctl.set(const ProtocolSettings()),
          ),
      ],
    );
  }
}

/// A row of choice chips (one selected).
class _Choices<T> extends StatelessWidget {
  const _Choices({required this.value, required this.options, required this.onChanged});

  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final e in options.entries)
        ChoiceChip(label: Text(e.value), selected: e.key == value, onSelected: (_) => onChanged(e.key)),
    ],
  );
}
