import 'package:flutter/foundation.dart';
import 'package:scan__vind/models/location.dart';
import 'package:scan__vind/supabase/supabase_config.dart';

class LocationService extends ChangeNotifier {
  List<Location> _locations = [];
  bool _isLoading = false;

  static const String defaultHomeLocationName = 'Thuis';
  static const String defaultHomeLocationType = 'Home';

  List<Location> get locations => _locations;
  bool get isLoading => _isLoading;

  Future<void> loadLocations() async {
    final uid = SupabaseApp.uid;
    _isLoading = true;
    notifyListeners();
    try {
      if (uid == null) {
        _locations = [];
        return;
      }

      final rows = await SupabaseService.select(
        'locations',
        filters: {'owner_user_id': uid},
        orderBy: 'created_at',
        ascending: true,
      );

      if (rows.isEmpty) {
        // Guarantee every account starts with a default "Thuis" location.
        try {
          final inserted = await SupabaseService.insert('locations', {
            'owner_user_id': uid,
            'name': defaultHomeLocationName,
            'type': defaultHomeLocationType,
            'address': null,
            'image_url': null,
            'is_active': true,
          });
          _locations = [Location.fromJson(inserted.first)];
        } catch (e) {
          debugPrint('LocationService failed to create default Home location: $e');
          _locations = [];
        }
      } else {
        _locations = rows.map((e) => Location.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('LocationService loadLocations failed: $e');
      _locations = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Location?> addLocation({required String name, required String type, String? address, String? imageUrl}) async {
    final uid = SupabaseApp.requireUid();
    try {
      final inserted = await SupabaseService.insert('locations', {
        'owner_user_id': uid,
        'name': name.trim(),
        'type': type.trim(),
        'address': address,
        'image_url': imageUrl,
        'is_active': true,
      });
      final loc = Location.fromJson(inserted.first);
      _locations = [..._locations, loc];
      notifyListeners();
      return loc;
    } catch (e) {
      debugPrint('LocationService addLocation failed: $e');
      rethrow;
    }
  }

  Future<void> updateLocation(Location location) async {
    try {
      await SupabaseService.update(
        'locations',
        {
          'name': location.name,
          'type': location.type,
          'address': location.address,
          'image_url': location.imageUrl,
          'updated_at': DateTime.now().toIso8601String(),
        },
        filters: {'id': location.id},
      );
      final idx = _locations.indexWhere((l) => l.id == location.id);
      if (idx != -1) {
        _locations[idx] = location.copyWith(updatedAt: DateTime.now());
        notifyListeners();
      }
    } catch (e) {
      debugPrint('LocationService updateLocation failed: $e');
      rethrow;
    }
  }

  Future<void> deleteLocation(String id) async {
    try {
      await SupabaseService.delete('locations', filters: {'id': id});
      _locations = _locations.where((l) => l.id != id).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('LocationService deleteLocation failed: $e');
      rethrow;
    }
  }

  Location? getLocationById(String id) {
    try {
      return _locations.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }
}
