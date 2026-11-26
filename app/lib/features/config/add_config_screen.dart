import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/scanner/qr_reader.dart';
import '../../core/servers/importer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import '../settings/appearance_screen.dart' show Segmented;
import 'import_preview.dart';
import 'qr_scan_screen.dart';

enum AddTab { link, qr, file }

typedef _Tab = AddTab;

/// Design board 11: add a subscription or configs by link, QR or file. The home screen's "+"
/// sheet opens it on a given tab, or already filled ([initialText], e.g. from the clipboard).
class AddConfigScreen extends ConsumerStatefulWidget {
  const AddConfigScreen({super.key, this.initialTab = AddTab.link, this.initialText});

  final AddTab initialTab;
  final String? initialText;

  @override
  ConsumerState<AddConfigScreen> createState() => _AddConfigScreenState();
}

class _AddConfigScreenState extends ConsumerState<AddConfigScreen> {
  final _text = TextEditingController();
  late _Tab _tab = widget.initialTab;
  ImportPlan? _plan;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final t = widget.initialText?.trim() ?? '';
    if (t.isNotEmpty) {
      _text.text = t;
      _plan = planImport(t);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _setText(String v) {
    setState(() {
      _plan = planImport(v);
      _error = null;
    });
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    _text.text = data?.text?.trim() ?? '';
    _setText(_text.text);
  }

  Future<void> _scan() async {
    final value = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const QrScanScreen()));
    if (value != null) {
      _text.text = value;
      _setText(value);
    }
  }

  Future<void> _qrFromImage() async {
    final l = context.l10n;
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img == null) return;
    final String? value;
    try {
      value = await ref.read(qrImageReaderProvider).read(img.path);
    } on Object {
      if (mounted) setState(() => _error = l.addNothing);
      return;
    }
    if (!mounted) return;
    if (value == null) {
      setState(() => _error = l.addNothing);
    } else {
      _text.text = value;
      _setText(value);
    }
  }

  Future<void> _pickFile() async {
    final f = await FilePicker.pickFile();
    if (f == null) return;
    final bytes = await f.readAsBytes();
    // configs are small text files; refuse anything big
    final text = bytes.length > 2000000 ? '' : String.fromCharCodes(bytes);
    _text.text = text.trim();
    _setText(_text.text);
  }

  Future<void> _add() async {
    final plan = _plan;
    if (plan == null) return;
    setState(() => _busy = true);
    final err = await runImport(ref, context, plan);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.addSaved)));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final plan = _plan;
    return SubPage(
      title: l.addTitle,
      children: [
        Segmented<_Tab>(
          value: _tab,
          options: {_Tab.link: l.addTabLink, _Tab.qr: l.addTabQr, _Tab.file: l.addTabFile},
          onChanged: (v) => setState(() => _tab = v),
        ),
        if (_tab == _Tab.link) ...[
          GhostButton(label: l.addFromClipboard, icon: Icons.content_paste_rounded, onPressed: _paste),
          TextField(
            controller: _text,
            onChanged: _setText,
            minLines: 3,
            maxLines: 8,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
            decoration: InputDecoration(
              hintText: l.addLinkHint,
              hintTextDirection: Directionality.of(context),
              filled: true,
              fillColor: t.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: t.line2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: t.line2),
              ),
            ),
          ),
        ],
        if (_tab == _Tab.qr) ...[
          PrimaryButton(label: l.addScanCamera, icon: Icons.qr_code_scanner_rounded, onPressed: _scan),
          GhostButton(label: l.addQrFromImage, icon: Icons.image_outlined, onPressed: _qrFromImage),
        ],
        if (_tab == _Tab.file) GhostButton(label: l.addPickFile, icon: Icons.upload_file_rounded, onPressed: _pickFile),
        if (plan != null) ImportPreview(plan: plan),
        if (_error != null) Text(_error!, style: const TextStyle(color: ThemeTokens.err, fontSize: 13)),
        PrimaryButton(
          label: _busy ? l.addAdding : l.addSave,
          onPressed: _busy || !planHasSomething(plan) ? null : _add,
        ),
        Text(l.importWarn, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
