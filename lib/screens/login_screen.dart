import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:scan__vind/nav.dart';
import 'package:scan__vind/services/user_service.dart';
import 'package:provider/provider.dart';
import 'package:scan__vind/services/location_service.dart';
import 'package:scan__vind/services/container_service.dart';
import 'package:scan__vind/services/item_service.dart';
import 'package:scan__vind/services/subscription_service.dart';
import 'package:scan__vind/services/tag_service.dart';
import 'package:scan__vind/theme.dart';
import 'package:scan__vind/auth/supabase_auth_manager.dart';
import 'package:scan__vind/app_assets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showBackendHint() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: LightModeColors.surfaceContainerLowest,
      builder: (context) {
        final t = Theme.of(context).textTheme;
        final cs = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Zakelijk inloggen (SSO)',
                  style: t.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(
                'Single Sign-On (SAML/SSO) is bedoeld voor teams en wordt later toegevoegd. '
                'Voor nu kun je inloggen met e-mail/wachtwoord of Google.',
                style: t.bodyMedium
                    ?.copyWith(color: LightModeColors.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(backgroundColor: cs.secondary),
                  child: const Text('Begrepen'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _login() async {
    setState(() {
      _error = null;
      _isLoading = true;
    });

    try {
      final email = _email.text.trim();
      final password = _password.text;

      if (!email.contains('@') || !email.contains('.')) {
        setState(() => _error = 'Vul een geldig e-mailadres in.');
        return;
      }
      if (password.length < 4) {
        setState(() => _error = 'Wachtwoord is te kort.');
        return;
      }

      final authUser =
          await SupabaseAuthManager().signInWithEmail(context, email, password);
      if (authUser == null) {
        setState(() => _error = 'Inloggen mislukt. Controleer je gegevens.');
        return;
      }

      // Ensure the user's core records exist.
      await UserService().getCurrentUser();
      // Reload Supabase-backed services now that we have a session.
      if (mounted) {
        await Future.wait([
          context.read<SubscriptionService>().refresh(),
          context.read<LocationService>().loadLocations(),
          context.read<ContainerService>().loadContainers(),
          context.read<ItemService>().loadItems(),
          context.read<TagService>().load(),
        ]);
      }
      if (!mounted) return;
      final next = GoRouterState.of(context).uri.queryParameters['next'];
      if (next != null && next.startsWith('/')) {
        context.go(next);
      } else {
        context.go(AppRoutes.home);
      }
    } catch (e) {
      debugPrint('Login failed: $e');
      if (!mounted) return;
      setState(() => _error = 'Inloggen mislukt. Probeer het opnieuw.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() {
      _error = null;
      _isLoading = true;
    });

    try {
      await SupabaseAuthManager().signInWithGoogle(context);
      // On web, the call triggers a redirect; code below may not run.
      if (!mounted) return;
      final next = GoRouterState.of(context).uri.queryParameters['next'];
      context
          .go((next != null && next.startsWith('/')) ? next : AppRoutes.home);
    } catch (e) {
      debugPrint('Google login failed: $e');
      if (!mounted) return;
      setState(
          () => _error = 'Inloggen met Google mislukt. Probeer het opnieuw.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _error = 'Vul eerst je e-mailadres in.');
      return;
    }

    setState(() {
      _error = null;
      _isLoading = true;
    });

    try {
      await SupabaseAuthManager().resetPassword(email: email, context: context);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Recovery e-mail verstuurd. Open de link om een nieuw wachtwoord te kiezen.')),
      );
    } catch (e) {
      debugPrint('Forgot password failed: $e');
      if (!mounted) return;
      setState(() => _error = 'Kon recovery e-mail niet versturen.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showRequestAccessSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: LightModeColors.surfaceContainerLowest,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nog geen account?',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(
              'Scan & Vind is in actieve ontwikkeling. '
              'Wil je toegang of een korte demo voor je gezin of team? '
              'Laat ons weten waar je naar op zoek bent, dan nemen we contact op.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: LightModeColors.onSurfaceVariant,
                    height: 1.35,
                  ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LightModeColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                    color:
                        LightModeColors.outlineVariant.withValues(alpha: 0.7)),
              ),
              child: Row(
                children: [
                  Icon(Icons.mail_outline,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Mail ons: support@scanenvind.nl',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Begrepen')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          _LoginBackground(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) {
                final maxWidth = c.maxWidth >= 980 ? 980.0 : 560.0;
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                      child: Column(
                        children: [
                          const SizedBox(height: 6),
                          _BrandHeader(),
                          const SizedBox(height: AppSpacing.lg),
                          Card(
                            clipBehavior: Clip.antiAlias,
                            child: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 20, 20, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Inloggen',
                                    style: text.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: cs.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Log in om je locaties, bakken, items en documenten te beheren.',
                                    style: text.bodyMedium?.copyWith(
                                      color: LightModeColors.onSurfaceVariant,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Text(
                                    'E-mailadres',
                                    style: text.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: LightModeColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _email,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: const InputDecoration(
                                      prefixIcon: Icon(Icons.mail_outline),
                                      hintText: 'naam@bedrijf.nl',
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Wachtwoord',
                                          style: text.labelLarge?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: LightModeColors.onSurface,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed:
                                            _isLoading ? null : _forgotPassword,
                                        child:
                                            const Text('Wachtwoord vergeten?'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _password,
                                    obscureText: _obscure,
                                    decoration: InputDecoration(
                                      prefixIcon:
                                          const Icon(Icons.lock_outline),
                                      hintText: '••••••••',
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(
                                            () => _obscure = !_obscure),
                                        icon: Icon(
                                          _obscure
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_error != null) ...[
                                    const SizedBox(height: 12),
                                    _ErrorBanner(text: _error!),
                                  ],
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 54,
                                    child: ElevatedButton.icon(
                                      onPressed: _isLoading ? null : _login,
                                      icon: _isLoading
                                          ? SizedBox(
                                              width: 18,
                                              height: 18,
                                              child:
                                                  CircularProgressIndicator(
                                                strokeWidth: 2.4,
                                                color: cs.onSecondary,
                                              ),
                                            )
                                          : Icon(Icons.login,
                                              color: cs.onSecondary),
                                      label: Text(
                                        _isLoading
                                            ? 'Inloggen…'
                                            : 'Inloggen',
                                        style: text.titleMedium?.copyWith(
                                          color: cs.onSecondary,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _DividerLabel(text: 'Of ga verder met'),
                                  const SizedBox(height: 14),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: OutlinedButton.icon(
                                      onPressed: _isLoading
                                          ? null
                                          : _loginWithGoogle,
                                      icon: Container(
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: LightModeColors.background,
                                          borderRadius:
                                              BorderRadius.circular(99),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'G',
                                          style: text.labelLarge?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: cs.primary,
                                          ),
                                        ),
                                      ),
                                      label: Text(
                                        'Google',
                                        style: text.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: OutlinedButton.icon(
                                      onPressed:
                                          _isLoading ? null : _showBackendHint,
                                      icon: Icon(Icons.key_outlined,
                                          color: cs.primary),
                                      label: Text(
                                        'Zakelijk (SSO)',
                                        style: text.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Center(
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          'Nog geen account? ',
                                          style: text.bodyMedium?.copyWith(
                                            color: LightModeColors
                                                .onSurfaceVariant,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: _showRequestAccessSheet,
                                          child: Text(
                                            'Vraag toegang aan',
                                            style: text.bodyMedium?.copyWith(
                                              color: cs.secondary,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _TrustRow(),
                          const SizedBox(height: 8),
                          if (kIsWeb) _WebHint(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginBackground extends StatelessWidget {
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
                Colors.black.withValues(alpha: 0.42),
                Colors.black.withValues(alpha: 0.10),
                Colors.black.withValues(alpha: 0.38),
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
        ),
      ],
    );
  }
}

class _BrandHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      decoration: BoxDecoration(
        color: LightModeColors.onImageTextScrim,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            ),
            padding: const EdgeInsets.all(10),
            child: Image.asset(
              AppAssets.logo,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stack) =>
                  Icon(Icons.qr_code_2, color: cs.onPrimary, size: 28),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scan & Vind',
                  style: t.titleLarge
                      ?.copyWith(color: cs.onPrimary, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  'Alles terugvinden in seconden.',
                  style: t.bodyMedium?.copyWith(
                    color: cs.onPrimary.withValues(alpha: 0.92),
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Scan QR-codes, beheer bakken, locaties, documenten en items op één centrale plek.',
                  style: t.bodySmall?.copyWith(
                    color: cs.onPrimary.withValues(alpha: 0.90),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    _BulletPill(icon: Icons.qr_code_2, label: 'QR-code beheer'),
                    _BulletPill(icon: Icons.flash_on, label: 'QuickStash'),
                    _BulletPill(icon: Icons.document_scanner_outlined, label: 'Document scanner'),
                    _BulletPill(icon: Icons.inventory_2_outlined, label: 'Locaties & bakken'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BulletPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: cs.onPrimary.withValues(alpha: 0.95)),
          const SizedBox(width: 6),
          Text(
            label,
            style: t.labelSmall?.copyWith(
              color: cs.onPrimary.withValues(alpha: 0.92),
              fontWeight: FontWeight.w800,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _DividerLabel extends StatelessWidget {
  final String text;
  const _DividerLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: LightModeColors.outline.withValues(alpha: 0.25),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: t.bodySmall?.copyWith(color: LightModeColors.onSurfaceVariant),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: LightModeColors.outline.withValues(alpha: 0.25),
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String text;
  const _ErrorBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: t.bodyMedium?.copyWith(color: cs.onErrorContainer),
      ),
    );
  }
}

class _TrustRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: LightModeColors.onImageTextScrim,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_user_outlined,
              size: 18, color: cs.onPrimary.withValues(alpha: 0.92)),
          const SizedBox(width: 8),
          Text(
            'Beveiligde verbinding',
            style: t.bodySmall
                ?.copyWith(color: cs.onPrimary.withValues(alpha: 0.92)),
          ),
        ],
      ),
    );
  }
}

class _WebHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Text(
      'Tip: op web kan Google inloggen een redirect openen.',
      textAlign: TextAlign.center,
      style: t.bodySmall?.copyWith(
        color: cs.onPrimary.withValues(alpha: 0.88),
        height: 1.35,
      ),
    );
  }
}
