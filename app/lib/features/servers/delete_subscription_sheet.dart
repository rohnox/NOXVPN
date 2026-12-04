import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../ui/widgets.dart';

/// Calm-inspired ModalBottomSheet for deleting a subscription (32 dp top corners, grabber,
/// 52 dp danger icon tile, bold title, explanation body, 56 dp red Delete pill + 56 dp Cancel pill).
Future<bool> showDeleteSubscriptionSheet(
  BuildContext context, {
  required String name,
  required int locationCount,
  required DigitStyle digits,
}) async {
  final res = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    barrierColor: const Color(0x8A020614),
    backgroundColor: Colors.transparent,
    builder: (ctx) => _DeleteSubscriptionSheet(name: name, locationCount: locationCount, digits: digits),
  );
  return res == true;
}

class _DeleteSubscriptionSheet extends StatelessWidget {
  const _DeleteSubscriptionSheet({required this.name, required this.locationCount, required this.digits});

  final String name;
  final int locationCount;
  final DigitStyle digits;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final fa = context.lang == 'fa';
    final countStr = localizeDigits('$locationCount', context.lang, digits);
    final title = fa ? 'حذف «$name»؟' : 'Delete “$name”?';
    final body = fa
        ? 'با این کار اشتراک و $countStr سرور آن حذف می‌شود. کانفیگ‌های دستی و سایر اشتراک‌ها بدون تغییر باقی می‌مانند.'
        : 'This removes the subscription and its $countStr locations. '
              'Your local configs and other subscriptions stay as they are.';
    final deleteLabel = fa ? 'حذف اشتراک' : 'Delete subscription';

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: t.base2,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border(
            top: BorderSide(color: t.line2.withValues(alpha: .7)),
            left: BorderSide(color: t.line),
            right: BorderSide(color: t.line),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Grabber
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: t.line2, borderRadius: BorderRadius.circular(99)),
              ),
            ),
            const SizedBox(height: 20),
            // 52 dp danger icon tile
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0x29EF4444),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0x52EF4444)),
                ),
                child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFCA5A5), size: 26),
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(body, style: const TextStyle(fontSize: 14, color: ThemeTokens.muted, height: 1.55)),
            const SizedBox(height: 22),
            // 56 dp red Delete pill
            SizedBox(
              height: 56,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(deleteLabel, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 10),
            // 56 dp glass Cancel pill
            SizedBox(
              height: 56,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: t.card,
                  foregroundColor: ThemeTokens.text,
                  side: BorderSide(color: t.line2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                ),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l.commonCancel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
