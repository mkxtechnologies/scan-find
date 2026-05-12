import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

import 'package:scan__vind/theme.dart';
import 'package:scan__vind/widgets/qr_scanner/qr_scanner_types.dart';

class _MobileQrScannerController implements QrScannerController {
  _MobileQrScannerController(this._inner);
  final QRViewController _inner;

  @override
  void dispose() => _inner.dispose();

  @override
  Future<void> pause() async => _inner.pauseCamera();

  @override
  Future<void> resume() async => _inner.resumeCamera();

  @override
  Future<void> toggleFlash() async => _inner.toggleFlash();
}

Widget buildQrScannerView(BuildContext context, {required ValueChanged<String> onCode, required ValueChanged<QrScannerController?> onControllerCreated, required double cutOutSize}) {
  return _MobileQrScannerView(onCode: onCode, onControllerCreated: onControllerCreated, cutOutSize: cutOutSize);
}

class _MobileQrScannerView extends StatefulWidget {
  const _MobileQrScannerView({required this.onCode, required this.onControllerCreated, required this.cutOutSize});

  final ValueChanged<String> onCode;
  final ValueChanged<QrScannerController?> onControllerCreated;
  final double cutOutSize;

  @override
  State<_MobileQrScannerView> createState() => _MobileQrScannerViewState();
}

class _MobileQrScannerViewState extends State<_MobileQrScannerView> {
  final GlobalKey _qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return QRView(
      key: _qrKey,
      onQRViewCreated: _onQRViewCreated,
      overlay: QrScannerOverlayShape(
        borderColor: LightModeColors.secondary,
        borderRadius: 16,
        borderLength: 30,
        borderWidth: 8,
        cutOutSize: widget.cutOutSize,
      ),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    _controller = controller;
    widget.onControllerCreated(_MobileQrScannerController(controller));

    controller.scannedDataStream.listen((scanData) {
      final code = scanData.code;
      if (code == null || code.isEmpty) return;
      widget.onCode(code);
    });
  }
}
