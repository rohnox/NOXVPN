import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/tokens.dart';
import 'widgets.dart';

/// "Delete X?" with Cancel / Delete. True only when Delete was pressed.
Future<bool> confirmDelete(BuildContext context, String question) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.commonCancel)),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: ThemeTokens.err),
          onPressed: () => Navigator.of(c).pop(true),
          child: Text(l.commonDelete),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// One text field (rename). Null = cancelled; the text is trimmed.
Future<String?> askText(BuildContext context, {required String title, String initial = '', String? hint}) async {
  final l = context.l10n;
  final ctl = TextEditingController(text: initial);
  try {
    final v = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctl,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
          onSubmitted: (v) => Navigator.of(c).pop(v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(), child: Text(l.commonCancel)),
          TextButton(onPressed: () => Navigator.of(c).pop(ctl.text), child: Text(l.commonSave)),
        ],
      ),
    );
    return v?.trim();
  } finally {
    ctl.dispose();
  }
}

/// Text field in the app's card style.
class FormInput extends StatelessWidget {
  const FormInput({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscure = false,
    this.ltr = false,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscure;
  final bool ltr;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c),
    );
    return TextField(
      controller: controller,
      obscureText: obscure,
      maxLines: obscure ? 1 : maxLines,
      minLines: 1,
      autocorrect: false,
      enableSuggestions: !obscure && !ltr,
      textDirection: ltr ? TextDirection.ltr : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintMaxLines: 2,
        hintTextDirection: Directionality.of(context),
        filled: true,
        fillColor: t.card,
        border: border(t.line2),
        enabledBorder: border(t.line2),
      ),
    );
  }
}
