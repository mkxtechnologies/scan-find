import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:scan__vind/theme.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  void _goBranch(BuildContext context, int index) {
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNavigation(currentIndex: navigationShell.currentIndex, onSelect: (i) => _goBranch(context, i)),
    );
  }
}

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const AppBottomNavigation({super.key, required this.currentIndex, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedBg = LightModeColors.interactiveSoft;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: LightModeColors.surfaceContainerLowest,
          border: Border(top: BorderSide(color: LightModeColors.outlineVariant.withValues(alpha: 0.6), width: 1)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, -4))],
        ),
        child: SizedBox(
          height: 70,
          child: Row(
            children: [
              Expanded(child: _NavItem(icon: Icons.home_outlined, label: 'Home', isSelected: currentIndex == 0, selectedBg: selectedBg, selectedColor: cs.primary, onTap: () => onSelect(0))),
              Expanded(child: _NavItem(icon: Icons.inventory_2_outlined, label: 'Bakken', isSelected: currentIndex == 1, selectedBg: selectedBg, selectedColor: cs.primary, onTap: () => onSelect(1))),
              Expanded(child: Center(child: _ScanButton(isSelected: currentIndex == 2, onTap: () => onSelect(2)))),
              Expanded(child: _NavItem(icon: Icons.search, label: 'Zoeken', isSelected: currentIndex == 3, selectedBg: selectedBg, selectedColor: cs.primary, onTap: () => onSelect(3))),
              Expanded(child: _NavItem(icon: Icons.person_outline, label: 'Account', isSelected: currentIndex == 4, selectedBg: selectedBg, selectedColor: cs.primary, onTap: () => onSelect(4))),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color selectedBg;
  final Color selectedColor;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.label, required this.isSelected, required this.selectedBg, required this.selectedColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelSmall;
    final fg = isSelected ? selectedColor : LightModeColors.onSurfaceVariant;

    final radius = BorderRadius.circular(18);

    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minWidth: 74, maxWidth: 110),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : Colors.transparent,
            borderRadius: radius,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                style: textStyle?.copyWith(
                  color: fg,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: 0.1,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _ScanButton({required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: isSelected ? 1 : 0),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        final lift = lerpDouble(0, -10, t) ?? 0;
        return Transform.translate(
          offset: Offset(0, lift),
          child: child,
        );
      },
      child: Semantics(
        button: true,
        label: 'Scan',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: cs.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 22, offset: const Offset(0, 12)),
                  BoxShadow(color: cs.primary.withValues(alpha: 0.22), blurRadius: 18, offset: const Offset(0, 8)),
                ],
              ),
              child: Icon(Icons.qr_code_scanner, color: cs.onPrimary, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
