import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:scan__vind/auth/auth_manager.dart';
import 'package:scan__vind/supabase/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

class SupabaseAuthManager extends AuthManager with EmailSignInManager, GoogleSignInManager {
  @override
  sb.User? get currentUser => SupabaseConfig.auth.currentUser;

  @override
  Future<void> signOut() async {
    try {
      await SupabaseConfig.auth.signOut();
    } catch (e) {
      debugPrint('Supabase signOut failed: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteUser(BuildContext context) async {
    // Client-side user deletion requires an admin/service-role context.
    // For now we sign the user out; implement true deletion via an Edge Function later.
    await signOut();
  }

  @override
  Future<void> updateEmail({required String email, required BuildContext context}) async {
    try {
      await SupabaseConfig.auth.updateUser(sb.UserAttributes(email: email));
    } catch (e) {
      debugPrint('Supabase updateEmail failed: $e');
      rethrow;
    }
  }

  @override
  Future<void> resetPassword({required String email, required BuildContext context}) async {
    try {
      // IMPORTANT (web): include an explicit callback *path* and a stable marker.
      // If the URL isn't allow-listed in Supabase Auth settings, Supabase will
      // silently fall back to the project Site URL (often just http://localhost:3000),
      // which lands on '/' and the app won't show the reset-password UI.
      final redirectTo = kIsWeb ? '${Uri.base.origin}/auth/callback?type=recovery' : null;
      await SupabaseConfig.auth.resetPasswordForEmail(email, redirectTo: redirectTo);
    } catch (e) {
      debugPrint('Supabase resetPassword failed: $e');
      rethrow;
    }
  }

  @override
  Future<sb.User?> signInWithGoogle(BuildContext context) async {
    try {
      // For web, Supabase performs a full-page redirect and returns with `?code=...`.
      // We send users back to our stable callback route, optionally including a `next`.
      final next = Uri.base.queryParameters['next'];
      final nextParam = (next != null && next.startsWith('/')) ? '&next=${Uri.encodeComponent(next)}' : '';
      final redirectTo = kIsWeb ? '${Uri.base.origin}/auth/callback?type=oauth$nextParam' : null;

      await SupabaseConfig.auth.signInWithOAuth(sb.OAuthProvider.google, redirectTo: redirectTo);
      return SupabaseConfig.auth.currentUser;
    } catch (e) {
      debugPrint('Supabase signInWithGoogle failed: $e');
      rethrow;
    }
  }

  @override
  Future<sb.User?> signInWithEmail(BuildContext context, String email, String password) async {
    try {
      final res = await SupabaseConfig.auth.signInWithPassword(email: email, password: password);
      return res.user;
    } catch (e) {
      debugPrint('Supabase signInWithEmail failed: $e');
      rethrow;
    }
  }

  @override
  Future<sb.User?> createAccountWithEmail(BuildContext context, String email, String password) async {
    try {
      final res = await SupabaseConfig.auth.signUp(email: email, password: password);
      return res.user;
    } catch (e) {
      debugPrint('Supabase createAccountWithEmail failed: $e');
      rethrow;
    }
  }
}
