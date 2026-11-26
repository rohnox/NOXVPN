import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format/formatters.dart';
import '../../core/servers/servers_controller.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../core/tunnel/tunnel_platform.dart';
import '../../ui/widgets.dart';
import 'home_screen.dart';

/// Connection details (design board 05). Real values only; the duration lives ONLY here.
class DetailsScreen extends ConsumerStatefulWidget {
  const DetailsScreen({super.key});

  @override
  ConsumerState<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends ConsumerState<DetailsScreen> {
  late final Timer _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  String _duration(Duration d, String lang, DigitStyle digits) {
    String two(int n) => n.toString().padLeft(2, '0');
    final s = '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
    return localizeDigits(s, lang, digits);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final s = ref.watch(tunnelProvider);
    final selected = ref.watch(serversProvider).selected;
    final at = s.connectedAt;
    String bytes(int b) => formatBytes(b, lang: lang, digits: digits);
    String ip(String? v) => v ?? l.detailsUnknown;

    return SubPage(
      title: l.homeDetails,
      children: [
        ListGroup(
          children: [
            _Row(l.detailsState, tunnelStateText(l, s)),
            if (s.profileName != null) _Row(l.detailsServer, s.profileName!),
            if (selected != null) _Row(l.detailsProtocol, selected.label, ltr: true),
            if (at != null) _Row(l.detailsDuration, _duration(DateTime.now().difference(at), lang, digits), ltr: true),
          ],
        ),
        ListGroup(
          children: [
            _Row(l.detailsDownload, s.trafficAvailable ? bytes(s.downlinkTotal) : l.detailsUnknown),
            _Row(l.detailsUpload, s.trafficAvailable ? bytes(s.uplinkTotal) : l.detailsUnknown),
          ],
        ),
        Text(l.detailsTrafficSource, style: Theme.of(context).textTheme.bodySmall),
        ListGroup(
          children: [
            _Row(l.detailsIpBefore, ip(s.ipBefore), ltr: true),
            _Row(l.detailsIpAfter, ip(s.ipAfter), ltr: true),
            if (s.countryAfter != null) _Row(l.detailsCountry, s.countryAfter!, ltr: true),
          ],
        ),
        Text(l.detailsSource(CloudflareIpChecker.source), style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.k, this.v, {this.ltr = false});

  final String k;
  final String v;
  final bool ltr;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(
      children: [
        Expanded(child: Text(k, style: Theme.of(context).textTheme.bodySmall)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            v,
            textAlign: TextAlign.end,
            textDirection: ltr ? TextDirection.ltr : null,
            style: TextStyle(fontWeight: FontWeight.w600, color: context.tokens.tx2, fontFeatures: tabular),
          ),
        ),
      ],
    ),
  );
}
