import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/settings/providers.dart';
import '../../core/store/store_controller.dart';
import '../../core/store/store_models.dart';
import '../../ui/widgets.dart';
import 'order_screen.dart';
import 'store_texts.dart';

final _myOrdersProvider = FutureProvider.autoDispose<List<StoreOrder>>((ref) => ref.read(storeApiProvider).orders());

/// The orders of this device (newest first).
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final cal = ref.watch(calendarProvider);
    final orders = ref.watch(_myOrdersProvider);
    return SubPage(
      title: l.storeMyOrders,
      children: switch (orders) {
        AsyncData(:final value) when value.isEmpty => [AppCard(child: Text(l.storeNoOrders))],
        AsyncData(:final value) => [
          ListGroup(
            children: [
              for (final o in value)
                ListRow(
                  title: o.plan.title,
                  subtitle:
                      '${orderStatusText(l, o.status)} · ${formatDate(o.createdAt, lang: lang, calendar: cal, digits: digits)}',
                  trailing: Text(
                    o.method == 'card'
                        ? tomanText(l, o.amountToman, lang: lang, digits: digits)
                        : l.storeUsdt(o.amountUsdt ?? ''),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  onTap: () async {
                    await Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => OrderScreen(orderId: o.id)));
                    ref.invalidate(_myOrdersProvider);
                  },
                ),
            ],
          ),
        ],
        AsyncError(:final error) => [
          AppCard(child: Text(storeErrorText(l, error))),
          GhostButton(label: l.storeRetry, onPressed: () => ref.invalidate(_myOrdersProvider)),
        ],
        _ => [
          const Center(
            child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
          ),
        ],
      },
    );
  }
}
