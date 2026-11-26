import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/servers/importer.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/servers/subscription.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';
import 'texts.dart';

/// Shows what an [ImportPlan] will add, before anything is stored.
class ImportPreview extends StatelessWidget {
  const ImportPreview({super.key, required this.plan});

  final ImportPlan plan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    return switch (plan) {
      SubscriptionPlan(:final url) => AppCard(
        highlighted: true,
        child: Row(
          children: [
            Icon(Icons.cloud_sync_outlined, color: t.tx),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.addIsSubscription, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    Uri.tryParse(url)?.host ?? '',
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      LinksPlan(:final specs, :final errors) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (specs.isNotEmpty)
            AppCard(
              highlighted: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.addFound(specs.length), style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  for (final s in specs.take(6))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(child: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          AppBadge(s.protocolLabel),
                        ],
                      ),
                    ),
                  if (specs.length > 6) Text('…', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          if (errors.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final e in errors.take(4))
              Text(shareLinkErrorText(l, e), style: const TextStyle(color: ThemeTokens.err, fontSize: 13)),
          ],
          if (specs.isEmpty && errors.isEmpty)
            Text(l.addNothing, style: const TextStyle(color: ThemeTokens.err, fontSize: 13)),
        ],
      ),
    };
  }
}

bool planHasSomething(ImportPlan? p) => switch (p) {
  SubscriptionPlan() => true,
  LinksPlan(:final specs) => specs.isNotEmpty,
  null => false,
};

/// Stores the plan. Returns an error text, or null on success.
Future<String?> runImport(WidgetRef ref, BuildContext context, ImportPlan plan) async {
  final l = context.l10n;
  final servers = ref.read(serversProvider.notifier);
  try {
    switch (plan) {
      case SubscriptionPlan(:final url):
        await servers.addSubscription(url);
      case LinksPlan(:final specs):
        for (final s in specs) {
          await servers.addManual(s);
        }
    }
    return null;
  } on SubscriptionFetchException catch (e) {
    return fetchExceptionText(l, e);
  }
}
