import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Builds the in-app browser for [start]. [allowed] decides which addresses it may open; everything else is handed to
/// [external]. Overridden in tests (a WebView needs a phone).
typedef ShopWebBuilder = Widget Function(
  BuildContext context,
  Uri start,
  bool Function(Uri) allowed,
  void Function(Uri) external,
);

final shopWebBuilderProvider = Provider<ShopWebBuilder>(
  (ref) =>
      (c, start, allowed, external) => _RealWeb(start, allowed, external),
);

/// The real WebView: JavaScript on (the website needs it) but NO JavaScript channel, so the page cannot call the app.
/// Its cache and storage are cleared when it closes; the cookies are cleared on logout.
class _RealWeb extends StatefulWidget {
  const _RealWeb(this.start, this.allowed, this.external);

  final Uri start;
  final bool Function(Uri) allowed;
  final void Function(Uri) external;

  @override
  State<_RealWeb> createState() => _RealWebState();
}

class _RealWebState extends State<_RealWeb> {
  late final WebViewController _c;

  @override
  void initState() {
    super.initState();
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (r) {
            final u = Uri.tryParse(r.url);
            if (u != null && widget.allowed(u)) return NavigationDecision.navigate;
            if (u != null) widget.external(u);
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(widget.start);
  }

  @override
  void dispose() {
    _c
      ..clearCache()
      ..clearLocalStorage();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _c);
}

/// Opens an https link in the system browser (never http, never another scheme).
Future<void> openExternalLink(Uri u) async {
  if (u.scheme == 'https') await launchUrl(u, mode: LaunchMode.externalApplication);
}
