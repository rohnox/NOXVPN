import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/probe/probe_controller.dart';
import '../../core/probe/probe_settings.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/dialogs.dart';
import '../../ui/widgets.dart';

String probeErrorText(AppLocalizations l, String code) => switch (code) {
  'empty' => l.testUrlsErrEmpty,
  'spaces' => l.testUrlsErrSpaces,
  'host' => l.testUrlsErrHost,
  _ => l.testUrlsErrScheme,
};

/// Which addresses a [TestUrlsScreen] shows: the health-check (real delay) address lives under
/// Settings > Connection, the exit-IP addresses under Settings > Account and subscription.
enum ProbePart { delay, ip }

/// The real-delay URL and the exit-IP URLs (with a fallback), one part of them per screen.
/// Addresses are checked before saving; each can go back to its default; a test button tries it.
class TestUrlsScreen extends ConsumerStatefulWidget {
  const TestUrlsScreen({super.key, required this.part});

  final ProbePart part;

  @override
  ConsumerState<TestUrlsScreen> createState() => _TestUrlsScreenState();
}

class _TestUrlsScreenState extends ConsumerState<TestUrlsScreen> {
  late final ProbeSettings _start = ref.read(probeSettingsProvider);
  late final _delay = TextEditingController(text: _start.delayUrl);
  late final _ip = TextEditingController(text: _start.ipUrl);
  late final _ip2 = TextEditingController(text: _start.ipFallbackUrl);
  String? _result;
  bool _busy = false;

  @override
  void dispose() {
    _delay.dispose();
    _ip.dispose();
    _ip2.dispose();
    super.dispose();
  }

  String? _err(TextEditingController c, {bool optional = false}) {
    if (optional && c.text.trim().isEmpty) return null;
    final e = probeUrlError(c.text);
    return e == null ? null : probeErrorText(context.l10n, e);
  }

  bool get _showDelay => widget.part == ProbePart.delay;
  bool get _showIp => widget.part == ProbePart.ip;

  bool get _valid =>
      (!_showDelay || _err(_delay) == null) && (!_showIp || (_err(_ip) == null && _err(_ip2, optional: true) == null));

  Future<void> _save() async {
    final l = context.l10n;
    if (!_valid) return setState(() {});
    await ref
        .read(probeSettingsProvider.notifier)
        .set(ProbeSettings(delayUrl: _delay.text.trim(), ipUrl: _ip.text.trim(), ipFallbackUrl: _ip2.text.trim()));
    if (!mounted) return;
    final connected = ref.read(tunnelProvider).state == TunnelState.connected;
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(connected ? l.testUrlsSavedReconnect : l.testUrlsSaved)));
  }

  Future<void> _test() async {
    final l = context.l10n;
    if (!_valid) return setState(() {});
    setState(() {
      _busy = true;
      _result = null;
    });
    final lang = context.lang;
    final digits = ref.read(digitsProvider);
    final ms = _showDelay ? await measureDelay(_delay.text.trim()) : null;
    final info = _showIp
        ? await UrlIpChecker(() => [_ip.text.trim(), if (_ip2.text.trim().isNotEmpty) _ip2.text.trim()])
              .lookup(timeout: const Duration(seconds: 6))
        : null;
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = [
        if (_showDelay) ms == null ? l.testUrlsDelayFail : l.testUrlsDelayOk(localizeDigits('$ms', lang, digits)),
        if (_showIp) info == null ? l.testUrlsIpFail : l.testUrlsIpOk(info.ip, info.country ?? '?'),
      ].join('\n');
    });
  }

  Widget _field(TextEditingController c, String label, String def, {bool optional = false}) {
    final l = context.l10n;
    final err = _err(c, optional: optional);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormInput(controller: c, label: label, ltr: true),
        Row(
          children: [
            Expanded(
              child: err == null
                  ? const SizedBox.shrink()
                  : Text(err, style: const TextStyle(color: ThemeTokens.err, fontSize: 12)),
            ),
            TextButton.icon(
              onPressed: () => setState(() => c.text = def),
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: Text(l.testUrlsDefault),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SubPage(
      title: l.testUrlsTitle,
      children: [
        Text(l.testUrlsIntro, style: Theme.of(context).textTheme.bodySmall),
        if (_showDelay)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _field(_delay, l.testUrlsDelay, ProbeSettings.defaultDelayUrl),
                Text(l.testUrlsDelayHint, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        if (_showIp)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _field(_ip, l.testUrlsIp, ProbeSettings.defaultIpUrl),
                const SizedBox(height: 6),
                _field(_ip2, l.testUrlsIpFallback, ProbeSettings.defaultIpFallbackUrl, optional: true),
                Text(l.testUrlsIpHint, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        Row(children: [AppBadge(l.testUrlsReconnect, tone: BadgeTone.warn)]),
        if (_result != null) AppCard(child: Text(_result!, style: const TextStyle(fontSize: 13, height: 1.6))),
        Row(
          children: [
            Expanded(
              child: GhostButton(
                icon: Icons.network_check_rounded,
                label: _busy ? l.testUrlsTesting : l.testUrlsTest,
                onPressed: _busy ? null : _test,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(label: l.commonSave, onPressed: _save),
            ),
          ],
        ),
      ],
    );
  }
}
