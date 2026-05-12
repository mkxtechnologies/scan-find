import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:scan__vind/nav.dart';
import 'package:scan__vind/services/user_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
    _navTimer = Timer(const Duration(milliseconds: 1250), _resolveNext);
  }

  Future<void> _resolveNext() async {
    try {
      final user = await UserService().getCurrentUser();
      if (!mounted) return;
      context.go(user == null ? AppRoutes.login : AppRoutes.home);
    } catch (e) {
      debugPrint('Splash resolve failed: $e');
      if (!mounted) return;
      context.go(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cs.primary, cs.primary.withValues(alpha: 0.82), cs.primary.withValues(alpha: 0.70)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              const _SplashWaves(),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 106,
                        height: 106,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 30, offset: const Offset(0, 18))],
                        ),
                        child: Icon(Icons.qr_code_2, color: Colors.white.withValues(alpha: 0.90), size: 46),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Scan&Vind',
                        textAlign: TextAlign.center,
                        style: text.headlineLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Directe toegang tot locaties en\ninformatie via een simpele scan.',
                        textAlign: TextAlign.center,
                        style: text.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.65), height: 1.45),
                      ),
                      const SizedBox(height: 28),
                      _LoadingDots(controller: _controller),
                      const SizedBox(height: 10),
                      Text(
                        'LADEN…',
                        style: text.labelLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.35),
                          letterSpacing: 2.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatelessWidget {
  const _LoadingDots({required this.controller});

  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = (t + i * 0.14) % 1.0;
            final y = (1 - (phase * 2 - 1).abs()) * 8;
            final alpha = 0.40 + (1 - (phase * 2 - 1).abs()) * 0.45;
            return Transform.translate(
              offset: Offset(0, -y),
              child: Container(
                margin: EdgeInsets.only(left: i == 0 ? 0 : 8),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: alpha),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _SplashWaves extends StatelessWidget {
  const _SplashWaves();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: 130,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(46), topRight: Radius.circular(46)),
                ),
              ),
            ),
            Positioned(
              left: -40,
              right: -40,
              bottom: -60,
              child: Container(
                height: 170,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(120),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
