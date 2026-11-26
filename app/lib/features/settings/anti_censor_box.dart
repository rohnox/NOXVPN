import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routing/net_controller.dart';
import '../../core/routing/net_settings.dart';
import '../../ui/widgets.dart';

/// Anti-censorship (phase 4): one "automatic" switch for beginners; each option on its own below.
class AntiCensorBox extends ConsumerStatefulWidget {
  const AntiCensorBox({super.key, this.badge});

  /// The "Advanced" tag of the first row.
  final String? badge;

  @override
  ConsumerState<AntiCensorBox> createState() => _AntiCensorBoxState();
}

class _AntiCensorBoxState extends ConsumerState<AntiCensorBox> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = ref.watch(netSettingsProvider).anti;
    final ctl = ref.read(netSettingsProvider.notifier);
    Future<void> set(AntiCensor Function(AntiCensor) f) => ctl.update((s) => s.copyWith(anti: f(s.anti)));
    final showAll = _open || !a.isAuto;
    return ListGroup(
      children: [
        ListRow(
          leading: Icons.auto_fix_high_rounded,
          title: l.antiAuto,
          badge: widget.badge,
          subtitle: l.antiAutoBody,
          trailing: Switch(
            value: a.isAuto,
            onChanged: (v) => v ? set((_) => const AntiCensor()) : setState(() => _open = true),
          ),
        ),
        if (!showAll)
          ListRow(title: l.antiShowOptions, onTap: () => setState(() => _open = true))
        else ...[
          ListRow(
            title: l.antiFragment,
            subtitle: l.antiFragmentBody,
            trailing: Switch(
              value: a.fragment,
              onChanged: (v) => set((x) => x.copyWith(fragment: v)),
            ),
          ),
          ListRow(
            title: l.antiFingerprint,
            subtitle: a.fingerprint == 'link' ? l.antiFingerprintLink : a.fingerprint,
            trailing: DropdownButton<String>(
              value: a.fingerprint,
              underline: const SizedBox.shrink(),
              items: [
                for (final f in fingerprints)
                  DropdownMenuItem(value: f, child: Text(f == 'link' ? l.antiFingerprintLink : f)),
              ],
              onChanged: (v) => v == null ? null : set((x) => x.copyWith(fingerprint: v)),
            ),
          ),
          ListRow(
            title: l.antiMux,
            subtitle: l.antiMuxBody,
            trailing: Switch(
              value: a.mux,
              onChanged: (v) => set((x) => x.copyWith(mux: v)),
            ),
          ),
        ],
      ],
    );
  }
}
