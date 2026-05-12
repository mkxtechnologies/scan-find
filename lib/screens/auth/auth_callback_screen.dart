import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Handles Supabase email links (magic link + password recovery) on web.
///
/// Supabase appends tokens to the URL fragment. On web we must explicitly
/// call `getSessionFromUrl` to persist the session.
class AuthCallbackScreen extends StatefulWidget {
  const AuthCallbackScreen({super.key});

  @override
  State<AuthCallbackScreen> createState() => _AuthCallbackScreenState();
}

class _AuthCallbackScreenState extends State<AuthCallbackScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _handle();
  }

  Map<String, String> _parseFragmentParams(Uri uri) {
    // Normally Supabase returns tokens in the URL fragment.
    // If go_router redirects, fragments can be lost; we preserve them via the
    // special `__fragment` query param.
    final preserved = uri.queryParameters['__fragment'];
    final frag = uri.fragment.isNotEmpty ? uri.fragment : (preserved ?? '');
    if (frag.isEmpty) return const {};
    final idx = frag.indexOf('?');
    final q = idx >= 0 ? frag.substring(idx + 1) : frag;
    try {
      return Uri.splitQueryString(q);
    } catch (_) {
      return const {};
    }
  }

  Map<String, String> _parseAllParams(Uri uri) {
    // Supabase may return parameters either in the query (PKCE code) or in the
    // fragment (implicit flow / legacy). We support both.
    final merged = <String, String>{};
    merged.addAll(uri.queryParameters);
    merged.addAll(_parseFragmentParams(uri));
    return merged;
  }

  Future<void> _handle() async {
    if (!kIsWeb) {
      // Mobile deep links are handled later via scheme/universal links.
      if (!mounted) return;
      context.go('/login');
      return;
    }

    try {
      final uri = Uri.base;
      // Persist session from magic-link / recovery URL.
      await Supabase.instance.client.auth.getSessionFromUrl(uri);

      final params = _parseAllParams(uri);
      final type = params['type'];
      final next = params['next'];
      if (!mounted) return;

      if (type == 'recovery') {
        context.go('/reset-password');
      } else if (next != null && next.startsWith('/')) {
        context.go(next);
      } else {
        // magiclink / signup / invite
        context.go('/');
      }
    } catch (e) {
      debugPrint('Auth callback failed: $e');
      if (!mounted) return;
      setState(() => _error = 'Inloggen via email-link mislukt. Probeer het opnieuw.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.6)),
                const SizedBox(height: 14),
                Text('Bezig met inloggen…', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error), textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  FilledButton(onPressed: () => context.go('/login'), child: const Text('Terug naar login')),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
