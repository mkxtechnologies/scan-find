import 'package:flutter/widgets.dart';

/// Minimal controller abstraction so screens don't need to import platform scanner packages.
abstract class QrScannerController {
  Future<void> pause();
  Future<void> resume();
  Future<void> toggleFlash();
  void dispose();
}

typedef QrScannerViewBuilder = Widget Function(
  BuildContext context, {
  required ValueChanged<String> onCode,
  required ValueChanged<QrScannerController?> onControllerCreated,
  required double cutOutSize,
});
