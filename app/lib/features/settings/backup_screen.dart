import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/backup/backup.dart';
import '../../core/brand/brand_config.g.dart';
import '../../core/routing/net_controller.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../ui/widgets.dart';

/// Where backup files go / come from (overridden in tests).
abstract interface class BackupFiles {
  Future<bool> save(String name, Uint8List bytes);
  Future<String?> pick();
}

class PickerBackupFiles implements BackupFiles {
  @override
  Future<bool> save(String name, Uint8List bytes) async =>
      (await FilePicker.saveFile(fileName: name, bytes: bytes)) != null;

  @override
  Future<String?> pick() async {
    final f = await FilePicker.pickFile();
    if (f == null) return null;
    final b = await f.readAsBytes();
    return b.length > 20000000 ? null : utf8.decode(b, allowMalformed: true);
  }
}

final backupFilesProvider = Provider<BackupFiles>((ref) => PickerBackupFiles());

/// Encrypted backup and restore of servers, subscriptions and settings.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  String _err(AppLocalizations l, Object e) => switch (e) {
    BackupException(code: 'wrong_passphrase') => l.backupWrongPass,
    BackupException(code: 'too_new') => l.backupTooNew,
    BackupException() => l.backupNotBackup,
    _ => l.backupFailed,
  };

  Future<void> _export() async {
    final l = context.l10n;
    if (_pass.text.length < 8) return setState(() => _message = l.backupPassShort);
    if (_pass.text != _pass2.text) return setState(() => _message = l.backupPassMismatch);
    setState(() => _busy = true);
    try {
      final content = await collectBackup(ref.read(serverRepositoryProvider), ref.read(settingsRepositoryProvider));
      final file = await sealBackup(content, _pass.text);
      final d = DateTime.now();
      final name =
          '${BrandConfig.filePrefix}-backup-${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}.vpnbak';
      final ok = await ref.read(backupFilesProvider).save(name, Uint8List.fromList(utf8.encode(file)));
      setState(() => _message = ok ? l.backupSaved : l.backupCancelled);
    } on Object catch (e) {
      setState(() => _message = _err(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final l = context.l10n;
    final file = await ref.read(backupFilesProvider).pick();
    if (file == null || !mounted) return;
    final pass = await _askPass(l);
    if (pass == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final content = await openBackup(file, pass);
      final r = await restoreBackup(content, ref.read(serverRepositoryProvider), ref.read(settingsRepositoryProvider));
      for (final p in [themeIdProvider, localeCodeProvider, digitsProvider, calendarProvider, netSettingsProvider]) {
        ref.invalidate(p);
      }
      await ref.read(serversProvider.notifier).reload();
      setState(() => _message = l.backupRestored(r.servers, r.subscriptions, r.failedSubscriptions));
    } on Object catch (e) {
      setState(() => _message = _err(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askPass(AppLocalizations l) {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.backupPassword),
        content: TextField(controller: c, obscureText: true, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(c.text), child: Text(l.backupRestore)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SubPage(
      title: l.settingsBackup,
      children: [
        Text(l.backupBody, style: Theme.of(context).textTheme.bodySmall),
        SectionLabel(l.backupCreate),
        TextField(
          controller: _pass,
          obscureText: true,
          decoration: InputDecoration(labelText: l.backupPassword, border: const OutlineInputBorder()),
        ),
        TextField(
          controller: _pass2,
          obscureText: true,
          decoration: InputDecoration(labelText: l.backupPassword2, border: const OutlineInputBorder()),
        ),
        Text(l.backupPassNote, style: Theme.of(context).textTheme.bodySmall),
        PrimaryButton(label: l.backupCreate, icon: Icons.lock_outline_rounded, onPressed: _busy ? null : _export),
        SectionLabel(l.backupRestore),
        GhostButton(label: l.backupChooseFile, icon: Icons.file_open_outlined, onPressed: _busy ? null : _import),
        if (_busy) const LinearProgressIndicator(),
        if (_message != null) AppCard(child: Text(_message!)),
      ],
    );
  }
}
