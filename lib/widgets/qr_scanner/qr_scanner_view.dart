import 'package:flutter/widgets.dart';

import 'package:scan__vind/widgets/qr_scanner/qr_scanner_types.dart';
import 'package:scan__vind/widgets/qr_scanner/qr_scanner_view_stub_impl.dart'
    if (dart.library.html) 'package:scan__vind/widgets/qr_scanner/qr_scanner_view_web.dart'
    if (dart.library.io) 'package:scan__vind/widgets/qr_scanner/qr_scanner_view_mobile.dart';

/// Cross-platform QR scanner view.
///
/// - On mobile/desktop: uses the camera scanner implementation.
/// - On web: shows a lightweight manual input UI (so Dreamflow Web Preview won't crash).
class QrScannerView extends StatelessWidget {
  const QrScannerView({super.key, required this.onCode, required this.onControllerCreated, required this.cutOutSize});

  final ValueChanged<String> onCode;
  final ValueChanged<QrScannerController?> onControllerCreated;
  final double cutOutSize;

  @override
  Widget build(BuildContext context) => buildQrScannerView(context, onCode: onCode, onControllerCreated: onControllerCreated, cutOutSize: cutOutSize);
}

