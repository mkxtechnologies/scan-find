import 'package:flutter/foundation.dart';
import 'package:scan__vind/models/user.dart';
import 'package:scan__vind/services/onboarding_service.dart';
import 'package:scan__vind/supabase/supabase_config.dart';

class UserService {
  Future<User?> getCurrentUser() async {
    final authUser = SupabaseConfig.auth.currentUser;
    if (authUser == null) return null;

    try {
      // Ensure core records exist (profile/subscription/default location/QuickStash).
      await OnboardingService().ensureOnboarded(email: authUser.email ?? '');

      final profile = await SupabaseService.selectSingle('users', filters: {'id': authUser.id});
      final displayName = (profile?['display_name'] as String?)?.trim();
      return User(
        id: authUser.id,
        name: (displayName != null && displayName.isNotEmpty) ? displayName : 'Gebruiker',
        email: authUser.email ?? '',
        createdAt: authUser.createdAt != null ? DateTime.parse(authUser.createdAt!) : DateTime.now(),
      );
    } catch (e) {
      debugPrint('UserService getCurrentUser failed: $e');
      // If the DB tables are not applied yet, we still consider the user authenticated.
      return User(
        id: authUser.id,
        name: 'Gebruiker',
        email: authUser.email ?? '',
        createdAt: authUser.createdAt != null ? DateTime.parse(authUser.createdAt!) : DateTime.now(),
      );
    }
  }

  Future<Map<String, dynamic>?> getCurrentProfileRow() async {
    final uid = SupabaseApp.uid;
    if (uid == null) return null;
    return SupabaseService.selectSingle('users', filters: {'id': uid});
  }

  Future<void> clearUser() async {
    // Auth state is managed by Supabase; sign out via AuthManager.
  }
}
