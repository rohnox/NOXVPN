import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/servers/manual_link.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/servers/share_link.dart';
import '../../core/theme/tokens.dart';
import '../../ui/dialogs.dart';
import '../../ui/widgets.dart';
import '../settings/appearance_screen.dart' show Segmented;
import 'texts.dart';

/// Add > Manual config: a step-by-step form. What is typed becomes a normal share link that goes
/// through the same parser and checks as a pasted one before it is saved.
class ManualConfigScreen extends ConsumerStatefulWidget {
  const ManualConfigScreen({super.key});

  @override
  ConsumerState<ManualConfigScreen> createState() => _ManualConfigScreenState();
}

class _ManualConfigScreenState extends ConsumerState<ManualConfigScreen> {
  var _c = const ManualConfig();
  final _name = TextEditingController();
  final _host = TextEditingController();
  final _port = TextEditingController(text: '443');
  final _id = TextEditingController();
  final _pass = TextEditingController();
  final _sni = TextEditingController();
  final _fp = TextEditingController();
  final _pbk = TextEditingController();
  final _sid = TextEditingController();
  final _path = TextEditingController();
  final _hostHeader = TextEditingController();
  final _service = TextEditingController();
  bool _vision = false;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _host, _port, _id, _pass, _sni, _fp, _pbk, _sid, _path, _hostHeader, _service]) {
      c.dispose();
    }
    super.dispose();
  }

  ManualConfig _read() => _c.copyWith(
    name: _name.text,
    host: _host.text.trim(),
    port: int.tryParse(_port.text.trim()) ?? 0,
    id: _id.text,
    password: _pass.text,
    sni: _sni.text,
    fingerprint: _fp.text,
    publicKey: _pbk.text,
    shortId: _sid.text,
    flow: _c.protocol == 'vless' && _vision ? 'xtls-rprx-vision' : '',
    path: _path.text,
    hostHeader: _hostHeader.text,
    serviceName: _service.text,
  );

  Future<void> _save() async {
    final l = context.l10n;
    final c = _read();
    if (c.host.isEmpty) return setState(() => _error = shareLinkErrorText(l, const ShareLinkException('bad_host')));
    if (c.port <= 0 || c.port > 65535) {
      return setState(() => _error = shareLinkErrorText(l, const ShareLinkException('bad_port')));
    }
    if (c.usesPassword && c.password.isEmpty) return setState(() => _error = l.manualNeedPassword);
    final ServerSpec spec;
    try {
      spec = parseShareLink(buildManualLink(c));
    } on ShareLinkException catch (e) {
      return setState(() => _error = shareLinkErrorText(l, e));
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(serversProvider.notifier).addManual(spec);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.addSaved)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = _c;
    const labels = {
      'vless': 'VLESS',
      'vmess': 'VMess',
      'trojan': 'Trojan',
      'shadowsocks': 'Shadowsocks',
      'hysteria2': 'Hysteria2',
      'tuic': 'TUIC',
    };
    final tls = c.usesSecurity ? c.security != 'none' : true;
    return SubPage(
      title: l.manualTitle,
      children: [
        Text(l.manualIntro, style: Theme.of(context).textTheme.bodySmall),
        SectionLabel(l.manualProtocol),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in manualProtocols)
              ChoiceChip(
                label: Text(labels[p]!),
                selected: c.protocol == p,
                onSelected: (_) => setState(() {
                  final next = c.copyWith(protocol: p);
                  // REALITY is VLESS-only: another protocol falls back to TLS
                  _c = next.securities.isEmpty || next.securities.contains(c.security)
                      ? next
                      : next.copyWith(security: 'tls');
                  _error = null;
                }),
              ),
          ],
        ),
        FormInput(controller: _name, label: l.manualName),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: FormInput(controller: _host, label: l.manualHost, ltr: true),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FormInput(controller: _port, label: l.manualPort, ltr: true),
            ),
          ],
        ),
        if (c.usesId) FormInput(controller: _id, label: l.manualUuid, ltr: true),
        if (c.usesPassword) FormInput(controller: _pass, label: l.manualPassword, ltr: true),
        if (c.protocol == 'shadowsocks')
          DropdownButtonFormField<String>(
            initialValue: c.method,
            decoration: InputDecoration(labelText: l.manualMethod),
            items: [for (final m in manualSsMethods) DropdownMenuItem(value: m, child: Text(m))],
            onChanged: (v) => setState(() => _c = c.copyWith(method: v)),
          ),
        if (c.usesSecurity) ...[
          SectionLabel(l.manualSecurity),
          Segmented<String>(
            value: c.security,
            options: {
              for (final s in c.securities)
                s: switch (s) {
                  'none' => l.manualNone,
                  'reality' => 'REALITY',
                  _ => 'TLS',
                },
            },
            onChanged: (v) => setState(() => _c = c.copyWith(security: v)),
          ),
        ],
        if (tls && c.protocol != 'shadowsocks') ...[
          FormInput(controller: _sni, label: l.manualSni, hint: 'example.com', ltr: true),
          if (c.usesSecurity) FormInput(controller: _fp, label: l.manualFingerprint, hint: 'chrome', ltr: true),
        ],
        if (c.security == 'reality' && c.protocol == 'vless') ...[
          FormInput(controller: _pbk, label: l.manualPublicKey, ltr: true),
          FormInput(controller: _sid, label: l.manualShortId, ltr: true),
        ],
        if (c.usesTransport) ...[
          SectionLabel(l.manualTransport),
          Segmented<String>(
            value: c.transport,
            options: const {'tcp': 'TCP', 'ws': 'WS', 'grpc': 'gRPC', 'httpupgrade': 'HTTPUpgrade'},
            onChanged: (v) => setState(() => _c = c.copyWith(transport: v)),
          ),
          if (c.transport == 'ws' || c.transport == 'httpupgrade') ...[
            FormInput(controller: _path, label: l.manualPath, hint: '/', ltr: true),
            FormInput(controller: _hostHeader, label: l.manualHostHeader, ltr: true),
          ],
          if (c.transport == 'grpc') FormInput(controller: _service, label: l.manualServiceName, ltr: true),
          if (c.protocol == 'vless' && c.transport == 'tcp' && c.security != 'none')
            _Switch(
              contentPadding: EdgeInsets.zero,
              title: Text(l.manualVision),
              value: _vision,
              onChanged: (v) => setState(() => _vision = v),
            ),
        ],
        if (c.security == 'tls' || c.protocol == 'hysteria2' || c.protocol == 'tuic')
          _Switch(
            contentPadding: EdgeInsets.zero,
            title: Text(l.manualInsecure),
            subtitle: Text(l.manualInsecureBody),
            value: c.insecure,
            onChanged: (v) => setState(() => _c = c.copyWith(insecure: v)),
          ),
        if (_error != null) Text(_error!, style: const TextStyle(color: ThemeTokens.err, fontSize: 13)),
        PrimaryButton(label: _busy ? l.addAdding : l.addSave, onPressed: _busy ? null : _save),
      ],
    );
  }
}

/// A switch row with its own Material: on a sub-page the themed background is a painted box,
/// which would hide a ListTile's ink.
class _Switch extends StatelessWidget {
  const _Switch({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.contentPadding,
  });

  final Widget title;
  final Widget? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: SwitchListTile(
      contentPadding: contentPadding,
      title: title,
      subtitle: subtitle,
      value: value,
      onChanged: onChanged,
    ),
  );
}
