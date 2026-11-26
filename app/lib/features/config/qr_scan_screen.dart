import 'package:flutter_zxing/flutter_zxing.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/widgets.dart';

/// Full-screen QR scanner; pops with the first value found. The camera permission is only
/// requested here, when the user opens the scanner. Decoding is ZXing C++ (flutter_zxing, MIT):
/// no Google services, no ML Kit.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  bool _done = false;
  bool _noCamera = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_noCamera)
            Center(
              child: Text(l.addNoCamera, style: const TextStyle(color: Colors.white)),
            )
          else
            ReaderWidget(
              codeFormat: Format.qrCode,
              tryHarder: true,
              tryInverted: true,
              showGallery: false,
              showToggleCamera: false,
              showFlashlight: true,
              scanDelay: const Duration(milliseconds: 300),
              cropPercent: 0.7,
              onControllerCreated: (controller, error) {
                if (error != null && mounted) setState(() => _noCamera = true);
              },
              onScan: (code) {
                final v = code.text;
                if (!code.isValid || v == null || v.isEmpty || _done) return;
                _done = true;
                Navigator.of(context).pop(v);
              },
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TopBar(title: l.addScanCamera),
            ),
          ),
        ],
      ),
    );
  }
}
