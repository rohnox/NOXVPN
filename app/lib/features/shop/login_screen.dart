import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format/formatters.dart';
import '../../core/shop/shop_api.dart';
import '../../core/shop/shop_config.dart' show shopWebAllowed;
import '../../core/shop/shop_flow.dart';
import '../../core/shop/shop_state.dart';
import '../../core/shop/shop_validators.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../settings/appearance_screen.dart' show Segmented;
import 'account_screens.dart' show ShopWebScreen;
import 'shop_secure_scope.dart';
import 'shop_widgets.dart';

/// Login: email + password (the default, and the only method when the server says nothing else), plus - only when the
/// server enables them - phone + SMS code, Telegram or the "I have a subscription" shortcut. The password is only in the
/// text field and in the request body: never stored, logged or kept after the screen closes. Pops `true` when a session
/// was created.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.shortcut = false});

  /// Start with the "I have a subscription" shortcut at once.
  final bool shortcut;

  static Future<bool> open(BuildContext context, {bool shortcut = false}) async =>
      (await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => LoginScreen(shortcut: shortcut)))) ??
      false;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String _method = 'password';
  bool _codeSent = false;
  bool _busy = false;
  String? _error;

  /// Field-level problems found before anything is sent (shown under the field, in the user's language).
  String? _emailError, _passError;
  int _resend = 0;
  Timer? _tick, _tgPoll;
  String? _tgState;
  final _backoff = ShopBackoff();

  @override
  void initState() {
    super.initState();
    if (widget.shortcut) WidgetsBinding.instance.addPostFrameCallback((_) => _subscription());
  }

  @override
  void dispose() {
    _tick?.cancel();
    _tgPoll?.cancel();
    for (final c in [_phone, _code, _email, _pass]) {
      c.dispose();
    }
    super.dispose();
  }

  ShopApi get _api => ref.read(shopApiProvider);

  Future<void> _run(Future<void> Function() f) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
    } on ShopException catch (e) {
      if (mounted) setState(() => _error = shopErrorText(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _done() async {
    await ref.read(shopSessionProvider.notifier).recheck();
    unawaited(ref.read(dashboardProvider.notifier).load());
    if (mounted) Navigator.of(context).pop(true);
  }

  String get _phoneText => normalizeDigits(_phone.text.trim());

  Future<void> _sendCode() => _run(() async {
    final r = await _api.requestCode(_phoneText);
    setState(() {
      _codeSent = true;
      _resend = r.resendIn;
    });
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _resend <= 1) {
        t.cancel();
        if (mounted) setState(() => _resend = 0);
      } else {
        setState(() => _resend--);
      }
    });
  });

  Future<void> _verify() => _run(() async {
    await _api.verifyCode(_phoneText, normalizeDigits(_code.text.trim()));
    await _done();
  });

  Future<void> _password() async {
    final l = context.l10n;
    final emailOk = isValidEmail(_email.text);
    final passOk = _pass.text.isNotEmpty;
    setState(() {
      _emailError = emailOk ? null : l.shopLoginEmailInvalid;
      _passError = passOk ? null : l.shopLoginPasswordEmpty;
    });
    if (!emailOk || !passOk) return;
    await _run(() async {
      await _api.loginPassword(_email.text.trim(), _pass.text);
      // The password is not needed any more: do not keep it in the field.
      _pass.clear();
      await _done();
    });
  }

  void _forgot(String url) {
    final u = Uri.tryParse(url);
    if (u == null || !shopWebAllowed(u, ref.read(shopWebDomainsProvider))) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShopWebScreen(title: context.l10n.shopLoginForgot, path: '', url: u),
      ),
    );
  }

  Future<void> _telegram() => _run(() async {
    final t = await _api.telegramStart();
    _tgState = t.state;
    final uri = Uri.tryParse(t.url);
    if (uri != null && uri.scheme == 'https') await launchUrl(uri, mode: LaunchMode.externalApplication);
    _scheduleTelegramPoll();
    if (mounted) setState(() {});
  });

  void _scheduleTelegramPoll() {
    _tgPoll?.cancel();
    _tgPoll = Timer(_backoff.next(), () async {
      final s = _tgState;
      if (s == null || !mounted) return;
      try {
        final r = await _api.telegramPoll(s);
        if (r != null) {
          _tgState = null;
          await _done();
          return;
        }
      } on ShopException catch (e) {
        if (mounted) setState(() => _error = shopErrorText(context.l10n, e));
        _tgState = null;
        return;
      }
      _scheduleTelegramPoll();
    });
  }

  Future<void> _subscription() => _run(() async {
    final l = context.l10n;
    final tokens = await ref.read(shopSyncProvider).localTokens();
    if (tokens.isEmpty) {
      setState(() => _error = l.shopLoginSubNone);
      return;
    }
    for (final t in tokens) {
      try {
        await _api.loginWithSubscription(t);
        await _done();
        return;
      } on ShopException catch (e) {
        if (e.code == 'network') rethrow;
      }
    }
    if (mounted) setState(() => _error = l.shopLoginSubFail);
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final caps = ref.watch(shopCapabilitiesProvider).value;
    final methods = caps?.loginMethods ?? const ['password'];
    final form = [if (methods.contains('phone_code')) 'phone_code', if (methods.contains('password')) 'password'];
    if (form.isNotEmpty && !form.contains(_method)) _method = form.first;
    return ShopSecureScope(
      child: SubPage(
        title: l.shopLoginTitle,
        children: [
          if (form.length > 1)
            Segmented<String>(
              value: _method,
              options: {for (final m in form) m: m == 'phone_code' ? l.shopLoginWithCode : l.shopLoginWithPassword},
              onChanged: (v) => setState(() {
                _method = v;
                _error = null;
              }),
            ),
          const SizedBox(height: 14),
          if (_method == 'phone_code' && form.contains('phone_code')) ...[
            ShopField(
              controller: _phone,
              label: l.shopLoginPhone,
              keyboard: TextInputType.phone,
              ltr: true,
              enabled: !_codeSent,
            ),
            if (_codeSent)
              ShopField(controller: _code, label: l.shopLoginCode, keyboard: TextInputType.number, ltr: true),
            if (!_codeSent)
              PrimaryButton(label: l.shopLoginSendCode, onPressed: _busy ? null : _sendCode)
            else ...[
              PrimaryButton(label: l.shopLoginVerify, onPressed: _busy ? null : _verify),
              const SizedBox(height: 8),
              GhostButton(
                label: _resend > 0 ? l.shopLoginResend(_resend) : l.shopLoginSendCode,
                onPressed: _busy || _resend > 0 ? null : _sendCode,
              ),
            ],
          ] else if (form.contains('password')) ...[
            ShopField(
              controller: _email,
              label: l.shopLoginEmail,
              keyboard: TextInputType.emailAddress,
              ltr: true,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              errorText: _emailError,
              onChanged: (_) {
                if (_emailError != null) setState(() => _emailError = null);
              },
            ),
            ShopField(
              controller: _pass,
              label: l.shopLoginPassword,
              obscure: true,
              ltr: true,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              errorText: _passError,
              onChanged: (_) {
                if (_passError != null) setState(() => _passError = null);
              },
              onSubmitted: (_) => _busy ? null : _password(),
            ),
            PrimaryButton(label: l.shopLoginVerify, onPressed: _busy ? null : _password),
            if ((caps?.forgotPasswordUrl ?? '').isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  style: TextButton.styleFrom(foregroundColor: context.tokens.tx),
                  onPressed: _busy ? null : () => _forgot(caps!.forgotPasswordUrl),
                  child: Text(l.shopLoginForgot),
                ),
              ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            ShopNote(icon: Icons.error_outline_rounded, text: _error!, tone: ThemeTokens.err),
          ],
          if (methods.contains('telegram') || methods.contains('subscription')) ...[
            const SizedBox(height: 18),
            SectionLabel(l.shopLoginOr),
            if (methods.contains('telegram'))
              GhostButton(
                icon: Icons.send_rounded,
                label: _tgState == null ? l.shopLoginTelegram : l.shopLoginTelegramWait,
                onPressed: _busy || _tgState != null ? null : _telegram,
              ),
            if (methods.contains('telegram') && methods.contains('subscription')) const SizedBox(height: 8),
            if (methods.contains('subscription'))
              GhostButton(icon: Icons.vpn_key_outlined, label: l.shopHaveSub, onPressed: _busy ? null : _subscription),
          ],
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(top: 14),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
