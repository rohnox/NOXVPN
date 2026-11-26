import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../profiles/profiles_screen.dart';
import 'add_config_screen.dart';
import 'manual_config_screen.dart';

/// Configs are small text files; anything bigger is refused before reading it as text.
const _maxImportBytes = 2000000;

/// The "+" of the home and servers screens: five ways to add a server, a subscription or a
/// WireGuard / OpenVPN file. Each one ends in the same import checks as before (preview first,
/// nothing is added silently).
Future<void> showAddSheet(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final choice = await showModalBottomSheet<_AddAction>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: context.tokens.base,
    builder: (c) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
              child: Text(l.addSheetTitle, style: Theme.of(c).textTheme.titleMedium),
            ),
            for (final a in _AddAction.values) ...[
              _ActionRow(action: a, onTap: () => Navigator.of(c).pop(a)),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  await _run(context, ref, choice);
}

enum _AddAction { clipboard, url, qr, file, manual }

Future<void> _run(BuildContext context, WidgetRef ref, _AddAction a) async {
  final l = context.l10n;
  void snack(String text) => ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text)));
  Future<void> push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

  Future<void> importText(String text, {String? fileName, AddTab tab = AddTab.link}) async {
    if (looksLikeProfile(text, fileName: fileName)) {
      if (utf8.encode(text).length > maxProfileBytes) return snack(l.profilesErrBig);
      final r = await importProfileText(context, ref, text, fileName: fileName);
      if (r.error != null) snack(r.error!);
      return;
    }
    await push(AddConfigScreen(initialTab: tab, initialText: text));
  }

  switch (a) {
    case _AddAction.clipboard:
      final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim() ?? '';
      if (!context.mounted) return;
      if (text.isEmpty) return snack(l.addClipboardEmpty);
      await importText(text);
    case _AddAction.url:
      await push(const AddConfigScreen());
    case _AddAction.qr:
      await push(const AddConfigScreen(initialTab: AddTab.qr));
    case _AddAction.file:
      final f = await FilePicker.pickFile();
      if (f == null || !context.mounted) return;
      final bytes = await f.readAsBytes();
      if (!context.mounted) return;
      if (bytes.length > _maxImportBytes) return snack(l.profilesErrBig);
      await importText(utf8.decode(bytes, allowMalformed: true).trim(), fileName: f.name, tab: AddTab.file);
    case _AddAction.manual:
      await push(const ManualConfigScreen());
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.action, required this.onTap});

  final _AddAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final (icon, title, body) = switch (action) {
      _AddAction.clipboard => (Icons.content_paste_rounded, l.addSheetClipboard, l.addSheetClipboardBody),
      _AddAction.url => (Icons.link_rounded, l.addSheetUrl, l.addSheetUrlBody),
      _AddAction.qr => (Icons.qr_code_scanner_rounded, l.addSheetQr, l.addSheetQrBody),
      _AddAction.file => (Icons.upload_file_rounded, l.addSheetFile, l.addSheetFileBody),
      _AddAction.manual => (Icons.edit_note_rounded, l.addSheetManual, l.addSheetManualBody),
    };
    final r = BorderRadius.circular(16);
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: r,
            color: t.card,
            border: Border.all(color: t.line),
          ),
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: t.hi, borderRadius: BorderRadius.circular(12)),
                      child: Icon(icon, color: t.tx, size: 21),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          Text(body, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: ThemeTokens.navIcon, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
