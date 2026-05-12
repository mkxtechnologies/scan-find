import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Simple access checks for the web-only admin panel.
///
/// For now, we treat a single email address as `superadmin`.
/// Later we can replace this with a DB-backed role model (e.g. members.role).
class AdminAccessService {
  static const String superAdminEmail = 'info@mkxtechnologies.com';

  static bool isWebAdminPanelAllowed({required sb.User? authUser}) {
    if (!kIsWeb) return false;
    final email = authUser?.email?.trim().toLowerCase();
    return email == superAdminEmail;
  }
}
