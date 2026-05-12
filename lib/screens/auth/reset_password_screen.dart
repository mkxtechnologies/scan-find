import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _p1.dispose();
    _p2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      final a = _p1.text;
      final b = _p2.text;
      if (a.length < 8) {
        setState(() => _error = 'Kies een wachtwoord van minimaal 8 tekens.');
        return;
      }
      if (a != b) {
        setState(() => _error = 'Wachtwoorden komen niet overeen.');
        return;
      }

      await Supabase.instance.client.auth.updateUser(UserAttributes(password: a));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Wachtwoord aangepast. Je kunt nu inloggen.')));
      context.go('/login');
    } catch (e) {
      debugPrint('Reset password failed: $e');
      if (!mounted) return;
      setState(() => _error = 'Wachtwoord instellen mislukt. Vraag opnieuw een recovery link aan.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nieuw wachtwoord', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('Stel een nieuw wachtwoord in voor je account.', style: text.bodyMedium),
                    const SizedBox(height: 16),
                    TextField(controller: _p1, obscureText: true, decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline), labelText: 'Nieuw wachtwoord')),
                    const SizedBox(height: 12),
                    TextField(controller: _p2, obscureText: true, decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_reset_outlined), labelText: 'Herhaal wachtwoord')),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: text.bodyMedium?.copyWith(color: cs.error)),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.4)) : const Text('Opslaan'),
                      ),
                    ),
                    if (kIsWeb) ...[
                      const SizedBox(height: 10),
                      TextButton(onPressed: _busy ? null : () => context.go('/login'), child: const Text('Terug naar login')),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
