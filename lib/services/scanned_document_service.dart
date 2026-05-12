import 'package:flutter/foundation.dart';
import 'package:scan__vind/models/scanned_document.dart';
import 'package:scan__vind/supabase/supabase_config.dart';

class ScannedDocumentService extends ChangeNotifier {
  List<ScannedDocument> _docs = [];
  bool _isLoading = false;

  List<ScannedDocument> get documents => _docs;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    final uid = SupabaseApp.uid;
    _isLoading = true;
    notifyListeners();
    try {
      if (uid == null) {
        _docs = [];
        return;
      }

      final rows = await SupabaseService.select(
        'documents',
        filters: {'owner_user_id': uid},
        orderBy: 'created_at',
        ascending: false,
      );

      // Map DB rows into existing local model (MVP).
      _docs = rows
          .map((r) => ScannedDocument(
                id: r['id'] as String,
                title: (r['title'] as String?) ?? '',
                tags: const [],
                imagePath: r['file_path'] as String?,
                ocrText: (r['description'] as String?) ?? '',
                reminderDate: r['reminder_at'] != null ? DateTime.tryParse(r['reminder_at'] as String) : null,
                reminderType: (r['doc_type'] as String?) ?? 'Overig',
                createdAt: DateTime.tryParse((r['created_at'] as String?) ?? '') ?? DateTime.now(),
                updatedAt: DateTime.tryParse((r['updated_at'] as String?) ?? '') ?? DateTime.now(),
              ))
          .toList();
    } catch (e) {
      debugPrint('ScannedDocumentService load failed: $e');
      _docs = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> add({
    required String title,
    required String ocrText,
    List<String> tags = const [],
    String? imagePath,
    DateTime? reminderDate,
    required String reminderType,
  }) async {
    final uid = SupabaseApp.requireUid();
    try {
      final inserted = await SupabaseService.insert('documents', {
        'owner_user_id': uid,
        'title': title.trim(),
        'doc_type': reminderType,
        'description': ocrText,
        'reminder_at': reminderDate?.toIso8601String(),
        'file_path': imagePath,
        'is_archived': false,
      });

      final row = inserted.first;
      final doc = ScannedDocument(
        id: row['id'] as String,
        title: row['title'] as String,
        tags: tags,
        imagePath: row['file_path'] as String?,
        ocrText: row['description'] as String? ?? '',
        reminderDate: row['reminder_at'] != null ? DateTime.tryParse(row['reminder_at'] as String) : null,
        reminderType: row['doc_type'] as String? ?? 'Overig',
        createdAt: DateTime.tryParse((row['created_at'] as String?) ?? '') ?? DateTime.now(),
        updatedAt: DateTime.tryParse((row['updated_at'] as String?) ?? '') ?? DateTime.now(),
      );
      _docs = [doc, ..._docs];
      notifyListeners();
    } catch (e) {
      debugPrint('ScannedDocumentService add failed: $e');
      rethrow;
    }
  }
}
