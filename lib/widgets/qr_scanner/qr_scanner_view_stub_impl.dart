import 'package:flutter/widgets.dart';

import 'package:scan__vind/widgets/qr_scanner/qr_scanner_types.dart';

Widget buildQrScannerView(BuildContext context, {required ValueChanged<String> onCode, required ValueChanged<QrScannerController?> onControllerCreated, required double cutOutSize}) {
  onControllerCreated(null);
  return const SizedBox.shrink();
}
