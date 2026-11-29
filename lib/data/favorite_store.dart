import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan id resep favorit. Sejak UAS, data disimpan permanen
/// di perangkat memakai shared_preferences.
class FavoriteStore extends ChangeNotifier {
  FavoriteStore._();
  static final FavoriteStore instance = FavoriteStore._();

  static const _key = 'favorite_ids';
  final Set<int> _ids = {};

  Set<int> get ids => Set.unmodifiable(_ids);

  bool isFavorite(int id) => _ids.contains(id);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _ids
      ..clear()
      ..addAll((prefs.getStringList(_key) ?? []).map(int.parse));
  }

  Future<void> toggle(int id) async {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _ids.map((e) => '$e').toList());
  }
}
