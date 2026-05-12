import 'package:flutter/material.dart';

import 'package:scan__vind/theme.dart';
import 'package:scan__vind/widgets/qr_scanner/qr_scanner_types.dart';

class _WebNoopQrScannerController implements QrScannerController {
  @override
  void dispose() {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> toggleFlash() async {}
}

Widget buildQrScannerView(BuildContext context, {required ValueChanged<String> onCode, required ValueChanged<QrScannerController?> onControllerCreated, required double cutOutSize}) {
  onControllerCreated(_WebNoopQrScannerController());
  return _WebQrInput(onCode: onCode);
}

class _WebQrInput extends StatefulWidget {
  const _WebQrInput({required this.onCode});

  final ValueChanged<String> onCode;

  @override
  State<_WebQrInput> createState() => _WebQrInputState();
}

class _WebQrInputState extends State<_WebQrInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Render a subtle tinted background so it still feels like a dedicated scan screen.
    return Container(
      decoration: const BoxDecoration(color: LightModeColors.background),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: AppSpacing.paddingLg,
          child: DecoratedBox(
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: LightModeColors.primaryContainer.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.qr_code, color: LightModeColors.primary),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Text('Test QR-code', style: context.textStyles.titleLarge?.bold)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Dreamflow Preview draait op web. Camera scannen is hier uitgeschakeld, maar je kunt wel een code plakken om de flow te testen.', style: context.textStyles.bodyMedium),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: 'QR-code / container code',
                      hintText: 'Bijv. CONT-000123',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08))),
                    ),
                    onSubmitted: (_) => _submit(context),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton.icon(
                    onPressed: () => _submit(context),
                    icon: const Icon(Icons.arrow_forward, color: Colors.white),
                    label: const Text('Gebruik code'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    final code = _controller.text.trim();
    if (code.isEmpty) return;
    widget.onCode(code);
  }
}
