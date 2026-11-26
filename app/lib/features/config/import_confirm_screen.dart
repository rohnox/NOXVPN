import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/servers/importer.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import 'import_preview.dart';

/// Shown when a link is opened from another app (e.g. tapping a vless:// link in Telegram).
/// Nothing is stored until the user confirms.
class ImportConfirmScreen extends ConsumerStatefulWidget {
  const ImportConfirmScreen({super.key, required this.text});

  final String text;

  @override
  ConsumerState<ImportConfirmScreen> createState() => _ImportConfirmScreenState();
}

class _ImportConfirmScreenState extends ConsumerState<ImportConfirmScreen> {
  late final ImportPlan? _plan = planImport(widget.text);
  bool _busy = false;
  String? _error;

  Future<void> _add() async {
    setState(() => _busy = true);
    final err = await runImport(ref, context, _plan!);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
    if (err == null) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final plan = _plan;
    return SubPage(
      title: l.importTitle,
      children: [
        Text(l.importFromOtherApp, style: Theme.of(context).textTheme.bodySmall),
        if (plan != null) ImportPreview(plan: plan) else Text(l.addNothing),
        Text(l.importWarn, style: const TextStyle(color: ThemeTokens.warn, fontSize: 13)),
        if (_error != null) Text(_error!, style: const TextStyle(color: ThemeTokens.err, fontSize: 13)),
        PrimaryButton(
          label: _busy ? l.addAdding : l.importAdd,
          onPressed: _busy || !planHasSomething(plan) ? null : _add,
        ),
        GhostButton(label: l.importCancel, onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }
}
