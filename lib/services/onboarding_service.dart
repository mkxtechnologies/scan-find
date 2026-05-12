import 'package:flutter/foundation.dart';
import 'package:scan__vind/supabase/supabase_config.dart';

/// Ensures a newly authenticated user has all required core records.
///
/// Creates (if missing):
/// - `public.users` profile
/// - `public.subscriptions` row (Free defaults)
/// - default `public.locations` row
/// - hidden QuickStash `public.containers` row (`is_quickstash = true`)
///
/// This is implemented client-side for MVP.
/// Later you can move this to a DB trigger on `auth.users`.
class OnboardingService {
  Future<void> ensureOnboarded({required String email}) async {
    final uid = SupabaseApp.requireUid();

    // 1) Ensure profile row exists.
    Map<String, dynamic>? profile;
    try {
      profile = await SupabaseService.selectSingle('users', filters: {'id': uid});
    } catch (e) {
      debugPrint('Onboarding profile lookup failed: $e');
      rethrow;
    }

    if (profile == null) {
      final inserted = await SupabaseService.insert('users', {
        'id': uid,
        'owner_user_id': uid,
        'account_type': 'personal',
        'display_name': null,
      });
      profile = inserted.isNotEmpty ? inserted.first : null;
    }

    // 2) Subscription.
    String? subscriptionId = profile?['subscription_id'] as String?;
    if (subscriptionId == null || subscriptionId.isEmpty) {
      final subInserted = await SupabaseService.insert('subscriptions', {
        'owner_user_id': uid,
        'plan': 'free',
        'status': 'active',
        'can_use_quickstash': false,
        'can_use_documents': false,
        'max_locations': 1,
        'max_containers': 10,
        'max_items': 200,
        'max_members': 0,
        'max_documents': 0,
      });
      subscriptionId = subInserted.first['id'] as String;
    }

    // 3) Default location.
    String? defaultLocationId = profile?['default_location_id'] as String?;
    if (defaultLocationId == null || defaultLocationId.isEmpty) {
      final locInserted = await SupabaseService.insert('locations', {
        'owner_user_id': uid,
        'name': 'Thuis',
        'type': 'Woning',
        'is_active': true,
      });
      defaultLocationId = locInserted.first['id'] as String;
    }

    // 4) QuickStash container.
    String? quickstashContainerId = profile?['quickstash_container_id'] as String?;
    if (quickstashContainerId == null || quickstashContainerId.isEmpty) {
      final qsInserted = await SupabaseService.insert('containers', {
        'owner_user_id': uid,
        'location_id': defaultLocationId,
        'name': 'QuickStash',
        'type': 'system',
        'qr_code': null,
        'zone': null,
        'description': 'Hidden system container for QuickStash items',
        'is_archived': false,
        'is_quickstash': true,
      });
      quickstashContainerId = qsInserted.first['id'] as String;
    }

    // 5) Persist the link fields on profile.
    try {
      await SupabaseService.update(
        'users',
        {
          'owner_user_id': uid,
          'subscription_id': subscriptionId,
          'default_location_id': defaultLocationId,
          'quickstash_container_id': quickstashContainerId,
          'updated_at': DateTime.now().toIso8601String(),
        },
        filters: {'id': uid},
      );
    } catch (e) {
      debugPrint('Onboarding profile update failed: $e');
      rethrow;
    }
  }
}
