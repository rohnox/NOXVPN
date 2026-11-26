import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/servers/server_repository.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/servers/subscription.dart';
import '../../core/theme/tokens.dart';
import '../../ui/dialogs.dart';
import '../../ui/widgets.dart';
import '../config/texts.dart';

/// Edit one subscription: the user's own name and the link (a new link is downloaded first;
/// nothing changes if it does not work).
class SubscriptionEditScreen extends ConsumerStatefulWidget {
  const SubscriptionEditScreen({super.key, required this.sub});

  final SubscriptionRow sub;

  @override
  ConsumerState<SubscriptionEditScreen> createState() => _SubscriptionEditScreenState();
}

class _SubscriptionEditScreenState extends ConsumerState<SubscriptionEditScreen> {
  late final _name = TextEditingController(text: widget.sub.customName ?? '');
  final _link = TextEditingController();
  String _oldLink = '';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.read(serverRepositoryProvider).subscriptionUrl(widget.sub.id).then((u) {
      if (!mounted || u == null) return;
      _oldLink = u;
      _link.text = u;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final ctl = ref.read(serversProvider.notifier);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final link = _link.text.trim();
      if (link.isNotEmpty && link != _oldLink) await ctl.changeSubscriptionUrl(widget.sub.id, link);
      await ctl.renameSubscription(widget.sub.id, _name.text);
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(l.subsSaved)));
      Navigator.of(context).pop();
    } on SubscriptionFetchException catch (e) {
      if (mounted) setState(() => _error = fetchExceptionText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SubPage(
      title: l.subsEditTitle,
      children: [
        FormInput(controller: _name, label: l.subsName, hint: l.subsNameHint(widget.sub.panelName)),
        FormInput(controller: _link, label: l.subsLink, ltr: true, maxLines: 4),
        Text(l.subsLinkBody, style: Theme.of(context).textTheme.bodySmall),
        if (_error != null) Text(_error!, style: const TextStyle(color: ThemeTokens.err, fontSize: 13)),
        PrimaryButton(label: _busy ? l.addAdding : l.commonSave, onPressed: _busy ? null : _save),
      ],
    );
  }
}

/// Asks, then deletes a subscription with all its servers. True when deleted.
Future<bool> deleteSubscriptionAsked(BuildContext context, WidgetRef ref, SubscriptionRow sub) async {
  if (!await confirmDelete(context, context.l10n.subsDeleteConfirm(sub.name))) return false;
  await ref.read(serversProvider.notifier).deleteSubscription(sub.id);
  return true;
}

/// "Edit" and "Delete" under a subscription card.
class SubscriptionActions extends ConsumerWidget {
  const SubscriptionActions({super.key, required this.sub, this.onDeleted});

  final SubscriptionRow sub;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Row(
      children: [
        Expanded(
          child: GhostButton(
            small: true,
            icon: Icons.edit_outlined,
            label: l.subsEdit,
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SubscriptionEditScreen(sub: sub))),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GhostButton(
            small: true,
            icon: Icons.delete_outline_rounded,
            label: l.subsDelete,
            onPressed: () async {
              if (await deleteSubscriptionAsked(context, ref, sub)) onDeleted?.call();
            },
          ),
        ),
      ],
    );
  }
}
