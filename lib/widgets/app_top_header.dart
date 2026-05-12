import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:scan__vind/theme.dart';

/// Shared top header used across the app (except Account/Settings), matching the
/// provided design.
class AppTopHeader extends StatelessWidget implements PreferredSizeWidget {
  /// Path to the brand logo asset.
  ///
  /// If the asset isn't present yet, a safe fallback icon will be shown.
  static const String defaultLogoAsset = 'assets/images/scan_find_logo.png';

  final String title;
  final VoidCallback? onNotifications;
  final String avatarText;
  final VoidCallback? onAvatarTap;
  final String logoAsset;
  final List<Widget> trailingActions;

  const AppTopHeader({
    super.key,
    this.title = 'Scan & Vind',
    this.onNotifications,
    this.avatarText = 'SV',
    this.onAvatarTap,
    this.logoAsset = defaultLogoAsset,
    this.trailingActions = const [],
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = context.textStyles;

    return AppBar(
      title: Text(title, style: text.titleLarge?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w800)),
      leadingWidth: 56,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.full)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: Image.asset(
              logoAsset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) {
                debugPrint('Logo asset not found ($logoAsset): $error');
                return Center(child: Icon(Icons.qr_code_2, color: cs.primary, size: 18));
              },
            ),
          ),
        ),
      ),
      actions: [
        ...trailingActions,
        IconButton(
          tooltip: 'Notificaties',
          onPressed: onNotifications ?? () => _comingSoon(context),
          icon: Icon(Icons.notifications_none, color: cs.onPrimary),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: InkWell(
            onTap: onAvatarTap,
            customBorder: const CircleBorder(),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: cs.secondary,
              child: Text(avatarText, style: TextStyle(color: cs.onSecondary, fontWeight: FontWeight.w800)),
            ),
          ),
        ),
      ],
    );
  }

  void _comingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Binnenkort beschikbaar in deze demo.')),
    );
  }
}
