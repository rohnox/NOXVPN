import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/routing/net_settings.dart';
import '../../ui/widgets.dart';
import 'routing_widgets.dart';

/// Bottom sheet to add or edit one rule. Returns the rule, or null when cancelled.
Future<RouteRule?> editRule(BuildContext context, {RouteRule? rule}) => showModalBottomSheet<RouteRule>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _RuleEditor(rule: rule),
);

class _RuleEditor extends StatefulWidget {
  const _RuleEditor({this.rule});

  final RouteRule? rule;

  @override
  State<_RuleEditor> createState() => _RuleEditorState();
}

class _RuleEditorState extends State<_RuleEditor> {
  late RuleType _type = widget.rule?.type ?? RuleType.suffix;
  late RuleAction _action = widget.rule?.action ?? RuleAction.direct;
  late final _value = TextEditingController(text: widget.rule?.value ?? '');
  String? _error;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _save() {
    final v = cleanRuleValue(_type, normalizeDigits(_value.text));
    if (v == null || (v.isEmpty && !(_type == RuleType.iran || _type == RuleType.ads))) {
      setState(() => _error = context.l10n.ruleValueInvalid);
      return;
    }
    final id = widget.rule?.id ?? 'r${DateTime.now().microsecondsSinceEpoch}${Random().nextInt(999)}';
    Navigator.of(context)
        .pop(RouteRule(id: id, type: _type, value: v, action: _action, enabled: widget.rule?.enabled ?? true));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final list = _type == RuleType.iran || _type == RuleType.ads;
    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, 18 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.rule == null ? l.ruleAdd : l.ruleEdit,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 12),
          SectionLabel(l.ruleType),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in RuleType.values)
                ChoiceChip(
                  label: Text(ruleTypeText(l, t)),
                  selected: _type == t,
                  onSelected: (_) => setState(() {
                    _type = t;
                    _error = null;
                  }),
                ),
            ],
          ),
          if (!list) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _value,
              autofocus: widget.rule == null,
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                hintText: ruleTypeHint(l, _type),
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _save(),
            ),
          ] else if (_error != null)
            Text(_error!),
          const SizedBox(height: 12),
          SectionLabel(l.ruleActionLabel),
          SegmentedButton<RuleAction>(
            segments: [for (final a in RuleAction.values) ButtonSegment(value: a, label: Text(actionText(l, a)))],
            selected: {_action},
            onSelectionChanged: (s) => setState(() => _action = s.first),
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: l.ruleSave, onPressed: _save),
        ],
      ),
    );
  }
}
