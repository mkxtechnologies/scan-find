import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/quick_stash_service.dart';
import 'package:scan__vind/services/scanned_document_service.dart';
import 'package:scan__vind/services/subscription_service.dart';
import 'package:scan__vind/theme.dart';
import 'package:scan__vind/app_assets.dart';
import 'package:scan__vind/widgets/app_top_header.dart';
import 'package:scan__vind/widgets/qr_scanner/qr_scanner_view.dart';
import 'package:scan__vind/widgets/qr_scanner/qr_scanner_types.dart';

class QRScanScreen extends StatefulWidget {
  const QRScanScreen({super.key});

  @override
  State<QRScanScreen> createState() => _QRScanScreenState();
}

class _QRScanScreenState extends State<QRScanScreen> {
  QrScannerController? controller;
  bool _isProcessing = false;
  bool _isFlashOn = false;

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionService>();
    final cs = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    final cutOut = size.width * 0.68;

    return Scaffold(
      appBar: const AppTopHeader(),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _ScanBackground(planId: sub.planId),
          // Scanner is only meaningful on mobile. On web we show a beautiful scan
          // UI but route manual entry through the sheet.
          if (!kIsWeb)
            QrScannerView(
              cutOutSize: cutOut,
              onControllerCreated: (c) => setState(() => controller = c),
              onCode: (code) {
                if (!_isProcessing) _handleScan(code);
              },
            ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _ScanIconAction(
                        tooltip: 'Flash',
                        icon: _isFlashOn ? Icons.flash_on : Icons.flash_off,
                        onTap: kIsWeb
                            ? null
                            : () async {
                                try {
                                  await controller?.toggleFlash();
                                  if (mounted) setState(() => _isFlashOn = !_isFlashOn);
                                } catch (e) {
                                  debugPrint('Failed to toggle flash: $e');
                                }
                              },
                      ),
                      const SizedBox(width: 10),
                      _ScanIconAction(
                        tooltip: 'Handmatig invoeren',
                        icon: Icons.edit_outlined,
                        onTap: () => _showManualEntrySheet(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ScanFrame(size: cutOut),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: (Theme.of(context).brightness == Brightness.dark ? DarkModeColors.onImageTextScrim : LightModeColors.onImageTextScrim),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Scan een QR code',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Plaats de code binnen het frame',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onPrimary.withValues(alpha: 0.92), height: 1.35),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.containerMargin, 0, AppSpacing.containerMargin, 18),
                  child: Column(
                    children: [
                      const _ScanSectionLabel(text: 'Wat kun je doen?'),
                      const SizedBox(height: 10),
                      _FeatureCard(
                        icon: Icons.qr_code_2,
                        title: 'Scan een bestaande QR-code',
                        subtitle: 'Open direct de bak en zie alle items, tags en details.',
                        locked: false,
                        onTap: () => _showManualEntrySheet(context),
                      ),
                      const SizedBox(height: 10),
                      _FeatureCard(
                        icon: Icons.add_link,
                        title: 'Koppel een nieuwe QR-code aan een bak',
                        subtitle: 'Onbekende code? Maak meteen een nieuwe bak aan.',
                        locked: false,
                        onTap: () => context.pushNamed('container-new'),
                      ),
                      const SizedBox(height: 14),
                      const _ScanSectionLabel(text: 'Snel Opbergen'),
                      const SizedBox(height: 10),
                      _FeatureCard(
                        icon: Icons.flash_on,
                        title: 'QuickStash',
                        subtitle: 'Gebruik QuickStash voor spullen zonder vaste plek.',
                        badgeText: sub.canQuickStash ? null : 'Plus',
                        locked: !sub.canQuickStash,
                        onTap: () {
                          if (!sub.canQuickStash) {
                            _showFeatureLock(
                              context,
                              title: 'QuickStash is een Plus-functie',
                              description:
                                  'Sla items snel op zonder ze meteen aan een bak te koppelen. '
                                  'Upgrade naar Plus om QuickStash te activeren.',
                              requiredPlan: 'Plus',
                            );
                            return;
                          }
                          _showQuickStashSheet(context);
                        },
                      ),
                      const SizedBox(height: 14),
                      const _ScanSectionLabel(text: 'Documenten'),
                      const SizedBox(height: 10),
                      _FeatureCard(
                        icon: Icons.document_scanner_outlined,
                        title: 'Document scannen',
                        subtitle: 'Scan documenten en sla ze op met titel, tags en herinnering.',
                        badgeText: sub.canDocumentScan ? null : 'Pro',
                        locked: !sub.canDocumentScan,
                        onTap: () {
                          if (!sub.canDocumentScan) {
                            _showFeatureLock(
                              context,
                              title: 'Document scanner zit in Pro',
                              description:
                                  'Scan documenten met OCR en herinneringen. '
                                  'Upgrade naar Pro om documenten te kunnen scannen en bewaren.',
                              requiredPlan: 'Pro',
                            );
                            return;
                          }
                          _showDocumentScanSheet(context);
                        },
                      ),
                      const SizedBox(height: 14),
                      _HelpCard(
                        onTapManual: () => _showManualEntrySheet(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showFeatureLock(
    BuildContext context, {
    required String title,
    required String description,
    required String requiredPlan,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: LightModeColors.surfaceContainerLowest,
      builder: (sheetContext) => _FeatureLockSheet(
        title: title,
        description: description,
        requiredPlan: requiredPlan,
        onUpgrade: () {
          sheetContext.pop();
          context.push('/account');
        },
      ),
    );
  }

  Future<void> _showQuickStashSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: LightModeColors.surfaceContainerLowest,
      builder: (context) => const _QuickStashSheet(),
    );
  }

  Future<void> _showDocumentScanSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: LightModeColors.surfaceContainerLowest,
      builder: (context) => const _DocumentScanSheet(),
    );
  }

  Future<void> _showManualEntrySheet(BuildContext context) async {
    final code = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: LightModeColors.surfaceContainerLowest,
      builder: (context) => const _ManualQrEntrySheet(),
    );
    if (code == null || code.trim().isEmpty) return;
    if (!_isProcessing) _handleScan(code.trim());
  }

  void _handleScan(String qrCode) async {
    setState(() => _isProcessing = true);
    
    final containerService = context.read<ContainerService>();
    final container = containerService.getContainerByQrCode(qrCode);

    await controller?.pause();

    if (container != null) {
      if (mounted) {
        context.go('/containers/detail/${container.id}');
      }
    } else {
      if (mounted) {
        await _showNotFoundDialog(qrCode);
        await controller?.resume();
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _showNotFoundDialog(String qrCode) async {
    return showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(dialogContext).colorScheme.secondary.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.add_link, color: Theme.of(dialogContext).colorScheme.secondary),
            ),
            const SizedBox(width: AppSpacing.md),
            const Expanded(child: Text('QR-code nog niet gekoppeld')),
          ],
        ),
        content: Text(
          'De code "$qrCode" is nog niet aan een bak gekoppeld. '
          'Wil je nu een nieuwe bak aanmaken met deze QR-code?',
        ),
        actions: [
          TextButton(
            onPressed: () => dialogContext.pop(),
            child: const Text('Annuleren'),
          ),
          ElevatedButton(
            onPressed: () {
              dialogContext.pop();
              context.pushNamed(
                'container-new',
                queryParameters: {'qr': qrCode},
              );
            },
            child: const Text('Bak aanmaken'),
          ),
        ],
      ),
    );
  }
}

class _FeatureLockSheet extends StatelessWidget {
  final String title;
  final String description;
  final String requiredPlan;
  final VoidCallback onUpgrade;

  const _FeatureLockSheet({
    required this.title,
    required this.description,
    required this.requiredPlan,
    required this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 18 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cs.secondaryContainer.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cs.secondary.withValues(alpha: 0.35)),
                ),
                child: Icon(Icons.workspace_premium_outlined, color: cs.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.6)),
                ),
                child: Text(requiredPlan,
                    style: t.labelSmall?.copyWith(
                        fontWeight: FontWeight.w900, color: cs.onSurfaceVariant)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: t.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: onUpgrade,
              icon: Icon(Icons.workspace_premium_outlined, color: cs.onSecondary),
              label: Text(
                'Bekijk abonnementen',
                style: t.titleSmall?.copyWith(
                  color: cs.onSecondary,
                  fontWeight: FontWeight.w900,
                ),
              ),
              style: ElevatedButton.styleFrom(backgroundColor: cs.secondary),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => context.pop(),
              child: const Text('Later'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanIconAction extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onTap;

  const _ScanIconAction({required this.tooltip, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (Theme.of(context).brightness == Brightness.dark ? DarkModeColors.onImageTextScrim : LightModeColors.onImageTextScrim),
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Icon(icon, color: cs.onPrimary, size: 18),
        ),
      ),
    );
  }
}

class _ScanSectionLabel extends StatelessWidget {
  final String text;
  const _ScanSectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: t.labelLarge?.copyWith(color: Colors.white.withValues(alpha: 0.95), fontWeight: FontWeight.w900, letterSpacing: 0.2),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool locked;
  final String? badgeText;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.locked,
    required this.onTap,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: LightModeColors.surfaceContainerLowest.withValues(alpha: locked ? 0.82 : 0.92),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: (locked ? cs.surfaceContainerHighest : cs.secondaryContainer).withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(locked ? Icons.lock_outline : icon, color: locked ? cs.onSurfaceVariant : cs.secondary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: locked ? cs.onSurfaceVariant : cs.onSurface),
                          ),
                        ),
                        if (badgeText != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(AppRadius.full),
                              border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.55)),
                            ),
                            child: Text(badgeText!, style: t.labelSmall?.copyWith(fontWeight: FontWeight.w900, color: cs.onSurfaceVariant)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: t.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right, color: locked ? LightModeColors.onSurfaceVariant.withValues(alpha: 0.7) : LightModeColors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickStashSheet extends StatefulWidget {
  const _QuickStashSheet();

  @override
  State<_QuickStashSheet> createState() => _QuickStashSheetState();
}

class _QuickStashSheetState extends State<_QuickStashSheet> {
  final _picker = ImagePicker();
  final _itemController = TextEditingController();
  final _itemTagsController = TextEditingController();
  final _locController = TextEditingController();
  final _locTagsController = TextEditingController();

  XFile? _itemImage;
  Uint8List? _itemImageBytes;
  XFile? _locImage;
  Uint8List? _locImageBytes;
  bool _isSaving = false;

  @override
  void dispose() {
    _itemController.dispose();
    _itemTagsController.dispose();
    _locController.dispose();
    _locTagsController.dispose();
    super.dispose();
  }

  List<String> _parseTags(String raw) {
    final parts = raw.split(RegExp(r'[,\n]'));
    return parts.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
  }

  Future<void> _pickItemImage() async {
    try {
      final img = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
      if (img == null) return;
      final bytes = await img.readAsBytes();
      if (!mounted) return;
      setState(() {
        _itemImage = img;
        _itemImageBytes = bytes;
      });
    } catch (e) {
      debugPrint('QuickStash pick item image failed: $e');
    }
  }

  Future<void> _pickLocationImage() async {
    try {
      final img = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
      if (img == null) return;
      final bytes = await img.readAsBytes();
      if (!mounted) return;
      setState(() {
        _locImage = img;
        _locImageBytes = bytes;
      });
    } catch (e) {
      debugPrint('QuickStash pick location image failed: $e');
    }
  }

  Future<void> _save() async {
    final itemDesc = _itemController.text.trim();
    final locDesc = _locController.text.trim();
    if (itemDesc.isEmpty || locDesc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vul een item-beschrijving en opbergplek in.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await context.read<QuickStashService>().add(
        itemDescription: itemDesc,
        locationDescription: locDesc,
        itemTags: _parseTags(_itemTagsController.text),
        locationTags: _parseTags(_locTagsController.text),
        itemImagePath: _itemImage?.path,
        locationImagePath: _locImage?.path,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Opgeborgen!'), behavior: SnackBarBehavior.floating),
        );
        context.pop();
      }
    } catch (e) {
      debugPrint('QuickStash save failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Opslaan mislukt. Probeer opnieuw.'), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final t = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 18 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Snel opbergen', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text('Maak een snelle registratie met foto, tags en opbergplek.', style: t.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35)),
            const SizedBox(height: 18),
            _SheetSectionTitle(text: 'Item'),
            const SizedBox(height: 10),
            _PhotoPickRow(
              title: 'Foto item',
              subtitle: 'Maak een foto van het item',
              bytes: _itemImageBytes,
              onTap: _pickItemImage,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _itemController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Beschrijving',
                hintText: 'Bijv. oplader laptop, blauwe map…',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _itemTagsController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Tags (optioneel)',
                hintText: 'Bijv. kabels, werk, 2026',
                prefixIcon: Icon(Icons.sell_outlined),
              ),
            ),
            const SizedBox(height: 18),
            _SheetSectionTitle(text: 'Opbergplek'),
            const SizedBox(height: 10),
            _PhotoPickRow(
              title: 'Foto opbergplek',
              subtitle: 'Optioneel: foto van de plek',
              bytes: _locImageBytes,
              onTap: _pickLocationImage,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Beschrijving opbergplek',
                hintText: 'Bijv. kast rechtsboven, garage plank 2…',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locTagsController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Tags opbergplek (optioneel)',
                hintText: 'Bijv. zolder, winter, voorraad',
                prefixIcon: Icon(Icons.sell_outlined),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: Icon(Icons.check, color: Theme.of(context).colorScheme.onPrimary),
                label: Text(
                  _isSaving ? 'Opslaan…' : 'Opslaan',
                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentScanSheet extends StatefulWidget {
  const _DocumentScanSheet();

  @override
  State<_DocumentScanSheet> createState() => _DocumentScanSheetState();
}

class _DocumentScanSheetState extends State<_DocumentScanSheet> {
  final _picker = ImagePicker();
  final _titleController = TextEditingController();
  final _tagsController = TextEditingController();
  final _ocrController = TextEditingController();

  XFile? _image;
  Uint8List? _imageBytes;
  bool _isOcrRunning = false;
  bool _isSaving = false;
  DateTime? _reminderDate;
  String _reminderType = 'Overig';

  static const _reminderTypes = <String>['Versturen', 'Betalen', 'Indienen', 'Reageren', 'Opbergen', 'Herinneren', 'Overig'];

  @override
  void dispose() {
    _titleController.dispose();
    _tagsController.dispose();
    _ocrController.dispose();
    super.dispose();
  }

  List<String> _parseTags(String raw) {
    final parts = raw.split(RegExp(r'[,\n]'));
    return parts.map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();
  }

  Future<void> _pickDocumentImage() async {
    try {
      final img = await _picker.pickImage(source: ImageSource.camera, imageQuality: 92);
      if (img == null) return;
      final bytes = await img.readAsBytes();
      if (!mounted) return;
      setState(() {
        _image = img;
        _imageBytes = bytes;
      });
    } catch (e) {
      debugPrint('DocumentScan pick image failed: $e');
    }
  }

  Future<void> _runOcr() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OCR is momenteel alleen beschikbaar op mobiel.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    final img = _image;
    if (img == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maak eerst een foto van het document.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    setState(() => _isOcrRunning = true);
    try {
      final input = InputImage.fromFilePath(img.path);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final result = await recognizer.processImage(input);
      await recognizer.close();
      if (!mounted) return;
      setState(() {
        _ocrController.text = result.text;
        if (_titleController.text.trim().isEmpty) {
          _titleController.text = 'Document ${DateTime.now().day}-${DateTime.now().month}';
        }
      });
    } catch (e) {
      debugPrint('DocumentScan OCR failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OCR mislukt. Probeer een scherpere foto.'), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _isOcrRunning = false);
    }
  }

  Future<void> _pickReminderDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _reminderDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) return;
    if (!mounted) return;
    setState(() => _reminderDate = picked);
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geef het document een titel.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maak eerst een scan/foto van het document.'), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await context.read<ScannedDocumentService>().add(
        title: title,
        ocrText: _ocrController.text,
        tags: _parseTags(_tagsController.text),
        imagePath: _image?.path,
        reminderDate: _reminderDate,
        reminderType: _reminderType,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document opgeslagen.'), behavior: SnackBarBehavior.floating),
        );
        context.pop();
      }
    } catch (e) {
      debugPrint('DocumentScan save failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Opslaan mislukt. Probeer opnieuw.'), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 18 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Document scannen', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text('Maak een scan en laat OCR de tekst uitlezen voor snelle zoekbaarheid.', style: t.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35)),
            const SizedBox(height: 18),
            _PhotoPickRow(
              title: 'Scan',
              subtitle: 'Maak een foto van je document',
              bytes: _imageBytes,
              onTap: _pickDocumentImage,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: _isOcrRunning ? null : _runOcr,
                      icon: Icon(Icons.auto_awesome, color: cs.onSurface),
                      label: Text(_isOcrRunning ? 'OCR…' : 'OCR uitvoeren', style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: _pickReminderDate,
                      icon: Icon(Icons.event_outlined, color: cs.onSurface),
                      label: Text(
                        _reminderDate == null ? 'Datum' : '${_reminderDate!.day}-${_reminderDate!.month}-${_reminderDate!.year}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _reminderType,
              items: _reminderTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              decoration: const InputDecoration(
                labelText: 'Type herinnering',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              onChanged: (v) {
                if (v == null) return;
                setState(() => _reminderType = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Titel',
                hintText: 'Bijv. Factuur energieleverancier',
                prefixIcon: Icon(Icons.title_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tagsController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Tags (optioneel)',
                hintText: 'Bijv. factuur, zorg, 2026',
                prefixIcon: Icon(Icons.sell_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ocrController,
              minLines: 4,
              maxLines: 10,
              decoration: const InputDecoration(
                labelText: 'OCR tekst',
                hintText: 'Voer OCR uit of plak tekst…',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: Icon(Icons.save_outlined, color: Theme.of(context).colorScheme.onPrimary),
                label: Text(_isSaving ? 'Opslaan…' : 'Opslaan', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetSectionTitle extends StatelessWidget {
  final String text;
  const _SheetSectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900));
  }
}

class _PhotoPickRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final Uint8List? bytes;
  final VoidCallback onTap;

  const _PhotoPickRow({required this.title, required this.subtitle, required this.bytes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.7)),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: LightModeColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: LightModeColors.outlineVariant.withValues(alpha: 0.7)),
              ),
              clipBehavior: Clip.antiAlias,
              child: bytes == null
                  ? Icon(Icons.camera_alt_outlined, color: cs.onSurfaceVariant)
                  : Image.memory(bytes!, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: t.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.chevron_right, color: LightModeColors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _ScanBackground extends StatelessWidget {
  final String planId;

  const _ScanBackground({required this.planId});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(AppAssets.scanBackground, fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.45),
                Colors.black.withValues(alpha: 0.20),
                Colors.black.withValues(alpha: 0.55),
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
        ),
      ],
    );
  }
}

class _ScanFrame extends StatelessWidget {
  final double size;

  const _ScanFrame({required this.size});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final corner = size * 0.18;
    final stroke = 3.0;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ScanFramePainter(color: cs.secondary, corner: corner, stroke: stroke),
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  final Color color;
  final double corner;
  final double stroke;

  _ScanFramePainter({required this.color, required this.corner, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, corner)
        ..lineTo(0, 0)
        ..lineTo(corner, 0),
      p,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - corner, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, corner),
      p,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - corner)
        ..lineTo(0, size.height)
        ..lineTo(corner, size.height),
      p,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(size.width - corner, size.height)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width, size.height - corner),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanFramePainter oldDelegate) => oldDelegate.color != color || oldDelegate.corner != corner || oldDelegate.stroke != stroke;
}

class _HelpCard extends StatelessWidget {
  final VoidCallback onTapManual;

  const _HelpCard({required this.onTapManual});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTapManual,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: LightModeColors.surfaceContainerLowest.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(Icons.info_outline, color: cs.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hulp nodig?', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 2),
                    Text('Voer de code handmatig in als scannen niet werkt.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.chevron_right, color: LightModeColors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManualQrEntrySheet extends StatefulWidget {
  const _ManualQrEntrySheet();

  @override
  State<_ManualQrEntrySheet> createState() => _ManualQrEntrySheetState();
}

class _ManualQrEntrySheetState extends State<_ManualQrEntrySheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 18 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Code handmatig invoeren', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text('Plak of typ de QR-/container-code om de flow te testen of als de camera niet werkt.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LightModeColors.onSurfaceVariant, height: 1.35)),
          const SizedBox(height: 22),
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'QR-code / container code',
              hintText: 'Bijv. CONT-000123',
              prefixIcon: Icon(Icons.qr_code_2),
            ),
            onSubmitted: (v) => context.pop(v.trim()),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => context.pop(_controller.text.trim()),
              icon: Icon(Icons.arrow_forward, color: Theme.of(context).colorScheme.onPrimary),
              label: Text('Gebruik code', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}
