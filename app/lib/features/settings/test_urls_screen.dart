import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/probe/probe_controller.dart';
import '../../core/probe/probe_settings.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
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

/// Which addresses a [TestUrlsScreen] shows: ping type + delay URL live under
/// Settings > Connection, the exit-IP addresses under Settings > Account and subscription.
enum ProbePart { delay, ip }

/// Ping method + real-delay URL (with quick presets) and exit-IP URLs, one part per screen.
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
  late PingMode _mode = _start.pingMode;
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
    await ref.read(probeSettingsProvider.notifier).set(
      ProbeSettings(
        delayUrl: _delay.text.trim(),
        ipUrl: _ip.text.trim(),
        ipFallbackUrl: _ip2.text.trim(),
        pingMode: _mode,
      ),
    );
    resetPingClient();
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

  Widget _modeTile({
    required PingMode mode,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final t = context.tokens;
    final selected = _mode == mode;
    final r = BorderRadius.circular(14);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: selected ? t.hi.withValues(alpha: .72) : t.base2.withValues(alpha: .55),
          border: Border.all(color: selected ? ThemeTokens.aqua.withValues(alpha: .65) : t.line),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: () => setState(() => _mode = mode),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: selected ? ThemeTokens.aqua : t.tx2),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(subtitle, style: const TextStyle(fontSize: 11.5, color: ThemeTokens.muted)),
                      ],
                    ),
                  ),
                  Icon(
                    selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    size: 20,
                    color: selected ? ThemeTokens.aqua : ThemeTokens.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _presetBtn(String label, String url) {
    final t = context.tokens;
    final active = _delay.text.trim() == url;
    final r = BorderRadius.circular(12);
    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          color: active ? t.hi.withValues(alpha: .78) : t.base2.withValues(alpha: .55),
          border: Border.all(color: active ? ThemeTokens.aqua.withValues(alpha: .65) : t.line),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: () => setState(() => _delay.text = url),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: active ? t.a1 : t.tx2)),
                    Text(
                      url,
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: ThemeTokens.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fa = context.lang == 'fa';
    return SubPage(
      title: l.testUrlsTitle,
      children: [
        Text(l.testUrlsIntro, style: Theme.of(context).textTheme.bodySmall),
        if (_showDelay) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  fa ? 'نوع تست پینگ' : 'Ping method',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                _modeTile(
                  mode: PingMode.realDelay,
                  icon: Icons.speed_rounded,
                  title: fa ? 'تأخیر واقعی (HTTP 204 · v2rayNG)' : 'Real delay (HTTP 204 · v2rayNG)',
                  subtitle: fa
                      ? 'تست واقعی عبور ترافیک از داخل پروکسی (دقیق‌ترین معیار اتصال)'
                      : 'True HTTP 204 round-trip through the proxy',
                ),
                const SizedBox(height: 8),
                _modeTile(
                  mode: PingMode.tcp,
                  icon: Icons.bolt_rounded,
                  title: fa ? 'پینگ سریع TCP (مشابه TCPing)' : 'Fast TCP ping (TCPing)',
                  subtitle: fa
                      ? 'تست مستقیم اتصال TCP به سرور (بسیار سریع و عدد پایین‌تر)'
                      : 'Direct TCP handshake to the server (fastest, lowest ms)',
                ),
                const SizedBox(height: 8),
                _modeTile(
                  mode: PingMode.both,
                  icon: Icons.tune_rounded,
                  title: fa ? 'هر دو (تأخیر واقعی + TCP)' : 'Both (Real delay + TCP)',
                  subtitle: fa
                      ? 'تست هم‌زمان TCP و تأخیر واقعی برای هر سرور'
                      : 'Measures both TCP and real HTTP delay per server',
                ),
              ],
            ),
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _field(_delay, l.testUrlsDelay, ProbeSettings.defaultDelayUrl),
                Text(l.testUrlsDelayHint, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 10),
                _presetBtn(
                  fa ? 'پیشنهادی (سریع‌تر، بدون TLS اضافه داخل تونل)' : 'Fast HTTP 204 (single RTT, no extra TLS)',
                  ProbeSettings.fastHttpDelayUrl,
                ),
                const SizedBox(height: 6),
                _presetBtn(
                  fa ? 'استاندارد v2rayNG (Google HTTPS 204)' : 'v2rayNG standard (Google HTTPS 204)',
                  ProbeSettings.defaultDelayUrl,
                ),
                const SizedBox(height: 6),
                _presetBtn(
                  fa ? 'استاندارد PattN / v2rayN (google.com 204)' : 'PattN / v2rayN (google.com 204)',
                  ProbeSettings.googleDelayUrl,
                ),
                const SizedBox(height: 6),
                _presetBtn(
                  fa ? 'کلودفلر (Cloudflare 204)' : 'Cloudflare 204',
                  ProbeSettings.cloudflareDelayUrl,
                ),
              ],
            ),
          ),
        ],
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
