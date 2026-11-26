import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_zxing/flutter_zxing.dart';

/// Reads a QR code out of a picture from the gallery. ZXing C++ (flutter_zxing, MIT): no Google
/// services, no ML Kit, no network, nothing leaves the phone.
abstract interface class QrImageReader {
  /// The text of the first QR code in the image file, or null when there is none.
  Future<String?> read(String path);
}

class ZxingImageReader implements QrImageReader {
  const ZxingImageReader();

  @override
  Future<String?> read(String path) async {
    final result = await zx.readBarcodeImagePathString(
      path,
      DecodeParams(format: Format.qrCode, tryHarder: true, tryRotate: true, tryInverted: true),
    );
    final text = result.text;
    return result.isValid && text != null && text.isNotEmpty ? text : null;
  }
}

/// Overridden in tests (the native decoder only exists on the phone).
final qrImageReaderProvider = Provider<QrImageReader>((ref) => const ZxingImageReader());
