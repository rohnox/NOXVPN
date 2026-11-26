import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/profiles/vpn_file.dart';
import '../../core/servers/server_repository.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/servers/share_link.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_state.dart';
import '../../ui/dialogs.dart';
import '../../ui/widgets.dart';
import '../config/texts.dart';

/// The "WG/OVPN files" group of the servers tab: import `.ovpn` / `.conf` files (or
/// `wireguard://` links), pick the profile to use, rename it, change its OpenVPN login, delete it.
/// [embedded]: shown inside the servers tab (no own title, no own scrolling).
class ProfilesScreen extends ConsumerStatefulWidget {
  const ProfilesScreen({super.key, this.embedded = false, this.only});

  final bool embedded;

  /// Show only this kind ([vpnKindWireGuard] / [vpnKindOpenVpn]); null = every file.
  final String? only;

  @override
  ConsumerState<ProfilesScreen> createState() => _ProfilesScreenState();
}

/// Profile files are a few KB; anything this big is not one.
const maxProfileBytes = 512 * 1024;
const _maxFileBytes = maxProfileBytes;

/// True when [text] (or the file name) is a WireGuard / OpenVPN profile rather than share
/// links, a subscription or a sing-box JSON.
bool looksLikeProfile(String text, {String? fileName}) {
  final name = (fileName ?? '').toLowerCase();
  if (name.endsWith('.ovpn') || name.endsWith('.conf')) return true;
  final t = text.trimLeft();
  if (const {'wireguard', 'wg'}.contains(schemeOf(t.split('\n').first.trim()))) return true;
  if (RegExp(r'^\s*\[Interface\]', multiLine: true).hasMatch(t)) return true;
  return RegExp(r'^\s*remote\s+\S+', multiLine: true).hasMatch(t) &&
      RegExp(r'^\s*(client|dev\s+tun|<ca>)', multiLine: true).hasMatch(t);
}

/// Reads a profile's text (a `.ovpn` / `.conf` file or a `wireguard://` link), asks for the
/// OpenVPN login when the file needs one, then adds it and makes it the profile in use.
/// Returns the error text, or null when it was added (or the login was cancelled: [added] false).
Future<({String? error, bool added})> importProfileText(
  BuildContext context,
  WidgetRef ref,
  String text, {
  String? fileName,
}) async {
  final l = context.l10n;
  final ServerSpec spec;
  try {
    final firstLine = text.trim().split('\n').first.trim();
    if (const {'wireguard', 'wg'}.contains(schemeOf(firstLine))) {
      spec = parseShareLink(firstLine);
    } else {
      var file = VpnFile.parse(text, fileName: fileName);
      if (file.needsLogin) {
        final withLogin = await askProfileLogin(context, file);
        if (withLogin == null) return (error: null, added: false);
        file = withLogin;
      }
      spec = file.toSpec();
    }
  } on VpnFileException catch (e) {
    return (error: vpnFileErrorText(l, e), added: false);
  } on ShareLinkException catch (e) {
    return (error: shareLinkErrorText(l, e), added: false);
  }
  await ref.read(serversProvider.notifier).addProfile(spec);
  if (context.mounted) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.profilesAdded(spec.name))));
  }
  return (error: null, added: true);
}

class _ProfilesScreenState extends ConsumerState<ProfilesScreen> {
  bool _busy = false;
  String? _error;

  ServersController get _ctl => ref.read(serversProvider.notifier);

  Future<void> _pickFile() async {
    final f = await FilePicker.pickFile();
    if (f == null || !mounted) return;
    final bytes = await f.readAsBytes();
    if (!mounted) return;
    if (bytes.length > _maxFileBytes) {
      setState(() => _error = context.l10n.profilesErrBig);
      return;
    }
    await importText(utf8.decode(bytes, allowMalformed: true), fileName: f.name);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isNotEmpty) await importText(text);
  }

  /// Reads a file's text (or a `wireguard://` link), asks for the OpenVPN login when the file
  /// needs one, then adds it and makes it the profile in use.
  Future<void> importText(String text, {String? fileName}) async {
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      final r = await importProfileText(context, ref, text, fileName: fileName);
      if (mounted && r.error != null) setState(() => _error = r.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Uses a profile; an OpenVPN file still without its login asks for it first.
  Future<void> _select(ServerRow row) async {
    final file = await ref.read(serverRepositoryProvider).profileFile(row.id);
    if (!mounted) return;
    if (file != null && file.needsLogin) {
      final withLogin = await askProfileLogin(context, file);
      if (withLogin == null) return;
      await _ctl.replaceProfile(row.id, withLogin.toSpec());
    }
    await _ctl.selectProfile(row.id);
  }

  Future<void> _rename(ServerRow row) async {
    final name = await askText(context, title: context.l10n.serverRename, initial: row.name);
    if (name != null && name.isNotEmpty) await _ctl.renameServer(row.id, name);
  }

  Future<void> _login(ServerRow row) async {
    final file = await ref.read(serverRepositoryProvider).profileFile(row.id);
    if (file == null || !mounted) return;
    final withLogin = await askProfileLogin(context, file);
    if (withLogin != null) await _ctl.replaceProfile(row.id, withLogin.toSpec());
  }

  Future<void> _delete(ServerRow row) async {
    if (!await confirmDelete(context, context.l10n.serverDeleteConfirm(row.name))) return;
    final s = ref.read(serversProvider);
    final inUse = s.group is ProfilesGroup && s.selectedId == row.id;
    if (inUse && ref.read(tunnelProvider).state != TunnelState.disconnected) {
      await ref.read(tunnelProvider.notifier).disconnect();
    }
    await _ctl.deleteServer(row.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = ref.watch(serversProvider);
    final inGroup = s.group is ProfilesGroup;
    final files = [
      for (final r in s.profiles)
        if (widget.only == null || r.protocol == widget.only) r,
    ];
    final children = [
      if (!widget.embedded) TopBar(title: l.profilesTitle, showBack: false),
      Text(l.profilesIntro, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: PrimaryButton(
              small: true,
              icon: Icons.upload_file_rounded,
              label: l.profilesImport,
              onPressed: _busy ? null : _pickFile,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GhostButton(
              small: true,
              icon: Icons.content_paste_rounded,
              label: l.profilesPaste,
              onPressed: _busy ? null : _paste,
            ),
          ),
        ],
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(_error!, style: const TextStyle(color: ThemeTokens.err, fontSize: 13)),
        ),
      const SizedBox(height: 14),
      if (files.isEmpty)
        AppCard(child: Text(l.profilesEmpty))
      else
        ListGroup(
          children: [
            for (final r in files)
              _ProfileTile(
                row: r,
                selected: inGroup && s.selectedId == r.id,
                onTap: () => _select(r),
                onRename: () => _rename(r),
                onLogin: r.protocol == vpnKindOpenVpn ? () => _login(r) : null,
                onDelete: () => _delete(r),
              ),
          ],
        ),
      const SizedBox(height: 12),
      Text(l.profilesHint, style: Theme.of(context).textTheme.bodySmall),
    ];
    if (widget.embedded) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), children: children);
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.row,
    required this.selected,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
    this.onLogin,
  });

  final ServerRow row;
  final bool selected;
  final VoidCallback onTap, onRename, onDelete;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: selected ? t.tx : ThemeTokens.muted,
              size: 20,
            ),
            const SizedBox(width: 12),
            Icon(
              row.protocol == vpnKindOpenVpn ? Icons.vpn_lock_rounded : Icons.shield_outlined,
              size: 20,
              color: t.tx2,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${row.label} · ${row.hostHint}',
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (selected) AppBadge(l.serverInUse, tone: BadgeTone.ok),
            PopupMenuButton<VoidCallback>(
              tooltip: l.serversManage,
              icon: const Icon(Icons.more_vert_rounded, size: 20, color: ThemeTokens.muted),
              onSelected: (f) => f(),
              itemBuilder: (_) => [
                PopupMenuItem(value: onRename, child: Text(l.serverRename)),
                if (onLogin != null) PopupMenuItem(value: onLogin, child: Text(l.profilesLogin)),
                PopupMenuItem(value: onDelete, child: Text(l.commonDelete)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for an OpenVPN profile's username and password. Null = cancelled.
Future<VpnFile?> askProfileLogin(BuildContext context, VpnFile file) async {
  final l = context.l10n;
  final user = TextEditingController(text: file.username);
  final pass = TextEditingController(text: file.password);
  try {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.profilesLogin),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(file.name.isEmpty ? l.profilesLoginBody : '${file.name}\n${l.profilesLoginBody}'),
              const SizedBox(height: 12),
              FormInput(controller: user, label: l.profilesUsername, ltr: true),
              const SizedBox(height: 10),
              FormInput(controller: pass, label: l.profilesPassword, obscure: true, ltr: true),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(l.commonSave)),
        ],
      ),
    );
    if (ok != true || user.text.trim().isEmpty) return null;
    return file.copyWith(username: user.text.trim(), password: pass.text);
  } finally {
    user.dispose();
    pass.dispose();
  }
}
