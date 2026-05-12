import 'package:flutter/foundation.dart';
import 'package:scan__vind/services/user_service.dart';
import 'package:scan__vind/supabase/supabase_config.dart';

/// Subscription/entitlement state loaded from Supabase `public.subscriptions`.
///
/// Apple IAP validation still happens client-side, but the resulting entitlement
/// mirror is stored here for access control and record limits.
class SubscriptionService extends ChangeNotifier {
  static const String planFree = 'free';
  static const String planPlus = 'plus';
  static const String planFamily = 'family';
  static const String planPro = 'pro';
  static const String planBusiness = 'business';

  bool _initialized = false;
  bool _isLoading = false;

  String _planId = planFree;
  bool _canQuickStash = false;
  bool _canDocuments = false;
  int _maxLocations = 1;
  int _maxContainers = 10;
  int _maxItems = 200;
  int _maxMembers = 0;
  int _maxDocuments = 0;

  bool get isInitialized => _initialized;
  bool get isLoading => _isLoading;
  String get planId => _planId;

  bool get hasPlus => _planRank(_planId) >= _planRank(planPlus);
  bool get hasFamily => _planRank(_planId) >= _planRank(planFamily);
  bool get hasPro => _planRank(_planId) >= _planRank(planPro);
  bool get hasBusiness => _planId == planBusiness;

  bool get canQuickStash => _canQuickStash || hasPlus;
  bool get canDocumentScan => _canDocuments || hasPro || hasBusiness;

  int get maxLocations => _maxLocations;
  int get maxContainers => _maxContainers;
  int get maxItems => _maxItems;
  int get maxMembers => _maxMembers;
  int get maxDocuments => _maxDocuments;

  int _planRank(String id) => switch (id) {
        planFree => 0,
        planPlus => 1,
        planFamily => 2,
        planPro => 3,
        planBusiness => 4,
        _ => 0,
      };

  Future<void> init() async {
    if (_initialized) return;
    await refresh();
    _initialized = true;
    notifyListeners();
  }

  Future<void> refresh() async {
    final uid = SupabaseApp.uid;
    if (uid == null) {
      _planId = planFree;
      _applyDefaults();
      return;
    }

    _isLoading = true;
    notifyListeners();
    try {
      // Ensure onboarding has created profile + subscription.
      await UserService().getCurrentUser();
      final profile = await SupabaseService.selectSingle('users', filters: {'id': uid});
      final subId = profile?['subscription_id'] as String?;
      if (subId == null || subId.isEmpty) {
        _planId = planFree;
        _applyDefaults();
        return;
      }

      final sub = await SupabaseService.selectSingle('subscriptions', filters: {'id': subId});
      if (sub == null) {
        _planId = planFree;
        _applyDefaults();
        return;
      }

      _planId = (sub['plan'] as String?) ?? planFree;
      _canQuickStash = (sub['can_use_quickstash'] as bool?) ?? false;
      _canDocuments = (sub['can_use_documents'] as bool?) ?? false;
      _maxLocations = (sub['max_locations'] as int?) ?? 1;
      _maxContainers = (sub['max_containers'] as int?) ?? 10;
      _maxItems = (sub['max_items'] as int?) ?? 200;
      _maxMembers = (sub['max_members'] as int?) ?? 0;
      _maxDocuments = (sub['max_documents'] as int?) ?? 0;
    } catch (e) {
      debugPrint('SubscriptionService refresh failed: $e');
      _planId = planFree;
      _applyDefaults();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _applyDefaults() {
    _canQuickStash = false;
    _canDocuments = false;
    _maxLocations = 1;
    _maxContainers = 10;
    _maxItems = 200;
    _maxMembers = 0;
    _maxDocuments = 0;
  }

  /// For admin/testing UI: updates the plan in Supabase.
  /// In production you should only update this after validating Apple IAP.
  Future<void> setPlanId(String value) async {
    if (value == _planId) return;
    final uid = SupabaseApp.uid;
    if (uid == null) return;

    try {
      final profile = await SupabaseService.selectSingle('users', filters: {'id': uid});
      final subId = profile?['subscription_id'] as String?;
      if (subId == null || subId.isEmpty) return;
      await SupabaseService.update('subscriptions', {'plan': value, 'updated_at': DateTime.now().toIso8601String()}, filters: {'id': subId});
      await refresh();
    } catch (e) {
      debugPrint('SubscriptionService setPlanId failed: $e');
    }
  }
}
